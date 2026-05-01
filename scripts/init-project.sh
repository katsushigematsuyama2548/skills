#!/bin/bash
# Initialize a new project with the standard skill-set scaffolding:
#   - CLAUDE.md / CONTEXT.md from templates/
#   - docs/adr/0001-template.md
#   - .claude/{knowledge,runbooks,skills,hooks,memory}/ with .gitkeep
#   - .gitignore from template
#   - docs/specs/.gitkeep / docs/plans/.gitkeep
#
# Idempotent: existing files are skipped (Lazy Creation philosophy).
# Does NOT run `git init` so it can be applied to existing repos.

set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: bash scripts/init-project.sh <project-path>" >&2
    exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATES_DIR="$REPO_DIR/templates"
PROJECT_DIR="$1"

if [ ! -d "$TEMPLATES_DIR" ]; then
    echo "ERROR: templates directory not found: $TEMPLATES_DIR" >&2
    exit 1
fi

mkdir -p "$PROJECT_DIR"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

echo "Initializing project at: $PROJECT_DIR"
echo "From templates:           $TEMPLATES_DIR"
echo ""

# copy_if_absent <src> <dst>
#   Copy src to dst only when dst does not exist (idempotent).
copy_if_absent() {
    local src="$1"
    local dst="$2"
    if [ -e "$dst" ]; then
        echo "skip: $dst (already exists)"
        return 0
    fi
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    echo "created: $dst"
}

# 1. CLAUDE.md
copy_if_absent "$TEMPLATES_DIR/CLAUDE.md.template" "$PROJECT_DIR/CLAUDE.md"

# 2. CONTEXT.md
copy_if_absent "$TEMPLATES_DIR/CONTEXT.md.template" "$PROJECT_DIR/CONTEXT.md"

# 3. ADR template
copy_if_absent "$TEMPLATES_DIR/adr/0001-template.md" "$PROJECT_DIR/docs/adr/0001-template.md"

# 4. .claude/ skeleton (recurse into claude-dir/, including .gitkeep)
if [ -d "$TEMPLATES_DIR/claude-dir" ]; then
    while IFS= read -r src; do
        rel="${src#$TEMPLATES_DIR/claude-dir/}"
        copy_if_absent "$src" "$PROJECT_DIR/.claude/$rel"
    done < <(find "$TEMPLATES_DIR/claude-dir" -type f)
fi

# 5. .gitignore
copy_if_absent "$TEMPLATES_DIR/.gitignore.template" "$PROJECT_DIR/.gitignore"

# 6. docs/specs and docs/plans placeholders
mkdir -p "$PROJECT_DIR/docs/specs" "$PROJECT_DIR/docs/plans"
for placeholder in "docs/specs/.gitkeep" "docs/plans/.gitkeep"; do
    if [ ! -e "$PROJECT_DIR/$placeholder" ]; then
        : > "$PROJECT_DIR/$placeholder"
        echo "created: $PROJECT_DIR/$placeholder"
    else
        echo "skip: $PROJECT_DIR/$placeholder (already exists)"
    fi
done

echo ""
echo "Done."
echo ""
echo "Next steps:"
echo "  1. cd \"$PROJECT_DIR\""
echo "  2. git init   (if not already a git repo)"
echo "  3. Create the GitHub repo if needed (e.g. gh repo create)"
echo "  4. Edit CLAUDE.md to fill in project name, stack, and absolute rules"
