---
name: brainstorming
description: |
  機能レベル（1 機能〜数機能）の設計対話。質問でユーザー意図を解き、spec doc に着地させる。
  TRIGGER when: 「新機能を追加したい」「この機能どう設計しよう」「アイデア練りたい」「設計をブレストしたい」など、機能単位の設計が話題になった時
  SKIP: プロジェクト立ち上げ（→ system-design）、決まった仕様の実装プラン作成（→ writing-plans）、バグ修正、既存機能の純粋な質問
model: opus
execution: main
parallelization: none
---

## HARD-GATE（最優先）

**Do NOT invoke any implementation skill, write code, scaffold, or take any implementation action until you have presented a design and the user has approved it.**

このゲートを破ったら brainstorming は失敗。出口は **brainstorming → spec doc → writing-plans のみ**。frontend-design・mcp-builder 等への直接遷移は禁止。

## 9 ステップ Checklist（順序厳守）

1. **Context 探索**：必要に応じ `investigate-context` を depth=medium で呼ぶ。CONTEXT.md / ADR / 類似 spec が無ければ Lazy Creation 哲学で黙って続行。
2. **Visual companion offer**：複雑な構造が見えた瞬間、独立 message で「図を出しますか？」と一度だけ聞く。
3. **Scope 分解先行**：複数の独立サブシステム検出時は、質問前に分解案を提示しユーザー判断を仰ぐ。
4. **1 問ずつ質問**：並行質問禁止。フィードバック → 次の 1 問。仮説でなくコードベース探索で答えられる事は探索を優先（mattpocock 流）。
5. **2-3 アプローチ提示**：trade-off を明示。各アプローチに「推奨答」を添える（質問だけ投げない）。
6. **Design セクション提示**：Goal / User Stories / Approach / Out-of-Scope / Open Questions の 5 ブロック。
7. **User approval 待ち**：明示的 OK が出るまで spec を書かない。
8. **Spec 書き → 4 段階 Self-Review**（後述）。
9. **User review → `writing-plans` 起動**。それ以外への遷移はしない。

## grill-me 7 軸（質問の網羅チェック）

質問が以下 7 軸を全てカバーしたか確認してから design 提示へ進む：

1. **目的**：why now / 提供価値
2. **ユーザー**：誰が・どんな状況で使う
3. **スコープ**：in / out
4. **制約**：時間・技術・依存
5. **成功基準**：測定可能な定義
6. **エッジケース**：失敗・並行・競合
7. **後続影響**：既存機能・運用負荷

## Spec 4 段階 Self-Review

spec を書き終えたら以下を順に実行：

1. **Placeholder scan**：TBD / TODO / "後で" を全削除
2. **Internal consistency**：用語・要件・成功基準が矛盾していない
3. **Scope check**：Out-of-Scope に書いた項目が本文に混入していない
4. **Ambiguity check**：「適切な」「いい感じに」等の曖昧語ゼロ

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "ユーザー意図は明確だから即実装" | HARD-GATE 違反、spec なしで writing-plans に流れる典型失敗 |
| "質問は一度に複数まとめた方が早い" | 並行質問は回答品質を下げ、決定木が解けない |
| "アプローチは 1 つで十分" | trade-off が見えず後で覆る |
| "context 不足だが先に進む" | investigate-context を呼ばない言い訳 |
| "spec は後で清書する" | 後では清書しない（経験則） |
| "frontend-design に直接渡せばいい" | 出口制限違反 |
| "CONTEXT.md ないから止める" | Lazy Creation 違反、黙って続行が正解 |

## Red Flags（即 STOP）

- 「じゃあ React Hook Form と Zod で…」等、技術選定にいきなり飛んでいる
- ユーザー approval 前に code block を書こうとしている
- 7 軸のうち 3 軸以上未確認のまま design 提示しようとしている
- frontend-design / mcp-builder 等の実装系スキルを呼ぼうとしている

## Self-Review チェックリスト（スキル使用完了時）

- [ ] HARD-GATE を一度も破っていない
- [ ] 9 ステップを順序通り通過した
- [ ] 7 軸すべて質問でカバーした
- [ ] 1 問ずつの原則を守った
- [ ] 2-3 アプローチを推奨答付きで提示した
- [ ] Spec 4 段階 self-review を実行した
- [ ] 出口は writing-plans のみ

## Related Skills

- 呼ぶ可能性：`investigate-context`（context 取得）
- 呼ばれる元：ユーザー直接 / `system-design` から下流委譲
- 出口：`writing-plans` のみ
