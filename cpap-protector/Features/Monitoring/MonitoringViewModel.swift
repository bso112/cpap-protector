import AVFoundation
import SwiftUI

@Observable
final class MonitoringViewModel {
    private(set) var state: MonitoringState = .idle
    private(set) var session: MonitoringSession?
    private(set) var lastDetection: SnoringDetection?

    let alarmController = AlarmController()

    private let audioSessionManager = AudioSessionManager()
    private let streamAnalyzer = AudioStreamAnalyzer()
    private var classifier: SnoringClassifier?
    private var interruptionObserver: (any NSObjectProtocol)?
    private var timer: Timer?

    var configuration: AlarmConfiguration {
        get { alarmController.configuration }
        set { alarmController.configuration = newValue }
    }

    func startMonitoring() {
        guard state == .idle || state == .paused else { return }

        do {
            try audioSessionManager.configure()

            classifier = SnoringClassifier(threshold: configuration.sensitivityThreshold)
            classifier?.onDetection = { [weak self] detection in
                DispatchQueue.main.async {
                    self?.handleDetection(detection)
                }
            }

            try streamAnalyzer.start(with: classifier!)

            alarmController.prepare()

            if state != .paused {
                session = MonitoringSession()
            }
            state = .monitoring

            UIApplication.shared.isIdleTimerDisabled = true

            startSessionTimer()
            observeInterruptions()

            Log.audio.info("Monitoring started")
        } catch {
            Log.audio.error("Failed to start monitoring: \(error)")
            state = .idle
        }
    }

    func stopMonitoring() {
        streamAnalyzer.stop()
        audioSessionManager.deactivate()
        alarmController.shutdown()

        if let observer = interruptionObserver {
            NotificationCenter.default.removeObserver(observer)
            interruptionObserver = nil
        }

        timer?.invalidate()
        timer = nil

        session?.endTime = Date()
        state = .idle
        classifier = nil

        UIApplication.shared.isIdleTimerDisabled = false

        Log.audio.info("Monitoring stopped")
    }

    func dismissAlarm() {
        alarmController.dismissAlarm()
        state = .monitoring
        Log.alarm.info("Alarm dismissed, resuming monitoring")
    }

    private func handleDetection(_ detection: SnoringDetection) {
        lastDetection = detection
        session?.detectionCount += 1

        guard state == .monitoring else { return }

        state = .alarming
        alarmController.triggerAlarm()
    }

    private func startSessionTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.session = self?.session
        }
    }

    private func observeInterruptions() {
        interruptionObserver = audioSessionManager.addInterruptionObserver { [weak self] type in
            DispatchQueue.main.async {
                switch type {
                case .began:
                    self?.streamAnalyzer.stop()
                    self?.state = .paused
                    Log.audio.info("Audio interrupted - paused")
                case .ended:
                    self?.startMonitoring()
                    Log.audio.info("Audio interruption ended - resuming")
                @unknown default:
                    break
                }
            }
        }
    }
}
