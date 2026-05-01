#!/bin/bash
# Claude Code SessionStart hook
# Outputs ambient session context: skills available, recent ADRs, project type

set -e

PROJECT_ROOT=""
if [ -f "./CLAUDE.md" ] || [ -d "./.claude" ]; then
    PROJECT_ROOT="$(pwd)"
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "SESSION CONTEXT"
echo ""

# Personal global skills
if [ -d "$HOME/.claude/skills" ]; then
    SKILLS=$(ls -1 "$HOME/.claude/skills" 2>/dev/null | tr '\n' ',' | sed 's/,$//' | sed 's/,/, /g')
    if [ -n "$SKILLS" ]; then
        echo "🛠 PERSONAL SKILLS: $SKILLS"
    fi
fi

# Project-specific skills
if [ -n "$PROJECT_ROOT" ] && [ -d "$PROJECT_ROOT/.claude/skills" ]; then
    PJ_SKILLS=$(ls -1 "$PROJECT_ROOT/.claude/skills" 2>/dev/null | tr '\n' ',' | sed 's/,$//' | sed 's/,/, /g')
    if [ -n "$PJ_SKILLS" ]; then
        echo "🛠 PROJECT SKILLS: $PJ_SKILLS"
    fi
fi

# Recent ADRs (last 3 from project)
if [ -n "$PROJECT_ROOT" ] && [ -d "$PROJECT_ROOT/docs/adr" ]; then
    ADR_FILES=$(ls -1t "$PROJECT_ROOT/docs/adr"/*.md 2>/dev/null | head -3)
    if [ -n "$ADR_FILES" ]; then
        echo ""
        echo "🗂 RECENT DECISIONS:"
        while IFS= read -r f; do
            title=$(head -1 "$f" 2>/dev/null | sed 's/^# *//')
            bn=$(basename "$f" .md)
            echo "  → docs/adr/$bn — $title"
        done <<< "$ADR_FILES"
    fi
fi

# Project type detection
if [ -n "$PROJECT_ROOT" ]; then
    if [ -f "$PROJECT_ROOT/package.json" ]; then
        TYPE="Node.js"
        if grep -q "react-native" "$PROJECT_ROOT/package.json" 2>/dev/null; then
            TYPE="React Native"
        elif grep -q "\"next\"" "$PROJECT_ROOT/package.json" 2>/dev/null; then
            TYPE="Next.js"
        fi
        echo ""
        echo "📋 PROJECT TYPE: $TYPE"
    elif [ -f "$PROJECT_ROOT/Cargo.toml" ]; then
        echo ""
        echo "📋 PROJECT TYPE: Rust"
    elif [ -f "$PROJECT_ROOT/pyproject.toml" ] || [ -f "$PROJECT_ROOT/requirements.txt" ]; then
        echo ""
        echo "📋 PROJECT TYPE: Python"
    fi
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
