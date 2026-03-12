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

    struct InterruptionEvent: Sendable {
        let type: AVAudioSession.InterruptionType
        let shouldResume: Bool
    }

    func addInterruptionObserver(_ handler: @escaping @Sendable (InterruptionEvent) -> Void) -> any NSObjectProtocol {
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: session,
            queue: .main
        ) { notification in
            guard let typeValue = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

            var shouldResume = true
            if type == .ended,
               let optionsValue = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt {
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                shouldResume = options.contains(.shouldResume)
            }

            handler(InterruptionEvent(type: type, shouldResume: shouldResume))
        }
    }
}
