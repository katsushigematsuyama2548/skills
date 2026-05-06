---
name: test-driven-development
description: |
  プロダクトコードを書く前に必ず失敗テストを書かせる実装フェーズの Iron Law スキル。
  TRIGGER when: 実装に着手する / バグ修正する / writing-plans の plan を実行する / 「コード書いて」「実装して」「機能追加して」など、プロダクトコードを書こうとした時
  SKIP: 純粋な質問・調査、ドキュメント作成、リファクタリングだけ、設定ファイルや CI 編集
model: sonnet
execution: flexible
parallelization: none
---

## Iron Law

**NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST**

破ったら書いたコードは **削除**する（後述）。例外なし。

このスキルは `writing-plans` から **REQUIRED SUB-SKILL** として宣言される側。plan を実行する時は本スキルを必ず通る。

## RED-GREEN-REFACTOR ループ

1. **RED**：失敗するテストを 1 本書く。実行して fail を確認。fail メッセージを読む（=その理由を口頭で説明できる状態にする）
2. **GREEN**：その 1 本を通すための **最小**実装を書く。他のテストを通すコードを先回りで書かない
3. **REFACTOR**：GREEN 後にだけリファクタする。RED 中・実装途中のリファクタ禁止
4. 次のテストへ。1 本ずつ縦に進む

## Vertical Slices（水平禁止）

「全テストまとめ書き → 全実装まとめ書き」は **禁止**。1 機能完結の縦スライス（test→impl→refactor）を 1 ループで閉じる。複数テストをまとめて RED にしない。

## Delete Means Delete

テスト前にプロダクトコードを書いてしまったら **削除**する。以下も全部禁止：

- 「reference として残す」→ コメントアウトでも残さない
- 「テストを書いた後に適応させる」→ 適応は記憶バイアス、再生成しろ
- 「git stash に逃がす」→ stash も復元の温床

削除後、テストを書いてから **ゼロから書き直す**。

## Tests as Specs

テスト名は仕様文書になるように書く。`test_returns_empty_list_when_user_has_no_orders` のように、読めば挙動が分かる名前。`test_1` / `test_works` 禁止。

## Edge Case Discovery の論理

Tests-first だから、**実装前に edge case を発見できる**。実装してから書くテストは「自分が覚えている挙動」しか検証できない。空入力・null・境界値・並行性などをテスト先行で列挙する。

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "単純すぎてテスト不要" | 単純さは事後判断、テストの効果は予測できない |
| "後でテスト書く" | 後では書かない（経験則） |
| "既に手動テスト済" | 回帰検出できない、再現不能 |
| "スプリント末で削除は無駄" | 残すと次スプリントで loophole の根になる |
| "spirit は守ってるから letter は緩めて OK" | spirit を破ったら letter も即破る |
| "reference として keep" | reference は loophole の温床 |
| "テスト後で fix する" | RED を直視できないなら設計が間違ってる |
| "test-for-test の方が時間かかる" | 計測してない感想、tests-first は edge case 発見で逆に速い |

## Red Flags STOP

以下を考えたら **即 STOP** してテストに戻る：

- Code before test（コードを先に書いた）
- Test after implementation（実装後にテスト追加）
- Test passes immediately（実装が空でも通る = テストが弱い）
- Can't explain why test failed（fail 理由を言語化できない）
- 「動いてるから月曜までにテスト追加すればいい」

## Self-Review チェックリスト

実装フェーズ完了時に確認：

- [ ] 全プロダクトコードに対応する RED → GREEN の履歴がある
- [ ] テスト名が仕様として読める
- [ ] 縦スライスで進んだ（水平まとめ実装なし）
- [ ] 「先に書いてしまったコード」は削除済み（コメントアウトも残さない）
- [ ] リファクタは GREEN 後にのみ実施
- [ ] Red Flags に該当した瞬間に戻った記録がある

## Related Skills

- 呼ばれる側：`writing-plans`（REQUIRED SUB-SKILL として）
- 呼ぶ：`investigate-context`（既存テストパターン / 命名規約 / 類似 spec を curated 取得したい時に depth=light or medium で）
- 完了主張前：`verification-before-completion`
