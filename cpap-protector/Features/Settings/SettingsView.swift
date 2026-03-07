import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: SettingsViewModel
    var onConfigurationChanged: ((AlarmConfiguration) -> Void)?

    var body: some View {
        Form {
            Section("감지 민감도") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("민감도")
                        Spacer()
                        Text("\(Int(viewModel.configuration.sensitivityThreshold * 100))%")
                            .foregroundStyle(.secondary)
                    }
                    Slider(
                        value: $viewModel.configuration.sensitivityThreshold,
                        in: Constants.Detection.minThreshold...Constants.Detection.maxThreshold,
                        step: Constants.Detection.thresholdStep
                    )
                }

                Text("낮을수록 민감하게 감지합니다")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("알람 방식") {
                Toggle("소리 알람", isOn: $viewModel.configuration.soundEnabled)
                Toggle("진동 알람", isOn: $viewModel.configuration.hapticEnabled)
                Toggle("알림", isOn: $viewModel.configuration.notificationEnabled)
            }

            Section("알람 볼륨") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "speaker.fill")
                        Slider(value: $viewModel.configuration.alarmVolume, in: 0...1)
                        Image(systemName: "speaker.wave.3.fill")
                    }
                }
            }

            Section("정보") {
                HStack {
                    Text("마이크 사용")
                    Spacer()
                    Image(systemName: "circle.fill")
                        .foregroundStyle(.orange)
                        .font(.caption2)
                    Text("오렌지 표시기")
                        .foregroundStyle(.secondary)
                }
                Text("모니터링 중 상단에 오렌지색 마이크 표시기가 나타납니다. 이는 정상적인 동작입니다.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("설정")
        .onChange(of: viewModel.configuration) {
            viewModel.save()
            onConfigurationChanged?(viewModel.configuration)
        }
    }
}
