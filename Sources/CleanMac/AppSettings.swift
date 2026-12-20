import CleanMacKit
import Combine
import Foundation

/// The user's app-wide preferences, persisted in `UserDefaults`.
///
/// Changing `language` publishes the new value to every observing view and
/// posts ``languageDidChangeNotification`` so AppKit-owned chrome (the main
/// menu and window titles) can be refreshed too.
@MainActor
final class AppSettings: ObservableObject {
    static let languageDefaultsKey = "appLanguage"
    static let languageDidChangeNotification = Notification.Name(
        "AppSettings.languageDidChange"
    )

    @Published var language: AppLanguage {
        didSet {
            guard language != oldValue else { return }
            defaults.set(language.rawValue, forKey: Self.languageDefaultsKey)
            NotificationCenter.default.post(
                name: Self.languageDidChangeNotification,
                object: self
            )
        }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let stored = defaults.string(forKey: Self.languageDefaultsKey),
           let language = AppLanguage(rawValue: stored)
        {
            self.language = language
        } else {
            self.language = AppLanguage.systemPreferred
        }
    }
}
