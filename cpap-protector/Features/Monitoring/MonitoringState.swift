import Foundation

enum MonitoringState: Sendable {
    case idle
    case monitoring
    case alarming
    case paused

    var displayText: String {
        switch self {
        case .idle: "대기 중"
        case .monitoring: "모니터링 중"
        case .alarming: "코골이 감지!"
        case .paused: "일시 정지"
        }
    }

    var isActive: Bool {
        self == .monitoring || self == .alarming
    }
}
