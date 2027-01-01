#!/bin/bash
# Packs the Mac app that `electron-builder --mac --universal --dir` left in dist/mac-universal
# into a .dmg (drag to Applications) and a .zip, both in out/:  tools/mac-package.sh <name prefix>
#
# The app isn't signed with an Apple Developer ID, so it gets an ad-hoc signature: without any
# signature, Apple Silicon Macs refuse to open it at all ("is damaged"). With it, macOS asks once
# (right-click > Open, or System Settings > Privacy & Security > Open Anyway).
set -euo pipefail
prefix="$1"
app=$(ls -d dist/mac-universal/*.app | head -1)
echo "app: $app"
codesign --force --deep --sign - "$app"
codesign --verify --deep --strict --verbose=2 "$app"
lipo -archs "$app/Contents/MacOS/"* | head -1   # should list x86_64 arm64

mkdir -p out
# zip with ditto so the framework symlinks inside the app survive
ditto -c -k --sequesterRsrc --keepParent "$app" "out/$prefix-mac.zip"
# the disk image: the app next to a shortcut to Applications
stage=$(mktemp -d)
cp -R "$app" "$stage/"
ln -s /Applications "$stage/Applications"
hdiutil create -volname "Knight & Duck" -srcfolder "$stage" -ov -format UDZO "out/$prefix-mac.dmg"
ls -la out
