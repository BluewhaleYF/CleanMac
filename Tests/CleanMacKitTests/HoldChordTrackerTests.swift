import CoreGraphics
import XCTest
@testable import CleanMacKit

final class HoldChordTrackerTests: XCTestCase {
    private let command: CGEventFlags = [.maskCommand]
    private let escape = HoldChordTracker.escapeKeyCode

    private func pressCommand(
        _ tracker: inout HoldChordTracker,
        at time: TimeInterval,
        flags: CGEventFlags = [.maskCommand]
    ) {
        tracker.consume(
            eventTypeRawValue: CGEventType.flagsChanged.rawValue,
            keyCode: 55,
            flags: flags,
            at: time
        )
    }

    private func pressEscape(
        _ tracker: inout HoldChordTracker,
        at time: TimeInterval,
        flags: CGEventFlags
    ) {
        tracker.consume(
            eventTypeRawValue: CGEventType.keyDown.rawValue,
            keyCode: escape,
            flags: flags,
            at: time
        )
    }

    private func releaseEscape(
        _ tracker: inout HoldChordTracker,
        at time: TimeInterval,
        flags: CGEventFlags
    ) {
        tracker.consume(
            eventTypeRawValue: CGEventType.keyUp.rawValue,
            keyCode: escape,
            flags: flags,
            at: time
        )
    }

    func testRequiresCommandFirstThenEscapeAndFiresExactlyOnce() {
        var tracker = HoldChordTracker(holdDuration: 1.5)

        pressCommand(&tracker, at: 10.0)
        XCTAssertFalse(tracker.isChordDown)
        XCTAssertNil(tracker.chordStartedAt)
        XCTAssertEqual(tracker.progress(at: 10.0), 0)

        pressEscape(&tracker, at: 10.25, flags: command)
        XCTAssertTrue(tracker.isChordDown)
        XCTAssertEqual(tracker.chordStartedAt, 10.25)
        XCTAssertEqual(tracker.progress(at: 10.25), 0, accuracy: 0.0001)
        XCTAssertEqual(tracker.progress(at: 11.0), 0.5, accuracy: 0.0001)
        XCTAssertEqual(tracker.progress(at: 11.75), 1.0, accuracy: 0.0001)

        XCTAssertFalse(tracker.poll(at: 11.749))
        XCTAssertEqual(tracker.progress(at: 11.749), 0.99933, accuracy: 0.0001)
        XCTAssertTrue(tracker.poll(at: 11.75))
        XCTAssertTrue(tracker.hasTriggeredExit)
        XCTAssertFalse(tracker.poll(at: 12.0))
        XCTAssertEqual(tracker.progress(at: 12.0), 1.0, accuracy: 0.0001)
        XCTAssertFalse(
            tracker.consume(
                eventTypeRawValue: CGEventType.keyUp.rawValue,
                keyCode: escape,
                flags: command,
                at: 12.1
            )
        )
    }

    func testEscapeFirstThenCommandStartsClockWhenCommandArrives() {
        var tracker = HoldChordTracker(holdDuration: 1.5)
        pressEscape(&tracker, at: 1.0, flags: [])
        XCTAssertFalse(tracker.isChordDown)
        XCTAssertNil(tracker.chordStartedAt)

        pressCommand(&tracker, at: 1.3)
        XCTAssertTrue(tracker.isChordDown)
        XCTAssertEqual(tracker.chordStartedAt, 1.3)
        XCTAssertEqual(tracker.progress(at: 2.05), 0.5, accuracy: 0.0001)
    }

    func testEscapeKeyRepeatDoesNotRestartTheClock() {
        var tracker = HoldChordTracker(holdDuration: 1.5)
        pressCommand(&tracker, at: 0.0)
        pressEscape(&tracker, at: 0.25, flags: command)
        let originalStart = tracker.chordStartedAt

        for time in [0.8, 1.2, 1.6, 2.0] {
            pressEscape(&tracker, at: time, flags: command)
            XCTAssertEqual(tracker.chordStartedAt, originalStart)
        }
        XCTAssertTrue(tracker.poll(at: 1.75))
    }

    func testReleasingEscapeCancelsAndPressingAgainRestartsClock() {
        var tracker = HoldChordTracker(holdDuration: 1.5)
        pressCommand(&tracker, at: 0)
        pressEscape(&tracker, at: 1.0, flags: command)

        releaseEscape(&tracker, at: 2.0, flags: command)
        XCTAssertFalse(tracker.isChordDown)
        XCTAssertNil(tracker.chordStartedAt)
        XCTAssertEqual(tracker.progress(at: 2.0), 0)
        XCTAssertFalse(tracker.poll(at: 99.0))

        pressEscape(&tracker, at: 2.1, flags: command)
        XCTAssertEqual(tracker.chordStartedAt, 2.1)
        XCTAssertFalse(tracker.poll(at: 3.599))
        XCTAssertTrue(tracker.poll(at: 3.6))
    }

    func testReleasingCommandEndsChordWhileEscapeStaysDown() {
        var tracker = HoldChordTracker(holdDuration: 1.5)
        pressCommand(&tracker, at: 0)
        pressEscape(&tracker, at: 0.2, flags: command)
        XCTAssertTrue(tracker.isChordDown)

        pressCommand(&tracker, at: 1.0, flags: [])
        XCTAssertFalse(tracker.isCommandDown)
        XCTAssertTrue(tracker.isEscapeDown)
        XCTAssertFalse(tracker.isChordDown)
        XCTAssertNil(tracker.chordStartedAt)
        XCTAssertEqual(tracker.progress(at: 1.5), 0)
        XCTAssertFalse(tracker.poll(at: 10))

        pressCommand(&tracker, at: 2.0)
        XCTAssertEqual(tracker.chordStartedAt, 2.0)
        XCTAssertTrue(tracker.poll(at: 3.5))
    }

    func testControlOrShiftAloneDoNotCountAsCommand() {
        var tracker = HoldChordTracker(holdDuration: 1.0)
        pressEscape(&tracker, at: 0, flags: [.maskControl, .maskShift, .maskAlternate])
        XCTAssertFalse(tracker.isChordDown)
        XCTAssertTrue(tracker.isEscapeDown)
        XCTAssertFalse(tracker.isCommandDown)
        XCTAssertFalse(tracker.poll(at: 100))
    }

    func testOtherKeyEventsDoNotBreakAChord() {
        var tracker = HoldChordTracker(holdDuration: 1.5)
        pressCommand(&tracker, at: 0)
        pressEscape(&tracker, at: 0.5, flags: command)

        tracker.consume(
            eventTypeRawValue: CGEventType.keyDown.rawValue,
            keyCode: 0,
            flags: command,
            at: 0.7
        )
        tracker.consume(
            eventTypeRawValue: CGEventType.keyUp.rawValue,
            keyCode: 0,
            flags: command,
            at: 0.8
        )
        tracker.consume(
            eventTypeRawValue: CGEventType.keyDown.rawValue,
            keyCode: 100,
            flags: command,
            at: 0.9
        )

        XCTAssertEqual(tracker.chordStartedAt, 0.5)
        XCTAssertTrue(tracker.isChordDown)
        XCTAssertTrue(tracker.poll(at: 2.0))
    }

    func testNonKeyboardEventsAreIgnoredEvenWithoutCommandFlag() {
        var tracker = HoldChordTracker(holdDuration: 1.5)
        pressCommand(&tracker, at: 0)
        pressEscape(&tracker, at: 1.0, flags: command)

        let systemDefined = tracker.consume(
            eventTypeRawValue: 14,
            keyCode: 0,
            flags: [],
            at: 1.2
        )
        let mouseMoved = tracker.consume(
            eventTypeRawValue: CGEventType.mouseMoved.rawValue,
            keyCode: 0,
            flags: [],
            at: 1.3
        )

        XCTAssertTrue(systemDefined)
        XCTAssertTrue(mouseMoved)
        XCTAssertTrue(tracker.isCommandDown)
        XCTAssertEqual(tracker.chordStartedAt, 1.0)
        XCTAssertTrue(tracker.poll(at: 2.5))
    }

    func testResetTransientStateStopsAChordWithoutTriggeringExit() {
        var tracker = HoldChordTracker(holdDuration: 1.5)
        pressCommand(&tracker, at: 0)
        pressEscape(&tracker, at: 0.2, flags: command)

        tracker.resetTransientState()
        XCTAssertFalse(tracker.isEscapeDown)
        XCTAssertFalse(tracker.isCommandDown)
        XCTAssertNil(tracker.chordStartedAt)
        XCTAssertFalse(tracker.hasTriggeredExit)
        XCTAssertFalse(tracker.poll(at: 100))
        XCTAssertEqual(tracker.progress(at: 100), 0)

        // A following key-up without a preceding key-down is harmless.
        releaseEscape(&tracker, at: 100.5, flags: [])
        XCTAssertFalse(tracker.isEscapeDown)
        pressCommand(&tracker, at: 101)
        pressEscape(&tracker, at: 101.1, flags: command)
        XCTAssertTrue(tracker.poll(at: 102.6))
    }

    func testProgressIsClampedBeforeStartAndAfterCompletion() {
        var tracker = HoldChordTracker(holdDuration: 1.0)
        XCTAssertEqual(tracker.progress(at: 0), 0)
        pressCommand(&tracker, at: 5)
        pressEscape(&tracker, at: 5.5, flags: command)
        XCTAssertEqual(tracker.progress(at: 5.0), 0)
        XCTAssertEqual(tracker.progress(at: 6.5), 1.0, accuracy: 0.0001)
        XCTAssertEqual(tracker.progress(at: 500), 1.0, accuracy: 0.0001)
        _ = tracker.poll(at: 6.5)
        XCTAssertEqual(tracker.progress(at: 500), 1.0, accuracy: 0.0001)
    }

    func testDefaultHoldDurationIsTwoSeconds() {
        var tracker = HoldChordTracker()
        XCTAssertEqual(tracker.holdDuration, 2.0)

        pressCommand(&tracker, at: 0)
        pressEscape(&tracker, at: 0.5, flags: command)
        XCTAssertFalse(tracker.poll(at: 2.499))
        XCTAssertTrue(tracker.poll(at: 2.5))
    }
}
