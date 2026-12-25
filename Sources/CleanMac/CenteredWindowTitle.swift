import AppKit

/// A title label that lets clicks and drags fall through to the title bar, so
/// the window can still be moved and zoomed from the text itself.
private final class PassThroughTitleLabel: NSTextField {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

/// Draws a centered copy of an `NSWindow` title.
///
/// On macOS 27, AppKit places the system title at the leading edge of the
/// title bar and does not offer a public alignment setting. Hide the system
/// title and draw a label centered in its place instead. The real
/// `window.title` remains untouched for the Dock, Mission Control, the Window
/// menu and accessibility.
@MainActor
final class CenteredWindowTitle {
    private let label: PassThroughTitleLabel
    private var titleObservation: NSKeyValueObservation?

    init(window: NSWindow) {
        label = PassThroughTitleLabel(labelWithString: "")

        guard let titlebar = window.standardWindowButton(.closeButton)?.superview,
              let frameView = window.contentView?.superview,
              abs(titlebar.frame.width - frameView.frame.width) < 1,
              let lastTrafficLight = window.standardWindowButton(.zoomButton)
        else { return }

        window.titleVisibility = .hidden
        window.setAccessibilityTitleUIElement(label)

        label.font = .titleBarFont(ofSize: 0)
        label.textColor = .windowFrameTextColor
        label.alignment = .center
        label.lineBreakMode = .byTruncatingTail
        label.maximumNumberOfLines = 1
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        label.translatesAutoresizingMaskIntoConstraints = false
        titlebar.addSubview(label)

        // Prefer the true center of the bar. The lower priority lets the title
        // give way rather than break the window layout if a window is ever too
        // narrow to fit both the traffic lights and the title.
        let centerX = label.centerXAnchor.constraint(equalTo: titlebar.centerXAnchor)
        centerX.priority = NSLayoutConstraint.Priority(480)
        let centerY = label.centerYAnchor.constraint(equalTo: titlebar.centerYAnchor)
        centerY.priority = NSLayoutConstraint.Priority(480)

        let clearTrafficLights: NSLayoutConstraint
        if window.windowTitlebarLayoutDirection == .rightToLeft {
            clearTrafficLights = label.rightAnchor.constraint(
                lessThanOrEqualTo: lastTrafficLight.leftAnchor,
                constant: -8
            )
        } else {
            clearTrafficLights = label.leftAnchor.constraint(
                greaterThanOrEqualTo: lastTrafficLight.rightAnchor,
                constant: 8
            )
        }
        clearTrafficLights.priority = .dragThatCannotResizeWindow

        NSLayoutConstraint.activate([centerX, centerY, clearTrafficLights])
        updateLabel(from: window)

        titleObservation = window.observe(\.title, options: [.new]) { [weak self] window, _ in
            MainActor.assumeIsolated {
                self?.updateLabel(from: window)
            }
        }
    }

    private func updateLabel(from window: NSWindow) {
        label.stringValue = window.title.components(separatedBy: .newlines).joined(separator: " ")
    }
}
