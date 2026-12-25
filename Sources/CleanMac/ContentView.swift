import AppKit
import CleanMacKit
import SwiftUI

struct ContentView: View {
    static let wideSize = CGSize(width: 560, height: 240)
    static let chineseSize = CGSize(width: 420, height: 240)

    /// Both Chinese localizations use a narrower window; all other languages
    /// keep the wider window their longer exit hint needs.
    static func size(for language: AppLanguage) -> CGSize {
        language.isChinese ? chineseSize : wideSize
    }

    @ObservedObject var model: CleanModeModel
    @ObservedObject var settings: AppSettings
    @Environment(\.colorScheme) private var colorScheme

    private var language: AppLanguage { settings.language }

    var body: some View {
        let windowSize = Self.size(for: language)

        VStack(spacing: 0) {
            Spacer(minLength: 0)

            VStack(spacing: 18) {
                Button(action: model.beginCleaning) {
                    Text(language.text(model.isCleaning ? .cleaning : .startCleaning))
                        .font(.system(size: 15, weight: .medium))
                        .frame(minWidth: 132)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.roundedRectangle)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
                .disabled(model.isCleaning || !model.hasSelectedTargets)
                .help(
                    language.text(
                        model.hasSelectedTargets ? .startCleaningHelp : .selectAtLeastOneHelp
                    )
                )
                .accessibilityIdentifier("startCleaningButton")
                .accessibilityLabel(language.text(model.isCleaning ? .cleaning : .startCleaning))
                .accessibilityHint(
                    language.text(
                        model.isCleaning
                            ? .cleaningAccessibilityHint
                            : .startCleaningAccessibilityHint
                    )
                )

                OptionsView(model: model, language: language)

                ExitHintView(
                    isCleaning: model.isCleaning,
                    language: language,
                    progress: model.currentExitProgress,
                    quitAfterExitChord: $settings.quitAfterExitChord
                )
            }

            Spacer(minLength: 0)

            AttributionView(language: language)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 10)
        .frame(width: windowSize.width, height: windowSize.height)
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
    let language: AppLanguage

    private var version: String {
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? ""
    }

    var body: some View {
        VStack(spacing: 2) {
            Text("v\(version)")
                .accessibilityLabel(
                    String(format: language.text(.versionLabel), version)
                )
            Text("Copyright © 2026-2027 BluewhaleYF")
        }
        .font(.system(size: 10.5))
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
    }
}

private struct OptionsView: View {
    @ObservedObject var model: CleanModeModel
    let language: AppLanguage

    var body: some View {
        HStack(spacing: 14) {
            Text(language.text(.optionsTitle))
                .font(.system(size: 13))
                .foregroundStyle(.secondary)

            Toggle(language.text(.keyboardOption), isOn: $model.disableKeyboard)
                .accessibilityIdentifier("disableKeyboardToggle")
                .help(language.text(.keyboardExplanation))

            HStack(spacing: 4) {
                Toggle(language.text(.screenOption), isOn: $model.disableScreen)
                    .accessibilityIdentifier("disableScreenToggle")

                Image(systemName: "questionmark.circle")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(2)
                    .contentShape(Circle())
                    .help(language.text(.screenExplanation))
                    .accessibilityLabel(language.text(.screenExplanation))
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
    let language: AppLanguage
    let progress: () -> Double
    var quitAfterExitChord: Binding<Bool>? = nil

    var body: some View {
        // TimelineView ticks with the display while cleaning, so the bar is
        // driven by the monotonic hold clock instead of a timer wake-up.
        TimelineView(.animation(minimumInterval: 1.0 / 120.0, paused: !isCleaning)) { _ in
            let clampedProgress = min(max(progress(), 0), 1)

            HStack(spacing: 0) {
                HStack(spacing: 0) {
                    Text(language.text(.exitHintPrefix) + " ")
                    Text("⌘Command+Esc")
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    Text(" " + language.text(.exitHintSuffix))
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(language.text(.exitAccessibilityLabel))
                .accessibilityValue(
                    isCleaning
                        ? String(
                            format: language.text(.exitAccessibilityCleaningValue),
                            Int(clampedProgress * 100)
                        )
                        : language.text(.exitAccessibilityIdleValue)
                )

                if let quitAfterExitChord {
                    Text(" ")
                    Toggle(
                        language.text(.quitAfterExitChordSuffix),
                        isOn: quitAfterExitChord
                    )
                    .toggleStyle(.checkbox)
                    .font(.system(size: 13))
                    .disabled(isCleaning)
                    .help(language.text(.quitAfterExitChordExplanation))
                    .accessibilityIdentifier("quitAfterExitChordToggle")
                    .accessibilityHint(language.text(.quitAfterExitChordExplanation))
                }
            }
            .font(.system(size: 13))
            .foregroundStyle(.secondary)
            // The bar is drawn below the text rather than stacked in the
            // layout. Its hidden idle height must not affect vertical centering.
            .overlay(alignment: .bottom) {
                NativeProgressBar(value: clampedProgress)
                    .frame(width: 230, height: 6)
                    .offset(y: 16)
                    .opacity(isCleaning ? 1 : 0)
                    .animation(.easeInOut(duration: 0.2), value: isCleaning)
                    .accessibilityHidden(true)
            }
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
