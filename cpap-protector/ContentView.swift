import SwiftUI

struct ContentView: View {
    @State private var monitoringViewModel = MonitoringViewModel()
    @State private var settingsViewModel = SettingsViewModel()
    @State private var onboardingViewModel = OnboardingViewModel()
    @State private var showOnboarding: Bool

    init() {
        let completed = UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding)
        _showOnboarding = State(initialValue: !completed)
    }

    var body: some View {
        NavigationStack {
            MonitoringView(viewModel: monitoringViewModel)
                .navigationTitle("CPAP Guard")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink {
                            SettingsView(viewModel: settingsViewModel) { config in
                                monitoringViewModel.configuration = config
                            }
                        } label: {
                            Image(systemName: "gearshape")
                        }
                    }
                }
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingView(viewModel: onboardingViewModel) {
                showOnboarding = false
            }
            .interactiveDismissDisabled()
        }
        .onAppear {
            monitoringViewModel.configuration = settingsViewModel.configuration
        }
    }
}

#Preview {
    ContentView()
}
