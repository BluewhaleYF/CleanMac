import CoreGraphics
import XCTest
@testable import CleanMacKit

final class EventMaskTests: XCTestCase {
    private func has(_ mask: CGEventMask, _ rawValue: UInt32) -> Bool {
        (mask & (CGEventMask(1) << CGEventMask(rawValue))) != 0
    }

    func testKeyboardMaskCoversAllKeyboardAndMediaEventTypes() {
        let mask = CleanModeEventMask.keyboardMask
        for rawValue in [
            CGEventType.keyDown.rawValue,
            CGEventType.keyUp.rawValue,
            CGEventType.flagsChanged.rawValue,
            14 // systemDefined: media and other special keys
        ] {
            XCTAssertTrue(has(mask, rawValue), "Missing keyboard event type \(rawValue)")
        }
    }

    func testPointerMaskCoversMouseTrackpadScrollAndGestureEvents() {
        let mask = CleanModeEventMask.pointerMask
        let expected: [UInt32] = [
            1, 2, 3, 4, 5, 6, 7,          // mouse down/up, move, drag
            18, 19, 20,                   // rotate, begin/end gesture
            22, 23, 24,                   // scroll, tablet point/proximity
            25, 26, 27,                   // other mouse
            29, 30, 31, 32, 33, 34,       // gesture, magnify, swipe, smart magnify, quick look, pressure
            37, 38, 40                    // direct touch, change mode, mouse cancelled
        ]
        for rawValue in expected {
            XCTAssertTrue(has(mask, rawValue), "Missing pointer event type \(rawValue)")
        }
    }

    func testMasksAreDisjointAndDoNotSwallowUnrelatedAppKitEvents() {
        XCTAssertEqual(CleanModeEventMask.keyboardMask & CleanModeEventMask.pointerMask, 0)

        let combined = CleanModeEventMask.keyboardMask | CleanModeEventMask.pointerMask
        for rawValue: UInt32 in [
            0,  // null
            8,  // mouseEntered
            9,  // mouseExited
            13, // appKitDefined
            15, // applicationDefined
            16, // periodic
            17  // cursorUpdate
        ] {
            XCTAssertFalse(has(combined, rawValue), "Unexpected event type \(rawValue)")
        }
    }

    func testPermissionStateRequiresBothGrants() {
        XCTAssertTrue(CleanModePermissionState(canListen: true, canPost: true).isReady)
        XCTAssertFalse(CleanModePermissionState(canListen: true, canPost: false).isReady)
        XCTAssertFalse(CleanModePermissionState(canListen: false, canPost: true).isReady)
        XCTAssertFalse(CleanModePermissionState(canListen: false, canPost: false).isReady)
    }
}
