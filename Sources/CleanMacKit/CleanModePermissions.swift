import CoreGraphics
import Foundation

/// The two privacy grants a consuming event tap needs.
///
/// - `canListen`: Input Monitoring, needed to see keyboard and pointer events.
/// - `canPost`: PostEvent access. On macOS 26 and earlier this is granted by
///   Accessibility; on macOS 27.0–27.2 it is called Device Control and Data
///   Access; on macOS 27.3 and later it lives under System & App Protection
///   Override.
public struct CleanModePermissionState: Equatable {
    public let canListen: Bool
    public let canPost: Bool

    public init(canListen: Bool, canPost: Bool) {
        self.canListen = canListen
        self.canPost = canPost
    }

    public var isReady: Bool { canListen && canPost }
}

public enum CleanModePermissions {
    /// Reads the current grants without showing any system UI.
    public static func current() -> CleanModePermissionState {
        CleanModePermissionState(
            canListen: CGPreflightListenEventAccess(),
            canPost: CGPreflightPostEventAccess()
        )
    }

    /// Registers CleanMac with the Input Monitoring privacy pane / prompt.
    @discardableResult
    public static func requestListenAccess() -> Bool {
        CGRequestListenEventAccess()
    }

    /// Registers CleanMac with the PostEvent / Accessibility privacy pane.
    @discardableResult
    public static func requestPostAccess() -> Bool {
        CGRequestPostEventAccess()
    }
}
