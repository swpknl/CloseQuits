#!/bin/sh
# Builds a universal CloseQuits.app into dist/.
# Set SIGN_IDENTITY to a "Developer ID Application: …" identity for distributable builds.
set -eu
cd "$(dirname "$0")/.."

VERSION=$(cat VERSION)
APP=dist/CloseQuits.app
SIGN_IDENTITY=${SIGN_IDENTITY:--}

swift build -c release --arch arm64 --arch x86_64
BIN=$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/CloseQuits" "$APP/Contents/MacOS/"

ICONSET=.build/AppIcon.iconset
swift scripts/make-icon.swift "$ICONSET"
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

sed "s/__VERSION__/$VERSION/g" Resources/Info.plist > "$APP/Contents/Info.plist"

if [ "$SIGN_IDENTITY" = "-" ]; then
    codesign --force --sign - "$APP"
else
    codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
fi
codesign --verify --strict "$APP"
echo "Built $APP ($VERSION)"
