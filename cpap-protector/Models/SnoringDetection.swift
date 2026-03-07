import Foundation

struct SnoringDetection: Sendable {
    let timestamp: Date
    let confidence: Double
    let classification: String

    var isSnoring: Bool {
        classification == "snoring"
    }
}
