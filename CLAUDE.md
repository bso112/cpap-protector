# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

CPAP Protector (branded "CPAP Guard") is an iOS app that monitors audio during sleep to detect snoring via on-device ML sound classification. When snoring is detected (indicating a CPAP mask may have come off), it triggers multi-modal alarms. All UI text is in Korean.

## Build & Run

- **Xcode project:** `cpap-protector.xcodeproj` (no workspace, no CocoaPods/SPM dependencies)
- **iOS deployment target:** 17.0
- **Scheme:** `cpap-protector`
- **No third-party dependencies** — uses only Apple frameworks (AVFoundation, SoundAnalysis, CoreHaptics, UserNotifications, SwiftUI, Observation)
- Build via Xcode or: `xcodebuild -project cpap-protector.xcodeproj -scheme cpap-protector -sdk iphonesimulator build`
- No test target currently exists

## Architecture

**MVVM with @Observable** (Swift Observation framework, not Combine ObservableObject).

### Audio Pipeline

```
Microphone → AudioSessionManager → AudioStreamAnalyzer → SnoringClassifier → MonitoringViewModel
```

1. **AudioSessionManager** — Configures AVAudioSession (`.playAndRecord`, `.measurement` mode), handles audio interruptions
2. **AudioStreamAnalyzer** — Runs `AVAudioEngine` with tap on input node (8192-byte buffer), feeds buffers to `SNAudioStreamAnalyzer` on a dedicated `analysisQueue`
3. **SnoringClassifier** — Wraps `SNClassifySoundRequest` (Apple's built-in sound classifier), implements `SNResultsObserving`, fires callback when confidence ≥ threshold

### Alarm System

```
AlarmController (orchestrator, @Observable)
├── HapticAlarmEngine    — CoreHaptics pulse pattern (20 cycles)
├── AudioAlarmPlayer     — Plays alarm.caf (falls back to generated 880Hz sine wave)
└── NotificationAlarmService — Time-sensitive Korean notification
```

`AlarmConfiguration` (persisted as JSON in UserDefaults) controls which alarm channels are enabled, sensitivity threshold (0.5–0.9), and volume.

### App Flow

- **Onboarding** (first launch): permission requests for microphone + notifications, then sets UserDefaults flag
- **ContentView**: Navigation hub, gates onboarding vs main monitoring screen
- **MonitoringView**: States are `idle` → `monitoring` → `alarming` (or `paused` on audio interruption)
- **SettingsView**: Sensitivity, alarm toggles, volume

## Key Conventions

- **Threading**: Detection callbacks dispatched to main thread; audio analysis on dedicated serial queue (`com.cpap-protector.analysis`); `nonisolated(unsafe)` used for @Sendable callbacks
- **Idle timer disabled** during active monitoring to prevent screen lock
- **Background audio** enabled via `UIBackgroundModes: audio` in Info.plist
- **Structured logging** via `OSLog` with categories: Audio, Detection, Alarm, Permission (see `Utilities/Logger.swift`)
- **Models** (`SnoringDetection`, `MonitoringSession`, `AlarmConfiguration`) are all `Sendable`
- **Constants** centralized in `Utilities/Constants.swift` (buffer sizes, thresholds, haptic parameters)
