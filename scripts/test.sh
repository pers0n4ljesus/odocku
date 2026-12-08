#!/usr/bin/env bash
# Quiet package tests. Usage: scripts/test.sh [filter]
set -uo pipefail
cd "$(dirname "$0")/../Packages/OdockuKit"
LOG=../../build/last-test.log
mkdir -p ../../build
swift test ${1:+--filter "$1"} >"$LOG" 2>&1
STATUS=$?
grep -E "error:|✘|failed" "$LOG" | grep -v "^warning: 'odockukit'" | head -40
grep -E "Test run with" "$LOG" | tail -1
[[ $STATUS -ne 0 ]] && echo "TESTS FAILED — full log: build/last-test.log"
exit $STATUS
