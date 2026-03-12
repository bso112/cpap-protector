import Foundation

nonisolated enum Constants {
    enum Audio {
        static let bufferSize: UInt32 = 8192
        static let sampleRate: Double = 44100.0
    }

    enum Detection {
        static let defaultThreshold: Double = 0.7
        static let minThreshold: Double = 0.5
        static let maxThreshold: Double = 0.9
        static let thresholdStep: Double = 0.05
        static let alarmCooldown: TimeInterval = 5.0
    }

    enum Haptic {
        static let pulseFrequency: Float = 10.0
        static let intensity: Float = 1.0
        static let sharpness: Float = 1.0
        static let pulseDuration: TimeInterval = 0.05
        static let pauseDuration: TimeInterval = 0.05
    }

    enum UserDefaultsKeys {
        static let alarmConfiguration = "alarmConfiguration"
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
    }
}
