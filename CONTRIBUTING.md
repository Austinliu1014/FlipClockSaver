# Contributing

感谢你愿意改进 FlipClockSaver。这个项目保持轻量，优先接受清晰、可验证、范围小的改动。

## 开发流程

1. Fork 仓库并创建分支。
2. 用 Xcode 打开对应项目。
3. 修改后至少构建以下两个 target：

```bash
xcodebuild -project FlipClockSaver.xcodeproj \
  -target FlipClockSaver \
  -configuration Release \
  CODE_SIGNING_ALLOWED=NO \
  build

xcodebuild -project FlipClockPreviewApp/FlipClockPreviewApp.xcodeproj \
  -target FlipClockPreviewApp \
  -configuration Release \
  CODE_SIGNING_ALLOWED=NO \
  build
```

4. 提交 PR，说明变更内容和验证结果。

## 约定

- 保持原生 AppKit/ScreenSaver 实现，不引入不必要依赖。
- 不提交本地构建产物、证书、配置文件或 `.DS_Store`。
- UI 调整需要同时检查屏保模式、系统设置预览和独立预览 App。
- Web 预览只作为演示入口，不应成为屏保功能的必需运行时。
