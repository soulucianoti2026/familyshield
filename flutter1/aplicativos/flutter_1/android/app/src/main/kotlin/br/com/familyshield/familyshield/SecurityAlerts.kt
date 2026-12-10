package br.com.familyshield.familyshield

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.media.AudioAttributes
import android.net.Uri
import android.provider.Settings
import android.media.AudioManager

object SecurityAlerts {
    // Sound is immutable after creation: a versioned channel upgrades existing installs.
    const val channel = "familyshield_risk_siren_v2"
    private val vibration = longArrayOf(0, 250, 150, 250, 150, 400)
    private fun sound(context: Context) = Uri.parse("android.resource://${context.packageName}/raw/${context.resources.getResourceEntryName(R.raw.risk_siren)}")
    private fun audio() = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION)
        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()

    fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < 26) return
        val manager = context.getSystemService(NotificationManager::class.java)
        val description = "Aviso em destaque e sirene curta para mensagens com indicador de risco acima de 30/100."
        manager.getNotificationChannel(channel)?.let {
            if (it.description != description) {
                it.description = description
                manager.createNotificationChannel(it)
            }
            return
        }
        val old = manager.getNotificationChannel("familyshield_risk")
        val next = NotificationChannel(channel, "Possível golpe · sirene", old?.importance ?: NotificationManager.IMPORTANCE_HIGH)
        next.description = description
        val customSound = Build.VERSION.SDK_INT >= 30 && old?.hasUserSetSound() == true
        next.setSound(if (customSound) old?.sound else sound(context), audio())
        next.enableVibration(true)
        next.vibrationPattern = vibration
        next.lockscreenVisibility = Notification.VISIBILITY_PRIVATE
        manager.createNotificationChannel(next)
    }

    fun settingsIntent(context: Context): Intent {
        ensureChannel(context)
        return if (Build.VERSION.SDK_INT >= 26) Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
            .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName).putExtra(Settings.EXTRA_CHANNEL_ID, channel)
        else Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:${context.packageName}"))
    }
    fun allowed(context: Context): Boolean {
        ensureChannel(context)
        if (Build.VERSION.SDK_INT >= 33 && context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return false
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 24 && !manager.areNotificationsEnabled()) return false
        return Build.VERSION.SDK_INT < 26 || manager.getNotificationChannel(channel)?.importance != NotificationManager.IMPORTANCE_NONE
    }
    fun post(context: Context, score: Int, demo: Boolean = false): Boolean {
        fun record(reason: String) {
            if (!demo) {
                CaptureRuntime.preferences(context).edit().putString("lastAlert", "$score/100 · $reason")
                    .putLong("lastAlertAt", System.currentTimeMillis()).apply()
                CaptureRuntime.changed()
            }
        }
        if (score <= 30) { record("Não disparado: pontuação até 30/100. O alarme exige mais de 30/100."); return false }
        if (!CaptureRuntime.preferences(context).getBoolean("alerts", true)) { record("Alertas desativados no app."); return false }
        RiskOverlay.show(context, score, demo)
        if (!allowed(context)) { record("Notificações bloqueadas no Android."); return false }
        val manager = context.getSystemService(NotificationManager::class.java)
        val intent = Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        val pending = PendingIntent.getActivity(context, 411, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, channel) else Notification.Builder(context)
        if (Build.VERSION.SDK_INT < 26) builder.setPriority(Notification.PRIORITY_HIGH).setSound(sound(context), audio()).setVibrate(vibration)
        // Each incoming message is a NEW alert, not an update of the permanent 411 notification.
        // Remove the previous alert to keep the tray bounded. OS cooldown/DND still applies.
        val prefs = CaptureRuntime.preferences(context)
        val previousId = prefs.getInt("riskNotificationId", 411)
        val nextId = if (previousId >= 1000000) 412 else previousId + 1
        if (!demo) {
            check(prefs.edit().putInt("riskNotificationId", nextId).commit())
            manager.cancel(previousId)
        }
        manager.notify(if (demo) 410 else nextId, builder.setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setContentTitle(if (demo) "TESTE · Sirene de segurança" else "Atenção: possível golpe!")
            .setContentText(if (demo) "Este é um teste do aviso com sirene do Family Shield." else "Risco $score/100. Não pague nem envie dados antes de verificar. Toque para conferir.")
            .setStyle(Notification.BigTextStyle().bigText(if (demo) "Demonstração do aviso de segurança." else "PARE E CONFIRME\nIndicador de risco: $score/100.\nNão pague, não informe senhas e confirme por outro canal."))
            .setColor(android.graphics.Color.RED)
            .setCategory(Notification.CATEGORY_ERROR)
            .setContentIntent(pending).setAutoCancel(true).setOnlyAlertOnce(false)
            .setVisibility(Notification.VISIBILITY_PRIVATE).build())
        val audioManager = context.getSystemService(AudioManager::class.java)
        val channelInfo = if (Build.VERSION.SDK_INT >= 26) manager.getNotificationChannel(channel) else null
        val reason = when {
            channelInfo != null && channelInfo.importance < NotificationManager.IMPORTANCE_HIGH -> "Publicado; canal sem prioridade alta. Confira aviso na tela."
            channelInfo != null && channelInfo.sound == null -> "Publicado; canal configurado sem som."
            audioManager.ringerMode != AudioManager.RINGER_MODE_NORMAL || audioManager.getStreamVolume(AudioManager.STREAM_NOTIFICATION) == 0 -> "Publicado; aparelho em silêncio/vibração ou volume zerado."
            manager.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_ALL -> "Publicado; Não Perturbe pode silenciar o aviso."
            else -> "Novo alerta com sirene solicitado ao Android."
        }
        record(reason)
        return true
    }
}
