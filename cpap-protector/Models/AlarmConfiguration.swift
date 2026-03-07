import Foundation

struct AlarmConfiguration: Codable, Sendable, Equatable {
    var sensitivityThreshold: Double
    var soundEnabled: Bool
    var hapticEnabled: Bool
    var notificationEnabled: Bool
    var alarmVolume: Float

    static let `default` = AlarmConfiguration(
        sensitivityThreshold: 0.7,
        soundEnabled: true,
        hapticEnabled: true,
        notificationEnabled: true,
        alarmVolume: 1.0
    )
}
