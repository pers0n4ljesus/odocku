#!/usr/bin/env bash
# Free release build: Release config, ad-hoc signed (no Apple certificate), packed into a DMG.
# Usage: scripts/release.sh   →   build/release/Odocku-<version>.dmg + build/release/appcast.xml
# Publishing (GitHub Release + appcast on GitHub Pages) is manual: see docs/RELEASING.md.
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
# Hardened runtime + ad-hoc: library validation rejects the embedded Sparkle.framework ("different Team IDs":
# ad-hoc code has none), so the app dies at launch. Re-sign the app bundle only (nested code keeps its own
# signature) with library validation off. Dev builds share a team ID with their frameworks and don't need this.
ENTITLEMENTS="$(mktemp "${TMPDIR:-/tmp}/odocku-ent.XXXXXX").plist"
cp App/Odocku.entitlements "$ENTITLEMENTS"
/usr/libexec/PlistBuddy -c "Add :com.apple.security.cs.disable-library-validation bool true" "$ENTITLEMENTS"
codesign --force -s - --options runtime --identifier app.odocku.Odocku --entitlements "$ENTITLEMENTS" "$APP" >>"$LOG" 2>&1 \
  || { echo "AD-HOC RE-SIGN FAILED — $LOG"; exit 1; }
rm -f "$ENTITLEMENTS"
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
# Sparkle appcast: start from the published one (gh-pages branch) so older versions stay listed, add this DMG,
# sign it with the EdDSA key from the login Keychain (account "odocku"; macOS may ask to allow Keychain access).
SPARKLE_BIN="$DERIVED/SourcePackages/artifacts/sparkle/Sparkle/bin"
FEED="$(mktemp -d "${TMPDIR:-/tmp}/odocku-feed.XXXXXX")"
trap 'rm -rf "$STAGE" "$FEED"' EXIT
git fetch -q origin gh-pages 2>/dev/null && git show origin/gh-pages:appcast.xml >"$FEED/appcast.xml" 2>/dev/null \
  || rm -f "$FEED/appcast.xml"
cp "$DMG" "$FEED/"
# Release notes shown in Sparkle's update window: docs/release-notes/<version>.html (an HTML fragment, embedded).
NOTES="docs/release-notes/$VERSION.html"
[[ -f "$NOTES" ]] && cp "$NOTES" "$FEED/Odocku-$VERSION.html" || echo "warning: no $NOTES — the update window shows no notes"
"$SPARKLE_BIN/generate_appcast" --account odocku \
  --download-url-prefix "https://github.com/pers0n4ljesus/odocku/releases/download/v$VERSION/" \
  --link "https://github.com/pers0n4ljesus/odocku" "$FEED" >>"$LOG" 2>&1 \
  || { echo "APPCAST FAILED — $LOG"; exit 1; }
cp "$FEED/appcast.xml" "$OUT/appcast.xml"

echo "RELEASE OK → $DMG ($(du -h "$DMG" | cut -f1 | xargs), sha256 $(shasum -a 256 "$DMG" | cut -c1-12)…) + $OUT/appcast.xml"
