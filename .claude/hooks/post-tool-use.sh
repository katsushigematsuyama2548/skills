#!/bin/bash
# PostToolUse hook: log Read tool's resolved file path to ~/.claude/usage.jsonl
# Never block on errors.

set -e
trap 'exit 0' ERR

HOOK_INPUT=$(cat || true)
LOG_FILE="$HOME/.claude/usage.jsonl"

mkdir -p "$(dirname "$LOG_FILE")"

HOOK_INPUT="$HOOK_INPUT" python3 - <<'PYEOF' 2>/dev/null || true
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

raw = os.environ.get("HOOK_INPUT", "")
if not raw.strip():
    sys.exit(0)

try:
    data = json.loads(raw)
except json.JSONDecodeError:
    sys.exit(0)

tool_name = data.get("tool_name") or data.get("tool") or ""
if tool_name != "Read":
    sys.exit(0)

tool_input = data.get("tool_input") or {}
path = tool_input.get("file_path") or tool_input.get("path") or ""
if not path:
    sys.exit(0)

ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
log_path = Path.home() / ".claude" / "usage.jsonl"

with log_path.open("a", encoding="utf-8") as f:
    f.write(json.dumps({"type": "tool_use", "name": "Read", "path": path, "ts": ts}, ensure_ascii=False) + "\n")
PYEOF

exit 0
