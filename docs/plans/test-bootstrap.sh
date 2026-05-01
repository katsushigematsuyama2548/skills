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
