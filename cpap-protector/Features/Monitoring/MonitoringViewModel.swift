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
    private var foregroundObserver: (any NSObjectProtocol)?
    private var backgroundObserver: (any NSObjectProtocol)?
    private var timer: Timer?
    private var lastAlarmDismissedAt: Date?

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
            classifier?.onError = { [weak self] _ in
                DispatchQueue.main.async {
                    guard let self, self.state == .monitoring else { return }
                    Log.audio.info("Classification error detected, will recover on foreground return")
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
            observeAppLifecycle()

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
        if let observer = foregroundObserver {
            NotificationCenter.default.removeObserver(observer)
            foregroundObserver = nil
        }
        if let observer = backgroundObserver {
            NotificationCenter.default.removeObserver(observer)
            backgroundObserver = nil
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
        lastAlarmDismissedAt = Date()
        state = .monitoring
        Log.alarm.info("Alarm dismissed, resuming monitoring")
    }

    private func handleDetection(_ detection: SnoringDetection) {
        lastDetection = detection
        session?.detectionCount += 1

        guard state == .monitoring else { return }

        // 알람 해제 직후 쿨다운 (5초) — 버퍼에 남은 감지 결과로 즉시 재알람 방지
        if let dismissedAt = lastAlarmDismissedAt,
           Date().timeIntervalSince(dismissedAt) < Constants.Detection.alarmCooldown {
            return
        }

        state = .alarming
        alarmController.triggerAlarm()
    }

    private func startSessionTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.session = self?.session
        }
    }

    private func restartPipeline() {
        do {
            try audioSessionManager.configure()

            // 항상 새로 생성 — 백그라운드 CoreML 에러 후 기존 classifier 상태가 망가질 수 있음
            classifier = SnoringClassifier(threshold: configuration.sensitivityThreshold)
            classifier?.onDetection = { [weak self] detection in
                DispatchQueue.main.async {
                    self?.handleDetection(detection)
                }
            }
            classifier?.onError = { [weak self] _ in
                DispatchQueue.main.async {
                    guard let self, self.state == .monitoring else { return }
                    Log.audio.info("Classification error detected, will recover on foreground return")
                }
            }

            try streamAnalyzer.start(with: classifier!)
            Log.audio.info("Pipeline restarted successfully")
        } catch {
            Log.audio.error("Failed to restart pipeline: \(error)")
        }
    }

    private func observeAppLifecycle() {
        // 백그라운드 진입 시 분석기 중단 — CoreML GPU 에러 원천 차단
        backgroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self, self.state == .monitoring || self.state == .alarming else { return }
            Log.audio.info("App entering background, stopping analyzer to prevent GPU error")
            self.streamAnalyzer.stop()
            self.classifier = nil
        }

        // 포그라운드 복귀 시 파이프라인 재시작
        foregroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self, self.state == .monitoring || self.state == .alarming else { return }
            Log.audio.info("App returning to foreground, restarting pipeline")
            self.restartPipeline()
        }
    }

    private func observeInterruptions() {
        interruptionObserver = audioSessionManager.addInterruptionObserver { [weak self] event in
            DispatchQueue.main.async {
                switch event.type {
                case .began:
                    self?.streamAnalyzer.stop()
                    self?.state = .paused
                    Log.audio.info("Audio interrupted - paused")
                case .ended:
                    if event.shouldResume {
                        self?.restartPipeline()
                        self?.state = .monitoring
                        Log.audio.info("Audio interruption ended - resuming")
                    } else {
                        Log.audio.info("Audio interruption ended - system advised not to resume")
                    }
                @unknown default:
                    break
                }
            }
        }
    }
}
