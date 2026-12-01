# DayPin

**把每一个值得期待的日子，钉在你的 Mac 上。**

DayPin 是面向 macOS 的原生离线倒数日应用。当前 MVP 提供状态栏面板、事件新增与编辑、搜索、置顶、删除、自然日倒数/正数计算和本地 JSON 持久化。

## 菜单栏显示示例

> ✈️ 夏日旅行 · 还剩 21 天

点击图标或事件名可打开事件面板，点击倒数文字可在总天数、周和天、年月日、目标日期之间切换。

## 环境要求

- macOS 26 或更高版本
- Swift 6.3 工具链及 macOS SDK

## 构建

```sh
./Scripts/build.sh
open work/build/DayPin.app
```

运行 `./Scripts/build.sh --universal` 可使用 macOS 命令行工具生成同时支持 Apple Silicon 和 Intel 的应用。发布包使用 ad-hoc 签名，未经过 Apple 公证。

## 隐私

事件仅保存在 `~/Library/Application Support/DayPin/events.json`。应用不含账号、分析或网络服务。

## 协议

MIT。加入原创素材后会补充素材授权说明。
