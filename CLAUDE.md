# CLAUDE.md

このリポジトリは個人カスタム Claude Code スキルセット。
~/.claude/skills/ にシンボリックリンクされ、全プロジェクトで使われる。

## Installation

ローカル開発環境にスキルを反映するには:

```bash
bash scripts/install.sh
```

これで以下が ~/.claude/ にシンボリックリンクされる:
- skills/* → ~/.claude/skills/
- hooks/* → ~/.claude/hooks/
- activation-rules.json → ~/.claude/

## Architecture

スキルは `skills/` 以下に **フラット**に配置される（バケット分けなし）。

```
skills/<skill-name>/
├── SKILL.md           # 必須（frontmatter + 本文）
├── *.md               # 補助ドキュメント（SKILL.md が長くなった時に分離）
└── scripts/           # 決定論的処理が必要な場合のみ
```

ADR は `docs/adr/` に連番ファイルとして置く（mattpocock 流ミニマル形式、規約は下記参照）。

## 新しいスキルを追加するときの手順

1. `skills/<skill-name>/SKILL.md` を作成（後述「スキル開発規約」に従う）
2. `README.md` のスキル一覧に追加
3. `activation-rules.json` にトリガー登録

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
