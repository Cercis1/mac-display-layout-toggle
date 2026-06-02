# Display Layout Toggle for macOS

一键切换 MacBook 内建屏和外接显示器的排列位置。

Switch your MacBook display arrangement with one hotkey.

关键词 / Keywords:

macOS 屏幕排列, MacBook 外接显示器, 显示器快捷键, 切换屏幕位置, 笔记本屏幕在显示器下方, 笔记本屏幕在显示器右边, 多显示器工具, external monitor hotkey, MacBook monitor layout, display arrangement, CoreGraphics display tool.

## 中文说明

这是一个很小的 macOS 工具，适合经常移动笔记本位置的人。

比如你的 MacBook 有时放在外接显示器下面，有时放在外接显示器右边。按一次快捷键，它会自动在两种屏幕排列之间切换：

- MacBook 内建屏在外接显示器右边
- MacBook 内建屏在外接显示器下方

默认快捷键：

```text
Control + Option + Command + D
```

### 特性

- 一键切换内建屏位置：右边 / 下方。
- 后台常驻运行，登录后自动启动。
- 使用 macOS 原生 CoreGraphics API。
- 不依赖 Hammerspoon、displayplacer、Python 包或其他第三方常驻工具。
- 自动识别 MacBook 内建屏和外接显示器。

### 系统要求

- macOS
- MacBook 内建屏处于开启状态
- 至少连接一个外接显示器
- 如果需要从源码重新构建，需要 Xcode Command Line Tools

安装 Command Line Tools：

```bash
xcode-select --install
```

### 快速安装

如果你只想使用工具，建议从 GitHub Releases 下载最新的 zip：

```text
https://github.com/Cercis1/mac-display-layout-toggle/releases/latest
```

下载后解压，进入文件夹运行：

```bash
./install.sh
```

如果你想从源码构建：

```bash
git clone git@github.com:Cercis1/mac-display-layout-toggle.git
cd mac-display-layout-toggle
./build.sh
./install.sh
```

### 必须开启的 macOS 权限

这个工具需要监听全局快捷键，并调整屏幕排列，所以 macOS 需要授予两个权限。

打开：

```text
系统设置 -> 隐私与安全性 -> 辅助功能
```

开启：

```text
Display Layout Toggle
```

然后打开：

```text
系统设置 -> 隐私与安全性 -> 输入监控
```

开启：

```text
Display Layout Toggle
```

如果 macOS 弹出提示，说需要退出并重新打开应用，请选择：

```text
退出并重新打开
```

然后重新启动后台服务：

```bash
./install.sh
```

### 使用方法

按：

```text
Control + Option + Command + D
```

每按一次，MacBook 内建屏会在这两个位置之间切换：

```text
外接显示器下方 <-> 外接显示器右边
```

### 查看状态和日志

查看后台服务状态：

```bash
launchctl print gui/$(id -u)/com.kenny.display-layout-toggle
```

查看日志：

```bash
tail -f logs/display-layout-toggle.log
```

正常启动时日志里应该能看到：

```text
Keyboard event tap enabled.
DisplayLayoutToggle started as Cocoa accessory app.
```

快捷键触发成功时会看到：

```text
Keyboard event tap received hotkey.
Moved built-in display ...
```

### 卸载

```bash
./uninstall.sh
```

这会停止并移除后台 LaunchAgent，但不会删除项目文件夹。

如果还想删除 macOS 权限，请手动到下面两个位置移除 `Display Layout Toggle`：

- `系统设置 -> 隐私与安全性 -> 辅助功能`
- `系统设置 -> 隐私与安全性 -> 输入监控`

### 常见问题

#### 按快捷键没反应

先看日志：

```bash
tail -50 logs/display-layout-toggle.log
```

如果看到：

```text
Failed to create keyboard event tap
```

说明权限没有生效。请确认已经开启：

- 辅助功能
- 输入监控

然后运行：

```bash
./install.sh
```

#### 权限看起来开了，但还是没反应

如果你授权之后又运行过 `./build.sh`，macOS 可能会把它当成一个“变了的应用”。

可以这样处理：

1. 在“输入监控”里移除 `Display Layout Toggle`。
2. 重新添加 `Display Layout Toggle.app`。
3. 如果 macOS 提示，选择“退出并重新打开”。
4. 运行 `./install.sh`。

平时不要运行 `./build.sh`，除非你改了源码。

#### 屏幕切换方向不是我想要的

当前版本主要支持这个常见场景：

- 一个 MacBook 内建屏
- 一个主要外接显示器
- 在“内建屏在右边”和“内建屏在下方”之间切换

如果你有多个外接显示器、旋转屏幕，或者想切换到左边/上方，需要修改 `DisplayLayoutToggle.m` 里的 CoreGraphics 坐标逻辑。

## English

This is a tiny macOS utility for people who often move their laptop between two physical positions:

- MacBook screen below the external monitor
- MacBook screen to the right of the external monitor

Press:

```text
Control + Option + Command + D
```

to toggle between the two layouts.

### Features

- Toggle the built-in MacBook display between `right of external monitor` and `below external monitor`.
- Runs quietly in the background as a LaunchAgent.
- Uses native macOS CoreGraphics APIs.
- No Hammerspoon, displayplacer, Swift runtime, Python package, or third-party app dependency.
- Automatically detects the built-in display and an external monitor.

### Quick Install

If you only want to use the tool, download the latest zip from GitHub Releases:

```text
https://github.com/Cercis1/mac-display-layout-toggle/releases/latest
```

Unzip it, enter the folder, then run:

```bash
./install.sh
```

To build from source:

```bash
git clone git@github.com:Cercis1/mac-display-layout-toggle.git
cd mac-display-layout-toggle
./build.sh
./install.sh
```

### Required macOS Permissions

Enable `Display Layout Toggle` in both:

- `System Settings -> Privacy & Security -> Accessibility`
- `System Settings -> Privacy & Security -> Input Monitoring`

If macOS asks the app to quit and reopen, choose `Quit & Reopen`, then run:

```bash
./install.sh
```

### Usage

Press:

```text
Control + Option + Command + D
```

Each press toggles the built-in MacBook display:

```text
below external monitor <-> right of external monitor
```

The external display is kept at origin `(0, 0)`. The built-in display is moved relative to it.

### Check Status

```bash
launchctl print gui/$(id -u)/com.kenny.display-layout-toggle
```

`com.kenny.display-layout-toggle` is the default LaunchAgent label used by `install.sh`.

View logs:

```bash
tail -f logs/display-layout-toggle.log
```

### Uninstall

```bash
./uninstall.sh
```

This stops and removes the LaunchAgent. It does not delete the project folder.

### Troubleshooting

If the hotkey does nothing, check the log:

```bash
tail -50 logs/display-layout-toggle.log
```

If you see:

```text
Failed to create keyboard event tap
```

grant both permissions:

- Accessibility
- Input Monitoring

Then run:

```bash
./install.sh
```

If you rebuilt the app after granting permissions, macOS may treat it as a changed app. Remove `Display Layout Toggle` from Input Monitoring, add `Display Layout Toggle.app` again, then run `./install.sh`.

## Development

Build:

```bash
./build.sh
```

Install or restart the LaunchAgent:

```bash
./install.sh
```

Stop and remove the LaunchAgent:

```bash
./uninstall.sh
```

Main source file:

```text
DisplayLayoutToggle.m
```

## How It Works

The app listens for the global hotkey using a macOS keyboard event tap, then uses CoreGraphics display configuration APIs to move the built-in display origin.

It is packaged as a lightweight background `.app` because macOS privacy permissions are more reliable for app bundles than for raw command-line binaries.

## License

Add a license before publishing. MIT is a good default for a small utility like this.
