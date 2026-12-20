import AppKit
import SwiftUI

struct ContentView: View {
    @ObservedObject var model: CleanModeModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 22) {
            Button(action: model.beginCleaning) {
                Text(model.isCleaning ? "清洁中…" : "开始清洁")
                    .font(.system(size: 15, weight: .medium))
                    .frame(minWidth: 132)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
            .disabled(model.isCleaning)
            .accessibilityIdentifier("startCleaningButton")
            .accessibilityLabel(model.isCleaning ? "清洁中" : "开始清洁")
            .accessibilityHint(
                model.isCleaning
                    ? "键盘和触控板已锁定。按住 Command 加 Esc 一点五秒退出。"
                    : "锁定键盘和触控板"
            )

            ExitHintView(
                isCleaning: model.isCleaning,
                progress: model.currentExitProgress
            )
        }
        .padding(.horizontal, 36)
        .frame(width: 420, height: 220)
        .background(backgroundColor)
    }

    /// Pure white in light appearance; the standard system window surface in
    /// dark appearance. The window, titlebar, button and progress view all
    /// follow the user's system appearance and accent color automatically.
    private var backgroundColor: Color {
        colorScheme == .dark ? Color(nsColor: .windowBackgroundColor) : .white
    }
}

private struct ExitHintView: View {
    let isCleaning: Bool
    let progress: () -> Double

    var body: some View {
        // TimelineView ticks with the display while cleaning, so the bar is
        // driven by the monotonic hold clock instead of a timer wake-up.
        TimelineView(.animation(minimumInterval: 1.0 / 120.0, paused: !isCleaning)) { _ in
            let clampedProgress = min(max(progress(), 0), 1)

            VStack(spacing: 10) {
                HStack(spacing: 0) {
                    Text("退出方式：按住 ")
                    Text("⌘ Command + Esc")
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    Text(" 约 1.5 秒退出")
                }
                .font(.system(size: 13))
                .foregroundStyle(.secondary)

                NativeProgressBar(value: clampedProgress)
                    .frame(width: 230, height: 6)
                    .opacity(isCleaning ? 1 : 0)
                    .animation(.easeInOut(duration: 0.2), value: isCleaning)
                    .accessibilityHidden(true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("退出方式")
            .accessibilityValue(
                isCleaning
                    ? "按住 Command 加 Esc 一点五秒退出。进度百分之 \(Int(clampedProgress * 100))。"
                    : "开始清洁后，按住 Command 加 Esc 一点五秒退出。"
            )
        }
    }
}

/// AppKit's determinate bar is the native control to use here. At exactly
/// zero, macOS still paints a small accent tip on a determinate
/// `NSProgressIndicator` (as well as on SwiftUI's `ProgressView`), so the
/// zero state uses an empty native-looking track instead.
private struct NativeProgressBar: View {
    let value: Double

    var body: some View {
        ZStack {
            if value > 0 {
                NativeProgressIndicator(value: value)
            } else {
                Capsule(style: .continuous)
                    .fill(Color(nsColor: .quaternaryLabelColor).opacity(0.78))
                    .frame(height: 2.5)
            }
        }
    }
}

private struct NativeProgressIndicator: NSViewRepresentable {
    let value: Double

    func makeNSView(context: Context) -> NSProgressIndicator {
        let indicator = NSProgressIndicator()
        indicator.style = .bar
        indicator.isIndeterminate = false
        indicator.minValue = 0
        indicator.maxValue = 1
        indicator.controlSize = .small
        indicator.doubleValue = min(max(value, 0), 1)
        return indicator
    }

    func updateNSView(_ indicator: NSProgressIndicator, context: Context) {
        indicator.doubleValue = min(max(value, 0), 1)
    }
}
