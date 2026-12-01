# DayPin

**Pin your important days, beautifully.**

DayPin is a native, local-first countdown app for macOS. This repository is an early MVP built with Swift, SwiftUI and AppKit. It currently supports a menu bar popover, event creation and editing, search, pinning, deletion, date countdowns and local JSON persistence.

## Menu bar example

> ✈️ Summer Trip · 还剩 21 天

The label says “21 days left.” Click the icon or event name to open the event panel. Click the countdown to cycle through days, weeks and days, years/months/days, and the target date.

## Requirements

- macOS 26 or later
- Swift 6.3 toolchain and macOS SDK

## Build

```sh
./Scripts/build.sh
open work/build/DayPin.app
```

Run `./Scripts/build.sh --universal` to build for Apple Silicon and Intel with the macOS Command Line Tools. Release builds are ad-hoc signed and are not notarized.

## Privacy

Events are stored locally in `~/Library/Application Support/DayPin/events.json`. DayPin has no account, analytics, or network service.

## License

MIT. Original art licensing will be documented when original assets are added.

简体中文说明见 [README.zh-CN.md](README.zh-CN.md)。
