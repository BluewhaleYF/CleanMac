import CoreGraphics

/// Decides which pointer-class events each input-lock option should swallow.
///
/// macOS 27 delivers touchscreen contacts as gesture-type CGEvents (type 29)
/// whose undocumented field 110 carries IOHID event type 59
/// (`kSLSHIDEventTypeDirectTouch`). AppKit later decodes those into
/// `NSEventTypeDirectTouch` and, when no gesture recognizer claims them, may
/// emulate mouse input. Filtering the raw event is what prevents that
/// emulation from ever reaching an app.
public enum CleanModeEventRouter {
    /// The undocumented CGEvent field holding the IOHID event type for
    /// gesture events.
    public static let hidEventTypeField = CGEventField(rawValue: 110)!
    public static let directTouchHIDEventType: Int64 = 59
    public static let gestureEventRawValue: UInt32 = 29
    public static let directTouchEventRawValue: UInt32 = 37

    public static func isTouchscreenEvent(
        rawType: UInt32,
        hidEventType: Int64
    ) -> Bool {
        guard rawType == gestureEventRawValue
            || rawType == directTouchEventRawValue
        else {
            return false
        }
        return hidEventType == directTouchHIDEventType
    }

    /// Returns true only for direct-touch contacts when touchscreen
    /// suppression is selected. Keyboard events do not go through this
    /// helper; they are always observed for the exit chord.
    public static func shouldSwallowPointerEvent(
        rawType: UInt32,
        hidEventType: Int64,
        options: InputLockOptions
    ) -> Bool {
        options.contains(.touchscreen)
            && isTouchscreenEvent(rawType: rawType, hidEventType: hidEventType)
    }
}
