import XCTest
@testable import CleanMacKit

final class CleanModeEventRouterTests: XCTestCase {
    private let gestureType = CleanModeEventRouter.gestureEventRawValue
    private let directTouchType = CleanModeEventRouter.directTouchEventRawValue
    private let directTouchHIDType = CleanModeEventRouter.directTouchHIDEventType

    func testDirectTouchIsRecognisedOnlyForGestureOrDirectTouchEvents() {
        XCTAssertTrue(
            CleanModeEventRouter.isTouchscreenEvent(
                rawType: gestureType,
                hidEventType: directTouchHIDType
            )
        )
        XCTAssertTrue(
            CleanModeEventRouter.isTouchscreenEvent(
                rawType: directTouchType,
                hidEventType: directTouchHIDType
            )
        )
        XCTAssertFalse(
            CleanModeEventRouter.isTouchscreenEvent(
                rawType: gestureType,
                hidEventType: 8 // trackpad zoom gesture
            )
        )
        XCTAssertFalse(
            CleanModeEventRouter.isTouchscreenEvent(
                rawType: 30, // magnify
                hidEventType: directTouchHIDType
            )
        )
    }

    func testTouchscreenOptionOnlyBlocksTouchscreenContacts() {
        let touchscreen: InputLockOptions = [.touchscreen]

        XCTAssertTrue(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: gestureType,
                hidEventType: directTouchHIDType,
                options: touchscreen
            )
        )
        XCTAssertFalse(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: gestureType,
                hidEventType: 8,
                options: touchscreen
            )
        )
        XCTAssertFalse(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: 1,
                hidEventType: 0,
                options: touchscreen
            )
        )
    }

    func testTrackpadOptionBlocksPointerButNotDirectTouch() {
        let trackpad: InputLockOptions = [.trackpad]

        XCTAssertTrue(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: 1,
                hidEventType: 0,
                options: trackpad
            )
        )
        XCTAssertTrue(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: gestureType,
                hidEventType: 8,
                options: trackpad
            )
        )
        XCTAssertFalse(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: gestureType,
                hidEventType: directTouchHIDType,
                options: trackpad
            )
        )
    }

    func testBothPointerOptionsAndNoOptions() {
        let both: InputLockOptions = [.trackpad, .touchscreen]
        XCTAssertTrue(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: gestureType,
                hidEventType: directTouchHIDType,
                options: both
            )
        )
        XCTAssertTrue(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: 1,
                hidEventType: 0,
                options: both
            )
        )
        XCTAssertFalse(
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: gestureType,
                hidEventType: directTouchHIDType,
                options: []
            )
        )
    }
}

final class TouchscreenSupportTests: XCTestCase {
    func testAllProledModelsRequireBuiltInMultiTouch() {
        for model in ["Mac17,10", "Mac17,11", "Mac17,12", "Mac17,13"] {
            XCTAssertTrue(
                TouchscreenSupport.isSupported(
                    modelIdentifier: model,
                    builtInScreenSupportsMultiTouch: true
                ),
                "Expected \(model) to support touchscreen with a touch-capable built-in display"
            )
            XCTAssertFalse(
                TouchscreenSupport.isSupported(
                    modelIdentifier: model,
                    builtInScreenSupportsMultiTouch: false
                )
            )
        }
    }

    func testNonProledAndUnknownModelsAreNotSupported() {
        for model in ["Mac17,7", "Mac17,9", "MacBookPro18,3", "Mac17,14", ""] {
            XCTAssertFalse(
                TouchscreenSupport.isSupported(
                    modelIdentifier: model,
                    builtInScreenSupportsMultiTouch: true
                ),
                "Expected \(model) not to support touchscreen"
            )
        }
        XCTAssertFalse(
            TouchscreenSupport.isSupported(
                modelIdentifier: nil,
                builtInScreenSupportsMultiTouch: true
            )
        )
    }
}

final class InputLockOptionsTests: XCTestCase {
    func testOptionsCanBeCombinedIndependently() {
        let all: InputLockOptions = [.keyboard, .trackpad, .touchscreen]

        XCTAssertTrue(all.contains(.keyboard))
        XCTAssertTrue(all.contains(.trackpad))
        XCTAssertTrue(all.contains(.touchscreen))
        XCTAssertEqual(all.rawValue, 0b111)
        XCTAssertEqual(InputLockOptions.keyboard.rawValue, 0b001)
        XCTAssertEqual(InputLockOptions.trackpad.rawValue, 0b010)
        XCTAssertEqual(InputLockOptions.touchscreen.rawValue, 0b100)
        let none: InputLockOptions = []
        XCTAssertTrue(none.isEmpty)
    }

    func testScreenOptionAddsTouchscreenOnlyOnSupportedMacs() {
        let unsupportedScreen = InputLockOptions.cleaningSelection(
            disableKeyboard: false,
            disableTrackpad: false,
            disableScreen: true,
            supportsTouchscreen: false
        )
        XCTAssertTrue(unsupportedScreen.isEmpty)

        let supportedScreen = InputLockOptions.cleaningSelection(
            disableKeyboard: false,
            disableTrackpad: false,
            disableScreen: true,
            supportsTouchscreen: true
        )
        XCTAssertEqual(supportedScreen, [.touchscreen])

        let supportedWithoutScreen = InputLockOptions.cleaningSelection(
            disableKeyboard: true,
            disableTrackpad: false,
            disableScreen: false,
            supportsTouchscreen: true
        )
        XCTAssertEqual(supportedWithoutScreen, [.keyboard])
        XCTAssertFalse(supportedWithoutScreen.contains(.touchscreen))

        let all = InputLockOptions.cleaningSelection(
            disableKeyboard: true,
            disableTrackpad: true,
            disableScreen: true,
            supportsTouchscreen: true
        )
        XCTAssertEqual(all, [.keyboard, .trackpad, .touchscreen])
    }
}
