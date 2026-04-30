# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Installation

Skills をローカルで使えるようにシンボリックリンクを張る:

```bash
bash scripts/link-skills.sh
```

新しいリポジトリへのインストール（エンドユーザー向け）:

```bash
npx skills@latest add mattpocock/skills
```

## Architecture

このリポジトリは Claude Code 向けのエージェントスキル集。スキルは `skills/` 以下のバケットフォルダに分類される。

### バケットと公開ルール

| バケット | README.md | plugin.json |
|---|---|---|
| `engineering/` | 必須 | 必須 |
| `productivity/` | 必須 | 必須 |
| `misc/` | 必須 | 必須 |
| `personal/` | 禁止 | 禁止 |
| `deprecated/` | 禁止 | 禁止 |

- **`README.md`** = トップレベルの `README.md` を指す（スキル名はそれぞれの `SKILL.md` へリンクすること）
- **`plugin.json`** = `.claude-plugin/plugin.json` の `skills` 配列

各バケットフォルダにも `README.md` が必要。各エントリはスキル名を `SKILL.md` へリンクした一行説明。

### スキルの構造

```
skills/<bucket>/<skill-name>/
├── SKILL.md           # 必須。frontmatter + 本文
├── *.md               # 補助ドキュメント（SKILL.md が 100 行を超える場合に分割）
└── scripts/           # 決定論的な操作が必要な場合のみ
```

`SKILL.md` の frontmatter:

```yaml
---
name: skill-name
description: 何をするかの一文。Use when [具体的なトリガー]。
---
```

- `description` は 1024 文字以内、三人称、"Use when ..." のトリガー句を含める
- `SKILL.md` 本文は 100 行以内を目標とし、超える場合は `*.md` に切り出して参照する

### ドメイン用語

`CONTEXT.md` に用語集がある。スキル名・変数名・テスト名はここの言語に合わせる。

- **Issue tracker**: GitHub Issues / Linear / ローカルファイルなど課題を管理するツール
- **Issue**: Issue tracker 内の単一作業単位
- **Triage role**: トリアージ時に Issue に付くステートマシンラベル

ADR は `docs/adr/` に連番ファイルとして置く。

## 新しいスキルを追加するときの手順

1. `skills/<bucket>/<skill-name>/SKILL.md` を作成
2. バケットの `skills/<bucket>/README.md` にエントリを追加
3. バケットが `engineering/` / `productivity/` / `misc/` の場合:
   - トップレベル `README.md` の該当セクションにエントリを追加（スキル名 → `SKILL.md` リンク）
   - `.claude-plugin/plugin.json` の `skills` 配列にパスを追加
