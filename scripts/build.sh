#!/usr/bin/env bash
# Build FindMyCursor.app (universal arm64 + x86_64) and a drag-to-Applications DMG.
#
#   scripts/build.sh              -> build/FindMyCursor.app + build/FindMyCursor-<version>.dmg
#   scripts/build.sh --install    -> also copy to /Applications and launch
#
# Signing: ad-hoc by default. Set SIGN_IDENTITY="Developer ID Application: ..." to sign for real
# (notarization is a separate step, see README).
set -euo pipefail

cd "$(dirname "$0")/.."
VERSION="${VERSION:-$(cat VERSION)}"
BUILD="${BUILD:-$(git rev-list --count HEAD 2>/dev/null || echo 1)}"
SIGN_IDENTITY="${SIGN_IDENTITY:--}"
NAME=FindMyCursor
OUT=build
APP="$OUT/$NAME.app"
DMG="$OUT/$NAME-$VERSION.dmg"

rm -rf "$OUT"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

source scripts/sdk.sh

echo "==> Compiling $NAME $VERSION ($BUILD) with $(basename "$SDKROOT")"
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -sdk "$SDKROOT" -target "$arch-apple-macos13.0" \
    Sources/main.swift -o "$OUT/$NAME-$arch"
done
lipo -create "$OUT/$NAME-arm64" "$OUT/$NAME-x86_64" -output "$APP/Contents/MacOS/$NAME"
rm "$OUT/$NAME-arm64" "$OUT/$NAME-x86_64"

sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" Resources/Info.plist > "$APP/Contents/Info.plist"
plutil -lint "$APP/Contents/Info.plist" >/dev/null

echo "==> Icon"
swift scripts/make-icon.swift "$OUT/AppIcon.iconset"
iconutil -c icns "$OUT/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$OUT/AppIcon.iconset"

echo "==> Signing ($SIGN_IDENTITY)"
if [ "$SIGN_IDENTITY" = "-" ]; then
  codesign --force --deep --sign - "$APP"
else
  codesign --force --deep --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
fi
codesign --verify --strict "$APP"

echo "==> DMG"
STAGE="$OUT/dmg"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "$NAME" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG" >/dev/null
rm -rf "$STAGE"
[ "$SIGN_IDENTITY" = "-" ] || codesign --force --sign "$SIGN_IDENTITY" --timestamp "$DMG"

echo "Built $APP"
echo "Built $DMG"

if [ "${1:-}" = "--install" ]; then
  echo "==> Installing to /Applications"
  pkill -x "$NAME" 2>/dev/null || true
  rm -rf "/Applications/$NAME.app"
  cp -R "$APP" /Applications/
  if [ "$SIGN_IDENTITY" = "-" ]; then
    # Ad-hoc signatures change each build; clear the stale Input Monitoring entry so macOS records the new cdhash.
    tccutil reset ListenEvent com.penguinstone.findmycursor >/dev/null 2>&1 || true
  fi
  open "/Applications/$NAME.app"
fi
