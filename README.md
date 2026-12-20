# CleanMac

> [!IMPORTANT]
> **本项目完全由 AI 开发。** 代码、界面、文档与发布流程均由 AI 生成和维护，应用图标由用户提供。

## 1. 简单介绍

CleanMac 是一款基于 Swift 开发的原生 macOS 小工具：清洁前可以按需勾选要禁用的项目——键盘、触控板或屏幕。在支持触摸屏的 PROLED XDR 款 MacBook Pro 上，选中屏幕时还会同时禁用触摸屏触控。选中项目后点击最上方的「开始清洁」，就能放心擦拭而不误触。界面极简，浅色/深色外观自动跟随系统。清洁完成后，按住 **Command + Esc** 约 2 秒即可退出。

本项目采用 [MIT 许可证](LICENSE)，Copyright © 2026-2027 [BluewhaleYF](https://github.com/BluewhaleYF)。主界面底部显示版本与版权信息；「关于 CleanMac」中可查看版权、MIT 许可证和仓库链接。

![CleanMac 界面](Docs/screenshot-idle.png)

## 2. 下载方法与软件要求

### 一键下载

**[⬇️ 点击下载 CleanMac.dmg](https://github.com/BluewhaleYF/CleanMac/releases/latest/download/CleanMac.dmg)**

下载后双击打开 `CleanMac.dmg`，将 `CleanMac.app` 拖到 `Applications` 快捷方式上，推出磁盘映像后再打开应用。磁盘映像内只有 `CleanMac.app` 和 `Applications` 快捷方式。

也提供 [CleanMac.app.zip](https://github.com/BluewhaleYF/CleanMac/releases/latest/download/CleanMac.app.zip) 作为备用下载。

### 软件要求

- macOS 13.0 或更高版本
- 支持 Apple 芯片与 Intel 芯片的 Mac
- 首次打开如出现“无法验证开发者”提示，请按系统提示前往“系统设置 → 隐私与安全性”允许打开

## 3. 使用方法

> [!IMPORTANT]
> **退出方法：**清洁过程中，按住 **Command + Esc** 不要松开，约 2 秒后进度条会填满，CleanMac 自动退出并解除全部禁用。单按 Esc 或 Command + Q 不能退出清洁模式。

### 首次使用：完成系统授权

CleanMac 需要两项系统授权。点击「开始清洁」后，CleanMac 会弹出说明并引导你打开对应的设置页面；每完成一项，回到 CleanMac 再点一次「开始清洁」。

1. **输入监控**：在“系统设置 → 隐私与安全性 → 输入监控”中打开 CleanMac 的开关。如果列表中没有 CleanMac，点列表下方的 `+` 添加。
2. **系统与 App 保护覆盖**：在“系统设置 → 隐私与安全性 → 系统与 App 保护覆盖”中，点列表下方的 `+`，选择 CleanMac（通常位于“最近请求”中），然后点 **覆盖系统保护**（Override System Protections）。不要选择仅控制部分 App 的选项。按提示逐项确认警告，并输入 Mac 密码。
3. 两项授权都开启后，回到 CleanMac 再点一次「开始清洁」；按钮变成「清洁中…」即已生效。

> 在 macOS 27.0–27.2 中，第二项名为「设备控制与数据访问」；在 macOS 26 及更早版本中名为「辅助功能」；macOS 27.3 及更高版本中名为「系统与 App 保护覆盖」。如果此前拒绝过授权，也可以按上面的路径手动开启。

「系统与 App 保护覆盖」的授权范围看起来较大，但 CleanMac 只在清洁期间用它来拦截输入，不会记录、保存或上传你的任何输入内容。

### 选择要禁用的项目

主界面最上方是「开始清洁」按钮，下方的「清洁时禁用」有三个复选框，可以任意多选，至少选择一项后才能开始：

- **键盘**：禁用键盘输入，包括媒体键。
- **触控板**：禁用触控板，同时也禁用鼠标、滚轮和触控板手势。
- **屏幕**：勾选并开始清洁后，所有屏幕都会显示全屏黑色遮罩；若 Mac 支持触摸屏，还会同时禁用触摸屏触控。将鼠标移到「屏幕」旁的问号图标上可查看这条说明。黑屏底部仍会显示退出提示和进度。

### 开始清洁与退出

1. 勾选要禁用的项目，然后点击「开始清洁」。按钮显示「清洁中…」后，所选项目会暂时无响应；这是正常的清洁状态。
2. 清洁完成后，**按住 Command + Esc 不要松开，直到进度条填满**（约 2 秒）。时间到后 CleanMac 会自动退出并恢复输入。中途松开任意一个键，进度条会归零，需要重新按住。
3. 未开始清洁时，可以从菜单栏选择「CleanMac → 退出 CleanMac」，或按 `⌘Q` 正常退出。
4. 授权一次后无需每次重复。如果移动了 CleanMac.app 或更换了 App 文件，系统可能会要求重新授权。

> 注意：Touch ID、电源键等硬件按键无法被 CleanMac 拦截，清洁时请避开。
