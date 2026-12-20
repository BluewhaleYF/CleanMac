import Foundation

/// The interface languages CleanMac ships with.
///
/// The raw value is the language identifier stored in `UserDefaults` and used
/// to look up the localized copy in ``AppText``.
public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case simplifiedChinese = "zh-Hans"
    case traditionalChinese = "zh-Hant"
    case english = "en"

    public var id: String { rawValue }

    /// The language's own name, shown in the language picker.
    public var nativeName: String {
        switch self {
        case .simplifiedChinese: return "简体中文"
        case .traditionalChinese: return "繁體中文"
        case .english: return "English"
        }
    }

    /// Picks the first supported language from the user's preferred languages.
    /// Falls back to Simplified Chinese, the app's original and development
    /// language, when none of the user's preferences are supported.
    public static var systemPreferred: AppLanguage {
        resolved(preferredLanguages: Locale.preferredLanguages) ?? .simplifiedChinese
    }

    /// Returns the first supported language in `preferredLanguages`, preserving
    /// the caller's order. Unsupported identifiers are skipped.
    public static func resolved(preferredLanguages: [String]) -> AppLanguage? {
        for identifier in preferredLanguages {
            if let language = resolved(identifier: identifier) {
                return language
            }
        }
        return nil
    }

    /// Maps a language identifier such as `zh-Hant-TW`, `zh-TW`, or `en-US`
    /// to a supported language. Returns `nil` for unsupported languages.
    public static func resolved(identifier: String) -> AppLanguage? {
        let components = identifier
            .lowercased()
            .split(whereSeparator: { $0 == "-" || $0 == "_" })
            .map(String.init)
        guard let primary = components.first else { return nil }

        switch primary {
        case "en":
            return .english
        case "zh":
            if components.contains("hant") {
                return .traditionalChinese
            }
            if components.contains("hans") {
                return .simplifiedChinese
            }
            if components.contains("tw")
                || components.contains("hk")
                || components.contains("mo")
            {
                return .traditionalChinese
            }
            return .simplifiedChinese
        default:
            return nil
        }
    }
}

public extension AppLanguage {
    /// The localized copy for `key` in this language.
    func text(_ key: AppText) -> String {
        key.text(in: self)
    }
}
