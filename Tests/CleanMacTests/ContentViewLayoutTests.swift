import CleanMacKit
import XCTest
@testable import CleanMac

final class ContentViewLayoutTests: XCTestCase {
    @MainActor
    func testChineseLocalizationsUseCompactWidth() {
        for language in [AppLanguage.simplifiedChinese, .traditionalChinese] {
            XCTAssertEqual(ContentView.size(for: language), ContentView.chineseSize)
            XCTAssertEqual(ContentView.size(for: language).width, 420)
        }
    }

    @MainActor
    func testOtherLocalizationsKeepWideWidth() {
        for language in [AppLanguage.english, .japanese, .korean, .spanish] {
            XCTAssertEqual(ContentView.size(for: language), ContentView.wideSize)
            XCTAssertEqual(ContentView.size(for: language).width, 560)
        }
    }

    @MainActor
    func testChineseLocalizationsShareTheSameCompactSize() {
        XCTAssertEqual(
            ContentView.size(for: .simplifiedChinese),
            ContentView.size(for: .traditionalChinese)
        )
        XCTAssertNotEqual(
            ContentView.size(for: .simplifiedChinese),
            ContentView.size(for: .english)
        )
    }
}
