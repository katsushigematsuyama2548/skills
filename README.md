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

## スキル一覧

| スキル | 用途 |
|---|---|
| `writing-skills` | 他スキルの作成・改善（メタスキル） |
| `investigate-context` | 他スキルから呼ばれる context 収集ユーティリティ |
| `system-design` | PRD レベル（プロジェクト立ち上げ・大規模アーキテクチャ）の対話設計 |
| `brainstorming` | 機能レベル（1〜数機能）の対話設計、9 ステップ + grill-me 7 軸 |
| `writing-plans` | spec doc → 実装計画。No Placeholders + Bite-Sized step |
| `test-driven-development` | RED-GREEN-REFACTOR Iron Law、Vertical slices |
| `verification-before-completion` | 完了 claim 前の Gate Function 5 ステップ強制 |
| `code-review` | unified review（4 観点 sectioning：規約 / バグ / 簡素化 / アーキ） |
| `systematic-debugging` | 3 仮説の sectioning 並列検証で根本原因を特定 |
| `subagent-driven-development` | plan をタスクごとにサブ分配する orchestrator |
| `retro` | 気づいた瞬間に呼ぶ即時改善スキル |
| `wire-context` | リンク整合性監査・修復（4 軸 sectioning） |
| `gc` | usage.jsonl ベースの陳腐化検出、削除提案 PR |
| `caveman` | 圧縮通信モード（filler / 丁寧語を削る、technical accuracy 保持） |

## Templates

新規プロジェクト雛形（`templates/`）を `bash scripts/init-project.sh <pj-path>` で展開。

## 自動活性化

- SessionStart hook: スキル一覧 + 直近 ADR を ambient 注入
- UserPromptSubmit hook: activation-rules.json でプロンプトをマッチして注入
- PreToolUse hook: Skill 読み込み・ツール使用を `~/.claude/usage.jsonl` に記録（gc 連携）
- PostToolUse hook: Read で読んだファイルパスを `~/.claude/usage.jsonl` に記録

## Phase 計画

- ✅ Phase 1：基盤 + 7 スキル（writing-skills / investigate-context / system-design / brainstorming / writing-plans / TDD / verification）+ templates + 自動活性化インフラ
- ✅ Phase 2：品質 3 スキル（code-review / systematic-debugging / subagent-driven-development）
- ✅ Phase 3：進化 3 スキル（retro / wire-context / gc）+ usage.jsonl hooks (PreToolUse / PostToolUse)
- ✅ Phase 4：仕上げ（caveman + priority レベル正式化 + references/ 規約）— 14 スキル全実装完了
