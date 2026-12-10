#!/bin/sh
# Zips dist/CloseQuits.app, notarizing it first if NOTARY_PROFILE is set.
set -eu
cd "$(dirname "$0")/.."

VERSION=$(cat VERSION)
APP=dist/CloseQuits.app
ZIP=dist/CloseQuits-$VERSION.zip

ditto -c -k --keepParent "$APP" "$ZIP"

if [ -n "${NOTARY_PROFILE:-}" ]; then
    xcrun notarytool submit "$ZIP" --keychain-profile "$NOTARY_PROFILE" --wait
    xcrun stapler staple "$APP"
    ditto -c -k --keepParent "$APP" "$ZIP"
fi

(cd dist && shasum -a 256 "CloseQuits-$VERSION.zip" > "CloseQuits-$VERSION.zip.sha256")
echo "Packaged $ZIP"
