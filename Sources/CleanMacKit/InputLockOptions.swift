import Foundation

/// The input classes CleanMac can suppress during one cleaning session.
public struct InputLockOptions: OptionSet, Hashable, Sendable {
    public let rawValue: UInt8

    public init(rawValue: UInt8) {
        self.rawValue = rawValue
    }

    /// Keyboard keys, including media and other system-defined keys. The
    /// Command + Esc exit chord is observed even when this option is off.
    public static let keyboard = InputLockOptions(rawValue: 1 << 0)

    /// Trackpad, mouse, scroll-wheel, tablet, and trackpad-gesture input.
    public static let trackpad = InputLockOptions(rawValue: 1 << 1)

    /// Direct touch input from the built-in PROLED XDR touchscreen.
    public static let touchscreen = InputLockOptions(rawValue: 1 << 2)

    /// Builds the event-tap selection for the main window options.
    ///
    /// Touchscreen suppression is an effect of the screen option, not a
    /// separate user choice: selecting the screen always shows the black
    /// curtain and also locks touch input when the Mac supports it.
    public static func cleaningSelection(
        disableKeyboard: Bool,
        disableTrackpad: Bool,
        disableScreen: Bool,
        supportsTouchscreen: Bool
    ) -> InputLockOptions {
        var options: InputLockOptions = []
        if disableKeyboard { options.insert(.keyboard) }
        if disableTrackpad { options.insert(.trackpad) }
        if disableScreen && supportsTouchscreen { options.insert(.touchscreen) }
        return options
    }
}
