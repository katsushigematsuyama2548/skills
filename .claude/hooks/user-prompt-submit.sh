#!/bin/bash
# Claude Code UserPromptSubmit hook
# Reads prompt from stdin (JSON), matches against activation-rules.json,
# outputs skill activation hints.

set -e

# Hook should never block or error Claude Code; trap any failure to silent exit.
trap 'exit 0' ERR

INPUT=$(cat)

# Resolve the directory this script lives in, then look for activation-rules.json
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# hooks/ -> .claude/ -> activation-rules.json
HOOK_PARENT="$(dirname "$SCRIPT_DIR")"

# Find activation-rules.json (script-relative first, then CWD, then user-global)
RULES_FILE=""
if [ -f "$HOOK_PARENT/activation-rules.json" ]; then
    RULES_FILE="$HOOK_PARENT/activation-rules.json"
elif [ -f "./.claude/activation-rules.json" ]; then
    RULES_FILE="./.claude/activation-rules.json"
elif [ -f "$HOME/.claude/activation-rules.json" ]; then
    RULES_FILE="$HOME/.claude/activation-rules.json"
fi

if [ -z "$RULES_FILE" ]; then
    exit 0
fi

# Match using Python (pass input via env var to avoid stdin/heredoc conflict)
# `|| true` ensures any python error doesn't propagate to Claude Code as hook failure.
HOOK_INPUT="$INPUT" RULES_FILE="$RULES_FILE" python3 <<'PYEOF' || true
import json, re, sys, os

input_data = os.environ.get("HOOK_INPUT", "")
try:
    payload = json.loads(input_data)
    prompt = payload.get("prompt", "")
except Exception:
    prompt = input_data.strip()

if not prompt:
    sys.exit(0)

rules_file = os.environ.get("RULES_FILE")
if not rules_file or not os.path.exists(rules_file):
    sys.exit(0)

with open(rules_file) as f:
    rules = json.load(f)

matches = {"critical": [], "high": [], "medium": []}

for skill_name, skill_data in rules.get("skills", {}).items():
    triggers = skill_data.get("triggers", {})
    priority = skill_data.get("priority", "medium")
    matched = False

    for kw in triggers.get("keywords", []):
        if kw.lower() in prompt.lower():
            matched = True
            break

    if not matched:
        for pattern in triggers.get("intentPatterns", []):
            try:
                if re.search(pattern, prompt, re.IGNORECASE | re.DOTALL):
                    matched = True
                    break
            except re.error:
                continue

    if matched:
        bucket = priority if priority in matches else "medium"
        matches[bucket].append(skill_name)

if any(matches.values()):
    print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    print("SKILL ACTIVATION CHECK")
    print()
    if matches["critical"]:
        print("CRITICAL SKILLS (REQUIRED):")
        for s in matches["critical"]:
            print(f"  -> {s}")
        print()
    if matches["high"]:
        print("RECOMMENDED SKILLS:")
        for s in matches["high"]:
            print(f"  -> {s}")
        print()
    if matches["medium"]:
        print("SUGGESTED SKILLS:")
        for s in matches["medium"]:
            print(f"  -> {s}")
        print()
    print("ACTION: Use Skill tool to invoke critical skills BEFORE responding")
    print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
PYEOF
