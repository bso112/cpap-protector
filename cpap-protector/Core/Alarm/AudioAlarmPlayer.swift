import AVFoundation

final class AudioAlarmPlayer {
    private var player: AVAudioPlayer?
    private var isPlaying = false

    func startAlarm(volume: Float = 1.0) {
        guard !isPlaying else { return }

        guard let url = Bundle.main.url(forResource: "alarm", withExtension: "caf") else {
            Log.alarm.error("alarm.caf not found, using system sound fallback")
            startFallbackAlarm(volume: volume)
            return
        }

        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1
            player?.volume = volume
            player?.play()
            isPlaying = true
            Log.alarm.info("Audio alarm started")
        } catch {
            Log.alarm.error("Audio alarm failed: \(error)")
            startFallbackAlarm(volume: volume)
        }
    }

    func stopAlarm() {
        guard isPlaying else { return }
        player?.stop()
        player = nil
        isPlaying = false
        Log.alarm.info("Audio alarm stopped")
    }

    private func startFallbackAlarm(volume: Float) {
        let sampleRate: Double = 44100
        let duration: Double = 1.0
        let frequency: Double = 880.0
        let frameCount = Int(sampleRate * duration)

        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else { return }
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount)) else { return }
        buffer.frameLength = AVAudioFrameCount(frameCount)

        guard let floatData = buffer.floatChannelData?[0] else { return }
        for i in 0..<frameCount {
            let sample = sin(2.0 * .pi * frequency * Double(i) / sampleRate)
            floatData[i] = Float(sample) * 0.8
        }

        do {
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("alarm_fallback.caf")
            let file = try AVAudioFile(forWriting: tempURL, settings: format.settings)
            try file.write(from: buffer)

            player = try AVAudioPlayer(contentsOf: tempURL)
            player?.numberOfLoops = -1
            player?.volume = volume
            player?.play()
            isPlaying = true
            Log.alarm.info("Fallback audio alarm started")
        } catch {
            Log.alarm.error("Fallback alarm also failed: \(error)")
        }
    }
}
