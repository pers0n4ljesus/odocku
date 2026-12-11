#!/usr/bin/env bash
# Free release build: Release config, ad-hoc signed (no Apple certificate), packed into a DMG.
# Usage: scripts/release.sh   →   build/release/Odocku-<version>.dmg
# Ad-hoc signing goes through xcodebuild (not a re-sign afterwards) so each target keeps its own
# identifier and entitlements; DockGuard accepts peers by bundle identifier only, so this build works with it.
set -euo pipefail
cd "$(dirname "$0")/.."
LOG=build/last-release.log
DERIVED=build/ReleaseDerivedData
OUT=build/release
mkdir -p build "$OUT"
[[ project.yml -nt Odocku.xcodeproj/project.pbxproj || ! -d Odocku.xcodeproj ]] && xcodegen generate --quiet

if ! xcodebuild -project Odocku.xcodeproj -scheme Odocku -configuration Release \
  -derivedDataPath "$DERIVED" -destination 'platform=macOS,arch=arm64' \
  CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= PROVISIONING_PROFILE_SPECIFIER= \
  CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
  build >"$LOG" 2>&1; then
  grep -E "error:" "$LOG" | sort -u | head -20
  echo "RELEASE BUILD FAILED — full log: $LOG"
  exit 1
fi

APP="$DERIVED/Build/Products/Release/Odocku.app"
codesign --verify --deep --strict "$APP" >>"$LOG" 2>&1 || { echo "SIGNATURE CHECK FAILED — $LOG"; exit 1; }
SIGNATURE=$(codesign -dv "$APP" 2>&1)
[[ "$SIGNATURE" == *"Signature=adhoc"* ]] || { echo "NOT AD-HOC SIGNED — check $LOG"; exit 1; }
[[ "$(codesign -d --entitlements - "$APP" 2>&1)" != *get-task-allow* ]] || { echo "DEBUG ENTITLEMENT IN RELEASE"; exit 1; }

VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP/Contents/Info.plist")
DMG="$OUT/Odocku-$VERSION.dmg"
STAGE=$(mktemp -d "${TMPDIR:-/tmp}/odocku-dmg.XXXXXX")
trap 'rm -rf "$STAGE"' EXIT
ditto "$APP" "$STAGE/Odocku.app"
ln -s /Applications "$STAGE/Applications"
rm -f "$DMG"
hdiutil create -volname "Odocku $VERSION" -srcfolder "$STAGE" -fs APFS -format ULFO "$DMG" >>"$LOG" 2>&1 \
  || { echo "DMG FAILED — $LOG"; exit 1; }
echo "RELEASE OK → $DMG ($(du -h "$DMG" | cut -f1 | xargs), sha256 $(shasum -a 256 "$DMG" | cut -c1-12)…)"
