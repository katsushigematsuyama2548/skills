#!/bin/bash
# Install personal skill set:
#   - Symlink .claude/skills/<each>/ into ~/.claude/skills/<each>/
#   - Symlink .claude/hooks/<each>.sh into ~/.claude/hooks/<each>.sh
#   - Symlink .claude/activation-rules.json into ~/.claude/activation-rules.json
#   - Register hooks in ~/.claude/settings.json

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_DIR="$REPO_DIR/.claude"
TARGET_DIR="$HOME/.claude"

echo "Installing from: $SOURCE_DIR"
echo "Target: $TARGET_DIR"
echo ""

mkdir -p "$TARGET_DIR/skills" "$TARGET_DIR/hooks"

# 1. Symlink each skill directory under .claude/skills/
if [ -d "$SOURCE_DIR/skills" ]; then
    for skill_dir in "$SOURCE_DIR/skills"/*/; do
        [ -d "$skill_dir" ] || continue
        skill_name=$(basename "$skill_dir")
        target="$TARGET_DIR/skills/$skill_name"
        if [ -e "$target" ] && [ ! -L "$target" ]; then
            echo "WARN: $target exists and is not a symlink. Skipping."
            continue
        fi
        rm -f "$target"
        ln -s "$skill_dir" "$target"
        echo "✓ Linked skill: $skill_name"
    done
fi

# 2. Symlink hook scripts
if [ -d "$SOURCE_DIR/hooks" ]; then
    for hook_file in "$SOURCE_DIR/hooks"/*.sh; do
        [ -f "$hook_file" ] || continue
        hook_name=$(basename "$hook_file")
        target="$TARGET_DIR/hooks/$hook_name"
        if [ -e "$target" ] && [ ! -L "$target" ]; then
            echo "WARN: $target exists and is not a symlink. Skipping."
            continue
        fi
        rm -f "$target"
        ln -s "$hook_file" "$target"
        echo "✓ Linked hook: $hook_name"
    done
fi

# 3. Symlink activation-rules.json
if [ -f "$SOURCE_DIR/activation-rules.json" ]; then
    target="$TARGET_DIR/activation-rules.json"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        echo "WARN: $target exists and is not a symlink. Skipping."
    else
        rm -f "$target"
        ln -s "$SOURCE_DIR/activation-rules.json" "$target"
        echo "✓ Linked activation-rules.json"
    fi
fi

# 4. Register hooks in settings.json
SETTINGS_FILE="$TARGET_DIR/settings.json"

python3 - <<PYEOF
import json
from pathlib import Path

settings_path = Path("$SETTINGS_FILE")
home = Path.home()

if settings_path.exists():
    settings = json.loads(settings_path.read_text())
else:
    settings = {}

settings.setdefault("hooks", {})

def add_hook(event_name, command):
    settings["hooks"].setdefault(event_name, [])
    for entry in settings["hooks"][event_name]:
        for h in entry.get("hooks", []):
            if h.get("command") == command:
                return False
    settings["hooks"][event_name].append({
        "hooks": [{"type": "command", "command": command}]
    })
    return True

ss_cmd = f"bash {home}/.claude/hooks/session-start.sh"
ups_cmd = f"bash {home}/.claude/hooks/user-prompt-submit.sh"
pre_cmd = f"bash {home}/.claude/hooks/pre-tool-use.sh"
post_cmd = f"bash {home}/.claude/hooks/post-tool-use.sh"

added = []
if add_hook("SessionStart", ss_cmd):
    added.append("SessionStart")
if add_hook("UserPromptSubmit", ups_cmd):
    added.append("UserPromptSubmit")
if add_hook("PreToolUse", pre_cmd):
    added.append("PreToolUse")
if add_hook("PostToolUse", post_cmd):
    added.append("PostToolUse")

settings_path.write_text(json.dumps(settings, indent=2, ensure_ascii=False))

if added:
    print(f"✓ Registered hooks: {', '.join(added)}")
else:
    print("✓ Hooks already registered")
PYEOF

echo ""
echo "✅ Installation complete"
echo ""
echo "Restart Claude Code to apply hook changes."
