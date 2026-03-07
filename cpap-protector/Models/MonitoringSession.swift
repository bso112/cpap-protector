import Foundation

struct MonitoringSession: Sendable {
    let id: UUID
    let startTime: Date
    var endTime: Date?
    var detectionCount: Int

    init() {
        self.id = UUID()
        self.startTime = Date()
        self.endTime = nil
        self.detectionCount = 0
    }

    var duration: TimeInterval {
        (endTime ?? Date()).timeIntervalSince(startTime)
    }

    var formattedDuration: String {
        let total = Int(duration)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}
