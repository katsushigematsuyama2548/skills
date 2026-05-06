---
name: verification-before-completion
description: |
  「完了しました」「修正しました」「テスト通りました」と claim する前に、fresh な検証エビデンスの取得を強制するゲートスキル。
  TRIGGER when: 「完了」「終わった」「fix した」「全部通る」「動いた」「いけました」と言いそうになった時 / commit 直前 / PR 作成直前 / ユーザーへの完了レポート出力直前 / subagent から `[completed]` を受け取った直後
  SKIP: 作業途中の進捗共有（「次は X やります」）、純粋な調査・質問への回答、設計議論
model: sonnet
execution: flexible
parallelization: none
---

## Iron Law

**NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE**

「完了した」「直した」「通る」と言う前に、必ず今この瞬間の出力を取って一致を照合する。記憶・古いログ・subagent の自己申告は **証拠ではない**。

## Gate Function（5 ステップ・順序厳守・スキップ禁止）

1. **IDENTIFY**：claim ごとに「何が証拠になるか」を先に書き出す（テスト出力 / linter / type check / build artifact / 実機の挙動 / VCS diff など）
2. **RUN**：その fresh コマンドを **今** 実行する。古いログ・前回の記憶・subagent report を流用しない
3. **READ**：出力を **full** で読む。要約・抜粋・末尾だけ、は禁止
4. **VERIFY**：claim と output を **1 行ずつ** 照合する。一致しない・曖昧なら claim を取り下げる
5. **THEN claim**：1〜4 が揃って初めて完了宣言を書く

1 つでも飛ばしたら Iron Law 違反。やり直す。

## Red Flags（書きたくなったら STOP）

- "should" / "probably" / "seems" / "たぶん" / "問題ないはず" / "おそらく動く"
- 検証前の満足表明（「いい感じ」「キレイになった」「スッキリした」）
- subagent の `[completed]` / "成功しました" をそのまま転記
- 「前に通ったから今も通るはず」
- 「diff 小さいから影響ない」

該当したら Gate Function を 1 から実行する。

## Common Failures（claim → 必要十分条件）

| Claim | Necessary & Sufficient Evidence |
|---|---|
| "Tests pass" | 全テストの fresh run 出力に "0 failures" / "OK" / 全緑が見える |
| "Linter clean" | 0 errors / 0 warnings（または許容ルールを明示） |
| "Type check OK" | 0 type errors の fresh 出力 |
| "Build success" | exit code 0 **かつ** 期待 artifact の存在確認 |
| "Bug fixed" | 元の repro が通らない fresh 確認（修正前ログとの差分） |
| "Refactor 安全" | 既存テスト全部緑 + 動作スナップショット一致 |

各 claim はこの右列が揃わない限り出さない。

## Agent Delegation Trap

subagent / Task / 並列エージェントの "成功しました" レポートは **未検証**。次を必須化：

1. `git status` / `git diff` で **実際のファイル変更** を自分の目で確認
2. fresh test / build / lint を **メイン側で再実行**
3. 期待 artifact / 状態の existence を直接確認
4. 不一致があれば subagent の claim を破棄して原因究明

`subagent-driven-development` とセットで使う。subagent の report を信用するな、actual state を信用せよ。

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "明らかだから検証不要" | "明らか" を信じた時に限ってバグる |
| "他のテストが通ってるから多分大丈夫" | "多分" は claim でなく希望観測 |
| "手動で目視したから OK" | 目視は fresh test の代替にならない |
| "Agent が完了って言ったから完了" | Agent report は仮説、検証で初めて事実 |
| "時間ない、後で確認" | 後で確認しないのが経験則。完了宣言が先に独り歩きする |
| "diff 小さいから安全" | 小 diff でも build 壊す。サイズと安全は無関係 |
| "前回通ったログがある" | 古いログは現在の状態を保証しない |

## Self-Review チェックリスト

完了宣言を書く直前に確認：

- [ ] claim ごとに証拠を IDENTIFY したか
- [ ] その証拠を **今** RUN したか（古いログでない）
- [ ] full output を READ したか（抜粋でない）
- [ ] claim と output を 1 行ずつ VERIFY したか
- [ ] subagent report を VCS diff / fresh run で再確認したか
- [ ] Red Flags の語彙を完了文に使っていないか

1 つでも未チェックなら完了宣言しない。

## Related Skills

- ペア：`subagent-driven-development`（subagent の report を受け取った直後に必ず本スキル）
- ペア：`test-driven-development`（"tests pass" claim の評価基準を共有）
- 呼ぶ：`investigate-context`（claim の「必要十分条件」を判断する規約 context が不足した時に depth=light で）
- 起動契機：commit / PR / レポート出力前の最終ゲート
