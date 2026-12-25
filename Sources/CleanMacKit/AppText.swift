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
    case quitAfterExitChordSuffix
    case quitAfterExitChordExplanation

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
        case .japanese: return japanese
        case .korean: return korean
        case .spanish: return spanish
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
        case .exitHintPrefix: return "按住"
        case .exitHintSuffix: return "2 秒退出"
        case .exitAccessibilityLabel: return "退出方式"
        case .exitAccessibilityIdleValue: return "开始清洁后，按住 Command 加 Esc 两秒退出。"
        case .exitAccessibilityCleaningValue: return "按住 Command 加 Esc 两秒退出。进度百分之 %d。"
        case .quitAfterExitChordSuffix: return "同时退出 CleanMac"
        case .quitAfterExitChordExplanation:
            return "取消勾选后，按住 Command+Esc 只会结束清洁并返回主界面，不会退出 CleanMac。"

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
        case .exitHintPrefix: return "按住"
        case .exitHintSuffix: return "2 秒退出"
        case .exitAccessibilityLabel: return "退出方式"
        case .exitAccessibilityIdleValue: return "開始清潔後，按住 Command 加 Esc 兩秒退出。"
        case .exitAccessibilityCleaningValue: return "按住 Command 加 Esc 兩秒退出。進度百分之 %d。"
        case .quitAfterExitChordSuffix: return "同時結束 CleanMac"
        case .quitAfterExitChordExplanation:
            return "取消勾選後，按住 Command+Esc 只會結束清潔並返回主畫面，不會結束 CleanMac。"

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
        case .exitHintPrefix: return "Hold"
        case .exitHintSuffix: return "for 2 seconds to exit"
        case .exitAccessibilityLabel: return "How to Exit"
        case .exitAccessibilityIdleValue: return "After cleaning starts, hold Command and Esc for two seconds to exit."
        case .exitAccessibilityCleaningValue: return "Hold Command and Esc for two seconds to exit. Progress: %d percent."
        case .quitAfterExitChordSuffix: return "and also quit CleanMac"
        case .quitAfterExitChordExplanation:
            return "When unchecked, holding Command+Esc ends cleaning and returns to the main window without quitting CleanMac."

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

    // MARK: - 日本語

    private var japanese: String {
        switch self {
        case .startCleaning: return "クリーニングを開始"
        case .cleaning: return "クリーニング中…"
        case .startCleaningHelp: return "選択した項目でクリーニングを開始します"
        case .selectAtLeastOneHelp: return "無効にする項目を少なくとも1つ選択してください"
        case .cleaningAccessibilityHint: return "クリーニングモードです。Command キーと Esc キーを2秒間押し続けると終了します。"
        case .startCleaningAccessibilityHint: return "選択した項目でクリーニングを開始します"
        case .versionLabel: return "バージョン v%@"
        case .optionsTitle: return "クリーニング中に無効化"
        case .keyboardOption: return "キーボード"
        case .screenOption: return "画面"
        case .keyboardExplanation: return "キーボード入力を無効にします（メディアキーを含む）"
        case .screenExplanation: return "選択してクリーニングを開始すると、すべての画面が全画面の黒いカーテンで覆われます。Mac にタッチスクリーンが搭載されている場合は、タッチ操作も無効になります。"
        case .exitHintPrefix: return "終了するには"
        case .exitHintSuffix: return "を2秒間押し続けます"
        case .exitAccessibilityLabel: return "終了方法"
        case .exitAccessibilityIdleValue: return "クリーニングを開始したら、Command キーと Esc キーを2秒間押し続けると終了します。"
        case .exitAccessibilityCleaningValue: return "Command キーと Esc キーを2秒間押し続けると終了します。進捗は %d パーセントです。"
        case .quitAfterExitChordSuffix: return "CleanMac も同時に終了"
        case .quitAfterExitChordExplanation:
            return "オフにすると、Command キーと Esc キーを押し続けてもクリーニングを終了してメイン画面に戻るだけで、CleanMac は終了しません。"

        case .aboutCleanMac: return "CleanMacについて"
        case .settingsMenuItem: return "設定…"
        case .hideCleanMac: return "CleanMacを隠す"
        case .hideOthers: return "ほかを隠す"
        case .showAll: return "すべてを表示"
        case .quitCleanMac: return "CleanMacを終了"
        case .settingsWindowTitle: return "設定"
        case .languageSettingLabel: return "言語"

        case .aboutLicenseLine: return "MIT ライセンスに基づいて提供されています。"
        case .aboutRepository: return "リポジトリ"
        case .aboutLicense: return "ライセンス"

        case .inputMonitoringAlertTitle: return "「入力監視」を許可"
        case .inputMonitoringAlertMessage:
            return """
            CleanMac は、クリーニング中に入力をブロックするため、キーボードなどの入力イベントを読み取る必要があります。入力内容が記録、保存、送信されることはありません。

            「システム設定」→「プライバシーとセキュリティ」→「入力監視」に進み、CleanMac をオンにしてから、ここに戻ってもう一度「クリーニングを開始」をクリックしてください。一覧に CleanMac がない場合は、一覧の下にある「+」ボタンをクリックして追加してください。

            完了後、CleanMac からもう一つの入力権限を許可するよう案内します。
            """
        case .openSystemSettings: return "システム設定を開く"
        case .later: return "あとで"
        case .permissionPromptTitle: return "「%@」を許可"
        case .permissionInputMonitoring: return "入力監視"
        case .permissionAccessibility: return "アクセシビリティ"
        case .permissionDeviceControlDataAccess: return "デバイス制御とデータアクセス"
        case .permissionAppProtectionOverride: return "システムとアプリの保護の上書き"
        case .postEventPermissionMessage:
            return """
            CleanMac は、クリーニング中にキーボードやタッチスクリーンの入力を一時的にブロックするため、この権限を必要とします。入力内容が記録、保存、送信されることはありません。

            「システム設定」→「プライバシーとセキュリティ」→「%@」に進み、CleanMac をオンにしてから、ここに戻ってもう一度「クリーニングを開始」をクリックしてください。
            """
        case .postEventOverrideMessage:
            return """
            CleanMac は、クリーニング中にキーボードやタッチスクリーンの入力を一時的にブロックするため、この権限を必要とします。入力内容が記録、保存、送信されることはありません。

            「システム設定」→「プライバシーとセキュリティ」→「システムとアプリの保護の上書き」に進みます：
            1. 一覧の下にある「+」ボタンをクリックし、CleanMac を選択します（通常は「最近の要求」にあります）。
            2. 「システム保護を上書き」をクリックします。一部のアプリのみを制御するオプションは選択しないでください。
            3. 警告を確認し、システムとアプリの保護の上書きを許可して、Mac のパスワードを入力します。

            完了したら、ここに戻ってもう一度「クリーニングを開始」をクリックしてください。
            """
        case .startFailureAlertTitle: return "クリーニングモードを開始できません"
        case .startFailureAlertMessage:
            return """
            macOS が CleanMac による入力のブロックを許可していません。次の 2 つの権限が両方ともオンになっていることを確認してください：

            • 入力監視
            • %@

            「システム設定」→「プライバシーとセキュリティ」で確認してから、もう一度「クリーニングを開始」をクリックしてください。
            """
        case .ok: return "OK"
        }
    }

    // MARK: - 한국어

    private var korean: String {
        switch self {
        case .startCleaning: return "청소 시작"
        case .cleaning: return "청소 중…"
        case .startCleaningHelp: return "선택한 항목으로 청소를 시작합니다"
        case .selectAtLeastOneHelp: return "비활성화할 항목을 하나 이상 선택하세요"
        case .cleaningAccessibilityHint: return "청소 모드가 켜져 있습니다. Command 키와 Esc 키를 2초 동안 누르고 있으면 종료됩니다."
        case .startCleaningAccessibilityHint: return "선택한 항목으로 청소를 시작합니다"
        case .versionLabel: return "버전 v%@"
        case .optionsTitle: return "청소 중 비활성화"
        case .keyboardOption: return "키보드"
        case .screenOption: return "화면"
        case .keyboardExplanation: return "키보드 입력을 비활성화합니다(미디어 키 포함)"
        case .screenExplanation: return "선택하고 청소를 시작하면 모든 화면이 전체 화면 검은색 막으로 덮입니다. Mac에 터치스크린이 있는 경우 터치 입력도 비활성화됩니다."
        case .exitHintPrefix: return "종료하려면"
        case .exitHintSuffix: return "키를 2초 동안 누르고 계세요"
        case .exitAccessibilityLabel: return "종료 방법"
        case .exitAccessibilityIdleValue: return "청소를 시작한 후 Command 키와 Esc 키를 2초 동안 누르고 있으면 종료됩니다."
        case .exitAccessibilityCleaningValue: return "Command 키와 Esc 키를 2초 동안 누르고 있으면 종료됩니다. 진행률: %d퍼센트."
        case .quitAfterExitChordSuffix: return "CleanMac도 함께 종료"
        case .quitAfterExitChordExplanation:
            return "선택을 해제하면 Command 키와 Esc 키를 누르고 있어도 청소가 끝나고 기본 화면으로 돌아가며 CleanMac은 종료되지 않습니다."

        case .aboutCleanMac: return "CleanMac에 관하여"
        case .settingsMenuItem: return "설정…"
        case .hideCleanMac: return "CleanMac 가리기"
        case .hideOthers: return "기타 가리기"
        case .showAll: return "모두 보기"
        case .quitCleanMac: return "CleanMac 종료"
        case .settingsWindowTitle: return "설정"
        case .languageSettingLabel: return "언어"

        case .aboutLicenseLine: return "MIT 라이선스에 따라 제공됩니다."
        case .aboutRepository: return "저장소"
        case .aboutLicense: return "라이선스"

        case .inputMonitoringAlertTitle: return "‘입력 모니터링’ 허용"
        case .inputMonitoringAlertMessage:
            return """
            CleanMac은 청소 중 입력을 차단하기 위해 키보드 등의 입력 이벤트를 읽어야 합니다. CleanMac은 입력 내용을 기록, 저장 또는 전송하지 않습니다.

            ‘시스템 설정’ → ‘개인정보 보호 및 보안’ → ‘입력 모니터링’ 항목으로 이동하여 CleanMac을 켠 다음, 여기로 돌아와 ‘청소 시작’을 다시 클릭하세요. 목록에 CleanMac이 없으면 목록 아래의 ‘+’ 버튼을 클릭하여 추가하세요.

            완료되면 CleanMac에서 다른 입력 권한을 켜도록 안내합니다.
            """
        case .openSystemSettings: return "시스템 설정 열기"
        case .later: return "나중에"
        case .permissionPromptTitle: return "‘%@’ 허용"
        case .permissionInputMonitoring: return "입력 모니터링"
        case .permissionAccessibility: return "손쉬운 사용"
        case .permissionDeviceControlDataAccess: return "기기 제어 및 데이터 접근"
        case .permissionAppProtectionOverride: return "시스템 및 앱 보호 기능 오버라이드"
        case .postEventPermissionMessage:
            return """
            CleanMac은 청소 중 키보드 또는 터치스크린 입력을 일시적으로 차단하기 위해 이 권한이 필요합니다. CleanMac은 입력 내용을 기록, 저장 또는 전송하지 않습니다.

            ‘시스템 설정’ → ‘개인정보 보호 및 보안’ → ‘%@’ 항목으로 이동하여 CleanMac을 켠 다음, 여기로 돌아와 ‘청소 시작’을 다시 클릭하세요.
            """
        case .postEventOverrideMessage:
            return """
            CleanMac은 청소 중 키보드 또는 터치스크린 입력을 일시적으로 차단하기 위해 이 권한이 필요합니다. CleanMac은 입력 내용을 기록, 저장 또는 전송하지 않습니다.

            ‘시스템 설정’ → ‘개인정보 보호 및 보안’ → ‘시스템 및 앱 보호 기능 오버라이드’ 항목으로 이동합니다:
            1. 목록 아래의 ‘+’ 버튼을 클릭하고 CleanMac을 선택합니다(보통 ‘최근 요청’에 있습니다).
            2. ‘시스템 보호 기능 오버라이드’를 클릭합니다. 일부 앱만 제어하는 옵션은 선택하지 마세요.
            3. 경고를 확인하고 시스템 및 앱 보호 기능 오버라이드를 허용한 다음 Mac 암호를 입력합니다.

            완료되면 여기로 돌아와 ‘청소 시작’을 다시 클릭하세요.
            """
        case .startFailureAlertTitle: return "청소 모드를 시작할 수 없음"
        case .startFailureAlertMessage:
            return """
            macOS에서 CleanMac의 입력 차단을 허용하지 않습니다. 아래 두 권한이 모두 켜져 있는지 확인하세요:

            • 입력 모니터링
            • %@

            ‘시스템 설정’ → ‘개인정보 보호 및 보안’에서 확인한 다음 ‘청소 시작’을 다시 클릭하세요.
            """
        case .ok: return "확인"
        }
    }

    // MARK: - Español

    private var spanish: String {
        switch self {
        case .startCleaning: return "Iniciar limpieza"
        case .cleaning: return "Limpiando…"
        case .startCleaningHelp: return "Inicia la limpieza con los elementos seleccionados"
        case .selectAtLeastOneHelp: return "Selecciona al menos un elemento para desactivar"
        case .cleaningAccessibilityHint: return "El modo de limpieza está activado. Mantén pulsados Command y Esc durante dos segundos para salir."
        case .startCleaningAccessibilityHint: return "Inicia la limpieza con los elementos seleccionados"
        case .versionLabel: return "Versión v%@"
        case .optionsTitle: return "Desactivar al limpiar"
        case .keyboardOption: return "Teclado"
        case .screenOption: return "Pantalla"
        case .keyboardExplanation: return "Desactiva la entrada del teclado, incluidas las teclas de medios"
        case .screenExplanation: return "Al seleccionarla e iniciar la limpieza, todas las pantallas se cubren con una cortina negra a pantalla completa; si tu Mac tiene pantalla táctil, también se desactiva la entrada táctil."
        case .exitHintPrefix: return "Para salir, mantén"
        case .exitHintSuffix: return "durante 2 segundos"
        case .exitAccessibilityLabel: return "Cómo salir"
        case .exitAccessibilityIdleValue: return "Cuando empiece la limpieza, mantén pulsados Command y Esc durante dos segundos para salir."
        case .exitAccessibilityCleaningValue: return "Mantén pulsados Command y Esc durante dos segundos para salir. Progreso: %d por ciento."
        case .quitAfterExitChordSuffix: return "y salir de CleanMac"
        case .quitAfterExitChordExplanation:
            return "Si la desactivas, mantener pulsados Command y Esc solo finaliza la limpieza y vuelve a la ventana principal, sin salir de CleanMac."

        case .aboutCleanMac: return "Acerca de CleanMac"
        case .settingsMenuItem: return "Ajustes…"
        case .hideCleanMac: return "Ocultar CleanMac"
        case .hideOthers: return "Ocultar otros"
        case .showAll: return "Mostrar todo"
        case .quitCleanMac: return "Salir de CleanMac"
        case .settingsWindowTitle: return "Ajustes"
        case .languageSettingLabel: return "Idioma"

        case .aboutLicenseLine: return "Con licencia MIT."
        case .aboutRepository: return "Repositorio"
        case .aboutLicense: return "Licencia"

        case .inputMonitoringAlertTitle: return "Activar “Monitorización de los dispositivos de entrada”"
        case .inputMonitoringAlertMessage:
            return """
            CleanMac necesita leer eventos de entrada, como los del teclado, para poder bloquearlos durante la limpieza. CleanMac nunca registra, guarda ni envía lo que escribes.

            Ve a Ajustes del Sistema → Privacidad y seguridad → Monitorización de los dispositivos de entrada, activa CleanMac y vuelve aquí para hacer clic de nuevo en Iniciar limpieza. Si CleanMac no aparece en la lista, haz clic en el botón + que hay debajo para añadirlo.

            Después, CleanMac te guiará para activar un permiso de entrada más.
            """
        case .openSystemSettings: return "Abrir Ajustes del Sistema"
        case .later: return "Más tarde"
        case .permissionPromptTitle: return "Activar “%@”"
        case .permissionInputMonitoring: return "Monitorización de los dispositivos de entrada"
        case .permissionAccessibility: return "Accesibilidad"
        case .permissionDeviceControlDataAccess: return "Control de dispositivos y acceso a datos"
        case .permissionAppProtectionOverride: return "Anulación de las protecciones del sistema y las apps"
        case .postEventPermissionMessage:
            return """
            CleanMac necesita este permiso para bloquear temporalmente la entrada del teclado o de la pantalla táctil durante la limpieza. CleanMac nunca registra, guarda ni envía lo que escribes.

            Ve a Ajustes del Sistema → Privacidad y seguridad → %@, activa CleanMac y vuelve aquí para hacer clic de nuevo en Iniciar limpieza.
            """
        case .postEventOverrideMessage:
            return """
            CleanMac necesita este permiso para bloquear temporalmente la entrada del teclado o de la pantalla táctil durante la limpieza. CleanMac nunca registra, guarda ni envía lo que escribes.

            Ve a Ajustes del Sistema → Privacidad y seguridad → Anulación de las protecciones del sistema y las apps:
            1. Haz clic en el botón + que hay debajo de la lista y elige CleanMac (normalmente aparece en Solicitudes recientes).
            2. Haz clic en Anular protecciones del sistema. No elijas la opción que solo controla algunas apps.
            3. Confirma las advertencias, permite la anulación de las protecciones del sistema y las apps e introduce tu contraseña de Mac.

            Cuando termines, vuelve aquí y haz clic de nuevo en Iniciar limpieza.
            """
        case .startFailureAlertTitle: return "No se pudo iniciar el modo de limpieza"
        case .startFailureAlertMessage:
            return """
            macOS no está permitiendo que CleanMac bloquee la entrada. Asegúrate de que los dos permisos siguientes estén activados:

            • Monitorización de los dispositivos de entrada
            • %@

            Puedes comprobarlos en Ajustes del Sistema → Privacidad y seguridad y, después, hacer clic de nuevo en Iniciar limpieza.
            """
        case .ok: return "Aceptar"
        }
    }
}
