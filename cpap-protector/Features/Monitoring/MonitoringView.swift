import SwiftUI

struct MonitoringView: View {
    @Bindable var viewModel: MonitoringViewModel

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            statusIndicator

            sessionInfo

            Spacer()

            if viewModel.state == .alarming {
                dismissButton
            } else {
                controlButton
            }

            batteryHint
        }
        .padding(24)
    }

    private var statusIndicator: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.15))
                    .frame(width: 180, height: 180)

                Circle()
                    .fill(statusColor.opacity(0.3))
                    .frame(width: 140, height: 140)

                Image(systemName: statusIcon)
                    .font(.system(size: 48))
                    .foregroundStyle(statusColor)
            }

            Text(viewModel.state.displayText)
                .font(.title2.bold())
                .foregroundStyle(statusColor)
        }
    }

    private var sessionInfo: some View {
        VStack(spacing: 8) {
            if let session = viewModel.session, viewModel.state.isActive {
                Text(session.formattedDuration)
                    .font(.system(.title, design: .monospaced))
                    .foregroundStyle(.secondary)

                if session.detectionCount > 0 {
                    Text("감지 횟수: \(session.detectionCount)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if let detection = viewModel.lastDetection, viewModel.state == .alarming {
                Text("신뢰도: \(Int(detection.confidence * 100))%")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
    }

    private var controlButton: some View {
        Button {
            if viewModel.state == .idle || viewModel.state == .paused {
                viewModel.startMonitoring()
            } else {
                viewModel.stopMonitoring()
            }
        } label: {
            Text(viewModel.state == .monitoring ? "모니터링 중지" : "모니터링 시작")
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(viewModel.state == .monitoring ? Color.red : Color.blue)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private var dismissButton: some View {
        Button {
            viewModel.dismissAlarm()
        } label: {
            Text("알람 해제")
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.orange)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private var batteryHint: some View {
        Group {
            if viewModel.state.isActive {
                Label("충전기 연결을 권장합니다", systemImage: "battery.100.bolt")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var statusColor: Color {
        switch viewModel.state {
        case .idle: .gray
        case .monitoring: .green
        case .alarming: .red
        case .paused: .yellow
        }
    }

    private var statusIcon: String {
        switch viewModel.state {
        case .idle: "moon.zzz"
        case .monitoring: "waveform"
        case .alarming: "exclamationmark.triangle.fill"
        case .paused: "pause.circle"
        }
    }
}
