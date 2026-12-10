package br.com.familyshield.familyshield

import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.EventChannel
import java.util.concurrent.Executors

object CaptureRuntime {
    val executor = Executors.newSingleThreadExecutor()
    val main = Handler(Looper.getMainLooper())
    @Volatile var connected = false
    @Volatile var sink: EventChannel.EventSink? = null
    @Volatile var storageError = false
    private var store: CaptureStore? = null
    fun store(context: Context): CaptureStore = synchronized(this) {
        store ?: CaptureStore(context.applicationContext).also { store = it }
    }
    fun preferences(context: Context) = context.getSharedPreferences("notification_capture", Context.MODE_PRIVATE)
    fun enabled(context: Context) = preferences(context).getBoolean("enabled", false)
    fun granted(context: Context): Boolean {
        val component = ComponentName(context, WhatsAppNotificationListener::class.java)
        return if (Build.VERSION.SDK_INT >= 27) context.getSystemService(NotificationManager::class.java).isNotificationListenerAccessGranted(component)
        else Settings.Secure.getString(context.contentResolver, "enabled_notification_listeners")?.split(':')?.any { ComponentName.unflattenFromString(it) == component } == true
    }
    fun changed() { main.post { sink?.success(true) } }
    fun status(context: Context): Map<String, Any> = mapOf(
        "enabled" to enabled(context), "granted" to granted(context), "connected" to connected,
        "notificationsAllowed" to SecurityAlerts.allowed(context), "storageError" to storageError,
        "overlayEnabled" to RiskOverlay.enabled(context), "overlayGranted" to RiskOverlay.granted(context),
        "lastAlert" to (preferences(context).getString("lastAlert", "Nenhum alerta real avaliado ainda.") ?: ""),
        "lastAlertAt" to preferences(context).getLong("lastAlertAt", 0),
    )
}
