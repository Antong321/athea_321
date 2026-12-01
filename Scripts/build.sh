#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/work/build"
APP="$OUT/DayPin.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>DayPin</string>
<key>CFBundleIdentifier</key><string>app.daypin.DayPin</string>
<key>CFBundleName</key><string>DayPin</string>
<key>CFBundleDisplayName</key><string>DayPin</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
sources=(
  "$ROOT/Sources/DayPin/Domain/DayPinEvent.swift"
  "$ROOT/Sources/DayPin/Data/EventStore.swift"
  "$ROOT/Sources/DayPin/App/DayPinApp.swift"
)
sdk="$(xcrun --sdk macosx --show-sdk-path)"
architectures=("$(uname -m)")
if [[ "${1:-}" == "--universal" ]]; then
  architectures=(arm64 x86_64)
fi
slices=()
for arch in "${architectures[@]}"; do
  slice="$OUT/DayPin-$arch"
  xcrun swiftc -swift-version 5 -O -sdk "$sdk" -target "$arch-apple-macosx26.0" \
    -framework AppKit -framework SwiftUI "${sources[@]}" -o "$slice"
  slices+=("$slice")
done
xcrun lipo -create "${slices[@]}" -output "$APP/Contents/MacOS/DayPin"
codesign --force --deep --sign - "$APP"
echo "Built $APP"
