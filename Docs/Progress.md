# DayPin 开发进度

## 已完成
- 检查工作目录与环境：macOS 26.6、arm64、Swift 6.3.3、macOS SDK 26.5、348 GiB 可用空间。
- Command Line Tools 可用；完整 Xcode / `xcodebuild` 不可用。
- 确认当前目录此前为空。

## 正在实现
- Swift/AppKit 原生菜单栏 MVP、事件 JSON 持久化、基础文档。

## 待办与限制
- 当前 CLI 提供的 SDK 目标为 arm64；Universal、SwiftUI 工程、完整测试、DMG 及 macOS 26.6 SDK 均待完整 Xcode 工具链。
- GitHub 身份验证/发布、Logo 选择、Intel 真机测试均未完成。
- 后续按阶段扩展功能并更新此文档。

## MVP 0.1.0 可运行原型
+- 已实现菜单栏 popover、事件列表/新增/编辑/搜索/置顶/删除、自然日倒数/正数、Application Support JSON 持久化。
+- 通过 `./Scripts/build.sh` 使用 Swift 6.3.3 编译成功；ad-hoc 代码签名验证成功。
+- 已通过 `open work/build/DayPin.app` 启动，进程可见。二进制仅含 arm64。
+- 当前无 gh CLI，GitHub 授权与仓库发布未完成。
+- 未完成：SwiftData、软删除/归档、分类/周期/农历、悬浮组件、主题素材、提醒、快捷指令、导入导出、CI、DMG/ZIP、UI/自动化测试及性能数据。不能将这些项目视为通过。
+- 主窗口/菜单栏基本结构已实现；需要用户实际体验后反馈视觉和交互意见。
