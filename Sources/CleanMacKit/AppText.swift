import Foundation

/// Every piece of user-facing copy CleanMac localizes.
///
/// The copy lives in a typed catalog instead of separate `.strings` tables so
/// an in-app language choice can be applied immediately and a missing
/// translation is caught by the compiler: each language switch must cover
/// every case.
public enum AppText: String, CaseIterable, Sendable {
    // Main window
    case startCleaning
    case cleaning
    case startCleaningHelp
    case selectAtLeastOneHelp
    case cleaningAccessibilityHint
    case startCleaningAccessibilityHint
    case versionLabel
    case optionsTitle
    case keyboardOption
    case screenOption
    case keyboardExplanation
    case screenExplanation
    case exitHintPrefix
    case exitHintSuffix
    case exitAccessibilityLabel
    case exitAccessibilityIdleValue
    case exitAccessibilityCleaningValue

    // Menu and settings
    case aboutCleanMac
    case settingsMenuItem
    case hideCleanMac
    case hideOthers
    case showAll
    case quitCleanMac
    case settingsWindowTitle
    case languageSettingLabel

    // About panel
    case aboutLicenseLine
    case aboutRepository
    case aboutLicense

    // Permission guidance
    case inputMonitoringAlertTitle
    case inputMonitoringAlertMessage
    case openSystemSettings
    case later
    case permissionPromptTitle
    case permissionInputMonitoring
    case permissionAccessibility
    case permissionDeviceControlDataAccess
    case permissionAppProtectionOverride
    case postEventPermissionMessage
    case postEventOverrideMessage
    case startFailureAlertTitle
    case startFailureAlertMessage
    case ok

    /// The copy for this key in `language`.
    public func text(in language: AppLanguage) -> String {
        switch language {
        case .simplifiedChinese: return simplifiedChinese
        case .traditionalChinese: return traditionalChinese
        case .english: return english
        }
    }

    // MARK: - 简体中文

    private var simplifiedChinese: String {
        switch self {
        case .startCleaning: return "开始清洁"
        case .cleaning: return "清洁中…"
        case .startCleaningHelp: return "按所选项目开始清洁"
        case .selectAtLeastOneHelp: return "请至少选择一个要禁用的项目"
        case .cleaningAccessibilityHint: return "已进入清洁模式。按住 Command 加 Esc 两秒退出。"
        case .startCleaningAccessibilityHint: return "按所选项目开始清洁"
        case .versionLabel: return "版本 v%@"
        case .optionsTitle: return "清洁时禁用"
        case .keyboardOption: return "键盘"
        case .screenOption: return "屏幕"
        case .keyboardExplanation: return "禁用键盘输入（包括媒体键）"
        case .screenExplanation: return "勾选并开始清洁后，所有屏幕都会显示全屏黑色遮罩；若 Mac 支持触摸屏，还会同时禁用触摸屏触控。"
        case .exitHintPrefix: return "退出方式：按住"
        case .exitHintSuffix: return "约 2 秒退出"
        case .exitAccessibilityLabel: return "退出方式"
        case .exitAccessibilityIdleValue: return "开始清洁后，按住 Command 加 Esc 两秒退出。"
        case .exitAccessibilityCleaningValue: return "按住 Command 加 Esc 两秒退出。进度百分之 %d。"

        case .aboutCleanMac: return "关于 CleanMac"
        case .settingsMenuItem: return "设置…"
        case .hideCleanMac: return "隐藏 CleanMac"
        case .hideOthers: return "隐藏其他"
        case .showAll: return "全部显示"
        case .quitCleanMac: return "退出 CleanMac"
        case .settingsWindowTitle: return "设置"
        case .languageSettingLabel: return "语言"

        case .aboutLicenseLine: return "基于 MIT 许可证授权。"
        case .aboutRepository: return "仓库"
        case .aboutLicense: return "许可证"

        case .inputMonitoringAlertTitle: return "开启“输入监控”权限"
        case .inputMonitoringAlertMessage:
            return """
            CleanMac 需要读取键盘等输入事件，才能在清洁时拦截它们。CleanMac 不会记录、保存或发送你的输入。

            请前往“系统设置”→“隐私与安全性”→“输入监控”，打开 CleanMac 的开关，然后回到这里再次点击“开始清洁”。如果列表中没有 CleanMac，请点按列表下方的“+”添加。

            完成后，CleanMac 还会引导你开启另一项输入权限。
            """
        case .openSystemSettings: return "打开系统设置"
        case .later: return "稍后"
        case .permissionPromptTitle: return "开启“%@”权限"
        case .permissionInputMonitoring: return "输入监控"
        case .permissionAccessibility: return "辅助功能"
        case .permissionDeviceControlDataAccess: return "设备控制与数据访问"
        case .permissionAppProtectionOverride: return "系统与 App 保护覆盖"
        case .postEventPermissionMessage:
            return """
            CleanMac 需要这项权限，才能在清洁期间暂时拦截键盘或触摸屏输入。CleanMac 不会记录、保存或发送你的输入。

            请前往“系统设置”→“隐私与安全性”→“%@”，打开 CleanMac 的开关，然后回到这里再次点击“开始清洁”。
            """
        case .postEventOverrideMessage:
            return """
            CleanMac 需要这项权限，才能在清洁期间暂时拦截键盘或触摸屏输入。CleanMac 不会记录、保存或发送你的输入。

            请前往“系统设置”→“隐私与安全性”→“系统与 App 保护覆盖”：
            1. 点按列表下方的“+”，选择 CleanMac（通常位于“最近请求”中）。
            2. 点按“覆盖系统保护”，不要选择仅控制部分 App 的选项。
            3. 按提示确认警告，允许覆盖系统与 App 保护，并输入 Mac 密码。

            完成后回到这里，再次点击“开始清洁”。
            """
        case .startFailureAlertTitle: return "无法启动清洁模式"
        case .startFailureAlertMessage:
            return """
            macOS 没有允许 CleanMac 拦截输入。请确认以下两项权限都已开启：

            • 输入监控
            • %@

            可以在“系统设置”→“隐私与安全性”中检查，然后再次点击“开始清洁”。
            """
        case .ok: return "好"
        }
    }

    // MARK: - 繁體中文

    private var traditionalChinese: String {
        switch self {
        case .startCleaning: return "開始清潔"
        case .cleaning: return "清潔中…"
        case .startCleaningHelp: return "依照所選項目開始清潔"
        case .selectAtLeastOneHelp: return "請至少選擇一個要停用的項目"
        case .cleaningAccessibilityHint: return "已進入清潔模式。按住 Command 加 Esc 兩秒退出。"
        case .startCleaningAccessibilityHint: return "依照所選項目開始清潔"
        case .versionLabel: return "版本 v%@"
        case .optionsTitle: return "清潔時停用"
        case .keyboardOption: return "鍵盤"
        case .screenOption: return "螢幕"
        case .keyboardExplanation: return "停用鍵盤輸入（包括媒體鍵）"
        case .screenExplanation: return "勾選並開始清潔後，所有螢幕都會顯示全螢幕黑色遮罩；若 Mac 支援觸控螢幕，還會同時停用觸控螢幕觸控。"
        case .exitHintPrefix: return "退出方式：按住"
        case .exitHintSuffix: return "約 2 秒退出"
        case .exitAccessibilityLabel: return "退出方式"
        case .exitAccessibilityIdleValue: return "開始清潔後，按住 Command 加 Esc 兩秒退出。"
        case .exitAccessibilityCleaningValue: return "按住 Command 加 Esc 兩秒退出。進度百分之 %d。"

        case .aboutCleanMac: return "關於 CleanMac"
        case .settingsMenuItem: return "設定…"
        case .hideCleanMac: return "隱藏 CleanMac"
        case .hideOthers: return "隱藏其他"
        case .showAll: return "全部顯示"
        case .quitCleanMac: return "結束 CleanMac"
        case .settingsWindowTitle: return "設定"
        case .languageSettingLabel: return "語言"

        case .aboutLicenseLine: return "依 MIT 授權條款授權。"
        case .aboutRepository: return "倉庫"
        case .aboutLicense: return "授權條款"

        case .inputMonitoringAlertTitle: return "開啟「輸入監控」權限"
        case .inputMonitoringAlertMessage:
            return """
            CleanMac 需要讀取鍵盤等輸入事件，才能在清潔時攔截它們。CleanMac 不會記錄、儲存或傳送你的輸入。

            請前往「系統設定」→「隱私權與安全性」→「輸入監控」，開啟 CleanMac 的開關，然後回到這裡再次點按「開始清潔」。如果列表中沒有 CleanMac，請點按列表下方的「+」加入。

            完成後，CleanMac 還會引導你開啟另一項輸入權限。
            """
        case .openSystemSettings: return "開啟系統設定"
        case .later: return "稍後"
        case .permissionPromptTitle: return "開啟「%@」權限"
        case .permissionInputMonitoring: return "輸入監控"
        case .permissionAccessibility: return "輔助使用"
        case .permissionDeviceControlDataAccess: return "裝置控制與資料取用"
        case .permissionAppProtectionOverride: return "覆蓋系統與 App 防護"
        case .postEventPermissionMessage:
            return """
            CleanMac 需要這項權限，才能在清潔期間暫時攔截鍵盤或觸控螢幕輸入。CleanMac 不會記錄、儲存或傳送你的輸入。

            請前往「系統設定」→「隱私權與安全性」→「%@」，開啟 CleanMac 的開關，然後回到這裡再次點按「開始清潔」。
            """
        case .postEventOverrideMessage:
            return """
            CleanMac 需要這項權限，才能在清潔期間暫時攔截鍵盤或觸控螢幕輸入。CleanMac 不會記錄、儲存或傳送你的輸入。

            請前往「系統設定」→「隱私權與安全性」→「覆蓋系統與 App 防護」：
            1. 點按列表下方的「+」，選擇 CleanMac（通常位於「最近要求」中）。
            2. 點按「覆蓋系統防護」，不要選擇僅控制部分 App 的選項。
            3. 依提示確認警告，允許覆蓋系統與 App 防護，並輸入 Mac 密碼。

            完成後回到這裡，再次點按「開始清潔」。
            """
        case .startFailureAlertTitle: return "無法啟動清潔模式"
        case .startFailureAlertMessage:
            return """
            macOS 沒有允許 CleanMac 攔截輸入。請確認以下兩項權限都已開啟：

            • 輸入監控
            • %@

            可以在「系統設定」→「隱私權與安全性」中檢查，然後再次點按「開始清潔」。
            """
        case .ok: return "好"
        }
    }

    // MARK: - English

    private var english: String {
        switch self {
        case .startCleaning: return "Start Cleaning"
        case .cleaning: return "Cleaning…"
        case .startCleaningHelp: return "Start cleaning with the selected items"
        case .selectAtLeastOneHelp: return "Select at least one item to disable"
        case .cleaningAccessibilityHint: return "Cleaning mode is on. Hold Command and Esc for two seconds to exit."
        case .startCleaningAccessibilityHint: return "Start cleaning with the selected items"
        case .versionLabel: return "Version v%@"
        case .optionsTitle: return "Disable During Cleaning"
        case .keyboardOption: return "Keyboard"
        case .screenOption: return "Screen"
        case .keyboardExplanation: return "Disable keyboard input, including media keys"
        case .screenExplanation: return "When selected, cleaning covers every display with a full-screen black curtain; if your Mac has a touchscreen, touch input is disabled as well."
        case .exitHintPrefix: return "To exit, hold"
        case .exitHintSuffix: return "for about 2 seconds"
        case .exitAccessibilityLabel: return "How to Exit"
        case .exitAccessibilityIdleValue: return "After cleaning starts, hold Command and Esc for two seconds to exit."
        case .exitAccessibilityCleaningValue: return "Hold Command and Esc for two seconds to exit. Progress: %d percent."

        case .aboutCleanMac: return "About CleanMac"
        case .settingsMenuItem: return "Settings…"
        case .hideCleanMac: return "Hide CleanMac"
        case .hideOthers: return "Hide Others"
        case .showAll: return "Show All"
        case .quitCleanMac: return "Quit CleanMac"
        case .settingsWindowTitle: return "Settings"
        case .languageSettingLabel: return "Language"

        case .aboutLicenseLine: return "Licensed under the MIT License."
        case .aboutRepository: return "Repository"
        case .aboutLicense: return "License"

        case .inputMonitoringAlertTitle: return "Turn On Input Monitoring"
        case .inputMonitoringAlertMessage:
            return """
            CleanMac needs to read keyboard and other input events so it can block them while cleaning. CleanMac never records, saves, or sends your input.

            Go to System Settings → Privacy & Security → Input Monitoring, turn on CleanMac, then come back here and click Start Cleaning again. If CleanMac isn’t listed, click the + button below the list to add it.

            After that, CleanMac will guide you through enabling one more input permission.
            """
        case .openSystemSettings: return "Open System Settings"
        case .later: return "Later"
        case .permissionPromptTitle: return "Turn On “%@”"
        case .permissionInputMonitoring: return "Input Monitoring"
        case .permissionAccessibility: return "Accessibility"
        case .permissionDeviceControlDataAccess: return "Device Control & Data Access"
        case .permissionAppProtectionOverride: return "System & App Protection Override"
        case .postEventPermissionMessage:
            return """
            CleanMac needs this permission to temporarily block keyboard or touchscreen input while cleaning. CleanMac never records, saves, or sends your input.

            Go to System Settings → Privacy & Security → %@, turn on CleanMac, then come back here and click Start Cleaning again.
            """
        case .postEventOverrideMessage:
            return """
            CleanMac needs this permission to temporarily block keyboard or touchscreen input while cleaning. CleanMac never records, saves, or sends your input.

            Go to System Settings → Privacy & Security → System & App Protection Override:
            1. Click the + button below the list and choose CleanMac (usually under Recently Requested).
            2. Click Override System Protections. Do not choose an option that only controls individual apps.
            3. Confirm the warnings, allow System & App Protection Override, and enter your Mac password.

            Then come back here and click Start Cleaning again.
            """
        case .startFailureAlertTitle: return "Unable to Start Cleaning Mode"
        case .startFailureAlertMessage:
            return """
            macOS is not allowing CleanMac to block input. Make sure both permissions below are turned on:

            • Input Monitoring
            • %@

            You can check them in System Settings → Privacy & Security, then click Start Cleaning again.
            """
        case .ok: return "OK"
        }
    }
}
