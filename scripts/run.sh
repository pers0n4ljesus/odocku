#!/usr/bin/env bash
# Build (Debug) and relaunch Odocku.
set -uo pipefail
cd "$(dirname "$0")/.."
scripts/build.sh Debug || exit 1
pkill -x Odocku 2>/dev/null
# Wait (≤5 s) for the old instance to finish quitting (it restores the Dock); opening while it is still
# exiting fails with LaunchServices error -609.
for _ in {1..50}; do pgrep -x Odocku >/dev/null || break; sleep 0.1; done
open build/DerivedData/Build/Products/Debug/Odocku.app
echo "Launched. Logs: log stream --predicate 'process == \"Odocku\"' --style compact"
