import Foundation

@Observable
final class OnboardingViewModel {
    let permissionManager = PermissionManager()

    var currentStep: OnboardingStep = .welcome
    var hasCompletedOnboarding: Bool {
        get { UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding) }
        set { UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding) }
    }

    enum OnboardingStep {
        case welcome
        case microphone
        case notification
        case complete
    }

    func requestMicrophone() async {
        _ = await permissionManager.requestMicrophonePermission()
        currentStep = .notification
    }

    func requestNotification() async {
        _ = await permissionManager.requestNotificationPermission()
        currentStep = .complete
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
    }
}
