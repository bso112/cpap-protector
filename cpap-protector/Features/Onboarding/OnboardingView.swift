import SwiftUI

struct OnboardingView: View {
    @Bindable var viewModel: OnboardingViewModel
    var onComplete: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            switch viewModel.currentStep {
            case .welcome:
                welcomeStep
            case .microphone:
                microphoneStep
            case .notification:
                notificationStep
            case .complete:
                completeStep
            }

            Spacer()
        }
        .padding(32)
    }

    private var welcomeStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "lungs.fill")
                .font(.system(size: 72))
                .foregroundStyle(.blue)

            Text("CPAP Guard")
                .font(.largeTitle.bold())

            Text("CPAP 마스크 이탈 시 코골이를 감지하고\n알람으로 알려드립니다.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button("시작하기") {
                viewModel.currentStep = .microphone
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    private var microphoneStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "mic.fill")
                .font(.system(size: 72))
                .foregroundStyle(.orange)

            Text("마이크 권한")
                .font(.title.bold())

            Text("코골이 소리를 감지하기 위해\n마이크 접근 권한이 필요합니다.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                Label("모니터링 중 상단에 오렌지색 표시기가 나타납니다", systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Button("마이크 권한 허용") {
                Task {
                    await viewModel.requestMicrophone()
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    private var notificationStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "bell.fill")
                .font(.system(size: 72))
                .foregroundStyle(.yellow)

            Text("알림 권한")
                .font(.title.bold())

            Text("코골이 감지 시 알림을 보내기 위해\n알림 권한이 필요합니다.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button("알림 권한 허용") {
                Task {
                    await viewModel.requestNotification()
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    private var completeStep: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.green)

            Text("준비 완료!")
                .font(.title.bold())

            Text("모든 설정이 완료되었습니다.\n이제 CPAP Guard를 사용할 수 있습니다.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button("시작하기") {
                viewModel.completeOnboarding()
                onComplete()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }
}
