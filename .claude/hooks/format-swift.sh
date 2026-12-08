#!/usr/bin/env bash
# PostToolUse: format the edited .swift file in place, silently (zero tokens on success).
f=$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)
[[ "$f" == *.swift && -f "$f" ]] && xcrun swift-format format -i "$f" >/dev/null 2>&1
exit 0
