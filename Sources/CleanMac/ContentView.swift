import AppKit
import SwiftUI

struct ContentView: View {
    @ObservedObject var model: CleanModeModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 18) {
            Button(action: model.beginCleaning) {
                Text(model.isCleaning ? "清洁中…" : "开始清洁")
                    .font(.system(size: 15, weight: .medium))
                    .frame(minWidth: 132)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
            .disabled(model.isCleaning || !model.hasSelectedTargets)
            .help(model.hasSelectedTargets ? "开始清洁" : "请至少选择一个要禁用的项目")
            .accessibilityIdentifier("startCleaningButton")
            .accessibilityLabel(model.isCleaning ? "清洁中" : "开始清洁")
            .accessibilityHint(
                model.isCleaning
                    ? "已进入清洁模式。按住 Command 加 Esc 两秒退出。"
                    : "按所选项目开始清洁"
            )

            OptionsView(model: model)

            ExitHintView(
                isCleaning: model.isCleaning,
                progress: model.currentExitProgress
            )

            AttributionView()
        }
        .padding(.horizontal, 24)
        .frame(width: 420, height: 240)
        .background(backgroundColor)
    }

    /// Pure white in light appearance; the standard system window surface in
    /// dark appearance. The window, titlebar, button and progress view all
    /// follow the user's system appearance and accent color automatically.
    private var backgroundColor: Color {
        colorScheme == .dark ? Color(nsColor: .windowBackgroundColor) : .white
    }
}

private struct AttributionView: View {
    private let developerURL = URL(string: "https://github.com/BluewhaleYF")!
    private let repositoryURL = URL(string: "https://github.com/BluewhaleYF/CleanMac")!

    var body: some View {
        HStack(spacing: 4) {
            Text("开发者：")
                .foregroundStyle(.secondary)

            Link("BluewhaleYF", destination: developerURL)
                .help("打开开发者 BluewhaleYF 的 GitHub 主页")
                .accessibilityIdentifier("developerLink")

            Text("·")
                .foregroundStyle(.secondary)

            Link("GitHub", destination: repositoryURL)
                .help("打开 CleanMac 的 GitHub 仓库")
                .accessibilityIdentifier("repositoryLink")
        }
        .font(.system(size: 11))
    }
}

private struct OptionsView: View {
    @ObservedObject var model: CleanModeModel

    private let screenExplanation = "勾选并开始清洁后，所有屏幕都会显示全屏黑色遮罩；若 Mac 支持触摸屏，还会同时禁用触摸屏触控。"

    var body: some View {
        HStack(spacing: 14) {
            Text("清洁时禁用")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)

            Toggle("键盘", isOn: $model.disableKeyboard)
                .accessibilityIdentifier("disableKeyboardToggle")
                .help("禁用键盘输入（包括媒体键）")

            Toggle("触控板", isOn: $model.disableTrackpad)
                .accessibilityIdentifier("disableTrackpadToggle")
                .help("禁用触控板、鼠标和滚轮输入")

            HStack(spacing: 4) {
                Toggle("屏幕", isOn: $model.disableScreen)
                    .accessibilityIdentifier("disableScreenToggle")

                Image(systemName: "questionmark.circle")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(2)
                    .contentShape(Circle())
                    .help(screenExplanation)
                    .accessibilityLabel(screenExplanation)
                    .accessibilityIdentifier("screenOptionHelp")
            }
        }
        .toggleStyle(.checkbox)
        .font(.system(size: 13))
        .disabled(model.isCleaning)
    }
}

struct ExitHintView: View {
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
                    Text(" 约 2 秒退出")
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
                    ? "按住 Command 加 Esc 两秒退出。进度百分之 \(Int(clampedProgress * 100))。"
                    : "开始清洁后，按住 Command 加 Esc 两秒退出。"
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
