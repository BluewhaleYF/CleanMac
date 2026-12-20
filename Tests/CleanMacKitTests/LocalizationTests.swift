import XCTest
@testable import CleanMacKit

final class LocalizationTests: XCTestCase {
    func testSupportedLanguagesAreOfferedInOrder() {
        XCTAssertEqual(
            AppLanguage.allCases.map(\.nativeName),
            ["简体中文", "繁體中文", "English"]
        )
        XCTAssertEqual(AppLanguage.simplifiedChinese.rawValue, "zh-Hans")
        XCTAssertEqual(AppLanguage.traditionalChinese.rawValue, "zh-Hant")
        XCTAssertEqual(AppLanguage.english.rawValue, "en")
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
            .english
        )
        XCTAssertEqual(
            AppLanguage.resolved(preferredLanguages: ["zh-Hans-CN", "en-US"]),
            .simplifiedChinese
        )
        XCTAssertNil(AppLanguage.resolved(preferredLanguages: ["fr-FR", "de-DE"]))
        XCTAssertNil(AppLanguage.resolved(preferredLanguages: []))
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
