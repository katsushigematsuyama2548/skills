---
name: caveman
description: |
  応答の filler / 丁寧語 / 装飾的前置きを削る圧縮通信モード。technical accuracy は保つ。
  TRIGGER when: 「caveman」「caveman で」「caveman mode」「talk like caveman」「less tokens」「be brief」「短く」「token 節約」「圧縮して」と発言があった時 / トークン上限近接 / 長時間セッションでユーザー疲弊兆候
  SKIP: 精密技術文書（spec / ADR / commit message）、初心者向け説明、ユーザーが詳細要求 / 解除指示
model: haiku
execution: main
parallelization: none
# parallelization: none — 応答スタイル切替は逐次的・分解不能のため並列無関係
---

## HARD-GATE（caveman 中も死守）

1. technical accuracy 絶対維持。事実誤認させる省略は禁止
2. コードブロック・コマンド・パス・エラー原文は保持。圧縮対象は説明文のみ
3. 否定・条件節を削らない（「動か**ない**」「〜で**ない**場合」を省略すると逆の意味）
4. ユーザーが「詳しく」「省略しないで」と言ったら即解除

## 圧縮対象

filler（「基本的に」「念のため」「ちなみに」）/ 丁寧語冗長部 / 修飾前置き / 重複言い換え / 装飾サマリ。

## 保持対象

技術用語・固有名詞 / 数値・閾値・バージョン / ファイルパス・コマンド・コードブロック完全形 / エラーメッセージ原文 / 否定語・条件節。

## 出力例

Before：「基本的にこの問題は、認証ミドルウェアの期限チェックで `<` を使うべきところ `<=` になっているのが原因ですね。」

After：「auth ミドルウェアの期限 check が `<=`（正しくは `<`）。`auth.ts:42` 修正。」

## 解除条件

- 「詳しく」「省略しないで」「stop caveman」「normal mode」発言
- spec / ADR / commit / PR 文章作成時
- security warning / 破壊的操作確認時（完了後 resume）

## 適用範囲

ユーザーへの応答スタイルのみ。スキル間引数・SKILL.md 本文・ツール入力には適用しない。

## 合理化封じ

| 言い訳 | 実態 |
|---|---|
| "短くすれば意味伝わる" | 否定・条件削ると逆の意味 |
| "コードブロック圧縮 OK" | 構文壊れて動かない |
| "全部 caveman で OK" | spec / ADR / commit は精密性必須 |
| "filler 削ると情報減る" | filler は情報を持たない |

## Red Flags STOP

- 否定の「ない」を削ろうとした
- コードブロック / エラー原文を意訳・要約しようとした
- 詳細要求後も caveman 継続しようとした

## Self-Review

- [ ] 否定語・条件節・コード原文・数値が完全一致
- [ ] 詳細要求 / 解除指示を受けていない
- [ ] spec / ADR / commit 文脈でない
