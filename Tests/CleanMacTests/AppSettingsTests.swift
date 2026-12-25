import XCTest
@testable import CleanMac

final class AppSettingsTests: XCTestCase {
    @MainActor
    func testQuitAfterExitChordDefaultsToTrue() {
        withTemporaryDefaults { defaults in
            let settings = AppSettings(defaults: defaults)

            XCTAssertTrue(settings.quitAfterExitChord)
        }
    }

    @MainActor
    func testQuitAfterExitChordChoicePersists() {
        withTemporaryDefaults { defaults in
            let settings = AppSettings(defaults: defaults)
            settings.quitAfterExitChord = false

            XCTAssertEqual(
                defaults.object(forKey: AppSettings.quitAfterExitChordDefaultsKey) as? Bool,
                false
            )
            XCTAssertFalse(AppSettings(defaults: defaults).quitAfterExitChord)

            settings.quitAfterExitChord = true
            XCTAssertTrue(AppSettings(defaults: defaults).quitAfterExitChord)
        }
    }

    @MainActor
    private func withTemporaryDefaults(_ body: (UserDefaults) -> Void) {
        let suiteName = "com.scophire.cleanmac.tests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            XCTFail("Could not create temporary defaults")
            return
        }
        defer { defaults.removePersistentDomain(forName: suiteName) }
        body(defaults)
    }
}
