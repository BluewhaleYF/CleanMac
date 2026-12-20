import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var window: NSWindow?
    private var model: CleanModeModel?

    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = makeMainMenu()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let model = CleanModeModel()
        self.model = model

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 220),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "CleanMac"
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.fullScreenNone]

        let hostingView = NSHostingView(rootView: ContentView(model: model))
        hostingView.frame = NSRect(x: 0, y: 0, width: 420, height: 220)
        hostingView.autoresizingMask = [.width, .height]
        window.contentView = hostingView

        window.delegate = self
        window.center()
        self.window = window

        window.makeKeyAndOrderFront(nil)
        activateApplication()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationWillTerminate(_ notification: Notification) {
        model?.shutdown()
        model = nil
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        if !flag {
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

    private func makeMainMenu() -> NSMenu {
        let mainMenu = NSMenu(title: "Main Menu")

        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)

        let appMenu = NSMenu(title: "CleanMac")
        appMenuItem.submenu = appMenu

        appMenu.addItem(
            withTitle: "关于 CleanMac",
            action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
            keyEquivalent: ""
        )
        appMenu.addItem(.separator())
        appMenu.addItem(
            withTitle: "隐藏 CleanMac",
            action: #selector(NSApplication.hide(_:)),
            keyEquivalent: "h"
        )

        let hideOthersItem = appMenu.addItem(
            withTitle: "隐藏其他",
            action: #selector(NSApplication.hideOtherApplications(_:)),
            keyEquivalent: "h"
        )
        hideOthersItem.keyEquivalentModifierMask = [.command, .option]

        appMenu.addItem(
            withTitle: "全部显示",
            action: #selector(NSApplication.unhideAllApplications(_:)),
            keyEquivalent: ""
        )
        appMenu.addItem(.separator())
        appMenu.addItem(
            withTitle: "退出 CleanMac",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )

        return mainMenu
    }
}
