import CleanMacKit
import SwiftUI

/// The whole content of the ⌘, Settings window: one compact language picker.
///
/// The picker's label is kept for accessibility only, so the window shows
/// nothing but the selection box.
struct SettingsView: View {
    static let size = CGSize(width: 220, height: 64)

    @ObservedObject var settings: AppSettings

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            Picker(
                settings.language.text(.languageSettingLabel),
                selection: $settings.language
            ) {
                ForEach(AppLanguage.allCases) { language in
                    Text(language.nativeName).tag(language)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .frame(width: 160)
            .accessibilityIdentifier("languagePicker")
            Spacer(minLength: 0)
        }
        .frame(width: Self.size.width, height: Self.size.height)
    }
}
