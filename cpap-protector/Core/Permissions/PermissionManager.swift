import AVFoundation
import UserNotifications

@Observable
final class PermissionManager {
    var microphoneGranted = false
    var notificationGranted = false

    var allPermissionsGranted: Bool {
        microphoneGranted && notificationGranted
    }

    func checkCurrentStatus() async {
        microphoneGranted = AVAudioApplication.shared.recordPermission == .granted

        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationGranted = settings.authorizationStatus == .authorized
    }

    func requestMicrophonePermission() async -> Bool {
        if AVAudioApplication.shared.recordPermission == .granted {
            microphoneGranted = true
            return true
        }
        let granted = await AVAudioApplication.requestRecordPermission()
        microphoneGranted = granted
        Log.permission.info("Microphone permission: \(granted)")
        return granted
    }

    func requestNotificationPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            notificationGranted = granted
            Log.permission.info("Notification permission: \(granted)")
            return granted
        } catch {
            Log.permission.error("Notification permission error: \(error)")
            return false
        }
    }
}
