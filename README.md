# DayPin · 时光钉

**Pin your important days, beautifully.**

DayPin is a native, local-first countdown app for macOS. This repository is an early MVP built with Swift, SwiftUI and AppKit. It currently supports a menu bar popover, event creation and editing, search, pinning, deletion, date countdowns and local JSON persistence.

## Requirements

- macOS 26 or later
- Swift 6.3 toolchain and macOS SDK

## Build

```sh
./Scripts/build.sh
open work/build/DayPin.app
```

The current development machine has Command Line Tools but not full Xcode. The build uses the installed SDK and targets the current architecture; it is not yet a Universal release build.

## Privacy

Events are stored locally in `~/Library/Application Support/DayPin/events.json`. DayPin has no account, analytics, or network service.

## License

MIT. Original art licensing will be documented when original assets are added.

简体中文说明见 [README.zh-CN.md](README.zh-CN.md)。
