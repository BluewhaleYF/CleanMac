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
}
