import CoreGraphics

/// The event types CleanMac consumes while it is in cleaning mode.
///
/// Keyboard events and pointing-device events are split across two taps so
/// that a missing keyboard permission cannot be hidden by the presence of
/// other event types in a combined mask. CoreGraphics clears bits for event
/// classes the process is not allowed to observe, and a tap with no permitted
/// bits left would return `nil`; a combined mask could otherwise succeed
/// while silently failing to see the keyboard.
public enum CleanModeEventMask {
    /// keyDown, keyUp, flagsChanged, and systemDefined (media / feature keys).
    public static let keyboardTypeRawValues: [UInt32] = [10, 11, 12, 14]

    /// All mouse, trackpad, scroll, tablet, pressure, and gesture event types
    /// delivered to a login session. This deliberately includes the legacy
    /// gesture family as well as newer direct-touch / change-mode /
    /// mouse-cancelled events.
    public static let pointerTypeRawValues: [UInt32] = [
        1, 2, 3, 4, 5, 6, 7,
        18, 19, 20, 22, 23, 24, 25, 26, 27,
        29, 30, 31, 32, 33, 34,
        37, 38, 40
    ]

    public static let keyboardMask: CGEventMask = makeMask(keyboardTypeRawValues)
    public static let pointerMask: CGEventMask = makeMask(pointerTypeRawValues)

    public static func makeMask(_ rawValues: [UInt32]) -> CGEventMask {
        rawValues.reduce(into: CGEventMask(0)) { mask, rawValue in
            mask |= CGEventMask(1) << CGEventMask(rawValue)
        }
    }
}
