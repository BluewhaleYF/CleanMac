import AppKit
import XCTest
@testable import CleanMac

final class CenteredWindowTitleTests: XCTestCase {
    @MainActor
    func testTitleIsCenteredAndClearsTrafficLights() {
        let window = makeWindow()
        defer { window.close() }
        let centeredTitle = CenteredWindowTitle(window: window)
        window.layoutIfNeeded()

        guard let label = window.accessibilityTitleUIElement() as? NSTextField,
              let titlebar = window.standardWindowButton(.closeButton)?.superview,
              let zoomButton = window.standardWindowButton(.zoomButton)
        else {
            XCTFail("Expected a titlebar label and standard window buttons")
            return
        }

        XCTAssertEqual(window.titleVisibility, .hidden)
        XCTAssertEqual(window.title, "CleanMac")
        XCTAssertEqual(label.stringValue, "CleanMac")
        XCTAssertEqual(label.frame.midX, titlebar.bounds.midX, accuracy: 1)
        XCTAssertEqual(label.frame.midY, titlebar.bounds.midY, accuracy: 1)
        XCTAssertGreaterThanOrEqual(label.frame.minX, zoomButton.frame.maxX + 8)
        withExtendedLifetime(centeredTitle) {}
    }

    @MainActor
    func testCenteredTitleFollowsWindowTitleChanges() {
        let window = makeWindow()
        defer { window.close() }
        let centeredTitle = CenteredWindowTitle(window: window)

        window.title = "设置"

        let label = window.accessibilityTitleUIElement() as? NSTextField
        XCTAssertEqual(label?.stringValue, "设置")
        withExtendedLifetime(centeredTitle) {}
    }

    @MainActor
    private func makeWindow() -> NSWindow {
        _ = NSApplication.shared
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 240),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "CleanMac"
        window.isReleasedWhenClosed = false
        return window
    }
}
