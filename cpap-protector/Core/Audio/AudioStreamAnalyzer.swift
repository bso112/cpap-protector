import AVFoundation
import SoundAnalysis

final class AudioStreamAnalyzer {
    private let audioEngine = AVAudioEngine()
    private var analyzer: SNAudioStreamAnalyzer?
    private let analysisQueue = DispatchQueue(label: "com.cpap-protector.analysis")
    private(set) var isRunning = false

    var isEngineRunning: Bool {
        audioEngine.isRunning
    }

    func start(with classifier: SnoringClassifier) throws {
        // 이미 실제로 동작 중이면 스킵
        if isRunning && audioEngine.isRunning { return }

        // 이전 상태 정리 후 재시작
        cleanUp()

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        analyzer = SNAudioStreamAnalyzer(format: recordingFormat)

        let request = try classifier.createRequest()
        try analyzer?.add(request, withObserver: classifier)

        inputNode.installTap(
            onBus: 0,
            bufferSize: Constants.Audio.bufferSize,
            format: recordingFormat
        ) { [weak self] buffer, time in
            self?.analysisQueue.async {
                self?.analyzer?.analyze(buffer, atAudioFramePosition: time.sampleTime)
            }
        }

        audioEngine.prepare()
        try audioEngine.start()
        isRunning = true
        Log.audio.info("Audio stream analyzer started")
    }

    func stop() {
        cleanUp()
        Log.audio.info("Audio stream analyzer stopped")
    }

    private func cleanUp() {
        if isRunning {
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        audioEngine.stop()
        analyzer?.removeAllRequests()
        analyzer = nil
        isRunning = false
    }
}
