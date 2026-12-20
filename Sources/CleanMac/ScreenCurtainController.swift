import AppKit
import SwiftUI

/// Covers every display with a black curtain while the "screen" option is on.
///
/// The curtain windows sit above the menu bar and Dock. They show only the
/// same exit hint and hold progress, so the exit chord stays discoverable.
@MainActor
final class ScreenCurtainController {
    private var windows: [NSWindow] = []
    private var model: CleanModeModel?
    private var settings: AppSettings?
    private var screenChangeObserver: NSObjectProtocol?

    var isActive: Bool {
        !windows.isEmpty
    }

    func start(for model: CleanModeModel, settings: AppSettings) {
        guard !isActive else { return }
        self.model = model
        self.settings = settings
        rebuildWindows()

        screenChangeObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.rebuildWindows()
            }
        }
    }

    func stop() {
        if let screenChangeObserver {
            NotificationCenter.default.removeObserver(screenChangeObserver)
        }
        screenChangeObserver = nil
        closeWindows()
        model = nil
        settings = nil
    }

    private func rebuildWindows() {
        closeWindows()
        guard let model, let settings else { return }

        for screen in NSScreen.screens {
            let window = CurtainWindow(
                contentRect: screen.frame,
                styleMask: [.borderless],
                backing: .buffered,
                defer: false
            )
            window.setFrame(screen.frame, display: false)
            window.isOpaque = true
            window.backgroundColor = .black
            window.hasShadow = false
            window.level = .screenSaver
            window.collectionBehavior = [
                .canJoinAllSpaces,
                .fullScreenAuxiliary,
                .stationary,
                .ignoresCycle
            ]
            window.hidesOnDeactivate = false
            window.ignoresMouseEvents = false
            window.appearance = NSAppearance(named: .darkAqua)
            window.isReleasedWhenClosed = false
            window.tabbingMode = .disallowed
            window.isMovable = false
            window.contentView = NSHostingView(
                rootView: ScreenCurtainView(model: model, settings: settings)
            )
            window.orderFrontRegardless()
            windows.append(window)
        }

        windows.first?.makeKey()
    }

    private func closeWindows() {
        for window in windows {
            window.orderOut(nil)
            window.close()
        }
        windows.removeAll()
    }
}

/// A borderless window cannot normally become key; the curtain needs key
/// status so an unlocked keyboard cannot send Return/Tab to the hidden main
/// window.
private final class CurtainWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

private struct ScreenCurtainView: View {
    @ObservedObject var model: CleanModeModel
    @ObservedObject var settings: AppSettings

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black

            ExitHintView(
                isCleaning: true,
                language: settings.language,
                progress: model.currentExitProgress
            )
                .opacity(0.85)
                .padding(.bottom, 48)
        }
        .ignoresSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(\.colorScheme, .dark)
    }
}
