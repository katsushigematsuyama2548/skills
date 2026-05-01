---
name: system-design
description: |
  PRD レベル（プロジェクト立ち上げ・大規模アーキテクチャ決定）をユーザーと対話しながら設計し、spec doc に落とすスキル。
  TRIGGER when: 「新規プロジェクト立ち上げ」「アーキテクチャを決めたい」「PRD を書きたい」「システム全体を設計したい」と発言があった時
  SKIP: 1 機能の追加（→ brainstorming）、実装中の判断（→ tdd / verification）、ライブラリ選定だけの局所判断
model: opus
execution: main
parallelization: sectioning
---

## HARD-GATE（冒頭・必読）

**ユーザーが spec doc を承認するまで、implementation skill 起動・コード生成・scaffold・ファイル作成（spec doc 自身を除く）を一切してはならない。**

違反したら破棄してやり直す。「軽く下書き」「とりあえず scaffold」も違反。

## 出口制限

このスキルから遷移してよい後継は以下のみ：

- `system-design` → spec doc 完成 → `writing-plans`
- `system-design` → 機能粒度に降りた → `brainstorming`

`tdd` / `frontend-design` / `mcp-builder` 等への直接遷移は **禁止**。

## ワークフロー

### Phase 0: context 収集（lazy）

`investigate-context` を depth=medium で呼ぶ。`CONTEXT.md` / `docs/adr/` / 既存 spec が無くても **flag せず** 続行。あれば再利用。

### Phase 1: scope 分解先行

ユーザー発話から複数の独立サブシステムが見えたら、詳細質問する前に「これを N プロジェクトに分けて、今回は X を扱う」を提案し、承認を取る。

### Phase 2: heavy mode 4 視点並列（sectioning）

論点が大きい時、サブエージェントを 4 つ並列ディスパッチし、各視点でリスク・前提・要件を抽出させる：

- Sub A: ビジネス視点（誰の何を解くか・成功指標）
- Sub B: ユーザー視点（User Stories の素材・主要フロー）
- Sub C: 技術視点（制約・lock-in・統合・非機能）
- Sub D: 運用視点（デプロイ・監視・コスト・誰が回すか）

主は 4 結果を統合し、矛盾と未決を一覧化する。

### Phase 3: grill-me 質問（直列・1 つずつ）

- 「インタビューするな」：既存 context から合成できる事は質問しない
- 残った未決のみ **1 つずつ** 質問する（並行質問禁止）
- 各質問に **推奨答** を添える（「私はこう考えるべきだと思う、根拠は X」）
- 決定木を順序付けてトレース（依存決定が先）
- ユーザーが提案を **load-bearing reason 付きで拒否**（=「これは X の理由でやらない」）した場合、`docs/adr/NNNN-slug.md` に「Considered / Rejected / Real trade-off」を記録するか確認する

### Phase 4: spec doc を書く

固定テンプレート（具体ファイル名は含めない・設計本質のみ）：

```
# <Project Name> Spec
## Problem
## Solution
## User Stories  (LONG numbered list, 1 つ 1 行)
## Implementation Decisions  (アーキテクチャ形状・統合パターン・lock-in、ファイル名なし)
## Testing Decisions
## Out of Scope  (明示的に除外する範囲)
```

### Phase 5: spec 4 段階 self-review

1. **placeholder scan**: TBD / TODO / "後で決める" / "適切な〜" を検索 → 残っていたら戻る
2. **internal consistency**: User Stories ↔ Implementation Decisions ↔ Out of Scope の食い違いがないか
3. **scope check**: Out of Scope に書いたものが他セクションで暗黙仕様化していないか
4. **ambiguity check**: 各文を 2 通り以上に解釈できないか

4 段階すべて PASS してからユーザーに提示。

### Phase 6: ユーザー承認 → 出口

承認後のみ `writing-plans` を起動、または機能粒度に降りるなら `brainstorming` に渡す。

## Red Flags（STOP 条件）

考えたら即停止：

- 「とりあえず React で scaffold」「ひとまず Hello World」
- User Stories / Out of Scope が空のまま Implementation Decisions を書く
- 「時間がないので質問は省略」
- ユーザーが沈黙した未決を主が勝手に埋める
- Spec self-review を 1 段階で済ませる

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "MVP だから粗くていい" | 粗い spec は粗い実装を生み、月曜に間に合わない |
| "ユーザーが急いでるので質問減らす" | 急ぎほど Out of Scope が事故の元 |
| "とりあえず scaffold して感触を見る" | HARD-GATE 違反、後戻り不能 |
| "User Stories は実装中に決まる" | 決まらない・既に書いた事を "仕様" にする |
| "ADR は重いから省略" | Hard to reverse + Real trade-off の 2 条件が立った時点で省略不可 |
| "推奨答を出すと誘導になる" | 推奨答なしの質問はインタビューに堕ちる |

## コンフリクト検出（既存 ADR との矛盾）

Phase 0 で読んだ `docs/adr/` の決定と、今回の spec の Implementation Decisions / Out of Scope が **矛盾するとき**、暗黙に上書きせず **明示フラグ**：

- 「ADR-NNNN（タイトル）と矛盾します。**新 ADR で上書き**するか、**この決定を撤回**するか確認させてください」
- ユーザー判断後、上書きなら新 ADR を作る、撤回なら spec を修正

矛盾を黙って通すのは禁止（後続スキルが古い ADR を信じて壊す）。

## Lazy Creation 哲学

`CONTEXT.md` / `docs/adr/` / 既存 spec の **不在を flag しない**。あれば使う、なければ続行。「○○がありません」と警告しない。

## Self-Review チェックリスト

- [ ] HARD-GATE が冒頭にある
- [ ] 出口制限を本文で明示した
- [ ] description が TRIGGER/SKIP を含み、ワークフロー要約がない
- [ ] frontmatter 全フィールド埋まる
- [ ] 合理化封じ table がある
- [ ] grill-me（1 つずつ・推奨答）と「インタビューするな」の両立を本文化した
- [ ] heavy mode の 4 視点並列を sectioning で記述した
- [ ] spec 4 段階 self-review を本文化した
- [ ] 圧力シナリオ（金曜 18 時・MVP 月曜・"React で作って"のみ）で PASS
- [ ] Token 上限内（< 500 words）

## Related Skills

- 呼ぶ可能性：`investigate-context`（context 収集）、`writing-plans`（承認後の後継）、`brainstorming`（機能粒度に降りる時）
- 呼ばれる元：ユーザー直接、`newproject`
