#!/bin/bash
# Bootstrap structure test
set -e
REPO_DIR="/Users/katusigematuyama/Documents/dev/skills"

required_dirs=(
    "$REPO_DIR/skills"
    "$REPO_DIR/skills/writing-skills"
    "$REPO_DIR/skills/investigate-context"
    "$REPO_DIR/hooks"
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
