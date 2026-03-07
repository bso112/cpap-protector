import AVFoundation
import SoundAnalysis

final class AudioStreamAnalyzer {
    private let audioEngine = AVAudioEngine()
    private var analyzer: SNAudioStreamAnalyzer?
    private let analysisQueue = DispatchQueue(label: "com.cpap-protector.analysis")
    private var isRunning = false

    func start(with classifier: SnoringClassifier) throws {
        guard !isRunning else { return }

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
        guard isRunning else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        analyzer?.removeAllRequests()
        analyzer = nil
        isRunning = false
        Log.audio.info("Audio stream analyzer stopped")
    }
}
