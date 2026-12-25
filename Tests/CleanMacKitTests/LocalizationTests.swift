import XCTest
@testable import CleanMacKit

final class LocalizationTests: XCTestCase {
    func testSupportedLanguagesAreOfferedInOrder() {
        XCTAssertEqual(
            AppLanguage.allCases.map(\.nativeName),
            ["简体中文", "繁體中文", "English", "日本語", "한국어", "Español"]
        )
        XCTAssertEqual(AppLanguage.simplifiedChinese.rawValue, "zh-Hans")
        XCTAssertEqual(AppLanguage.traditionalChinese.rawValue, "zh-Hant")
        XCTAssertEqual(AppLanguage.english.rawValue, "en")
        XCTAssertEqual(AppLanguage.japanese.rawValue, "ja")
        XCTAssertEqual(AppLanguage.korean.rawValue, "ko")
        XCTAssertEqual(AppLanguage.spanish.rawValue, "es")
    }

    func testResolvingLanguageIdentifiers() {
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-Hans-CN"), .simplifiedChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-Hans"), .simplifiedChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-CN"), .simplifiedChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-SG"), .simplifiedChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-Hant-TW"), .traditionalChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-Hant"), .traditionalChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-TW"), .traditionalChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-HK"), .traditionalChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-Hant-CN"), .traditionalChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "zh-Hans-TW"), .simplifiedChinese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "en"), .english)
        XCTAssertEqual(AppLanguage.resolved(identifier: "en-US"), .english)
        XCTAssertEqual(AppLanguage.resolved(identifier: "EN_gb"), .english)
        XCTAssertEqual(AppLanguage.resolved(identifier: "ja"), .japanese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "ja-JP"), .japanese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "JA_jp"), .japanese)
        XCTAssertEqual(AppLanguage.resolved(identifier: "ko"), .korean)
        XCTAssertEqual(AppLanguage.resolved(identifier: "ko-KR"), .korean)
        XCTAssertEqual(AppLanguage.resolved(identifier: "es"), .spanish)
        XCTAssertEqual(AppLanguage.resolved(identifier: "es-ES"), .spanish)
        XCTAssertEqual(AppLanguage.resolved(identifier: "es-419"), .spanish)
        XCTAssertEqual(AppLanguage.resolved(identifier: "es-MX"), .spanish)
        XCTAssertEqual(AppLanguage.resolved(identifier: "ES_es"), .spanish)
        XCTAssertNil(AppLanguage.resolved(identifier: "fr-FR"))
        XCTAssertNil(AppLanguage.resolved(identifier: "de"))
        XCTAssertNil(AppLanguage.resolved(identifier: ""))
    }

    func testPreferredLanguagesPickTheFirstSupportedOne() {
        XCTAssertEqual(
            AppLanguage.resolved(preferredLanguages: ["fr-FR", "zh-Hant-HK", "en-US"]),
            .traditionalChinese
        )
        XCTAssertEqual(
            AppLanguage.resolved(preferredLanguages: ["ja-JP", "en-GB"]),
            .japanese
        )
        XCTAssertEqual(
            AppLanguage.resolved(preferredLanguages: ["ko-KR", "es-ES"]),
            .korean
        )
        XCTAssertEqual(
            AppLanguage.resolved(preferredLanguages: ["es-419", "en-US"]),
            .spanish
        )
        XCTAssertEqual(
            AppLanguage.resolved(preferredLanguages: ["de-DE", "en-GB"]),
            .english
        )
        XCTAssertEqual(
            AppLanguage.resolved(preferredLanguages: ["zh-Hans-CN", "en-US"]),
            .simplifiedChinese
        )
        XCTAssertNil(AppLanguage.resolved(preferredLanguages: ["fr-FR", "de-DE"]))
        XCTAssertNil(AppLanguage.resolved(preferredLanguages: []))
    }

    func testOnlyChineseLocalizationsUseCompactWindowWidth() {
        XCTAssertTrue(AppLanguage.simplifiedChinese.isChinese)
        XCTAssertTrue(AppLanguage.traditionalChinese.isChinese)
        XCTAssertFalse(AppLanguage.english.isChinese)
        XCTAssertFalse(AppLanguage.japanese.isChinese)
        XCTAssertFalse(AppLanguage.korean.isChinese)
        XCTAssertFalse(AppLanguage.spanish.isChinese)
    }

    func testEveryStringExistsInEveryLanguage() {
        for language in AppLanguage.allCases {
            for key in AppText.allCases {
                let text = language.text(key)
                XCTAssertFalse(
                    text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    "\(key) is empty in \(language.rawValue)"
                )
            }
        }
    }

    func testFormatPlaceholdersMatchAcrossLanguages() {
        for key in AppText.allCases {
            let expected = placeholderCount(in: key.text(in: .simplifiedChinese))
            for language in AppLanguage.allCases {
                XCTAssertEqual(
                    placeholderCount(in: language.text(key)),
                    expected,
                    "\(key) has a different placeholder count in \(language.rawValue)"
                )
            }
        }
    }

    func testQuitAfterExitChordSuffixExistsInEveryLanguage() {
        XCTAssertEqual(AppLanguage.simplifiedChinese.text(.exitHintPrefix), "按住")
        XCTAssertEqual(AppLanguage.simplifiedChinese.text(.exitHintSuffix), "2 秒退出")
        XCTAssertEqual(
            AppLanguage.simplifiedChinese.text(.quitAfterExitChordSuffix),
            "同时退出 CleanMac"
        )
        for language in AppLanguage.allCases {
            XCTAssertTrue(
                language.text(.quitAfterExitChordSuffix).contains("CleanMac"),
                "quit suffix is missing CleanMac in \(language.rawValue)"
            )
            XCTAssertTrue(
                language.text(.quitAfterExitChordExplanation).contains("Command")
                    && language.text(.quitAfterExitChordExplanation).contains("Esc"),
                "quit explanation is missing Command or Esc in \(language.rawValue)"
            )
        }
    }

    func testFormatTemplatesCanBeRendered() {
        for language in AppLanguage.allCases {
            XCTAssertEqual(
                String(format: language.text(.versionLabel), "1.2.4"),
                language.text(.versionLabel).replacingOccurrences(of: "%@", with: "1.2.4")
            )
            XCTAssertEqual(
                String(format: language.text(.exitAccessibilityCleaningValue), 42),
                language.text(.exitAccessibilityCleaningValue).replacingOccurrences(of: "%d", with: "42")
            )
            XCTAssertTrue(
                String(format: language.text(.permissionPromptTitle), "Test").contains("Test")
            )
            XCTAssertTrue(
                String(
                    format: language.text(.postEventPermissionMessage),
                    "Test"
                ).contains("Test")
            )
            XCTAssertTrue(
                String(
                    format: language.text(.startFailureAlertMessage),
                    "Test"
                ).contains("Test")
            )
        }
    }

    private func placeholderCount(in text: String) -> Int {
        text.components(separatedBy: "%@").count - 1
            + text.components(separatedBy: "%d").count - 1
    }
}
