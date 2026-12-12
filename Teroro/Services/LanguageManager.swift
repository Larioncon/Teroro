import Combine
import Foundation
import SwiftUI
import WidgetKit

@MainActor
final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()

    private let storageKey = "app_language"

    @Published var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: storageKey)
            UserDefaults.standard.set([currentLanguage.rawValue], forKey: "AppleLanguages")
            UserDefaults(suiteName: "group.com.OleksaChmil.Timora")?.set(currentLanguage.rawValue, forKey: storageKey)
            WidgetCenter.shared.reloadAllTimelines()
            UserDefaults.standard.synchronize()
        }
    }

    var locale: Locale {
        Locale(identifier: currentLanguage.rawValue)
    }

    private init() {
        if let savedCode = UserDefaults.standard.string(forKey: storageKey),
           let savedLang = AppLanguage(rawValue: savedCode) {
            self.currentLanguage = savedLang
        } else {
            let detected = AppLanguage.detectDefaultLanguage()
            self.currentLanguage = detected
            UserDefaults.standard.set(detected.rawValue, forKey: storageKey)
            UserDefaults.standard.set([detected.rawValue], forKey: "AppleLanguages")
        }
        if let sharedDefaults = UserDefaults(suiteName: "group.com.OleksaChmil.Timora"),
           sharedDefaults.string(forKey: storageKey) != currentLanguage.rawValue {
            sharedDefaults.set(currentLanguage.rawValue, forKey: storageKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    func setLanguage(_ language: AppLanguage) {
        guard language != currentLanguage else { return }
        currentLanguage = language
    }

    nonisolated static var storedLanguageCode: String {
        UserDefaults.standard.string(forKey: "app_language") ?? AppLanguage.detectDefaultLanguage().rawValue
    }

    nonisolated static func resolveString(
        forKey key: String,
        languageCode: String,
        defaultValue: String? = nil
    ) -> String {
        if let bundlePath = Bundle.main.path(forResource: languageCode, ofType: "lproj"),
           let bundle = Bundle(path: bundlePath) {
            let value = bundle.localizedString(forKey: key, value: defaultValue, table: nil)
            if value != key { return value }
        }

        if languageCode != "en",
           let englishPath = Bundle.main.path(forResource: "en", ofType: "lproj"),
           let englishBundle = Bundle(path: englishPath) {
            let value = englishBundle.localizedString(forKey: key, value: defaultValue, table: nil)
            if value != key { return value }
        }

        return defaultValue ?? key
    }


    func localizedString(forKey key: String) -> String {
        Self.resolveString(forKey: key, languageCode: currentLanguage.rawValue)
    }
}
