import Foundation

/// Preferencias reales de la app (persistidas en UserDefaults).
final class SettingsStore {
    static let shared = SettingsStore()

    private enum Key {
        static let sounds = "darkreset.settings.sounds"
        static let language = "darkreset.settings.language"
    }

    static let supportedLanguages = ["es", "en"]

    private let defaults = UserDefaults.standard

    private init() {}

    var soundsEnabled: Bool {
        get {
            if defaults.object(forKey: Key.sounds) == nil { return true }
            return defaults.bool(forKey: Key.sounds)
        }
        set { defaults.set(newValue, forKey: Key.sounds) }
    }

    var language: String {
        get {
            let value = defaults.string(forKey: Key.language) ?? "es"
            return SettingsStore.supportedLanguages.contains(value) ? value : "es"
        }
        set {
            guard SettingsStore.supportedLanguages.contains(newValue) else { return }
            defaults.set(newValue, forKey: Key.language)
        }
    }
}
