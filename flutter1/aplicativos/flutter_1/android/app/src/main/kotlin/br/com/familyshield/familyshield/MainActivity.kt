package br.com.familyshield.familyshield

import io.flutter.embedding.android.FlutterActivity
import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import android.content.ComponentName
import android.provider.Settings
import android.service.notification.NotificationListenerService

class MainActivity : FlutterActivity() {
    private var permissionResult: MethodChannel.Result? = null
    private var demoAfterPermission = false
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "familyshield/capture_events").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) { CaptureRuntime.sink = events; events.success(true) }
            override fun onCancel(arguments: Any?) { CaptureRuntime.sink = null }
        })
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "familyshield/capture").setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(CaptureRuntime.status(this))
                "openOverlaySettings" -> try {
                    startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, android.net.Uri.parse("package:$packageName")))
                    result.success(null)
                } catch (_: RuntimeException) { result.error("unavailable", "Permissão de exibição indisponível.", null) }
                "setOverlay" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    if (CaptureRuntime.preferences(this).edit().putBoolean("overlay", enabled).commit()) {
                        if (!enabled) RiskOverlay.hide()
                        CaptureRuntime.changed(); result.success(null)
                    } else result.error("storage", "Não foi possível salvar a preferência.", null)
                }
                "openSettings" -> try { startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)); result.success(null) }
                    catch (_: RuntimeException) { result.error("unavailable", "Configuração de acesso indisponível.", null) }
                "openAlertSettings" -> try {
                    val settings = SecurityAlerts.settingsIntent(this)
                    startActivity(settings); result.success(null)
                } catch (_: RuntimeException) { result.error("unavailable", "Configuração de alertas indisponível.", null) }
                "requestAlertsPermission" -> {
                    if (permissionResult != null) result.success(false)
                    else if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                        demoAfterPermission = false; permissionResult = result
                        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 410)
                    } else result.success(SecurityAlerts.allowed(this))
                }
                "setEnabled", "setAlerts", "pending", "acknowledge" -> {
                    val context = applicationContext
                    CaptureRuntime.executor.execute {
                        try {
                            var response: Any? = null
                            when (call.method) {
                                "setEnabled" -> {
                                    val enabled = call.argument<Boolean>("enabled") ?: false
                                    val prefs = CaptureRuntime.preferences(context)
                                    val edit = prefs.edit().putBoolean("enabled", enabled)
                                    if (enabled && !prefs.getBoolean("enabled", false)) edit.putLong("enabledAt", System.currentTimeMillis())
                                    check(edit.commit())
                                    if (!enabled) CaptureRuntime.main.post { RiskOverlay.hide() }
                                    if (enabled && Build.VERSION.SDK_INT >= 24 && CaptureRuntime.granted(context) && !CaptureRuntime.connected) {
                                        CaptureRuntime.main.post { NotificationListenerService.requestRebind(ComponentName(context, WhatsAppNotificationListener::class.java)) }
                                    }
                                    CaptureRuntime.changed()
                                }
                                "setAlerts" -> {
                                    val enabled = call.argument<Boolean>("enabled") ?: false
                                    check(CaptureRuntime.preferences(context).edit().putBoolean("alerts", enabled).commit())
                                    if (!enabled) CaptureRuntime.main.post { RiskOverlay.hide() }
                                }
                                "pending" -> response = CaptureRuntime.store(context).pending()
                                "acknowledge" -> CaptureRuntime.store(context).acknowledge(call.argument<List<String>>("ids") ?: emptyList())
                            }
                            CaptureRuntime.main.post { result.success(response) }
                        } catch (_: Exception) { CaptureRuntime.main.post { result.error("storage", "Não foi possível atualizar a captura local.", null) } }
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "familyshield/notifications").setMethodCallHandler { call, result ->
            if (call.method != "showDemo") { result.notImplemented() }
            else if (permissionResult != null) { result.success(false) }
            else if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                permissionResult = result
                demoAfterPermission = true
                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 410)
            } else { result.success(postDemo()) }
        }
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 410) {
            permissionResult?.success(grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED && if (demoAfterPermission) postDemo() else SecurityAlerts.allowed(this))
            permissionResult = null
        }
    }
    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        CaptureRuntime.sink = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
    private fun postDemo(): Boolean = SecurityAlerts.post(this, 92, demo = true)
}
