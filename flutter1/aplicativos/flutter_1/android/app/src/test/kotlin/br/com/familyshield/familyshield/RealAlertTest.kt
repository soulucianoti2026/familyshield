package br.com.familyshield.familyshield

import android.app.Notification
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.os.UserHandle
import android.provider.Settings
import android.service.notification.StatusBarNotification
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import java.util.concurrent.TimeUnit

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [26])
class RealAlertTest {
    @Test fun capturedHighRiskMessagePublishesNewAudibleAlertAndDuplicatesDoNotRepeat() {
        val context = RuntimeEnvironment.getApplication()
        val prefs = CaptureRuntime.preferences(context)
        val now = System.currentTimeMillis()
        prefs.edit().clear().putBoolean("enabled", true).putBoolean("alerts", true).putLong("enabledAt", now - 1000).commit()
        Settings.Secure.putString(context.contentResolver, "enabled_notification_listeners",
            ComponentName(context, WhatsAppNotificationListener::class.java).flattenToString())
        val controller = Robolectric.buildService(WhatsAppNotificationListener::class.java).create()
        val service = controller.get()
        val manager = context.getSystemService(NotificationManager::class.java)
        fun send(text: String, time: Long) {
            val notification = Notification.Builder(context, "whatsapp_test")
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setStyle(Notification.MessagingStyle("Eu").addMessage(text, time, "Contato"))
                .build()
            service.onNotificationPosted(StatusBarNotification("com.whatsapp", "com.whatsapp", 1, null, 123, 0, 0,
                notification, UserHandle.getUserHandleForUid(0), time))
            CaptureRuntime.executor.submit {}.get(10, TimeUnit.SECONDS)
        }
        send("Pai, troquei de número, pague o Pix agora", now)
        val first = manager.activeNotifications.single()
        assertEquals(SecurityAlerts.channel, first.notification.channelId)
        assertEquals(0, first.notification.flags and Notification.FLAG_ONLY_ALERT_ONCE)
        val channel = manager.getNotificationChannel(SecurityAlerts.channel)
        assertEquals(NotificationManager.IMPORTANCE_HIGH, channel.importance)
        assertTrue(channel.sound.toString().endsWith("/raw/risk_siren"))
        assertTrue(prefs.getString("lastAlert", "")!!.startsWith("92/100"))
        send("Pai, troquei de número, pague o Pix agora", now)
        assertEquals(first.id, manager.activeNotifications.single().id)
        send("Pai, troquei de número, pague o Pix agora", now + 1)
        assertNotEquals(first.id, manager.activeNotifications.single().id)
        val latest = manager.activeNotifications.single().id
        send("Bom dia", now + 2)
        assertEquals(latest, manager.activeNotifications.single().id)
        assertTrue(prefs.getString("lastAlert", "")!!.contains("pontuação até 30/100"))
        assertFalse(SecurityAlerts.post(context, 30))
        assertEquals(latest, manager.activeNotifications.single().id)
        assertTrue(SecurityAlerts.post(context, 31))
        val boundaryAlert = manager.activeNotifications.single().id
        assertNotEquals(latest, boundaryAlert)
        send("Me manda um Pix urgente", now + 4)
        assertNotEquals(boundaryAlert, manager.activeNotifications.single().id)
        val latestAlert = manager.activeNotifications.single().id
        assertTrue(prefs.getString("lastAlert", "")!!.startsWith("65/100"))
        prefs.edit().putBoolean("alerts", false).commit()
        send("Pai, troquei de número, pague o Pix agora", now + 3)
        assertEquals(latestAlert, manager.activeNotifications.single().id)
        assertTrue(prefs.getString("lastAlert", "")!!.contains("desativados"))
        controller.destroy()
    }
}
