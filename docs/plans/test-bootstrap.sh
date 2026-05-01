#!/bin/bash
# Bootstrap structure test
set -e
REPO_DIR="/Users/katusigematuyama/Documents/dev/skills"

required_dirs=(
    "$REPO_DIR/.claude/skills"
    "$REPO_DIR/.claude/skills/writing-skills"
    "$REPO_DIR/.claude/skills/investigate-context"
    "$REPO_DIR/.claude/hooks"
    "$REPO_DIR/scripts"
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
