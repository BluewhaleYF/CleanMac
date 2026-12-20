import AppKit
import CoreGraphics
import Foundation

/// Identifies the Macs whose built-in display supports touch input.
public enum TouchscreenSupport {
    /// The 2026 MacBook Pro family with a PROLED XDR display and touch
    /// (14-inch M5 Pro / M5 Max: Mac17,11 and Mac17,13; 16-inch M5 Pro / M5
    /// Max: Mac17,10 and Mac17,12).
    public static let proledModelIdentifiers: Set<String> = [
        "Mac17,10",
        "Mac17,11",
        "Mac17,12",
        "Mac17,13"
    ]

    public static func isSupported(
        modelIdentifier: String?,
        builtInScreenSupportsMultiTouch: Bool
    ) -> Bool {
        guard builtInScreenSupportsMultiTouch, let modelIdentifier else {
            return false
        }
        return proledModelIdentifiers.contains(modelIdentifier)
    }

    public static func currentModelIdentifier() -> String? {
        var size = 0
        guard sysctlbyname("hw.model", nil, &size, nil, 0) == 0, size > 0 else {
            return nil
        }

        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname("hw.model", &buffer, &size, nil, 0) == 0 else {
            return nil
        }
        return String(cString: buffer)
    }

    /// Requires both a known PROLED XDR MacBook Pro model identifier and a
    /// built-in screen that reports multi-touch support. Requiring the
    /// built-in screen avoids enabling the option because an iPad used as a
    /// Sidecar display happens to be touch-capable.
    @MainActor
    public static func isCurrentMacSupported() -> Bool {
        if #available(macOS 27.0, *) {
            let hasBuiltInTouchScreen = NSScreen.screens.contains { screen in
                guard screen.touchCapabilities.contains(.multiTouch) else {
                    return false
                }
                guard let number = screen.deviceDescription[
                    NSDeviceDescriptionKey("NSScreenNumber")
                ] as? NSNumber else {
                    return false
                }
                return CGDisplayIsBuiltin(CGDirectDisplayID(number.uint32Value)) != 0
            }
            return isSupported(
                modelIdentifier: currentModelIdentifier(),
                builtInScreenSupportsMultiTouch: hasBuiltInTouchScreen
            )
        }
        return false
    }
}
