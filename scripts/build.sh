#!/usr/bin/env bash
# Quiet build: prints only errors/warnings and a one-line result (keeps agent context small).
# Usage: scripts/build.sh [Debug|Release]
set -uo pipefail
cd "$(dirname "$0")/.."
CONFIG="${1:-Debug}"
LOG=build/last-build.log
mkdir -p build
[[ project.yml -nt Odocku.xcodeproj/project.pbxproj || ! -d Odocku.xcodeproj ]] && xcodegen generate --quiet
xcodebuild -project Odocku.xcodeproj -scheme Odocku -configuration "$CONFIG" \
  -derivedDataPath build/DerivedData -destination 'platform=macOS,arch=arm64' \
  -allowProvisioningUpdates build >"$LOG" 2>&1
STATUS=$?
grep -E "^/.+:[0-9]+:[0-9]+: (error|warning):" "$LOG" | sed "s|$PWD/||" | sort -u | head -40
grep -E "^(error|xcodebuild: error)" "$LOG" | head -10
if [[ $STATUS -eq 0 ]]; then
  echo "BUILD OK ($CONFIG) → build/DerivedData/Build/Products/$CONFIG/Odocku.app"
else
  echo "BUILD FAILED ($CONFIG) — full log: $LOG"
fi
exit $STATUS
