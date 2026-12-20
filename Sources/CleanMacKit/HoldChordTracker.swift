import CoreGraphics
import Foundation

/// Tracks the hold-to-exit gesture: Command + Esc, held continuously.
///
/// The tracker is deliberately a small value type with no dependency on AppKit.
/// It is driven by the event-tap thread and read by the watchdog timer, both of
/// which hold `InputLockController`'s lock around calls into it.
public struct HoldChordTracker: Equatable {
    /// The virtual key code for Escape on a US keyboard; macOS uses the same
    /// virtual key code for Escape across keyboard layouts.
    public static let escapeKeyCode: CGKeyCode = 53
    public static let defaultHoldDuration: TimeInterval = 2.0

    public let holdDuration: TimeInterval
    public private(set) var isEscapeDown = false
    public private(set) var isCommandDown = false
    public private(set) var chordStartedAt: TimeInterval?
    public private(set) var hasTriggeredExit = false

    public init(holdDuration: TimeInterval = HoldChordTracker.defaultHoldDuration) {
        precondition(holdDuration > 0, "holdDuration must be positive")
        self.holdDuration = holdDuration
    }

    public var isChordDown: Bool {
        isEscapeDown && isCommandDown
    }

    /// Consumes one keyboard event.
    ///
    /// Only key-down, key-up, and flags-changed events are allowed to change
    /// state. In particular, a `systemDefined` or pointer event must never
    /// disturb a chord that is already being held.
    ///
    /// - Returns: `true` while the exit chord is being held.
    @discardableResult
    public mutating func consume(
        eventTypeRawValue: UInt32,
        keyCode: CGKeyCode,
        flags: CGEventFlags,
        at time: TimeInterval
    ) -> Bool {
        guard !hasTriggeredExit else { return false }

        let keyDown = CGEventType.keyDown.rawValue
        let keyUp = CGEventType.keyUp.rawValue
        let flagsChanged = CGEventType.flagsChanged.rawValue
        guard eventTypeRawValue == keyDown
            || eventTypeRawValue == keyUp
            || eventTypeRawValue == flagsChanged
        else {
            return isChordDown
        }

        switch eventTypeRawValue {
        case keyDown:
            if keyCode == Self.escapeKeyCode {
                isEscapeDown = true
            }
        case keyUp:
            if keyCode == Self.escapeKeyCode {
                isEscapeDown = false
            }
        default:
            break
        }

        // `flags` is the complete modifier state at the time of the event, so
        // it is safe to refresh Command from every keyboard event. That also
        // covers starting a tap while Command is already being held down.
        isCommandDown = flags.contains(.maskCommand)

        if isChordDown {
            if chordStartedAt == nil {
                chordStartedAt = time
            }
        } else {
            chordStartedAt = nil
        }

        return isChordDown
    }

    /// How far the current hold has progressed, from 0 to 1.
    public func progress(at time: TimeInterval) -> Double {
        if hasTriggeredExit { return 1 }
        guard let chordStartedAt else { return 0 }
        return min(max((time - chordStartedAt) / holdDuration, 0), 1)
    }

    /// Checks whether the chord has now been held long enough to exit.
    ///
    /// Returns `true` exactly once; further calls return `false`.
    @discardableResult
    public mutating func poll(at time: TimeInterval) -> Bool {
        guard !hasTriggeredExit,
              isChordDown,
              let chordStartedAt
        else {
            return false
        }

        guard time - chordStartedAt >= holdDuration else { return false }
        hasTriggeredExit = true
        return true
    }

    /// Forgets which keys are physically down after the event tap was
    /// interrupted. This prevents a stale key-up or timeout from allowing a
    /// later partial press to look like one continuous hold.
    public mutating func resetTransientState() {
        isEscapeDown = false
        isCommandDown = false
        chordStartedAt = nil
    }
}
