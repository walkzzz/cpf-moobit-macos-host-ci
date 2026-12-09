#!/usr/bin/env bash
# 编译 iOS 模拟器宿主，并手工装成一个 .app（不需要 Xcode 工程）。
set -euo pipefail
cd "$(dirname "$0")"

PAGE="${1:-../dist/gallery-sm.html}"
if [ ! -f "$PAGE" ]; then
  echo "ERR 页面不存在: $PAGE" >&2
  exit 2
fi

SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
mkdir -p build

xcrun swiftc -sdk "$SDK" -target arm64-apple-ios17.0-simulator -O main.swift -o build/CpfHost

APP=build/CpfHost.app
rm -rf "$APP"
mkdir -p "$APP"
cp build/CpfHost "$APP/CpfHost"
cp Info.plist "$APP/Info.plist"
cp "$PAGE" "$APP/gallery-sm.html"

# 模拟器不校验开发者证书，ad-hoc 签名就够。
codesign --force --sign - "$APP"
echo "APP $(pwd)/$APP $(du -k "$APP" | cut -f1) KB"
