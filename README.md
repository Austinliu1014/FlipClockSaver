# FlipClockSaver

一个原生 macOS 翻页时钟屏保，使用 `ScreenSaver.framework`、`AppKit` 和 Swift 实现。仓库同时包含一个独立的 macOS 预览 App，以及一个可在浏览器里打开的 Web 预览页。

A native macOS flip clock screen saver, preview app, and browser-based demo.

## 特性

- 原生 macOS `.saver` 屏保
- 翻页时钟动画，显示到秒
- 星期与日期显示
- 自动适配全屏、系统设置预览和独立预览窗口
- 深色高对比度视觉风格
- 独立预览 App，便于不安装屏保时查看效果
- Web 预览页，附带番茄钟、喝水提醒、起身提醒和农历/黄历展示

## 系统要求

- macOS 13.0 或更高版本
- Xcode 15 或更高版本
- Swift 5

## 构建屏保

1. 用 Xcode 打开 [`FlipClockSaver.xcodeproj`](FlipClockSaver.xcodeproj)。
2. 选择 `FlipClockSaver` target。
3. 执行 `Product > Build`。
4. 在 Xcode 的 `Products` 里找到 `FlipClockSaver.saver`。
5. 右键选择 `Show in Finder`，双击安装到“系统设置 > 屏幕保护程序”。

也可以在安装了完整 Xcode 的机器上使用命令行构建：

```bash
xcodebuild -project FlipClockSaver.xcodeproj \
  -target FlipClockSaver \
  -configuration Release \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGN_IDENTITY="" \
  build
```

## 运行预览 App

1. 用 Xcode 打开 [`FlipClockPreviewApp.xcodeproj`](FlipClockPreviewApp/FlipClockPreviewApp.xcodeproj)。
2. 选择 `FlipClockPreviewApp` target。
3. 执行 `Product > Run`。

命令行构建：

```bash
xcodebuild -project FlipClockPreviewApp/FlipClockPreviewApp.xcodeproj \
  -target FlipClockPreviewApp \
  -configuration Release \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGN_IDENTITY="" \
  build
```

## Web 预览

直接在浏览器打开 [`web-preview/index.html`](web-preview/index.html)。Web 预览不参与屏保安装，只用于快速查看视觉效果和附加功能。

`web-preview/lunar.min.js` 来自 [`lunar-javascript`](https://github.com/6tail/lunar-javascript)，许可信息见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

## 项目结构

```text
.
├── FlipClockSaver.xcodeproj
├── FlipClockSaver/
│   ├── FlipClockSaver.swift
│   └── Info.plist
├── FlipClockPreviewApp/
│   ├── FlipClockPreviewApp.xcodeproj
│   └── FlipClockPreviewApp/
│       ├── FlipClockPreviewApp.swift
│       └── PreviewInfo.plist
├── web-preview/
│   ├── index.html
│   └── lunar.min.js
└── .github/ISSUE_TEMPLATE/
```

## 许可

本项目使用 MIT License。详见 [`LICENSE`](LICENSE)。
