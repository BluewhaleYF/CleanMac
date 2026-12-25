import AppKit
import CleanMacKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let settings = AppSettings()
    private var window: NSWindow?
    private var settingsWindow: NSWindow?
    private var mainWindowTitle: CenteredWindowTitle?
    private var settingsWindowTitle: CenteredWindowTitle?
    private var model: CleanModeModel?
    private var languageObserver: NSObjectProtocol?

    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = makeMainMenu()
        languageObserver = NotificationCenter.default.addObserver(
            forName: AppSettings.languageDidChangeNotification,
            object: settings,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.applyLanguageToChrome()
            }
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let model = CleanModeModel(settings: settings)
        self.model = model
        let initialSize = ContentView.size(for: settings.language)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "CleanMac"
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.fullScreenNone]

        let hostingView = NSHostingView(
            rootView: ContentView(model: model, settings: settings)
        )
        hostingView.frame = NSRect(origin: .zero, size: initialSize)
        hostingView.autoresizingMask = [.width, .height]
        window.contentView = hostingView

        window.delegate = self
        window.center()
        self.window = window
        mainWindowTitle = CenteredWindowTitle(window: window)
        model.onExitWithoutQuitting = { [weak self] in
            self?.restoreMainWindowAfterCleaning()
        }

        window.makeKeyAndOrderFront(nil)
        activateApplication()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let languageObserver {
            NotificationCenter.default.removeObserver(languageObserver)
        }
        languageObserver = nil
        model?.shutdown()
        model = nil
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        if !(window?.isVisible ?? false) {
            window?.makeKeyAndOrderFront(nil)
        }
        return true
    }

    // While cleaning, the red close button is visually present but input is
    // already being swallowed. Refuse a programmatic close as well so the
    // window cannot disappear while the exit chord is still required.
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        !(model?.isCleaning ?? false)
    }

    private func activateApplication() {
        if #available(macOS 14.0, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    /// Brings the main window back after the exit chord ends cleaning without
    /// quitting the app, so the user can start another session or quit with ⌘Q.
    private func restoreMainWindowAfterCleaning() {
        guard let window else { return }
        NSApp.unhide(nil)
        if window.isMiniaturized {
            window.deminiaturize(nil)
        }
        window.makeKeyAndOrderFront(nil)
        activateApplication()
    }

    /// Rebuilds the AppKit-owned chrome after the in-app language changes.
    private func applyLanguageToChrome() {
        NSApp.mainMenu = makeMainMenu()
        settingsWindow?.title = settings.language.text(.settingsWindowTitle)
        resizeMainWindow(for: settings.language)
    }

    /// Chinese localizations need less room for their exit hint. Keep the
    /// window centered on its current position when switching between a
    /// Chinese and a non-Chinese language.
    private func resizeMainWindow(for language: AppLanguage) {
        guard let window else { return }
        let contentSize = ContentView.size(for: language)
        let targetFrameSize = window.frameRect(
            forContentRect: NSRect(origin: .zero, size: contentSize)
        ).size
        guard window.frame.size != targetFrameSize else { return }

        var frame = window.frame
        frame.origin.x -= (targetFrameSize.width - frame.width) / 2
        frame.size = targetFrameSize
        if let visibleFrame = window.screen?.visibleFrame {
            frame.origin.x = min(
                max(frame.origin.x, visibleFrame.minX),
                visibleFrame.maxX - frame.width
            )
        }
        window.setFrame(frame, display: true)
    }

    private func makeMainMenu() -> NSMenu {
        let language = settings.language
        let mainMenu = NSMenu(title: "Main Menu")

        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)

        let appMenu = NSMenu(title: "CleanMac")
        appMenuItem.submenu = appMenu

        let aboutItem = appMenu.addItem(
            withTitle: language.text(.aboutCleanMac),
            action: #selector(showAboutPanel),
            keyEquivalent: ""
        )
        aboutItem.target = self
        appMenu.addItem(.separator())

        let settingsItem = appMenu.addItem(
            withTitle: language.text(.settingsMenuItem),
            action: #selector(showSettings),
            keyEquivalent: ","
        )
        settingsItem.target = self
        appMenu.addItem(.separator())

        appMenu.addItem(
            withTitle: language.text(.hideCleanMac),
            action: #selector(NSApplication.hide(_:)),
            keyEquivalent: "h"
        )

        let hideOthersItem = appMenu.addItem(
            withTitle: language.text(.hideOthers),
            action: #selector(NSApplication.hideOtherApplications(_:)),
            keyEquivalent: "h"
        )
        hideOthersItem.keyEquivalentModifierMask = [.command, .option]

        appMenu.addItem(
            withTitle: language.text(.showAll),
            action: #selector(NSApplication.unhideAllApplications(_:)),
            keyEquivalent: ""
        )
        appMenu.addItem(.separator())
        appMenu.addItem(
            withTitle: language.text(.quitCleanMac),
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )

        return mainMenu
    }

    /// Opens the single-window Settings scene. The window is created lazily
    /// and kept around so reopening it keeps its position.
    @objc private func showSettings() {
        if settingsWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(origin: .zero, size: SettingsView.size),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = settings.language.text(.settingsWindowTitle)
            window.isReleasedWhenClosed = false
            window.collectionBehavior = [.fullScreenNone]
            window.tabbingMode = .disallowed

            let hostingView = NSHostingView(rootView: SettingsView(settings: settings))
            hostingView.frame = NSRect(origin: .zero, size: SettingsView.size)
            hostingView.autoresizingMask = [.width, .height]
            window.contentView = hostingView
            window.center()
            settingsWindow = window
            settingsWindowTitle = CenteredWindowTitle(window: window)
        }

        settingsWindow?.makeKeyAndOrderFront(nil)
        activateApplication()
    }

    @objc private func showAboutPanel() {
        let language = settings.language
        let font = NSFont.systemFont(ofSize: NSFont.smallSystemFontSize)
        let credits = NSMutableAttributedString(
            string: "Copyright © 2026-2027 BluewhaleYF\n\(language.text(.aboutLicenseLine))\n",
            attributes: [.font: font]
        )
        credits.append(
            NSAttributedString(
                string: language.text(.aboutRepository),
                attributes: [
                    .font: font,
                    .link: URL(string: "https://github.com/BluewhaleYF/CleanMac")!
                ]
            )
        )
        credits.append(NSAttributedString(string: "  ", attributes: [.font: font]))
        credits.append(
            NSAttributedString(
                string: language.text(.aboutLicense),
                attributes: [
                    .font: font,
                    .link: URL(string: "https://github.com/BluewhaleYF/CleanMac/blob/main/LICENSE")!
                ]
            )
        )

        NSApp.orderFrontStandardAboutPanel(
            options: [NSApplication.AboutPanelOptionKey.credits: credits]
        )
    }
}
