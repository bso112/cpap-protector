import CoreHaptics

final class HapticAlarmEngine {
    private var engine: CHHapticEngine?
    private var player: CHHapticAdvancedPatternPlayer?
    private var isPlaying = false

    func prepare() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            Log.alarm.info("Haptics not supported on this device")
            return
        }
        do {
            engine = try CHHapticEngine()
            engine?.resetHandler = { [weak self] in
                do {
                    try self?.engine?.start()
                } catch {
                    Log.alarm.error("Haptic engine reset failed: \(error)")
                }
            }
            try engine?.start()
            Log.alarm.info("Haptic engine prepared")
        } catch {
            Log.alarm.error("Haptic engine setup failed: \(error)")
        }
    }

    func startAlarm() {
        guard !isPlaying, let engine else { return }
        do {
            let pattern = try createPulsePattern()
            player = try engine.makeAdvancedPlayer(with: pattern)
            player?.loopEnabled = true
            try player?.start(atTime: CHHapticTimeImmediate)
            isPlaying = true
            Log.alarm.info("Haptic alarm started")
        } catch {
            Log.alarm.error("Haptic alarm start failed: \(error)")
        }
    }

    func stopAlarm() {
        guard isPlaying else { return }
        do {
            try player?.stop(atTime: CHHapticTimeImmediate)
            player = nil
            isPlaying = false
            Log.alarm.info("Haptic alarm stopped")
        } catch {
            Log.alarm.error("Haptic alarm stop failed: \(error)")
        }
    }

    func shutdown() {
        stopAlarm()
        engine?.stop()
        engine = nil
    }

    private func createPulsePattern() throws -> CHHapticPattern {
        var events: [CHHapticEvent] = []
        let pulseDuration = Constants.Haptic.pulseDuration
        let pauseDuration = Constants.Haptic.pauseDuration
        let cycleTime = pulseDuration + pauseDuration
        let pulseCount = 20

        for i in 0..<pulseCount {
            let relativeTime = Double(i) * cycleTime
            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: Constants.Haptic.intensity),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: Constants.Haptic.sharpness)
                ],
                relativeTime: relativeTime,
                duration: pulseDuration
            )
            events.append(event)
        }

        return try CHHapticPattern(events: events, parameters: [])
    }
}
