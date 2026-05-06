---
name: code-review
description: |
  コード変更の品質を独立した目で確認したい時に使う。
  TRIGGER when: 「レビューして」「コードレビュー」「review please」「diff をチェック」「マージ前確認」「PR 作成直前」と発言があった時 / commit 直後の自己レビュー
  SKIP: 機械的フォーマット直し、テスト実装、リファクタ実行（→ refactoring 系）、純粋な質問・調査
model: opus
execution: orchestrator
parallelization: sectioning
---

## HARD-GATE（冒頭・必読）

**fresh な diff と規約 context を取得せずレビューを始めてはならない。**

- diff 全文（`git diff <base>..HEAD` ＋ `--name-only`）
- 規約 context（`investigate-context` を depth=heavy で呼ぶ。`CLAUDE.md` / `docs/adr/` / `.claude/knowledge/` を集約）

揃わずに開始したら違反、破棄してやり直す。

## 2 つの Mode

- **Diff Review**（標準）: PR / commit → diff 入力
- **Existing Code Diagnose**: diagnose / simplify / zoom-out 系 → 対象ファイル全文

HARD-GATE と 4 観点 A/B/C/D は両 mode 共通。詳細 `references/modes.md`（spec §3.1 unified）。

## 起動条件分岐

- **3 行以下 かつ 1 ファイル**：メイン直接判定（sectioning なし）
- それ以外：必ず 4 サブ並列

## ワークフロー

### Phase 0: 入力収集（オーケストレーター責務）

1. mode 判定（Diff Review / Existing Code Diagnose）
2. 入力収集（diff or 対象ファイル全文）→ **詳細は `references/modes.md`**
3. `investigate-context` を depth=heavy で呼び、規約 context を取得
4. 起動条件分岐を判定

### Phase 1: 4 観点並列ディスパッチ（sectioning）

各サブにファイルを Read させない。**メインが diff 全文 + 観点別ガイドライン + 規約抜粋をペーストして渡す**。サブはセッション履歴を継承しない（星型トポロジー）。

| Sub | 観点 | model |
|---|---|---|
| A | 規約準拠（CLAUDE.md / ADR / knowledge 違反） | opus |
| B | バグ・データ損失リスク（境界値 / null / トランザクション / 並行性 / セキュリティ） | opus |
| C | 冗長・簡素化機会（既存ヘルパ重複 / 過剰抽象 / dead code / 命名一貫性） | sonnet |
| D | アーキテクチャ・大局視点（結合度 / レイヤー違反 / 既存パターン整合） | opus |

各サブは以下の **標準フォーマット**で返す：

```
## Critical
- <file>:<line> — <issue> — <観点 tag>
## Important
- ...
## Minor
- ...
```

`file:line` 引用は必須。

### Phase 2: 統合（Reduce）

主が 4 結果を統合：

1. 重複指摘を 1 項目に merge し、観点 tag を併記（例：`[A+D]`）
2. **Critical / Important / Minor** に最終分類
3. **サブ間の判断不一致**は捨てず「Sub B は Critical 判定 / Sub C は Minor 判定」と明示残し
4. レビュー結論が既存 ADR と矛盾する場合は明示フラグ（暗黙上書き禁止）

### Phase 3: ユーザー提示

3 段分類 + 不一致 + ADR 矛盾フラグをそのまま出す。「全体的に良いです」等の要約 LGTM は禁止。

ユーザーが指摘を **load-bearing reason で却下**した（「これは X の理由でこのままにする」）場合、「ADR に Considered / Rejected で残しますか？」と提案（spec 6.4）。次回レビューで同じ指摘を繰り返さないため。

## GateGuard 精神

レビューは書いた当人と **別 context** で実行する（サブは fresh）。「自分が書いたから OK」「動いてるから OK」を構造的に防ぐのが本スキルの存在理由。

## Lazy Creation

規約 context（`CLAUDE.md` / `docs/adr/` / `knowledge/`）の不在は **flag せず**続行。

## Red Flags（STOP 条件）

考えたら即停止：

- diff だけ見てレビュー開始（規約 context 未取得）
- 「軽そうだから 4 観点省略」（3 行以下分岐に該当しない限り省略不可）
- 1 サブの結果だけで報告（統合をサボる）
- サブにファイル Read を許す（context 汚染）
- ADR と矛盾する結論を黙って通す

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "diff が短いから 1 観点で十分" | 短い diff ほどデータ損失バグが紛れる |
| "規約 context 取らずに常識で判定" | "常識" は書いた当人の盲点と同じ盲点 |
| "金曜なので軽くレビューだけ" | 軽レビューはレビューしないより危険（承認の重みがつく） |
| "自分が書いたから論点把握済み" | だから第三者の目が要る（GateGuard） |
| "サブ統合は時間ないので主観で要約" | 主観要約 = サブを呼ばないのと同じ |
| "ADR と少し違うが問題ない" | ADR 矛盾は明示フラグが必須、判定はユーザー |

## Self-Review チェックリスト

- [ ] HARD-GATE が冒頭にある
- [ ] description が TRIGGER/SKIP を含み、ワークフロー要約がない
- [ ] frontmatter 全フィールド埋まる（execution: orchestrator / parallelization: sectioning）
- [ ] 4 観点（A/B/C/D）のサブ仕様と model 指定が本文化されている
- [ ] サブ出力の標準フォーマット（Critical/Important/Minor + file:line）が明示
- [ ] 統合段階で重複 merge / 不一致明示 / ADR 矛盾フラグが本文化
- [ ] 起動条件分岐（3 行以下 → メイン直接）が本文化
- [ ] Lazy Creation を本文化
- [ ] 合理化封じ table がある
- [ ] 圧力シナリオ（金曜 18 時・PR 直前・"LGTM" 誘惑）で PASS
- [ ] Token 上限内（< 500 words）

## Related Skills

- 呼ぶ：`investigate-context`（depth=heavy で規約 context 集約）
- 呼ばれる元：ユーザー直接、`subagent-driven-development`（タスク完了直後）、`verification-before-completion`（完了 claim 直前）
