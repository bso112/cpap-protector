@_exported import OSLog

nonisolated enum Log {
    static let audio = Logger(subsystem: Bundle.main.bundleIdentifier ?? "cpap-protector", category: "Audio")
    static let detection = Logger(subsystem: Bundle.main.bundleIdentifier ?? "cpap-protector", category: "Detection")
    static let alarm = Logger(subsystem: Bundle.main.bundleIdentifier ?? "cpap-protector", category: "Alarm")
    static let permission = Logger(subsystem: Bundle.main.bundleIdentifier ?? "cpap-protector", category: "Permission")
}
