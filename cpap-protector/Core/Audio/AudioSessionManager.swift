import AVFoundation

final class AudioSessionManager {
    private let session = AVAudioSession.sharedInstance()

    func configure() throws {
        try session.setCategory(
            .playAndRecord,
            mode: .measurement,
            options: [.defaultToSpeaker, .allowBluetoothA2DP]
        )
        try session.setActive(true, options: .notifyOthersOnDeactivation)
        Log.audio.info("Audio session configured")
    }

    func deactivate() {
        do {
            try session.setActive(false, options: .notifyOthersOnDeactivation)
            Log.audio.info("Audio session deactivated")
        } catch {
            Log.audio.error("Failed to deactivate audio session: \(error)")
        }
    }

    func addInterruptionObserver(_ handler: @escaping @Sendable (AVAudioSession.InterruptionType) -> Void) -> any NSObjectProtocol {
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: session,
            queue: .main
        ) { notification in
            guard let typeValue = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }
            handler(type)
        }
    }
}
