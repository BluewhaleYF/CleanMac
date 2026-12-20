import AppKit
import CleanMacKit
import Combine
import Foundation

/// Owns the state machine for the single window: idle → cleaning → exit.
@MainActor
final class CleanModeModel: ObservableObject {
    enum Phase: Equatable {
        case idle
        case cleaning
    }

    @Published private(set) var phase: Phase = .idle
    @Published var disableKeyboard = true
    @Published var disableTrackpad = true
    @Published var disableScreen = false
    @Published var disableTouchscreen = false

    let supportsTouchscreen: Bool

    private let screenCurtain = ScreenCurtainController()
    private var inputLock: InputLockController?
    private var cleaningActivity: NSObjectProtocol?
    private var isPresentingAlert = false

    init(supportsTouchscreen: Bool? = nil) {
        self.supportsTouchscreen = supportsTouchscreen
            ?? TouchscreenSupport.isCurrentMacSupported()
    }

    var isCleaning: Bool {
        phase == .cleaning
    }

    var hasSelectedTargets: Bool {
        disableKeyboard
            || disableTrackpad
            || disableScreen
            || (supportsTouchscreen && disableTouchscreen)
    }

    // MARK: - Starting

    func beginCleaning() {
        guard phase == .idle, !isPresentingAlert, hasSelectedTargets else { return }

        let permissions = CleanModePermissions.current()
        guard permissions.canListen else {
            presentInputMonitoringAlert()
            return
        }
        guard permissions.canPost else {
            presentPostEventAlert()
            return
        }

        let screenShouldBeLocked = disableScreen
        let options = inputLockOptions
        let controller = InputLockController(holdDuration: 1.5)
        do {
            try controller.start(options: options) { [weak self] in
                Task { @MainActor [weak self] in
                    self?.finishCleaningFromExitChord()
                }
            }
        } catch {
            NSLog(
                "CleanMac: could not start the input lock: %@",
                String(describing: error)
            )
            presentStartFailureAlert(error)
            return
        }

        inputLock = controller
        phase = .cleaning
        keepAwakeWhileCleaning()
        if screenShouldBeLocked {
            screenCurtain.start(for: self)
        }
    }

    /// Called from `applicationWillTerminate` or when the window closes.
    func shutdown() {
        endCleaningActivity()
        screenCurtain.stop()
        inputLock?.stop()
        inputLock = nil
    }

    private func finishCleaningFromExitChord() {
        guard phase == .cleaning else { return }

        endCleaningActivity()
        screenCurtain.stop()

        // Tear down the taps before asking AppKit to terminate. This also
        // guarantees the event tap cannot outlive this process or its window.
        inputLock?.stop()
        inputLock = nil
        NSApp.terminate(nil)
    }

    // Keep the display and system awake so the exit chord and its progress
    // indicator stay available for the whole cleaning session.
    private func keepAwakeWhileCleaning() {
        guard cleaningActivity == nil else { return }
        cleaningActivity = ProcessInfo.processInfo.beginActivity(
            options: [
                .userInitiated,
                .idleSystemSleepDisabled,
                .idleDisplaySleepDisabled
            ],
            reason: "Keep CleanMac's input lock and exit instructions available while cleaning"
        )
    }

    private func endCleaningActivity() {
        guard let cleaningActivity else { return }
        ProcessInfo.processInfo.endActivity(cleaningActivity)
        self.cleaningActivity = nil
    }

    // MARK: - Progress

    /// Read synchronously from the view's display-linked timeline.
    func currentExitProgress() -> Double {
        inputLock?.holdProgress ?? 0
    }

    private var inputLockOptions: InputLockOptions {
        var options: InputLockOptions = []
        if disableKeyboard { options.insert(.keyboard) }
        if disableTrackpad { options.insert(.trackpad) }
        if supportsTouchscreen && disableTouchscreen { options.insert(.touchscreen) }
        return options
    }

    // MARK: - Permission guidance

    private func presentInputMonitoringAlert() {
        guard !isPresentingAlert else { return }
        isPresentingAlert = true
        defer { isPresentingAlert = false }

        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = "开启“输入监控”权限"
        alert.informativeText = """
        CleanMac 需要读取键盘和触控板事件，才能在清洁时拦截它们。CleanMac 不会记录、保存或发送你的输入。

        请前往“系统设置”→“隐私与安全性”→“输入监控”，打开 CleanMac 的开关，然后回到这里再次点击“开始清洁”。如果列表中没有 CleanMac，请点按列表下方的“+”添加。

        完成后，CleanMac 还会引导你开启另一项输入权限。
        """
        alert.addButton(withTitle: "打开系统设置")
        alert.addButton(withTitle: "稍后")
        alert.buttons.last?.keyEquivalent = "\u{1b}"

        if alert.runModal() == .alertFirstButtonReturn {
            _ = CleanModePermissions.requestListenAccess()
            openSystemSettings(anchor: "Privacy_ListenEvent")
        }
    }

    private func presentPostEventAlert() {
        guard !isPresentingAlert else { return }
        isPresentingAlert = true
        defer { isPresentingAlert = false }

        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = "开启“\(postEventPermissionName)”权限"
        alert.informativeText = postEventPermissionInstructions
        alert.addButton(withTitle: "打开系统设置")
        alert.addButton(withTitle: "稍后")
        alert.buttons.last?.keyEquivalent = "\u{1b}"

        if alert.runModal() == .alertFirstButtonReturn {
            _ = CleanModePermissions.requestPostAccess()
            openSystemSettings(anchor: "Privacy_Accessibility")
        }
    }

    private func presentStartFailureAlert(_ error: Error) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "无法启动清洁模式"
        alert.informativeText = """
        macOS 没有允许 CleanMac 拦截输入。请确认以下两项权限都已开启：

        • 输入监控
        • \(postEventPermissionName)

        可以在“系统设置”→“隐私与安全性”中检查，然后再次点击“开始清洁”。
        """
        alert.addButton(withTitle: "好")
        alert.runModal()
    }

    private func openSystemSettings(anchor: String) {
        let specific = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)"
        )
        if let specific, NSWorkspace.shared.open(specific) {
            return
        }
        if let fallback = URL(
            string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension"
        ) {
            NSWorkspace.shared.open(fallback)
        }
    }

    private var operatingSystemVersion: OperatingSystemVersion {
        ProcessInfo.processInfo.operatingSystemVersion
    }

    private var usesAppProtectionOverrideFlow: Bool {
        let version = operatingSystemVersion
        return version.majorVersion > 27
            || (version.majorVersion == 27 && version.minorVersion >= 3)
    }

    private var postEventPermissionName: String {
        let version = operatingSystemVersion
        if usesAppProtectionOverrideFlow {
            return "系统与 App 保护覆盖"
        }
        if version.majorVersion >= 27 {
            return "设备控制与数据访问"
        }
        return "辅助功能"
    }

    private var postEventPermissionInstructions: String {
        if usesAppProtectionOverrideFlow {
            return """
            CleanMac 需要这项权限，才能在清洁期间暂时拦截键盘和触控板输入。CleanMac 不会记录、保存或发送你的输入。

            请前往“系统设置”→“隐私与安全性”→“系统与 App 保护覆盖”：
            1. 点按列表下方的“+”，选择 CleanMac（通常位于“最近请求”中）。
            2. 点按“覆盖系统保护”，不要选择仅控制部分 App 的选项。
            3. 按提示确认警告，允许覆盖系统与 App 保护，并输入 Mac 密码。

            完成后回到这里，再次点击“开始清洁”。
            """
        }

        return """
        CleanMac 需要这项权限，才能在清洁期间暂时拦截键盘和触控板输入。CleanMac 不会记录、保存或发送你的输入。

        请前往“系统设置”→“隐私与安全性”→“\(postEventPermissionName)”，打开 CleanMac 的开关，然后回到这里再次点击“开始清洁”。
        """
    }
}
