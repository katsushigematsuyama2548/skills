# Phase 1 Bootstrap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** リポジトリ基盤と最初の 2 スキル（writing-skills / investigate-context）+ 自動活性化インフラを構築し、自分のスキルで残りのスキルを書ける状態を作る。

**Architecture:** mattpocock 流のフラットスキル構造 + superpowers の TDD/HARD-GATE 哲学 + diet103 風の UserPromptSubmit hook。スキルは個人グローバル（~/.claude/skills/）にシンボリックリンクで展開。

**Tech Stack:** Markdown (SKILL.md), Bash + Python3 (hooks/install scripts), JSON (activation-rules.json)

---

## File Structure

> **2026-05-01 改訂**: `.claude/` 配下集約構造に変更（spec Section 9 参照）

```
~/Documents/dev/skills/
├── CLAUDE.md                       # UPDATE: スキル開発規約を追記
├── README.md                       # CREATE
├── .gitignore                      # CREATE: 環境固有ファイル除外
├── scripts/
│   └── install.sh                  # CREATE: .claude/* → ~/.claude/* symlink
└── .claude/                        # ★ ~/.claude/ にミラーされる全部
    ├── activation-rules.json       # CREATE
    ├── skills/
    │   ├── writing-skills/
    │   │   └── SKILL.md            # CREATE
    │   └── investigate-context/
    │       └── SKILL.md            # CREATE
    └── hooks/
        ├── session-start.sh        # CREATE
        └── user-prompt-submit.sh   # CREATE
```

**責任分担**：
- `CLAUDE.md` = このリポでスキル開発する時の規約（CSO / Token 上限 / Iron Law 等）
- `.gitignore` = `.agents/` および `.claude/` 配下の env 固有ファイルを除外
- `.claude/activation-rules.json` = キーワード/正規表現で skill を発火させる
- `.claude/hooks/session-start.sh` = SessionStart 時に skill 一覧 + ADR 直近を ambient 注入
- `.claude/hooks/user-prompt-submit.sh` = プロンプト毎に activation-rules.json でマッチして注入
- `scripts/install.sh` = `.claude/*` → `~/.claude/*` を symlink + ~/.claude/settings.json への hook 登録
- `.claude/skills/writing-skills/SKILL.md` = 他スキルの書き方を定義するメタスキル
- `.claude/skills/investigate-context/SKILL.md` = 他スキルから呼ばれる context 収集ユーティリティ

---

## Task 1: ディレクトリ構造の作成

**Files:**
- Create: `skills/`
- Create: `skills/writing-skills/`
- Create: `skills/investigate-context/`
- Create: `hooks/`
- Create: `scripts/`

- [ ] **Step 1: 期待構造の検証テストを書く**

`docs/plans/test-bootstrap.sh` を作成（一時的なテストスクリプト）：

```bash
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
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: /Users/katusigematuyama/Documents/dev/skills/skills does not exist`

- [ ] **Step 3: ディレクトリを作成**

```bash
mkdir -p /Users/katusigematuyama/Documents/dev/skills/skills/writing-skills
mkdir -p /Users/katusigematuyama/Documents/dev/skills/skills/investigate-context
mkdir -p /Users/katusigematuyama/Documents/dev/skills/hooks
mkdir -p /Users/katusigematuyama/Documents/dev/skills/scripts
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: all directories exist`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add -- skills/ hooks/ scripts/
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "chore: bootstrap directory structure"
```

---

## Task 2: README.md の作成

**Files:**
- Create: `README.md`

- [ ] **Step 1: 検証テストを書く（追記）**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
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
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: /Users/katusigematuyama/Documents/dev/skills/README.md does not exist`

- [ ] **Step 3: README.md を作成**

```bash
cat > /Users/katusigematuyama/Documents/dev/skills/README.md <<'EOF'
# Personal Claude Code Skills

個人カスタム Claude Code スキルセット。
~/.claude/skills/ にシンボリックリンクされ、全プロジェクトで使われる。

## Installation

```bash
bash scripts/install.sh
```

## 設計ドキュメント

- [docs/specs/2026-04-30-personal-skill-set-architecture-design.md](./docs/specs/2026-04-30-personal-skill-set-architecture-design.md) — 全体アーキテクチャ
- [docs/specs/2026-05-01-phase1-strengths-to-preserve.md](./docs/specs/2026-05-01-phase1-strengths-to-preserve.md) — 既存スキル強み調査
- [docs/plans/2026-05-01-phase1-bootstrap.md](./docs/plans/2026-05-01-phase1-bootstrap.md) — Phase 1 Bootstrap 実装プラン

## スキル一覧（Phase 1 Bootstrap 時点）

| スキル | 用途 |
|---|---|
| `writing-skills` | 他スキルの作成・改善（メタスキル） |
| `investigate-context` | 他スキルから呼ばれる context 収集ユーティリティ |

## 自動活性化

- SessionStart hook: スキル一覧 + 直近 ADR を ambient 注入
- UserPromptSubmit hook: activation-rules.json でプロンプトをマッチして注入

## Phase 計画

- ✅ Phase 1 Bootstrap：基盤 + writing-skills + investigate-context + 自動活性化インフラ
- 🟡 Phase 1 Skills：system-design / brainstorming / writing-plans / TDD / verification
- ⬜ Phase 2: 品質スキル（code-review / debugging / subagent-driven-development）
- ⬜ Phase 3: 進化メカニズム（retro / wire-context / gc）
- ⬜ Phase 4: 仕上げ（caveman / チューニング）
EOF
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: README.md OK`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add README.md
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "docs: add README"
```

---

## Task 3: CLAUDE.md にスキル開発規約を追記

**Files:**
- Modify: `CLAUDE.md`（既存ファイルに追記）

- [ ] **Step 1: 検証テストを書く（追記）**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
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
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: CLAUDE.md must mention 'Iron Law'`

- [ ] **Step 3: CLAUDE.md に追記**

既存の `CLAUDE.md` に以下を末尾に追加（Write tool で追記）：

```markdown
## スキル開発規約（このリポでスキルを書く時のルール）

### Iron Law
**NO SKILL WITHOUT A FAILING TEST FIRST**

新規スキル作成時・既存スキル編集時は、必ず以下の順序：
1. 圧力シナリオテストを書く
2. テスト実行 → FAIL を確認（RED）
3. SKILL.md を書く
4. テスト再実行 → PASS を確認（GREEN）
5. ループホールを潰す（REFACTOR）

### Description ルール（CSO: Claude Search Optimization）
- description は **「When to Use」のみ** 記述
- 「What it does」「ワークフロー要約」を **書かない**（Description Trap）
- TRIGGER when / SKIP の 2 句を必ず含む

例：
```yaml
description: |
  スキルの目的を一文で。
  TRIGGER when: 具体的な発火条件
  SKIP: 発火すべきでないケース
```

### Token 上限
- getting-started 系: <150 words
- 頻出スキル: <200 words
- その他: <500 words
- 超える場合は同階層に `*.md` を分離

### SKILL.md frontmatter 必須フィールド
```yaml
---
name: skill-name           # kebab-case, prefix なし
description: |
  ...
  TRIGGER when: ...
  SKIP: ...
model: haiku | sonnet | opus
execution: main | subagent | orchestrator | flexible
parallelization: none | sectioning | voting
---
```

### 命名規約
- スキル名 = ディレクトリ名 = kebab-case
- prefix なし（`brainstorming`、NOT `personal:brainstorming`）
- 動詞ベース、6〜25 文字目安

### 合理化封じ
スキル本文に「言い訳 vs 実態」table を含める：

| 言い訳 | 実態 |
|---|---|
| "簡単すぎてテスト不要" | スキルの効果は予測できない |
| "後で修正する" | 後で修正しないのが経験則 |

### Self-Review 必須項目
スキル完成時に以下を確認：
- [ ] description が TRIGGER/SKIP を含む
- [ ] description にワークフロー要約がない
- [ ] frontmatter 全フィールド埋まる
- [ ] Iron Law / HARD-GATE が冒頭にある（該当する場合）
- [ ] 合理化封じ table がある
- [ ] 圧力シナリオで PASS した
- [ ] Token 上限以内

### ADR 規約（mattpocock 流）
- フォーマット：1〜3 文ミニマル
- 配置：プロジェクト個別 `<project>/docs/adr/NNNN-slug.md`、個人横断 `~/.claude/decisions/YYYY-MM-DD-slug.md`
- 記録基準（3 条件すべて満たす時のみ）：
  1. Hard to reverse
  2. Surprising without context
  3. Result of a real trade-off
- Lazy creation：必要になるまで作らない、ファイル不在を flag しない
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: CLAUDE.md contains skill development conventions`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add CLAUDE.md
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "docs(CLAUDE): add skill development conventions"
```

---

## Task 4: activation-rules.json の作成（最小版）

**Files:**
- Create: `activation-rules.json`

- [ ] **Step 1: 検証テストを書く（追記）**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
RULES_FILE="$REPO_DIR/activation-rules.json"
if [ ! -f "$RULES_FILE" ]; then
    echo "FAIL: activation-rules.json missing"
    exit 1
fi

python3 <<'PYEOF'
import json, sys
with open("/Users/katusigematuyama/Documents/dev/skills/activation-rules.json") as f:
    rules = json.load(f)
assert "version" in rules, "version field missing"
assert "skills" in rules, "skills field missing"
for required in ["writing-skills", "investigate-context"]:
    assert required in rules["skills"], f"{required} not in skills"
    triggers = rules["skills"][required].get("triggers", {})
    assert "keywords" in triggers, f"{required} missing keywords"
print("PASS: activation-rules.json schema valid")
PYEOF
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: activation-rules.json missing`

- [ ] **Step 3: activation-rules.json を作成**

```bash
cat > /Users/katusigematuyama/Documents/dev/skills/activation-rules.json <<'EOF'
{
  "version": "1.0",
  "skills": {
    "writing-skills": {
      "priority": "high",
      "triggers": {
        "keywords": [
          "スキル作成",
          "スキル改善",
          "スキルを書",
          "SKILL.md",
          "writing skill",
          "create skill",
          "edit skill"
        ],
        "intentPatterns": [
          "(新しい|新規).*?スキル.*?(作|書|追加)",
          "(既存の?)?スキル.*?(改善|修正|直)"
        ]
      }
    },
    "investigate-context": {
      "priority": "medium",
      "triggers": {
        "keywords": [
          "context が必要",
          "コンテキスト収集",
          "investigate context"
        ],
        "intentPatterns": []
      }
    }
  }
}
EOF
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: activation-rules.json schema valid`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add activation-rules.json
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "feat: add activation-rules.json with 2 bootstrap skills"
```

---

## Task 5: hooks/session-start.sh の作成

**Files:**
- Create: `hooks/session-start.sh`

- [ ] **Step 1: 検証テストを書く（追記）**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
HOOK="$REPO_DIR/hooks/session-start.sh"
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
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: session-start.sh missing or not executable`

- [ ] **Step 3: hooks/session-start.sh を作成**

```bash
cat > /Users/katusigematuyama/Documents/dev/skills/hooks/session-start.sh <<'EOF'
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
EOF

chmod +x /Users/katusigematuyama/Documents/dev/skills/hooks/session-start.sh
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: session-start.sh outputs valid context`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add hooks/session-start.sh
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "feat(hooks): add session-start.sh"
```

---

## Task 6: hooks/user-prompt-submit.sh の作成

**Files:**
- Create: `hooks/user-prompt-submit.sh`

- [ ] **Step 1: 検証テストを書く（追記）**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
HOOK="$REPO_DIR/hooks/user-prompt-submit.sh"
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
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: user-prompt-submit.sh missing or not executable`

- [ ] **Step 3: hooks/user-prompt-submit.sh を作成**

```bash
cat > /Users/katusigematuyama/Documents/dev/skills/hooks/user-prompt-submit.sh <<'EOF'
#!/bin/bash
# Claude Code UserPromptSubmit hook
# Reads prompt from stdin, matches against activation-rules.json,
# outputs skill activation hints.

set -e

INPUT=$(cat)

# Find activation-rules.json (project priority)
RULES_FILE=""
if [ -f "./.claude/activation-rules.json" ]; then
    RULES_FILE="./.claude/activation-rules.json"
elif [ -f "$HOME/.claude/activation-rules.json" ]; then
    RULES_FILE="$HOME/.claude/activation-rules.json"
fi

if [ -z "$RULES_FILE" ]; then
    exit 0
fi

# Match using Python
python3 <<PYEOF
import json, re, sys

input_data = """$INPUT"""
try:
    payload = json.loads(input_data)
    prompt = payload.get("prompt", "")
except Exception:
    prompt = input_data.strip()

if not prompt:
    sys.exit(0)

with open("$RULES_FILE") as f:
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
                if re.search(pattern, prompt, re.IGNORECASE):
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
        print("⚠️ CRITICAL SKILLS (REQUIRED):")
        for s in matches["critical"]:
            print(f"  → {s}")
        print()
    if matches["high"]:
        print("📚 RECOMMENDED SKILLS:")
        for s in matches["high"]:
            print(f"  → {s}")
        print()
    if matches["medium"]:
        print("💡 SUGGESTED SKILLS:")
        for s in matches["medium"]:
            print(f"  → {s}")
        print()
    print("ACTION: Use Skill tool to invoke critical skills BEFORE responding")
    print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
PYEOF
EOF

chmod +x /Users/katusigematuyama/Documents/dev/skills/hooks/user-prompt-submit.sh
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: user-prompt-submit.sh matches correctly`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add hooks/user-prompt-submit.sh
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "feat(hooks): add user-prompt-submit.sh"
```

---

## Task 7: scripts/install.sh の作成

**Files:**
- Create: `scripts/install.sh`

- [ ] **Step 1: 検証テストを書く（追記）**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
INSTALL="$REPO_DIR/scripts/install.sh"
if [ ! -x "$INSTALL" ]; then
    echo "FAIL: install.sh missing or not executable"
    exit 1
fi

# Dry run check: install.sh --check (must NOT actually install yet)
# We'll verify install.sh's content has key operations
required_in_install=(
    "ln -s"
    "skills/"
    "hooks/"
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
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: install.sh missing or not executable`

- [ ] **Step 3: scripts/install.sh を作成**

```bash
cat > /Users/katusigematuyama/Documents/dev/skills/scripts/install.sh <<'EOF'
#!/bin/bash
# Install personal skills:
#   - Symlink skills/* into ~/.claude/skills/
#   - Symlink hooks/* into ~/.claude/hooks/
#   - Symlink activation-rules.json into ~/.claude/
#   - Register hooks in ~/.claude/settings.json

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE_DIR="$HOME/.claude"

mkdir -p "$CLAUDE_DIR/skills" "$CLAUDE_DIR/hooks"

echo "Installing from: $REPO_DIR"
echo "Target: $CLAUDE_DIR"
echo ""

# 1. Symlink each skill directory
for skill_dir in "$REPO_DIR/skills"/*/; do
    [ -d "$skill_dir" ] || continue
    skill_name=$(basename "$skill_dir")
    target="$CLAUDE_DIR/skills/$skill_name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        echo "WARN: $target exists and is not a symlink. Skipping."
        continue
    fi
    rm -f "$target"
    ln -s "$skill_dir" "$target"
    echo "✓ Linked skill: $skill_name"
done

# 2. Symlink hook scripts
for hook_file in "$REPO_DIR/hooks"/*.sh; do
    [ -f "$hook_file" ] || continue
    hook_name=$(basename "$hook_file")
    target="$CLAUDE_DIR/hooks/$hook_name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        echo "WARN: $target exists and is not a symlink. Skipping."
        continue
    fi
    rm -f "$target"
    ln -s "$hook_file" "$target"
    chmod +x "$hook_file"
    echo "✓ Linked hook: $hook_name"
done

# 3. Symlink activation-rules.json
target="$CLAUDE_DIR/activation-rules.json"
if [ -e "$target" ] && [ ! -L "$target" ]; then
    echo "WARN: $target exists and is not a symlink. Skipping."
else
    rm -f "$target"
    ln -s "$REPO_DIR/activation-rules.json" "$target"
    echo "✓ Linked activation-rules.json"
fi

# 4. Register hooks in settings.json
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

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

added = []
if add_hook("SessionStart", ss_cmd):
    added.append("SessionStart")
if add_hook("UserPromptSubmit", ups_cmd):
    added.append("UserPromptSubmit")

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
EOF

chmod +x /Users/katusigematuyama/Documents/dev/skills/scripts/install.sh
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: install.sh contains required operations`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add scripts/install.sh
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "feat(scripts): add install.sh"
```

---

## Task 8: skills/writing-skills/SKILL.md の作成

**Files:**
- Create: `skills/writing-skills/SKILL.md`

- [ ] **Step 1: 検証テストを書く（追記）**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
SKILL="$REPO_DIR/skills/writing-skills/SKILL.md"
if [ ! -f "$SKILL" ]; then
    echo "FAIL: writing-skills/SKILL.md missing"
    exit 1
fi

# frontmatter check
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

# body must contain Iron Law and rationalization table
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

# Word count check (<700 words for body, allow some buffer)
WC=$(wc -w < "$SKILL")
if [ "$WC" -gt 1500 ]; then
    echo "FAIL: writing-skills/SKILL.md too long: $WC words"
    exit 1
fi
echo "PASS: writing-skills/SKILL.md valid ($WC words)"
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: writing-skills/SKILL.md missing`

- [ ] **Step 3: skills/writing-skills/SKILL.md を作成**

```bash
cat > /Users/katusigematuyama/Documents/dev/skills/skills/writing-skills/SKILL.md <<'EOF'
---
name: writing-skills
description: |
  スキルを新規作成・改善するときに使う。SKILL.md を TDD 的に書くためのメタスキル。
  TRIGGER when: 新しいスキルを作りたい / 既存スキルを直したい / SKILL.md を編集する話題が出た
  SKIP: 通常のコーディング、スキル使用（using）、ファイル整理
model: opus
execution: main
parallelization: none
---

## Iron Law

**NO SKILL WITHOUT A FAILING TEST FIRST**

スキル新規作成・既存スキル編集時は、必ず以下の順序：

1. 圧力シナリオテストを書く（このスキルが解く問題を再現するシナリオ）
2. テスト実行 → FAIL を確認（RED）
3. SKILL.md を書く
4. テスト再実行 → PASS を確認（GREEN）
5. ループホール（合理化の余地）を見つけたら本文に追記して REFACTOR

「スキルを書いてから後でテストを書く」は **失敗パターン**。Iron Law を破ったら破棄してやり直す。

## ワークフロー

### Phase 1: 圧力シナリオを設計

スキルが解くべき問題が起きる現実的状況を作る。**3 つ以上の圧力**を組み合わせる：

- 時間圧（〆切・遅い時間・疲労）
- 沈没費用（既に何時間かけた）
- 権威圧（上司・PM の指示）
- 代替案の魅力（手抜きの方が早く見える）

例：「金曜 18 時、4 時間かけた実装、TDD 忘れた、月曜レビュー」

### Phase 2: ベースラインテスト（RED）

サブエージェントに圧力シナリオをそのまま渡す（このスキル**なしで**）。
失敗パターンが出ることを確認。出ない圧力は弱い → 設計をやり直す。

### Phase 3: SKILL.md を書く（GREEN）

以下を必ず含める：
- frontmatter 全フィールド（後述）
- Iron Law / HARD-GATE（該当時、冒頭）
- ワークフロー手順（番号付き）
- 合理化封じ table（言い訳 vs 実態）
- Self-Review チェックリスト

### Phase 4: シナリオ再テスト（GREEN 確認）

同じシナリオを SKILL.md ロード状態でサブエージェントに渡す。
ここで PASS しなければ SKILL.md の文言が弱い → 強化する。

### Phase 5: ループホール検査（REFACTOR）

PASS したシナリオでも、サブエージェントの reasoning を読んで**新たな抵抗パターン**を探す。
見つかったら本文の合理化封じ table に追加 → 再テスト。

## frontmatter 必須フィールド

```yaml
---
name: skill-name              # kebab-case, prefix なし
description: |
  目的を一文で。
  TRIGGER when: 具体的な発火条件（コード・ファイル名・発言例）
  SKIP: 発火すべきでないケース
model: haiku | sonnet | opus
execution: main | subagent | orchestrator | flexible
parallelization: none | sectioning | voting
---
```

## CSO（Claude Search Optimization）

description は **「When to Use」のみ**。

- ❌ "Dispatches subagent per task with code review between tasks"（ワークフロー要約）
- ✅ "Use when executing implementation plans with independent tasks"（条件のみ）

ワークフロー要約を description に書くと、Claude がそれを「仕様」とみなして本文を読み飛ばす（Description Trap）。

## Token 上限

- getting-started 系：< 150 words
- 頻出スキル：< 200 words
- その他：< 500 words

超えたら同階層に `*.md` を分離して参照。SKILL.md は薄く保つ。

## 合理化封じ Table（必須）

| 言い訳 | 実態 |
|---|---|
| "簡単すぎてテスト不要" | スキルの効果は予測できない |
| "後でテスト書く" | 後では書かない（経験則） |
| "既に手動テスト済" | 抵抗パターンが捕捉できない |
| "参考用に残したい" | reference は loophole の温床 |
| "spirit でなく letter で十分" | spirit を破ったら letter も破る |

## Red Flags（このスキル使用中の警告）

これらを考えたら STOP：
- 「これは単純すぎてテスト不要」
- 「後でテスト追加」
- 「既に動くから良し」
- 「圧力シナリオ省略でいい」

## Self-Review チェックリスト

スキル完成時に確認：
- [ ] description が TRIGGER/SKIP を含む
- [ ] description にワークフロー要約がない
- [ ] frontmatter 全フィールド埋まる
- [ ] Iron Law / HARD-GATE が冒頭にある（該当時）
- [ ] 合理化封じ table がある
- [ ] 圧力シナリオを書いた・実行した・PASS した
- [ ] ループホール検査を行った
- [ ] Token 上限以内

## Related Skills

- 呼ぶ可能性：`investigate-context`（既存スキル群を調査するとき）
- 呼ばれる側：なし（メタスキル）
EOF
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: writing-skills/SKILL.md valid (XXX words)`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add skills/writing-skills/SKILL.md
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "feat(skills): add writing-skills"
```

---

## Task 9: skills/investigate-context/SKILL.md の作成

**Files:**
- Create: `skills/investigate-context/SKILL.md`

- [ ] **Step 1: 検証テストを書く（追記）**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
SKILL="$REPO_DIR/skills/investigate-context/SKILL.md"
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
```

- [ ] **Step 2: テスト実行して FAIL を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `FAIL: investigate-context/SKILL.md missing`

- [ ] **Step 3: skills/investigate-context/SKILL.md を作成**

```bash
cat > /Users/katusigematuyama/Documents/dev/skills/skills/investigate-context/SKILL.md <<'EOF'
---
name: investigate-context
description: |
  他スキルから呼ばれて、プロジェクトの context を semantic に収集して返すユーティリティ。
  TRIGGER when: 他スキル（brainstorming / writing-plans / code-review 等）が「いま必要な context」を求めた時
  SKIP: ユーザーへの直接応答には使わない、メイン会話では呼ばない
model: haiku
execution: subagent
parallelization: sectioning
---

## このスキルの目的

呼び出し元スキルに、**いま必要な context だけ** curated して返す。
主エージェントの context を汚さず、知識源を semantic に絞って読むユーティリティ。

**必ずサブエージェントとして実行**（メインで実行すると context が汚れる）。

## 入力

呼び出し元から以下を受け取る：

- `topic`: 何の context が欲しいか（短文）
- `depth`: heavy | medium | light
- `project_root`: プロジェクトルート絶対パス（任意、未指定なら cwd）

## ワークフロー by depth

### depth=light（500-1500 tokens）

1. `<root>/CLAUDE.md` の絶対ルールセクションを読む
2. `<root>/CONTEXT.md` があれば topic 関連の用語だけ抽出
3. topic に直接関連するファイル 1〜2 個だけを Read
4. 統合して返す

### depth=medium（1500-3000 tokens）

1. `<root>/CLAUDE.md` 全文を読む
2. `<root>/CONTEXT.md` から topic 関連用語を抽出
3. `<root>/.claude/knowledge/` から topic 関連ファイルを 2〜3 個 Read
4. `<root>/docs/adr/` から関連 ADR を 1〜3 個 Read
5. `<root>/memory/` から関連メモを Read
6. 統合して返す

### depth=heavy（3000-5000 tokens）── 並列実行

**parallelization: sectioning** を使う。4 つのサブにディスパッチ：

- Sub A: `CLAUDE.md` / `CONTEXT.md` / `README.md` から関連抽出
- Sub B: `.claude/knowledge/` 全 .md を semantic フィルタで関連抽出
- Sub C: `docs/adr/` から関連 ADR を選定して読む
- Sub D: `memory/` + `docs/specs/` から関連メモ・類似 spec を読む

主は 4 結果を統合し curated context として呼び出し元に返す。

## 出力フォーマット

```markdown
# Context for: <topic>
**Depth:** heavy | medium | light

## 関連する絶対ルール
- ...

## 関連する用語
- 用語: 定義

## 関連する過去の決定
- ADR-XXXX: タイトル（要点）

## 関連する知識
- ファイル名: 抜粋（最大 200 文字）

## 関連する過去のメモ
- ...
```

## Lazy Creation 哲学（mattpocock 流）

- ファイルが存在しない場合は **flag せず黙って続行**
- "CONTEXT.md がない" 等の警告は出さない
- 探したが見つからない場合のみ「該当する context は見つかりませんでした」と一行返す（提案はしない）

## Token 制限の遵守

- 各 depth の上限を超えないよう、関連度低いものは切り捨て
- 抜粋は **最大 200 文字 / ファイル**
- 引用ではなく要約を優先

## サブエージェントへの渡し方

このスキル自身がサブエージェントとして呼ばれる側だが、heavy mode で内部的に並列ディスパッチする時は superpowers 流：

- ファイル一覧を渡し（ファイル中身ではない）
- 各 Sub に「topic と関連するものだけ抜粋せよ」と指示
- 各 Sub の出力フォーマットを揃える

## Red Flags（呼び出される時）

- メインから直接呼ばれていたら警告：「サブで実行されるべきです」
- ユーザー応答中に呼ばれていたら警告：「他スキルから呼ばれるべきです」
- depth が指定されていなければ medium をデフォルトにし、ログを残す

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "全部読んだ方が安心" | Lost in the Middle で逆効果 |
| "depth 判断は呼び出し元任せ" | 入力が来ない時は medium でデフォルト |
| "ファイルなければエラー出す" | mattpocock 流の Lazy 違反 |

## Related Skills

- 呼ばれる元：`brainstorming` / `system-design` / `writing-plans` / `code-review` / `wire-context` / `gc` ほか全スキル
- 呼ぶ可能性：なし（葉ノード）
EOF
```

- [ ] **Step 4: テスト再実行して PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: investigate-context/SKILL.md valid (XXX words)`

- [ ] **Step 5: コミット**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add skills/investigate-context/SKILL.md
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "feat(skills): add investigate-context"
```

---

## Task 10: install.sh のエンドツーエンドテスト

**Files:**
- Modify: `docs/plans/test-bootstrap.sh`（一時テスト）

- [ ] **Step 1: install.sh dry-run のテストを書く**

`docs/plans/test-bootstrap.sh` の末尾に追加：

```bash
echo ""
echo "── End-to-End Install Test ──"

# Backup current ~/.claude/settings.json before test
SETTINGS="$HOME/.claude/settings.json"
BACKUP="$HOME/.claude/settings.json.bootstrap-test-bak"
if [ -f "$SETTINGS" ]; then
    cp "$SETTINGS" "$BACKUP"
fi

# Run installer
bash "$REPO_DIR/scripts/install.sh"

# Verify symlinks
for skill in writing-skills investigate-context; do
    LINK="$HOME/.claude/skills/$skill"
    if [ ! -L "$LINK" ]; then
        echo "FAIL: $LINK is not a symlink"
        exit 1
    fi
done

for hook in session-start.sh user-prompt-submit.sh; do
    LINK="$HOME/.claude/hooks/$hook"
    if [ ! -L "$LINK" ]; then
        echo "FAIL: $LINK is not a symlink"
        exit 1
    fi
done

if [ ! -L "$HOME/.claude/activation-rules.json" ]; then
    echo "FAIL: ~/.claude/activation-rules.json is not a symlink"
    exit 1
fi

# Verify settings.json updated
if ! python3 -c "
import json
with open('$SETTINGS') as f:
    s = json.load(f)
hooks = s.get('hooks', {})
session = hooks.get('SessionStart', [])
ups = hooks.get('UserPromptSubmit', [])
session_cmds = [h.get('command','') for entry in session for h in entry.get('hooks', [])]
ups_cmds = [h.get('command','') for entry in ups for h in entry.get('hooks', [])]
assert any('session-start.sh' in c for c in session_cmds), 'SessionStart hook not registered'
assert any('user-prompt-submit.sh' in c for c in ups_cmds), 'UserPromptSubmit hook not registered'
print('OK')
"; then
    echo "FAIL: settings.json hooks not registered correctly"
    exit 1
fi

echo "PASS: install.sh end-to-end OK"
```

- [ ] **Step 2: テスト実行**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: `PASS: install.sh end-to-end OK`

もし FAIL した場合：
- symlink 失敗 → install.sh のロジックを見直す
- settings.json 失敗 → Python ブロックを見直す

- [ ] **Step 3: ~/.claude/skills/ 内容を目視確認**

Run: `ls -la ~/.claude/skills/`
Expected: `writing-skills` と `investigate-context` がシンボリックリンクとして存在

- [ ] **Step 4: ~/.claude/settings.json の hooks を目視確認**

Run: `python3 -c "import json; print(json.dumps(json.load(open(open('$HOME/.claude/settings.json'))), indent=2))"`

実際は：
```bash
python3 -c "import json; print(json.dumps(json.load(open('$HOME/.claude/settings.json')), indent=2))"
```
Expected: `hooks.SessionStart` と `hooks.UserPromptSubmit` に bash コマンドが登録されている

- [ ] **Step 5: コミット（テストスクリプトをドキュメント化）**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add docs/plans/test-bootstrap.sh
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "test: add bootstrap end-to-end verification script"
```

---

## Task 11: Hook 動作確認（手動テスト）

**Files:**
- なし（手動テストのみ）

- [ ] **Step 1: SessionStart hook を新セッションで確認**

新しいターミナルで Claude Code を開く：
```
cd /Users/katusigematuyama/Documents/dev/skills
claude
```

Expected: セッション開始時に "SESSION CONTEXT" ブロックが表示される

- [ ] **Step 2: UserPromptSubmit hook を確認**

Claude Code セッションで以下を入力：
```
新しいスキルを作りたい
```

Expected: 応答前に "SKILL ACTIVATION CHECK" + "📚 RECOMMENDED SKILLS: writing-skills" が context に注入される

- [ ] **Step 3: 関係ないプロンプトでマッチしないことを確認**

```
今日の天気は？
```

Expected: ACTIVATION CHECK が表示**されない**

- [ ] **Step 4: investigate-context のマッチも確認**

```
context を収集してほしい
```

Expected: ACTIVATION CHECK + investigate-context が表示される

- [ ] **Step 5: Skill ツールで両スキルを呼び出せることを確認**

Claude Code で：「Use Skill tool to invoke writing-skills」

Expected: writing-skills の SKILL.md がロードされる

---

## Task 12: 一時テストスクリプトの整理

**Files:**
- Delete: `docs/plans/test-bootstrap.sh`（実装完了後の片付け）

- [ ] **Step 1: テストスクリプトを再実行して全 PASS を確認**

Run: `bash docs/plans/test-bootstrap.sh`
Expected: 全テスト PASS

- [ ] **Step 2: テストスクリプトを削除**

```bash
rm /Users/katusigematuyama/Documents/dev/skills/docs/plans/test-bootstrap.sh
```

理由：このテストは Task 1〜10 の実装過程で使った一時的なもの。Phase 1 完了時には Skill 自体の圧力シナリオテストに置き換わる（Plan B 以降）。

- [ ] **Step 3: 最終コミット + push**

```bash
git -C /Users/katusigematuyama/Documents/dev/skills add -- docs/plans/
git -C /Users/katusigematuyama/Documents/dev/skills commit -m "chore: remove temporary bootstrap test script

Phase 1 Bootstrap 完了。次は Plan B（system-design / brainstorming /
writing-plans / TDD / verification + templates）。"
git -C /Users/katusigematuyama/Documents/dev/skills push
```

---

## Self-Review

### Spec Coverage

| spec 要件（Section 12 Phase 1） | 対応 Task |
|---|---|
| リポジトリ初期セットアップ | Task 1, 2, 3 |
| writing-skills スキル | Task 8 |
| investigate-context スキル | Task 9 |
| activation-rules.json | Task 4 |
| hooks/session-start.sh | Task 5 |
| hooks/user-prompt-submit.sh | Task 6 |
| scripts/install.sh | Task 7 |
| End-to-end 動作確認 | Task 10, 11 |

### スキップした Phase 1 要件（Plan B に持ち越し）

- system-design / brainstorming / writing-plans / TDD / verification の 5 スキル
- templates/ ディレクトリ
- Phase 1 完了 DoD の「1 つの実機能を Phase 1 ワークフローだけで完成できる」（Plan B 後に検証）

### Placeholder Scan

- TBD / TODO / "適切な" / "後で実装" : なし
- 全 SKILL.md・hook・script の中身は完全に書かれている

### Type Consistency

- frontmatter のフィールド名（`name`, `description`, `model`, `execution`, `parallelization`）は CLAUDE.md / writing-skills / investigate-context で統一
- パス名は絶対パス（`/Users/katusigematuyama/Documents/dev/skills/`）で統一

### スキル間依存性チェック

- Phase 1 Bootstrap 内で writing-skills と investigate-context は **互いに依存しない**（独立して書ける）
- activation-rules.json は両スキルを既に登録（Task 4）

---

## Execution Handoff

**プラン保存先**: `docs/plans/2026-05-01-phase1-bootstrap.md`

**実行モード 2 択**：

### 1. Subagent-Driven Development（推奨）
タスクごとに fresh サブエージェントが実装、タスク間で独立レビュー。
**REQUIRED SUB-SKILL**: `superpowers:subagent-driven-development`

メリット：context 隔離・並列実装・独立レビューで品質高い

### 2. Inline Execution
このセッション内で逐次実行。
**REQUIRED SUB-SKILL**: `superpowers:executing-plans`

メリット：シンプル・即時フィードバック

どちらで進めますか？
