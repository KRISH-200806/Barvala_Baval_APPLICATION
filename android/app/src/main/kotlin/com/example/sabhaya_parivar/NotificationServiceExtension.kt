package com.sabhayaparivar.app

import com.onesignal.notifications.INotificationReceivedEvent
import com.onesignal.notifications.INotificationServiceExtension

/**
 * Runs for every OneSignal push before it is displayed, including when the app is closed.
 * Drops a push whose title and body match one received in the last few seconds, so a message
 * the backend sends twice (different notification IDs, same content) is shown only once.
 * Foreground duplicates are handled in OneSignalService.showLocalNotification (Dart).
 *
 * Registered in AndroidManifest.xml via the com.onesignal.NotificationServiceExtension meta-data.
 */
class NotificationServiceExtension : INotificationServiceExtension {
    override fun onNotificationReceived(event: INotificationReceivedEvent) {
        val notification = event.notification
        if (notification.title == null && notification.body == null) return

        if (isDuplicate("${notification.title}|${notification.body}")) {
            event.preventDefault()
        }
    }

    companion object {
        private const val DUPLICATE_WINDOW_MS = 10_000L
        private val recentNotifications = HashMap<String, Long>()

        @Synchronized
        private fun isDuplicate(key: String): Boolean {
            val now = System.currentTimeMillis()
            recentNotifications.entries.removeAll { now - it.value > DUPLICATE_WINDOW_MS }
            if (recentNotifications.containsKey(key)) return true
            recentNotifications[key] = now
            return false
        }
    }
}
