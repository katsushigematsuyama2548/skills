#!/bin/bash
# Phase 1 Bootstrap smoke test
# 構造・規約・インフラの regression test
set -e
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

required_dirs=(
    "$REPO_DIR/.claude/skills"
    "$REPO_DIR/.claude/skills/writing-skills"
    "$REPO_DIR/.claude/skills/investigate-context"
    "$REPO_DIR/.claude/skills/system-design"
    "$REPO_DIR/.claude/skills/brainstorming"
    "$REPO_DIR/.claude/skills/writing-plans"
    "$REPO_DIR/.claude/skills/test-driven-development"
    "$REPO_DIR/.claude/skills/verification-before-completion"
    "$REPO_DIR/.claude/skills/code-review"
    "$REPO_DIR/.claude/skills/systematic-debugging"
    "$REPO_DIR/.claude/skills/subagent-driven-development"
    "$REPO_DIR/.claude/skills/retro"
    "$REPO_DIR/.claude/skills/wire-context"
    "$REPO_DIR/.claude/skills/gc"
    "$REPO_DIR/.claude/skills/caveman"
    "$REPO_DIR/.claude/hooks"
    "$REPO_DIR/scripts"
    "$REPO_DIR/templates"
    "$REPO_DIR/templates/adr"
    "$REPO_DIR/templates/claude-dir"
)

for d in "${required_dirs[@]}"; do
    if [ ! -d "$d" ]; then
        echo "FAIL: $d does not exist"
        exit 1
    fi
done
echo "PASS: all directories exist"

required_files=("$REPO_DIR/README.md")
for f in "${required_files[@]}"; do
    if [ ! -f "$f" ]; then
        echo "FAIL: $f does not exist"
        exit 1
    fi
done

# README.md must mention skill names
if ! grep -q "writing-skills" "$REPO_DIR/README.md"; then
    echo "FAIL: README.md must mention writing-skills"
    exit 1
fi
if ! grep -q "investigate-context" "$REPO_DIR/README.md"; then
    echo "FAIL: README.md must mention investigate-context"
    exit 1
fi

echo "PASS: README.md OK"

required_keywords=(
    "Iron Law"
    "CSO"
    "Token 上限"
    "TRIGGER when"
    "execution:"
    "parallelization:"
)
for kw in "${required_keywords[@]}"; do
    if ! grep -q "$kw" "$REPO_DIR/CLAUDE.md"; then
        echo "FAIL: CLAUDE.md must mention '$kw'"
        exit 1
    fi
done
echo "PASS: CLAUDE.md contains skill development conventions"

RULES_FILE="$REPO_DIR/.claude/activation-rules.json"
if [ ! -f "$RULES_FILE" ]; then
    echo "FAIL: .claude/activation-rules.json missing"
    exit 1
fi

python3 <<'PYEOF'
import json, sys
with open("/Users/katusigematuyama/Documents/dev/skills/.claude/activation-rules.json") as f:
    rules = json.load(f)
assert "version" in rules, "version field missing"
assert "skills" in rules, "skills field missing"
required_skills = [
    "writing-skills",
    "investigate-context",
    "system-design",
    "brainstorming",
    "writing-plans",
    "test-driven-development",
    "verification-before-completion",
    "code-review",
    "systematic-debugging",
    "subagent-driven-development",
    "retro",
    "wire-context",
    "gc",
    "caveman",
]
for required in required_skills:
    assert required in rules["skills"], f"{required} not in skills"
    triggers = rules["skills"][required].get("triggers", {})
    assert "keywords" in triggers, f"{required} missing keywords"
print(f"PASS: activation-rules.json schema valid ({len(required_skills)} skills)")
PYEOF

HOOK="$REPO_DIR/.claude/hooks/session-start.sh"
if [ ! -x "$HOOK" ]; then
    echo "FAIL: session-start.sh missing or not executable"
    exit 1
fi

# Run hook from a temp dir; should output skill list section
TMP=$(mktemp -d)
cd "$TMP"
OUTPUT=$(bash "$HOOK" 2>&1)
cd - > /dev/null
rm -rf "$TMP"

if ! echo "$OUTPUT" | grep -q "SESSION CONTEXT"; then
    echo "FAIL: session-start.sh did not output SESSION CONTEXT"
    exit 1
fi
echo "PASS: session-start.sh outputs valid context"

HOOK="$REPO_DIR/.claude/hooks/user-prompt-submit.sh"
if [ ! -x "$HOOK" ]; then
    echo "FAIL: user-prompt-submit.sh missing or not executable"
    exit 1
fi

# Test with a prompt that should match writing-skills
TEST_INPUT='{"prompt": "新しいスキルを作りたい"}'
OUTPUT=$(echo "$TEST_INPUT" | bash "$HOOK" 2>&1 || true)
if ! echo "$OUTPUT" | grep -q "writing-skills"; then
    echo "FAIL: user-prompt-submit.sh did not match writing-skills for 'スキル作'"
    echo "Output was: $OUTPUT"
    exit 1
fi

# Test with a prompt that should NOT match anything
TEST_INPUT='{"prompt": "今日の天気は？"}'
OUTPUT=$(echo "$TEST_INPUT" | bash "$HOOK" 2>&1 || true)
if echo "$OUTPUT" | grep -q "ACTIVATION"; then
    echo "FAIL: user-prompt-submit.sh wrongly matched on irrelevant prompt"
    exit 1
fi
echo "PASS: user-prompt-submit.sh matches correctly"

INSTALL="$REPO_DIR/scripts/install.sh"
if [ ! -x "$INSTALL" ]; then
    echo "FAIL: install.sh missing or not executable"
    exit 1
fi

# Verify install.sh contains key operations
required_in_install=(
    "ln -s"
    ".claude"
    "skills"
    "hooks"
    "activation-rules.json"
    "settings.json"
)
for kw in "${required_in_install[@]}"; do
    if ! grep -q "$kw" "$INSTALL"; then
        echo "FAIL: install.sh must reference '$kw'"
        exit 1
    fi
done
echo "PASS: install.sh contains required operations"

SKILL="$REPO_DIR/.claude/skills/writing-skills/SKILL.md"
if [ ! -f "$SKILL" ]; then
    echo "FAIL: writing-skills/SKILL.md missing"
    exit 1
fi

required_frontmatter=(
    "^name: writing-skills"
    "^description:"
    "^model:"
    "^execution:"
    "^parallelization:"
)
for pat in "${required_frontmatter[@]}"; do
    if ! grep -qE "$pat" "$SKILL"; then
        echo "FAIL: writing-skills/SKILL.md missing frontmatter '$pat'"
        exit 1
    fi
done

required_body=(
    "Iron Law"
    "NO SKILL WITHOUT A FAILING TEST FIRST"
    "RED-GREEN-REFACTOR"
    "TRIGGER when"
    "SKIP"
    "言い訳"
)
for kw in "${required_body[@]}"; do
    if ! grep -q "$kw" "$SKILL"; then
        echo "FAIL: writing-skills/SKILL.md missing '$kw'"
        exit 1
    fi
done

WC=$(wc -w < "$SKILL")
if [ "$WC" -gt 1500 ]; then
    echo "FAIL: writing-skills/SKILL.md too long: $WC words"
    exit 1
fi
echo "PASS: writing-skills/SKILL.md valid ($WC words)"

SKILL="$REPO_DIR/.claude/skills/investigate-context/SKILL.md"
if [ ! -f "$SKILL" ]; then
    echo "FAIL: investigate-context/SKILL.md missing"
    exit 1
fi

required_frontmatter=(
    "^name: investigate-context"
    "^execution: subagent"
    "^model: haiku"
)
for pat in "${required_frontmatter[@]}"; do
    if ! grep -qE "$pat" "$SKILL"; then
        echo "FAIL: investigate-context missing frontmatter '$pat'"
        exit 1
    fi
done

required_body=(
    "depth"
    "heavy"
    "medium"
    "light"
    "Lazy"
    "CLAUDE.md"
    "docs/adr"
    "knowledge"
)
for kw in "${required_body[@]}"; do
    if ! grep -q "$kw" "$SKILL"; then
        echo "FAIL: investigate-context missing '$kw'"
        exit 1
    fi
done

WC=$(wc -w < "$SKILL")
if [ "$WC" -gt 1500 ]; then
    echo "FAIL: investigate-context/SKILL.md too long: $WC words"
    exit 1
fi
echo "PASS: investigate-context/SKILL.md valid ($WC words)"

check_skill() {
    local name="$1"
    shift
    local body_keywords=("$@")
    local skill_path="$REPO_DIR/.claude/skills/$name/SKILL.md"

    if [ ! -f "$skill_path" ]; then
        echo "FAIL: $name/SKILL.md missing"
        exit 1
    fi

    local frontmatter_patterns=(
        "^name: $name"
        "^description:"
        "^model:"
        "^execution:"
        "^parallelization:"
    )
    for pat in "${frontmatter_patterns[@]}"; do
        if ! grep -qE "$pat" "$skill_path"; then
            echo "FAIL: $name/SKILL.md missing frontmatter '$pat'"
            exit 1
        fi
    done

    if ! grep -q "TRIGGER when" "$skill_path"; then
        echo "FAIL: $name/SKILL.md missing 'TRIGGER when'"
        exit 1
    fi
    if ! grep -q "SKIP" "$skill_path"; then
        echo "FAIL: $name/SKILL.md missing 'SKIP'"
        exit 1
    fi

    for kw in "${body_keywords[@]}"; do
        if ! grep -q "$kw" "$skill_path"; then
            echo "FAIL: $name/SKILL.md missing '$kw'"
            exit 1
        fi
    done

    local wc_value
    wc_value=$(wc -w < "$skill_path")
    if [ "$wc_value" -gt 1500 ]; then
        echo "FAIL: $name/SKILL.md too long: $wc_value words"
        exit 1
    fi
    echo "PASS: $name/SKILL.md valid ($wc_value words)"
}

check_skill "system-design" "HARD-GATE" "writing-plans" "Out of Scope" "言い訳"
check_skill "brainstorming" "HARD-GATE" "writing-plans" "言い訳"
check_skill "writing-plans" "Placeholder" "言い訳"
check_skill "test-driven-development" "Iron Law" "RED" "GREEN" "言い訳"
check_skill "verification-before-completion" "Iron Law" "IDENTIFY" "RUN" "READ" "VERIFY" "言い訳"
check_skill "code-review" "HARD-GATE" "sectioning" "Critical" "Important" "Minor" "言い訳"
check_skill "systematic-debugging" "Iron Law" "Reproduce" "Hypothes" "Verdict" "言い訳"
check_skill "subagent-driven-development" "HARD-GATE" "Agent Delegation" "checkpoint" "言い訳"
check_skill "retro" "HARD-GATE" "writing-skills" "ADR" "言い訳"
check_skill "wire-context" "HARD-GATE" "sectioning" "ADR" "activation-rules" "言い訳"
check_skill "gc" "HARD-GATE" "usage.jsonl" "PR" "陳腐" "言い訳"
check_skill "caveman" "HARD-GATE" "技術" "言い訳"

PRE_HOOK="$REPO_DIR/.claude/hooks/pre-tool-use.sh"
POST_HOOK="$REPO_DIR/.claude/hooks/post-tool-use.sh"
for h in "$PRE_HOOK" "$POST_HOOK"; do
    if [ ! -x "$h" ]; then
        echo "FAIL: $h missing or not executable"
        exit 1
    fi
done

TMP_LOG=$(mktemp)
HOME_BACKUP="$HOME"
export HOME=$(mktemp -d)
mkdir -p "$HOME/.claude"

echo '{"tool_name":"Skill","tool_input":{"skill":"brainstorming"}}' | bash "$PRE_HOOK"
echo '{"tool_name":"Read","tool_input":{"file_path":"/tmp/foo.md"}}' | bash "$PRE_HOOK"
echo '{"tool_name":"Bash","tool_input":{"command":"ls"}}' | bash "$PRE_HOOK"
echo '{"tool_name":"Read","tool_input":{"file_path":"/tmp/foo.md"}}' | bash "$POST_HOOK"

LOG="$HOME/.claude/usage.jsonl"
if [ ! -f "$LOG" ]; then
    rm -rf "$HOME"
    export HOME="$HOME_BACKUP"
    echo "FAIL: usage.jsonl was not created"
    exit 1
fi

LINES=$(wc -l < "$LOG")
rm -rf "$HOME"
export HOME="$HOME_BACKUP"

if [ "$LINES" -ne 3 ]; then
    echo "FAIL: expected 3 log entries, got $LINES"
    exit 1
fi
echo "PASS: usage.jsonl hooks log correctly (3 entries)"

required_templates=(
    "$REPO_DIR/templates/CLAUDE.md.template"
    "$REPO_DIR/templates/CONTEXT.md.template"
    "$REPO_DIR/templates/.gitignore.template"
    "$REPO_DIR/templates/adr/0001-template.md"
)
for f in "${required_templates[@]}"; do
    if [ ! -f "$f" ]; then
        echo "FAIL: template missing: $f"
        exit 1
    fi
done

claude_dir_subdirs=(knowledge runbooks skills hooks memory)
for sub in "${claude_dir_subdirs[@]}"; do
    if [ ! -f "$REPO_DIR/templates/claude-dir/$sub/.gitkeep" ]; then
        echo "FAIL: templates/claude-dir/$sub/.gitkeep missing"
        exit 1
    fi
done
echo "PASS: templates exist"

CLAUDE_TPL_LINES=$(wc -l < "$REPO_DIR/templates/CLAUDE.md.template")
if [ "$CLAUDE_TPL_LINES" -gt 30 ]; then
    echo "FAIL: CLAUDE.md.template > 30 lines: $CLAUDE_TPL_LINES"
    exit 1
fi
echo "PASS: CLAUDE.md.template within 30 lines ($CLAUDE_TPL_LINES)"

INIT="$REPO_DIR/scripts/init-project.sh"
if [ ! -x "$INIT" ]; then
    echo "FAIL: init-project.sh missing or not executable"
    exit 1
fi

TMP=$(mktemp -d)
bash "$INIT" "$TMP/sample-pj" > /dev/null
if [ ! -f "$TMP/sample-pj/CLAUDE.md" ]; then
    echo "FAIL: init-project.sh did not create CLAUDE.md"
    rm -rf "$TMP"
    exit 1
fi
if [ ! -d "$TMP/sample-pj/.claude/knowledge" ]; then
    echo "FAIL: init-project.sh did not create .claude/knowledge"
    rm -rf "$TMP"
    exit 1
fi
bash "$INIT" "$TMP/sample-pj" > /dev/null
echo "PASS: init-project.sh works and is idempotent"
rm -rf "$TMP"
