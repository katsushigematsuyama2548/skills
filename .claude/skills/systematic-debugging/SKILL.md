---
name: systematic-debugging
description: |
  バグや予期しない挙動の根本原因を特定する時に使う。
  TRIGGER when: 「バグが出た」「動かない」「壊れた」「失敗してる」「予期しない挙動」「test が落ちる」「regression」「diagnose」「debug」と発言があった時 / 作業中に予期しない挙動に遭遇した時
  SKIP: 仕様変更による既知の動作差（→ test-driven-development で更新）、純粋な質問・調査・設計議論
model: sonnet
execution: orchestrator
parallelization: sectioning
---

## Iron Law

**NO FIX WITHOUT A REPRODUCED FAILURE FIRST**

再現できない症状は仮説を立てる前に再現可能化する。「ログだけ見て fix」「直感で修正」「再現せずに claim」は **即 STOP**。

## Disciplined Loop（5 Phase・順序厳守）

### Phase 1: Reproduce
失敗を **毎回** 再現できるコマンドまたはテストを作る。intermittent な場合は再現率を上げる条件（並行数・データサイズ・環境）を最小組合せで突き止める。再現できないまま次に進まない。

### Phase 2: Minimize
再現コードから無関係な部分を削り、最小再現に縮める。残った要素はすべて症状に寄与している前提で次の仮説立案に使う。

### Phase 3: Hypothesize（3 仮説必須）
**競合・独立** な 3 仮説 A / B / C を立てる。1 つで「たぶんこれ」と確信していても 2 つ追加する。仮説間に依存があるなら直列に並べ、独立な切り口で再構成する。各仮説は「X が原因で Y が起きる」と一文で書く。

### Phase 4: 並列検証（Sectioning）
3 サブエージェントに **星型トポロジー** でディスパッチ。サブ間で通信させない。各サブに渡すもの：

- 仮説の言い直し（一文）
- 最小再現コードの全文
- 検証方法の指示（検証コードを書ける場所・実行コマンド）
- 報告フォーマット（下記）

サブの出力フォーマット標準化：

```
## 仮説
<仮説の言い直し>

## 検証方法
<何を実行したか・どんな検証コードを書いたか>

## 結果
<実行出力 / ログ・full で>

## 結論
SUPPORTED / REFUTED / INCONCLUSIVE
```

### Phase 5: Verdict & Fix
主が 3 結果を統合し、**証拠ベース** で正解仮説を判定する。

- **1 つだけ SUPPORTED** → その仮説に基づき修正 plan を作る
- **複数 SUPPORTED** → 仮説が独立でなかった、Phase 3 に戻り切り口を再設計
- **全 REFUTED** → 症状の理解が間違っている、Phase 3 に戻り **新しい 3 仮説** を立てる。修正に進まない
- **INCONCLUSIVE 混在** → 検証方法が弱い、Phase 4 を再ディスパッチ

修正フェーズに入ったら `test-driven-development` を起動（再現テストが既に RED）。修正完了 claim の前に `verification-before-completion` を起動。

## Red Flags STOP

以下を考えたら **即 STOP** して Phase 1 に戻る：

- 「再現せずに修正案を出す」
- 「ログを見て直感で fix」
- 「テストが落ちたから関連箇所を適当に修正」
- 「verify せず『たぶん直った』と claim」
- 「1 仮説で十分だから並列はスキップ」
- 「3 仮説のうち 2 つは形式的に埋める」（=独立性のない仮説）

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "見れば分かる" | 見えてるのは症状、根本原因は別場所が経験則 |
| "ログで十分" | ログは事後の痕跡、再現できないと検証できない |
| "再現は時間かかる" | 再現に投資した時間は修正の精度で回収する。直感修正の thrashing の方が遅い |
| "1 仮説で十分" | 1 仮説は確証バイアスの温床。3 競合仮説で初めて消去法が効く |
| "並列は重い" | サブ並列は独立 context で動く、メインの context を汚さない方が安い |
| "とりあえず修正してみる" | 修正は仮説検証ではない。直ったように見えても再発する |

## REQUIRED Sub-Skill 連携

- 修正フェーズ突入時：`test-driven-development`（Phase 1 で作った再現テストが RED の状態で起動）
- 完了 claim 前：`verification-before-completion`（fresh な fix 確認を強制）
- context 不足時：`investigate-context`（CONTEXT.md / runbooks があれば semantic に取る、不在は flag しない）

## Self-Review チェックリスト

修正 plan を出す直前に確認：

- [ ] Phase 1 で再現コマンドが毎回 fail する状態を作った
- [ ] Phase 2 で最小再現に縮めた
- [ ] 3 仮説が **競合・独立** に書けている
- [ ] 3 サブを並列ディスパッチした（直列に試していない）
- [ ] 各サブ報告が標準フォーマットで揃っている
- [ ] Verdict が SUPPORTED 1 つに収束した（または Phase 3 に戻った）
- [ ] 全 REFUTED のとき修正に進まず仮説を立て直した
- [ ] 修正フェーズで `test-driven-development` を起動する宣言がある
- [ ] 完了 claim 前に `verification-before-completion` を起動する宣言がある

1 つでも未チェックなら修正 plan を出さない。

## Related Skills

- 呼ぶ側：`test-driven-development`（修正フェーズ）、`verification-before-completion`（完了前ゲート）、`investigate-context`（context 補強）
- 呼ばれる側：実装中・テスト中・運用中に予期しない挙動を踏んだ全スキルから
