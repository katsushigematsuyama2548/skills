#!/bin/bash
# PreToolUse hook: log skill load and tool usage to ~/.claude/usage.jsonl
# Never block on errors (graceful degradation).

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
tool_input = data.get("tool_input") or {}

ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
log_path = Path.home() / ".claude" / "usage.jsonl"

events = []
if tool_name == "Skill":
    skill_name = tool_input.get("skill") or tool_input.get("name") or ""
    if skill_name:
        events.append({"type": "skill_load", "name": skill_name, "ts": ts})
elif tool_name and tool_name != "Read":
    event = {"type": "tool_use", "name": tool_name, "ts": ts}
    path = tool_input.get("file_path") or tool_input.get("path") or ""
    if path:
        event["path"] = path
    events.append(event)

if events:
    with log_path.open("a", encoding="utf-8") as f:
        for e in events:
            f.write(json.dumps(e, ensure_ascii=False) + "\n")
PYEOF

exit 0
