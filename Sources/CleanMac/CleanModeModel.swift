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
    @Published var disableScreen = false

    /// Called after the exit chord finishes cleaning when the user chose not
    /// to quit CleanMac. The app delegate uses it to bring the main window
    /// back to the front.
    var onExitWithoutQuitting: (() -> Void)?

    let supportsTouchscreen: Bool

    private let settings: AppSettings
    private let screenCurtain = ScreenCurtainController()
    private var inputLock: InputLockController?
    private var cleaningActivity: NSObjectProtocol?
    private var isPresentingAlert = false

    init(settings: AppSettings, supportsTouchscreen: Bool? = nil) {
        self.settings = settings
        self.supportsTouchscreen = supportsTouchscreen
            ?? TouchscreenSupport.isCurrentMacSupported()
    }

    var isCleaning: Bool {
        phase == .cleaning
    }

    var hasSelectedTargets: Bool {
        disableKeyboard
            || disableScreen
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
        let controller = InputLockController(
            holdDuration: HoldChordTracker.defaultHoldDuration
        )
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
            screenCurtain.start(for: self, settings: settings)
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

        // Tear down the taps before asking AppKit to terminate or returning
        // to the main window. This also guarantees the event tap cannot
        // outlive this process or its window.
        inputLock?.stop()
        inputLock = nil

        if settings.quitAfterExitChord {
            NSApp.terminate(nil)
        } else {
            phase = .idle
            onExitWithoutQuitting?()
        }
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
        InputLockOptions.cleaningSelection(
            disableKeyboard: disableKeyboard,
            disableScreen: disableScreen,
            supportsTouchscreen: supportsTouchscreen
        )
    }

    // MARK: - Permission guidance

    private func presentInputMonitoringAlert() {
        guard !isPresentingAlert else { return }
        isPresentingAlert = true
        defer { isPresentingAlert = false }

        let language = settings.language
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = language.text(.inputMonitoringAlertTitle)
        alert.informativeText = language.text(.inputMonitoringAlertMessage)
        alert.addButton(withTitle: language.text(.openSystemSettings))
        alert.addButton(withTitle: language.text(.later))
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

        let language = settings.language
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = String(
            format: language.text(.permissionPromptTitle),
            postEventPermissionName
        )
        alert.informativeText = postEventPermissionInstructions
        alert.addButton(withTitle: language.text(.openSystemSettings))
        alert.addButton(withTitle: language.text(.later))
        alert.buttons.last?.keyEquivalent = "\u{1b}"

        if alert.runModal() == .alertFirstButtonReturn {
            _ = CleanModePermissions.requestPostAccess()
            openSystemSettings(anchor: "Privacy_Accessibility")
        }
    }

    private func presentStartFailureAlert(_ error: Error) {
        let language = settings.language
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = language.text(.startFailureAlertTitle)
        alert.informativeText = String(
            format: language.text(.startFailureAlertMessage),
            postEventPermissionName
        )
        alert.addButton(withTitle: language.text(.ok))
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
        let language = settings.language
        let version = operatingSystemVersion
        if usesAppProtectionOverrideFlow {
            return language.text(.permissionAppProtectionOverride)
        }
        if version.majorVersion >= 27 {
            return language.text(.permissionDeviceControlDataAccess)
        }
        return language.text(.permissionAccessibility)
    }

    private var postEventPermissionInstructions: String {
        let language = settings.language
        if usesAppProtectionOverrideFlow {
            return language.text(.postEventOverrideMessage)
        }

        return String(
            format: language.text(.postEventPermissionMessage),
            postEventPermissionName
        )
    }
}
