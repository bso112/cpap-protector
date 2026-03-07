import Foundation

@Observable
final class SettingsViewModel {
    var configuration: AlarmConfiguration

    init(configuration: AlarmConfiguration = .default) {
        if let data = UserDefaults.standard.data(forKey: Constants.UserDefaultsKeys.alarmConfiguration),
           let saved = try? JSONDecoder().decode(AlarmConfiguration.self, from: data) {
            self.configuration = saved
        } else {
            self.configuration = configuration
        }
    }

    func save() {
        if let data = try? JSONEncoder().encode(configuration) {
            UserDefaults.standard.set(data, forKey: Constants.UserDefaultsKeys.alarmConfiguration)
        }
    }
}
