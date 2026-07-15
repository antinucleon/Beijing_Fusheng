#!/bin/zsh

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_ROOT="$ROOT/build"
APP="$BUILD_ROOT/Beijing Fushengji.app"
CONTENTS="$APP/Contents"
RESOURCES="$CONTENTS/Resources"
ICONSET="$BUILD_ROOT/AppIcon.iconset"

swift build --package-path "$ROOT" -c release
BIN_DIR="$(swift build --package-path "$ROOT" -c release --show-bin-path)"

rm -rf "$APP" "$ICONSET"
mkdir -p "$CONTENTS/MacOS" "$RESOURCES"

cp "$BIN_DIR/BeijingFushengji" "$CONTENTS/MacOS/BeijingFushengji"
cp "$ROOT/AppBundle/Info.plist" "$CONTENTS/Info.plist"
cp "$ROOT/LICENSE" "$RESOURCES/LICENSE.txt"
cp "$ROOT/NOTICE.md" "$RESOURCES/NOTICE.md"
ditto "$BIN_DIR/BeijingFushengji_BeijingFushengjiApp.bundle" "$RESOURCES/BeijingFushengji_BeijingFushengjiApp.bundle"

swift "$ROOT/scripts/make-icon.swift" "$ICONSET"
iconutil -c icns "$ICONSET" -o "$RESOURCES/AppIcon.icns"
rm -rf "$ICONSET"

codesign --force --deep --sign - "$APP"

echo "$APP"
