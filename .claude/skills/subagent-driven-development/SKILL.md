---
name: subagent-driven-development
description: |
  writing-plans の plan を実装フェーズに移す時に使う。
  TRIGGER when: 「plan を実行して」「この plan で実装して」「タスクを分配して進めて」「plan を流して」と発言があった時 / writing-plans の出力を持って実装フェーズに入る場面
  SKIP: plan が未完成（→ writing-plans）、単一タスクの即実装（→ test-driven-development を main で）、調査・設計フェーズ
model: sonnet
execution: orchestrator
parallelization: flexible
---

## HARD-GATE（冒頭・絶対）

以下を破ったら即やり直し：

1. **plan を Read する前にサブを起動しない**
2. **サブの `[completed]` を verification-before-completion なしに上に転送しない**
3. **サブにセッション履歴を継承させない**（星型トポロジー、ファイルも読ませない）

## 入力検証（サブ起動前に必ず）

- [ ] plan のファイルパスを受け取った
- [ ] plan を Read した
- [ ] plan に placeholder（`TBD` / `TODO` / `後で` / `...` / `など` / 「適切に」）が **ない**
- [ ] plan ヘッダに `REQUIRED SUB-SKILL: test-driven-development` と `verification-before-completion` が宣言されている
- [ ] File Structure 先行宣言が存在する

1 つでも違反 → `writing-plans` に差し戻し。plan で勝手に埋めない。

## 依存解析（並列化判断）

plan の File Structure を読み、タスクを以下に分類：

- **直列必須**：同一ファイルを編集する / 後続タスクが先行タスクの artifact 前提
- **並列可**：ファイル衝突なし・依存なし

並列化は `sectioning` で行うが、**ユーザーの明示承認**を取ってから。「速いから」だけで並列化しない（spec 11.5.8 オーバーヘッド）。デフォルトは逐次。

## サブへの context 構成（superpowers 流）

各サブに渡すもの **だけ**：

1. **該当タスクの全文ペースト**（plan 全文は渡さない）
2. **直接依存する設計部分**（File Structure の該当エントリ・型定義）
3. **規約抜粋**（CLAUDE.md / CONTEXT.md の該当行のみ、Lazy: 不在ならスキップ）
4. **REQUIRED SUB-SKILL 指示**：「test-driven-development を必ず通る」
5. **報告フォーマット指定**（下記）

サブに plan ファイルを Read させない。コントローラー（main）が組み立てる。

## サブ報告フォーマット（標準化・必須）

```
## Status
DONE / BLOCKED / FAILED

## 変更ファイル
- <絶対パス>: <1 行サマリ>

## 自己レビュー結果
- TDD 守った: yes/no（RED→GREEN の履歴）
- 既存テスト緑: yes/no（fresh run 出力の末尾）
- verification 走らせた: yes/no

## 残課題
（あれば箇条書き、なければ "なし"）
```

このフォーマット外の報告は **再依頼**。

## サブごとの review checkpoint（Agent Delegation Trap 対策）

各サブ完了後、main は `[completed]` を **そのまま信用しない**：

1. `git diff` / `git status` で **実際のファイル変更**を main の目で確認
2. fresh test を **main 側で再実行**（サブのログを流用しない）
3. `verification-before-completion` を起動し Gate Function 5 ステップ実行
4. 不一致なら claim を破棄 → 原因分析 → 再依頼

## 失敗ハンドリング

- BLOCKED / FAILED → `systematic-debugging` で原因分析
- リトライは **同じプロンプトで再起動しない**（同じ失敗を踏む）
- 原因に応じて：context 不足 → 追加 / モデル力不足 → 上位モデル / タスク過大 → 分割 / plan 不備 → ユーザーに escalate

## 完了 claim フロー

全タスク完了後：

1. main 自身が `verification-before-completion` を起動
2. Gate Function 5 ステップすべて PASS
3. 全 commit の diff を main で再確認
4. その後初めてユーザーに完了報告

## Red Flags（書きたくなったら STOP）

- サブの `[completed]` を verify せずユーザーに転送
- plan を読まずにサブ起動
- サブにセッション履歴 / plan 全文を継承
- placeholder 入りの plan で進める
- 「速いから」並列化（spec 11.5.8 違反）
- 並列サブが同じファイルを編集
- review checkpoint をスキップして次タスクへ

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "サブが [completed] と言ったから完了" | サブ report は仮説、verification で初めて事実 |
| "plan は流し読みで十分" | 流し読み = 入力検証スキップ = HARD-GATE 違反 |
| "サブ間で通信させた方が効率的" | 星型トポロジー違反、context 汚染と再現性喪失 |
| "並列化は速い" | 分割・統合・依存解析コストが上回る場面の方が多い |
| "review checkpoint は時間の無駄" | Agent Delegation Trap で後段で全壊する |
| "verification はサブで済んでるから main で要らない" | サブの自己申告は証拠ではない、fresh run が証拠 |

## Self-Review チェックリスト

各タスク完了時 / 全タスク完了時に確認：

- [ ] HARD-GATE 3 項目すべて守った
- [ ] plan の placeholder スキャン PASS
- [ ] 各サブに plan 全文を渡していない（該当タスクのみ）
- [ ] 各サブの報告がフォーマット準拠
- [ ] 各サブ完了後に git diff + fresh test + verification を実行
- [ ] 並列化したならユーザー承認を取った
- [ ] 完了報告前に main で verification-before-completion を起動
- [ ] Red Flags の語彙を完了文に使っていない

## Related Skills

- 前段：`writing-plans`（plan 作成元、REQUIRED SUB-SKILL 宣言を含む plan を出力）
- サブ内必須：`test-driven-development`（各タスクで RED→GREEN）
- ペア（必須）：`verification-before-completion`（サブ完了直後・全体完了直前）
- 失敗時：`systematic-debugging`（BLOCKED/FAILED の原因分析）
- context 補強：`investigate-context`（規約・ADR 抜粋が必要な時、Lazy）
