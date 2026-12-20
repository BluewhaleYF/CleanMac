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
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 240),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "CleanMac"
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.fullScreenNone]

        let hostingView = NSHostingView(rootView: ContentView(model: model))
        hostingView.frame = NSRect(x: 0, y: 0, width: 420, height: 240)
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

        let aboutItem = appMenu.addItem(
            withTitle: "关于 CleanMac",
            action: #selector(showAboutPanel),
            keyEquivalent: ""
        )
        aboutItem.target = self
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

    @objc private func showAboutPanel() {
        let font = NSFont.systemFont(ofSize: NSFont.smallSystemFontSize)
        let credits = NSMutableAttributedString(
            string: "Copyright © 2026-2027 BluewhaleYF\nLicensed under the MIT License.\n",
            attributes: [.font: font]
        )
        credits.append(
            NSAttributedString(
                string: "GitHub 仓库",
                attributes: [
                    .font: font,
                    .link: URL(string: "https://github.com/BluewhaleYF/CleanMac")!
                ]
            )
        )
        credits.append(NSAttributedString(string: "  ", attributes: [.font: font]))
        credits.append(
            NSAttributedString(
                string: "MIT 协议原文",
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
