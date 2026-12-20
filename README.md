# CleanMac

CleanMac 是一个给 Mac 用的极简“清洁模式”：点一下「开始清洁」，键盘、触控板、鼠标和滚轮输入会被暂时拦截，方便放心擦拭；清洁结束后，按住 **Command + Esc** 约 1.5 秒即可退出。

整个界面只有一个「开始清洁」按钮和一条退出提示。

界面只使用 macOS 原生控件：标准窗口标题栏与交通灯、SwiftUI 的 bordered prominent 按钮和 AppKit 的 `NSProgressIndicator` 进度条。浅色外观是纯白底色（`#FFFFFF`），深色外观自动使用系统窗口背景；按钮强调色、菜单和弹窗都跟随系统主题和 Accent Color。

![CleanMac 待机界面](Docs/screenshot-idle.png)

深色外观下自动适配：

![CleanMac 深色外观](Docs/screenshot-dark.png)

## 使用方法

1. 打开与项目文件夹并排的 `CleanMac.app`。
2. 点「开始清洁」。第一次使用时，macOS 会按顺序引导你完成两项系统授权（见下一节）。
3. 授权完成后，回到 CleanMac 再点一次「开始清洁」。按钮变成「清洁中」后，键盘、触控板、鼠标和滚轮输入会被吞掉。
4. 按住 **Command + Esc**。提示条下方的进度条会随按住时间填充，持续约 1.5 秒后 CleanMac 自动退出并解除拦截。中途松开任意一个键，进度会归零；先按住 Esc 再按 Command 也可以。

![CleanMac 清洁中界面](Docs/screenshot-cleaning.png)

深色外观下的清洁中界面：[查看截图](Docs/screenshot-dark-cleaning.png)。

> 清洁期间窗口的红叉按钮也会被输入拦截挡住，请使用 Command + Esc 退出。不处于清洁模式时，也可以用菜单「CleanMac → 退出 CleanMac」或 `⌘Q` 正常退出。

## 首次授权

macOS 不允许 App 自己给自己授权。CleanMac 会在需要时弹出说明，并调用系统请求接口、打开对应的系统设置页面。

### 1. 输入监控（Input Monitoring）

在 **系统设置 → 隐私与安全性 → 输入监控** 中打开 `CleanMac` 的开关。

如果列表中没有 `CleanMac`，点列表下方的 `+` 添加。CleanMac 打开这个页面之前已经调用过系统请求接口，所以通常能在“最近请求”或应用列表中找到。

### 2. PostEvent 权限

这是拦截输入所必需的权限，在 27.3 及更高版本中位于 **系统设置 → 隐私与安全性 → 系统与 App 保护覆盖**。

1. 点列表下方的 `+`（添加），选择 `CleanMac`（通常位于“最近请求”中）。
2. 点 **覆盖系统保护**（英文界面为 Override System Protections），不要选只允许控制部分 App 的选项。CleanMac 需要在整段清洁时间内拦截所有键盘和指针输入。
3. 按提示逐项确认警告，允许 **覆盖系统与 App 保护**，再输入你的 Mac 密码。
4. 回到 CleanMac，再点一次「开始清洁」。

系统设置里的这个页面名称和权限名会随 macOS 版本变化：

| macOS 版本 | 位置 / 名称 |
| --- | --- |
| 27.3 及更高 | 系统与 App 保护覆盖（System & App Protection Override） |
| 27.0 – 27.2 | 设备控制与数据访问（Device Control and Data Access） |
| 26 及更早 | 辅助功能（Accessibility） |

权限名称与授权流程可参考 [Apple 支持：如果 App 在 Mac 上请求“完全磁盘访问权限”或“系统与 App 保护覆盖”](https://support.apple.com/zh-cn/149699)；macOS 27.3 的逐项确认界面可参考 [DockLock 的图文说明](https://docklockpro.com/zh/system-app-protection-override/)。

“系统与 App 保护覆盖”是一个范围较广的系统权限。CleanMac 只用它来创建一个接收并丢弃输入事件的 event tap：**不记录、不保存、不发送任何输入内容，也没有网络功能或统计代码。** 输入拦截只在清洁模式内存在；退出或结束后 event tap 会被移除。

如果之前拒绝过授权，系统可能不再自动弹提示，按上面的步骤手动打开即可。移动 App、替换 App 或重新编译后，macOS 可能把它当作新的 App，需要重新授权。

## 实现方式

- 语言：Swift 5 模式（Swift 6.4 工具链），AppKit + SwiftUI，无第三方依赖。
- 部署目标：macOS 13.0；产物是 `arm64 + x86_64` 通用二进制。
- 界面：SwiftUI + 标准 `NSWindow` 标题栏；按钮使用 `.borderedProminent`，退出进度使用原生 `NSProgressIndicator`。浅色视图背景为纯白，深色视图背景为 `NSColor.windowBackgroundColor`；不设置 `NSApp.appearance`，菜单、弹窗、按钮强调色与标题栏都跟随系统设置。
- 在登录会话层（`.cgSessionEventTap` 的队首）安装两个消费型 event tap：一个只订阅键盘事件，另一个订阅指针、滚轮、平板、压力和触控板手势事件。分开安装是为了避免没有键盘权限时，组合 mask 被系统清位后仍错误地认为拦截成功。
- event tap 跑在独立线程的 run loop 上，UI 线程的绘制不会拖慢它。退出进度由 `TimelineView(.animation)` 随显示帧率更新，直接读取状态机的单调时钟，不再靠 25 ms 定时器发布中间值。
- 未按下退出组合键时，进度条的填充严格为 0：macOS 的原生确定型进度控件在值为 0 时仍会留下一个蓝色圆点，因此零进度状态改用一条空的系统色轨道，按住后才切回 `NSProgressIndicator`。
- 清洁期间使用进程活动断言阻止空闲休眠和息屏，保证退出提示和 Command + Esc 始终可用；退出时释放该断言。
- 退出判定与进度来自同一个小的状态机：只有 Command 和 Esc 同时按住的时间达到 1.5 秒才触发退出，按键自动重复不会重置计时。
- 收到系统 `tapDisabledByTimeout` / `tapDisabledByUserInput` 时会重新启用 tap 并清空瞬时按键状态，避免按残留状态误触发。
- 输入拦截失败时不会进入“清洁中”状态；App 退出、崩溃或 event tap 被系统禁用时，拦截都会自动失效。

### 边界

CleanMac 拦截的是登录会话里的键盘、指针、滚轮和触控板手势事件，包括同一会话中的外接键盘和鼠标。**Touch ID、电源键、盒盖感应等硬件级控制不受 event tap 控制**，清洁时请避开这些部件；它们仍按 macOS 原来的方式工作。

## 构建

需要安装 Xcode 或 Swift 命令行工具。在项目目录中执行：

```bash
./Scripts/build-app.sh
```

脚本会运行单元测试、构建 release 通用二进制、组装并 ad-hoc 签名 App，输出到项目文件夹旁边的 `../CleanMac.app`。也可以指定输出目录：

```bash
./Scripts/build-app.sh /path/to/output-directory
```

跳过测试：`SKIP_TESTS=1 ./Scripts/build-app.sh`。单独运行测试：`swift test`。

当前产物没有 Developer ID 签名，也没有经过 Apple 公证。本机源码构建的 App 可以直接运行；复制到其他 Mac 后如果被 Gatekeeper 拦下，需要按 macOS 的提示在“隐私与安全性”中允许打开。

在 macOS 27.3 SDK 下构建 `x86_64` 切片时，工具链会打印一条 Intel 架构弃用提示；这不影响生成的双架构产物，实际运行的系统版本下限由 `LC_BUILD_VERSION` 中的 macOS 13.0 决定。

## 项目结构

```text
CleanMac/
├── Package.swift
├── Sources/
│   ├── CleanMac/                 # AppKit/SwiftUI 界面和 App 生命周期
│   └── CleanMacKit/              # 与 UI 无关的输入拦截、事件 mask、按住状态机
├── Tests/CleanMacKitTests/       # 14 个单元测试
├── Resources/                    # Info.plist、App 图标
├── Scripts/build-app.sh          # 测试 → 通用构建 → 组装 → ad-hoc 签名
├── Tools/generate_icon.py        # 图标生成脚本（产物已提交）
├── Docs/                         # README 用的界面截图
└── README.md
```

## 已验证内容

- `swift test`：14 个单元测试全部通过，覆盖 Command / Esc 的按下顺序、按键自动重复、松键取消、重新开始计时、非键盘事件不干扰状态、1.5 秒一次触发，以及事件 mask 覆盖范围。
- 进度条：在模拟清洁状态中检查了零进度与按住进度；未按住时轨道没有任何蓝色像素，按住时按显示刷新节奏更新（60 Hz 显示屏上实测约 61 次/秒）。
- 界面截图使用实际构建的 App 窗口：浅色待机、浅色清洁中（临时预览状态），以及深色待机与深色清洁中（临时设置进程外观用于适配检查，最终代码不覆盖系统外观）。浅色与深色之间的切换由系统外观驱动。
- 实际的输入拦截需要用户在系统设置中授予上述两项权限后才能验证；构建环境中未开启“系统与 App 保护覆盖”，因此端到端拦截需要在授权后试用。
