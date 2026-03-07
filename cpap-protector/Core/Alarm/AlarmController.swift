import Foundation

@Observable
final class AlarmController {
    private(set) var isAlarming = false

    private let hapticEngine = HapticAlarmEngine()
    private let audioPlayer = AudioAlarmPlayer()
    private let notificationService = NotificationAlarmService()

    var configuration = AlarmConfiguration.default

    func prepare() {
        hapticEngine.prepare()
    }

    func triggerAlarm() {
        guard !isAlarming else { return }
        isAlarming = true
        Log.alarm.info("Alarm triggered")

        if configuration.hapticEnabled {
            hapticEngine.startAlarm()
        }
        if configuration.soundEnabled {
            audioPlayer.startAlarm(volume: configuration.alarmVolume)
        }
        if configuration.notificationEnabled {
            notificationService.sendAlarmNotification()
        }
    }

    func dismissAlarm() {
        guard isAlarming else { return }
        hapticEngine.stopAlarm()
        audioPlayer.stopAlarm()
        notificationService.cancelAllAlarmNotifications()
        isAlarming = false
        Log.alarm.info("Alarm dismissed")
    }

    func shutdown() {
        dismissAlarm()
        hapticEngine.shutdown()
    }
}
