#!/bin/zsh
set -euo pipefail

ROOT="${0:A:h}"
APP="$ROOT/NetSpeedLite.app"
export CLANG_MODULE_CACHE_PATH="${TMPDIR:-/tmp}/NetSpeedLite-module-cache"
export SWIFT_MODULECACHE_PATH="$CLANG_MODULE_CACHE_PATH"
mkdir -p "$APP/Contents/MacOS"
cp "$ROOT/Info.plist" "$APP/Contents/Info.plist"

clang -O2 -fobjc-arc -mmacosx-version-min=14.0 \
  -framework Cocoa \
  "$ROOT/main.m" \
  -o "$APP/Contents/MacOS/NetSpeedLite"

codesign --force --sign - "$APP"
echo "Built $APP"
