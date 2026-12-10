package br.com.familyshield.familyshield

import android.app.Notification
import android.os.Build
import androidx.core.app.NotificationCompat
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

class WhatsAppNotificationListener : NotificationListenerService() {
    override fun onListenerConnected() {
        CaptureRuntime.connected = true
        CaptureRuntime.changed()
        // Recover currently visible, post-consent notifications after reconnection.
        if (CaptureRuntime.enabled(this)) {
            try { activeNotifications?.forEach { onNotificationPosted(it) } } catch (_: SecurityException) { }
        }
    }
    override fun onListenerDisconnected() { CaptureRuntime.connected = false; CaptureRuntime.changed() }
    override fun onDestroy() { CaptureRuntime.connected = false; CaptureRuntime.changed(); super.onDestroy() }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        // Filter before inspecting extras: never read notifications from other apps.
        if (sbn.packageName !in CapturePolicy.packages || !CaptureRuntime.enabled(this)) return
        val notification = sbn.notification
        if (notification.flags and (Notification.FLAG_GROUP_SUMMARY or Notification.FLAG_ONGOING_EVENT) != 0 || notification.category == Notification.CATEGORY_CALL) return
        val consentAt = CaptureRuntime.preferences(this).getLong("enabledAt", Long.MAX_VALUE)
        if (sbn.postTime < consentAt) return
        try {
            val style = NotificationCompat.MessagingStyle.extractMessagingStyleFromNotification(notification)
            if (style != null && style.messages.isNotEmpty()) {
                // MessagingStyle includes older messages and sometimes local replies.
                style.messages.takeLast(50).forEach { message ->
                    val sender = message.sender?.toString() ?: return@forEach
                    if (message.timestamp >= consentAt && message.timestamp <= System.currentTimeMillis() + 60000) {
                        enqueue(sbn, message.text?.toString().orEmpty(), sender, message.timestamp, message.timestamp)
                    }
                }
            } else {
                val extras = notification.extras ?: return
                val text = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()?.takeIf { it.isNotBlank() }
                    ?: extras.getCharSequence(Notification.EXTRA_TEXT)?.toString().orEmpty()
                // Fallback identity is stable across redraws with the same notification timestamp.
                val time = notification.`when`.takeIf { it > 0 } ?: 0L
                enqueue(sbn, text, extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty(), time, sbn.postTime)
            }
        } catch (_: RuntimeException) { /* Malformed/vendor-specific extras: skip, never log message content. */ }
    }

    private fun enqueue(sbn: StatusBarNotification, raw: String, sender: String, identityTime: Long, receivedAt: Long) {
        val text = raw.trim().take(4000)
        if (!CapturePolicy.usable(text)) return
        val id = CapturePolicy.id(sbn.packageName, sbn.key, sender, identityTime, text)
        val source = if (sbn.packageName == "com.whatsapp.w4b") "WhatsApp Business" else "WhatsApp"
        val context = applicationContext
        CaptureRuntime.executor.execute {
            if (!CaptureRuntime.enabled(context) || !CaptureRuntime.granted(context)) return@execute
            if (receivedAt < CaptureRuntime.preferences(context).getLong("enabledAt", Long.MAX_VALUE)) return@execute
            try {
                if (CaptureRuntime.store(context).append(id, text, source, receivedAt)) {
                    CaptureRuntime.storageError = false
                    CaptureRuntime.changed()
                    try { SecurityAlerts.post(context, CapturePolicy.score(text)) } catch (_: RuntimeException) {
                        CaptureRuntime.preferences(context).edit().putString("lastAlert", "Falha ao publicar alerta. Confira as permissões no Android.")
                            .putLong("lastAlertAt", System.currentTimeMillis()).apply()
                        CaptureRuntime.changed()
                    }
                }
            } catch (_: RuntimeException) { CaptureRuntime.storageError = true; CaptureRuntime.changed() }
        }
    }
}
