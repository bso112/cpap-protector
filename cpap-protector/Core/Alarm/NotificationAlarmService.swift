import UserNotifications

final class NotificationAlarmService {
    private let center = UNUserNotificationCenter.current()

    func sendAlarmNotification() {
        let content = UNMutableNotificationContent()
        content.title = "코골이 감지!"
        content.body = "CPAP 마스크를 확인해주세요."
        content.sound = .defaultCritical
        content.interruptionLevel = .timeSensitive

        let request = UNNotificationRequest(
            identifier: "snoring_alarm_\(UUID().uuidString)",
            content: content,
            trigger: nil
        )

        center.add(request) { error in
            if let error {
                Log.alarm.error("Notification failed: \(error)")
            } else {
                Log.alarm.info("Alarm notification sent")
            }
        }
    }

    func cancelAllAlarmNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
}
