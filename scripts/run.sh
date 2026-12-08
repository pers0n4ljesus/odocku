#!/usr/bin/env bash
# Build (Debug) and relaunch Odocku.
set -uo pipefail
cd "$(dirname "$0")/.."
scripts/build.sh Debug || exit 1
pkill -x Odocku 2>/dev/null
open build/DerivedData/Build/Products/Debug/Odocku.app
echo "Launched. Logs: log stream --predicate 'process == \"Odocku\"' --style compact"
