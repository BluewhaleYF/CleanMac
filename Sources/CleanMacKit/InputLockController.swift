import CoreGraphics
import Foundation

/// Installs two consuming event taps for the duration of cleaning mode.
///
/// The keyboard tap exists separately from the pointer tap on purpose. See
/// `CleanModeEventMask` for why a combined mask is not sufficient.
///
/// The event taps live on a dedicated thread's run loop, so UI work on the
/// main thread cannot make a tap time out. A small watchdog on its own queue
/// checks whether Command + Esc has been held long enough.
public final class InputLockController {
    public enum StartError: Error, Equatable {
        case permissionsMissing
        case alreadyStarted
        case keyboardTapCreationFailed
        case pointerTapCreationFailed
        case eventSourceCreationFailed
    }

    private struct State {
        var chord: HoldChordTracker
        var setupSemaphore: DispatchSemaphore?
        var setupOutcome: Result<Void, StartError>?
        var threadFinishedSemaphore: DispatchSemaphore?
        var keyboardTap: CFMachPort?
        var pointerTap: CFMachPort?
        var tapRunLoop: CFRunLoop?
        var keyboardSource: CFRunLoopSource?
        var pointerSource: CFRunLoopSource?
        var watchdog: DispatchSourceTimer?
        var onExit: (() -> Void)?
        var options: InputLockOptions = []
        var hasStarted = false
        var isMonitoring = false
        var exitSignaled = false
    }

    private let stateLock = NSLock()
    private var state: State
    private let watchdogQueue = DispatchQueue(
        label: "com.scophire.cleanmac.watchdog",
        qos: .userInteractive
    )
    private let now: () -> TimeInterval

    /// - Parameters:
    ///   - holdDuration: How long Command + Esc must stay held to exit.
    ///   - now: A monotonic clock, injectable for tests.
    public init(
        holdDuration: TimeInterval = HoldChordTracker.defaultHoldDuration,
        now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    ) {
        self.now = now
        self.state = State(chord: HoldChordTracker(holdDuration: holdDuration))
    }

    deinit {
        stop()
    }

    /// Starts consuming keyboard and pointer events.
    ///
    /// The keyboard tap is always installed so Command + Esc can still be
    /// observed when keyboard locking is not selected. Keyboard events are
    /// only swallowed when `options` contains `.keyboard`; pointer events are
    /// only swallowed when the matching option is selected.
    ///
    /// The `onExit` closure is called at most once, from a background queue,
    /// after Command + Esc has been held for `holdDuration`. The caller is
    /// responsible for hopping to the main queue and terminating the app.
    ///
    /// - Throws: `StartError` when the required privacy grants are missing or
    ///   either event tap cannot be created. On failure no tap is left active.
    public func start(
        options: InputLockOptions,
        onExit: @escaping () -> Void
    ) throws {
        guard CleanModePermissions.current().isReady else {
            throw StartError.permissionsMissing
        }

        let needsPointerTap = options.contains(.trackpad)
            || options.contains(.touchscreen)
        let setupSemaphore = DispatchSemaphore(value: 0)
        let finishedSemaphore = DispatchSemaphore(value: 0)
        let thread = Thread { [weak self] in
            self?.runTapThread(needsPointerTap: needsPointerTap)
        }
        thread.name = "CleanMac Input Lock"
        thread.qualityOfService = .userInteractive

        try withState { state in
            guard !state.hasStarted else { throw StartError.alreadyStarted }
            state.hasStarted = true
            state.isMonitoring = true
            state.exitSignaled = false
            state.chord = HoldChordTracker(holdDuration: state.chord.holdDuration)
            state.setupSemaphore = setupSemaphore
            state.setupOutcome = nil
            state.threadFinishedSemaphore = finishedSemaphore
            state.onExit = onExit
            state.options = options
        }

        thread.start()
        setupSemaphore.wait()

        let outcome = withState { state -> Result<Void, StartError> in
            state.setupSemaphore = nil
            return state.setupOutcome ?? .failure(.keyboardTapCreationFailed)
        }

        switch outcome {
        case .success:
            startWatchdog()
        case .failure(let error):
            stop()
            throw error
        }
    }

    /// A snapshot of how far the hold-to-exit gesture has progressed (0...1).
    public var holdProgress: Double {
        withState { state in
            guard state.isMonitoring else { return 0 }
            if state.exitSignaled { return 1 }
            return state.chord.progress(at: now())
        }
    }

    public var isMonitoring: Bool {
        withState { $0.isMonitoring }
    }

    /// Removes any installed event taps and stops the watchdog. Safe to call
    /// repeatedly.
    public func stop() {
        let snapshot = withState { state -> (
            watchdog: DispatchSourceTimer?,
            runLoop: CFRunLoop?,
            keyboardTap: CFMachPort?,
            pointerTap: CFMachPort?,
            finished: DispatchSemaphore?
        ) in
            let result = (
                watchdog: state.watchdog,
                runLoop: state.tapRunLoop,
                keyboardTap: state.keyboardTap,
                pointerTap: state.pointerTap,
                finished: state.threadFinishedSemaphore
            )
            state.watchdog = nil
            state.isMonitoring = false
            state.exitSignaled = false
            state.onExit = nil
            state.chord.resetTransientState()
            return result
        }

        snapshot.watchdog?.cancel()

        if let runLoop = snapshot.runLoop {
            let stopped = DispatchSemaphore(value: 0)
            CFRunLoopPerformBlock(runLoop, CFRunLoopMode.defaultMode.rawValue) {
                if let tap = snapshot.keyboardTap {
                    CGEvent.tapEnable(tap: tap, enable: false)
                }
                if let tap = snapshot.pointerTap {
                    CGEvent.tapEnable(tap: tap, enable: false)
                }
                CFRunLoopStop(runLoop)
                stopped.signal()
            }
            CFRunLoopWakeUp(runLoop)
            _ = stopped.wait(timeout: .now() + 1)
        }

        if let finished = snapshot.finished {
            _ = finished.wait(timeout: .now() + 1)
        }

        withState { state in
            state.threadFinishedSemaphore = nil
        }
    }

    // MARK: - Event-tap thread

    private func runTapThread(needsPointerTap: Bool) {
        defer {
            _ = withState { state in
                state.threadFinishedSemaphore?.signal()
            }
        }

        let runLoop = CFRunLoopGetCurrent()
        let userInfo = Unmanaged.passUnretained(self).toOpaque()
        let callback: CGEventTapCallBack = { _, type, event, userInfo in
            guard let userInfo else { return Unmanaged.passUnretained(event) }
            let controller = Unmanaged<InputLockController>
                .fromOpaque(userInfo)
                .takeUnretainedValue()
            return controller.handleTapEvent(type: type, event: event)
        }

        guard let keyboardTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CleanModeEventMask.keyboardMask,
            callback: callback,
            userInfo: userInfo
        ) else {
            finishSetup(.failure(.keyboardTapCreationFailed))
            return
        }

        guard let keyboardSource = CFMachPortCreateRunLoopSource(
            kCFAllocatorDefault,
            keyboardTap,
            0
        ) else {
            CFMachPortInvalidate(keyboardTap)
            finishSetup(.failure(.eventSourceCreationFailed))
            return
        }

        var taps: [CFMachPort] = [keyboardTap]
        var sources: [CFRunLoopSource] = [keyboardSource]
        var pointerTap: CFMachPort?

        if needsPointerTap {
            guard let tap = CGEvent.tapCreate(
                tap: .cgSessionEventTap,
                place: .headInsertEventTap,
                options: .defaultTap,
                eventsOfInterest: CleanModeEventMask.pointerMask,
                callback: callback,
                userInfo: userInfo
            ) else {
                CFMachPortInvalidate(keyboardTap)
                finishSetup(.failure(.pointerTapCreationFailed))
                return
            }

            guard let source = CFMachPortCreateRunLoopSource(
                kCFAllocatorDefault,
                tap,
                0
            ) else {
                CFMachPortInvalidate(tap)
                CFMachPortInvalidate(keyboardTap)
                finishSetup(.failure(.eventSourceCreationFailed))
                return
            }

            pointerTap = tap
            taps.append(tap)
            sources.append(source)
        }

        withState { state in
            state.keyboardTap = keyboardTap
            state.pointerTap = pointerTap
            state.tapRunLoop = runLoop
            state.keyboardSource = sources[0]
            state.pointerSource = sources.count > 1 ? sources[1] : nil
        }

        for source in sources {
            CFRunLoopAddSource(runLoop, source, .defaultMode)
        }
        for tap in taps {
            CGEvent.tapEnable(tap: tap, enable: true)
        }
        finishSetup(.success(()))

        CFRunLoopRun()

        for tap in taps {
            CFMachPortInvalidate(tap)
        }
        for source in sources {
            CFRunLoopRemoveSource(runLoop, source, .defaultMode)
        }
        withState { state in
            state.keyboardTap = nil
            state.pointerTap = nil
            state.tapRunLoop = nil
            state.keyboardSource = nil
            state.pointerSource = nil
        }
    }

    private func finishSetup(_ outcome: Result<Void, StartError>) {
        let semaphore = withState { state -> DispatchSemaphore? in
            state.setupOutcome = outcome
            let semaphore = state.setupSemaphore
            state.setupSemaphore = nil
            return semaphore
        }
        semaphore?.signal()
    }

    private func handleTapEvent(
        type: CGEventType,
        event: CGEvent
    ) -> Unmanaged<CGEvent>? {
        let rawType = type.rawValue

        if rawType == CGEventType.tapDisabledByTimeout.rawValue
            || rawType == CGEventType.tapDisabledByUserInput.rawValue
        {
            // The system delivers this notice and then disables the tap until
            // we turn it back on. Resetting the transient key state avoids a
            // false chord after events may have been missed.
            let taps = withState { state -> [CFMachPort] in
                state.chord.resetTransientState()
                var taps: [CFMachPort] = []
                if let keyboardTap = state.keyboardTap { taps.append(keyboardTap) }
                if let pointerTap = state.pointerTap { taps.append(pointerTap) }
                return taps
            }
            for tap in taps {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }

        // Only real keyboard events may alter the chord state. A media-key
        // (systemDefined) event, for example, does not carry the same flags.
        if rawType == CGEventType.keyDown.rawValue
            || rawType == CGEventType.keyUp.rawValue
            || rawType == CGEventType.flagsChanged.rawValue
        {
            let keyCode = CGKeyCode(
                truncatingIfNeeded: event.getIntegerValueField(.keyboardEventKeycode)
            )
            let flags = event.flags
            let time = now()
            let shouldSwallow = withState { state -> Bool in
                if !state.exitSignaled {
                    _ = state.chord.consume(
                        eventTypeRawValue: rawType,
                        keyCode: keyCode,
                        flags: flags,
                        at: time
                    )
                }
                return state.options.contains(.keyboard)
            }
            return shouldSwallow ? nil : Unmanaged.passUnretained(event)
        }

        // systemDefined covers media/feature keys and is part of the keyboard
        // tap's mask.
        if rawType == 14 {
            let shouldSwallow = withState { $0.options.contains(.keyboard) }
            return shouldSwallow ? nil : Unmanaged.passUnretained(event)
        }

        // Pointer-tap events: direct-touch contacts from a PROLED XDR
        // touchscreen arrive as gesture-type CGEvents with HID event type 59.
        let hidEventType = event.getIntegerValueField(
            CleanModeEventRouter.hidEventTypeField
        )
        let shouldSwallow = withState { state in
            CleanModeEventRouter.shouldSwallowPointerEvent(
                rawType: rawType,
                hidEventType: hidEventType,
                options: state.options
            )
        }
        return shouldSwallow ? nil : Unmanaged.passUnretained(event)
    }

    // MARK: - Watchdog

    private func startWatchdog() {
        let timer = DispatchSource.makeTimerSource(queue: watchdogQueue)
        timer.schedule(
            deadline: .now() + .milliseconds(20),
            repeating: .milliseconds(20),
            leeway: .milliseconds(4)
        )
        timer.setEventHandler { [weak self] in
            self?.watchdogTick()
        }
        withState { state in
            state.watchdog = timer
        }
        timer.resume()
    }

    private func watchdogTick() {
        let currentTime = now()
        let handler: (() -> Void)? = withState { state in
            guard state.isMonitoring, !state.exitSignaled else { return nil }
            guard state.chord.poll(at: currentTime) else { return nil }
            state.exitSignaled = true
            return state.onExit
        }
        handler?()
    }

    // MARK: - Locking

    private func withState<T>(_ body: (inout State) throws -> T) rethrows -> T {
        stateLock.lock()
        defer { stateLock.unlock() }
        return try body(&state)
    }
}
