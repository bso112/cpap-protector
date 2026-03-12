import SoundAnalysis

nonisolated final class SnoringClassifier: NSObject, SNResultsObserving {
    nonisolated(unsafe) var onDetection: (@Sendable (SnoringDetection) -> Void)?
    nonisolated(unsafe) var onError: (@Sendable (Error) -> Void)?

    private let threshold: Double

    init(threshold: Double = Constants.Detection.defaultThreshold) {
        self.threshold = threshold
        super.init()
    }

    func createRequest() throws -> SNClassifySoundRequest {
        let request = try SNClassifySoundRequest(classifierIdentifier: .version1)
        return request
    }

    func request(_ request: SNRequest, didProduce result: SNResult) {
        guard let classification = result as? SNClassificationResult else { return }

        guard let snoring = classification.classifications.first(where: { $0.identifier == "snoring" }),
              snoring.confidence >= threshold else { return }

        let detection = SnoringDetection(
            timestamp: Date(),
            confidence: Double(snoring.confidence),
            classification: snoring.identifier
        )

        Log.detection.info("Snoring detected: confidence=\(snoring.confidence)")
        onDetection?(detection)
    }

    func request(_ request: SNRequest, didFailWithError error: Error) {
        Log.detection.error("Classification error: \(error)")
        onError?(error)
    }

    func requestDidComplete(_ request: SNRequest) {
        Log.detection.info("Classification request completed")
    }
}
