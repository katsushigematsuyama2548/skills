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

出口は **brainstorming → spec doc → writing-plans のみ**。frontend-design・mcp-builder 等への直接遷移は禁止。

## 9 ステップ Checklist（順序厳守）

1. **Context 探索**：必要に応じ `investigate-context` を depth=medium で呼ぶ。CONTEXT.md / ADR / 類似 spec が無ければ Lazy で続行。
2. **Visual companion offer**：複雑な構造が見えた瞬間、独立 message で「図を出しますか？」と一度だけ。
3. **Scope 分解先行**：複数の独立サブシステム検出時は質問前に分解案を提示。
4. **1 問ずつ質問**：並行禁止。仮説でなくコードベース探索を優先（mattpocock 流）。**対話で出た専門用語は CONTEXT.md 追加候補としてストック**（spec 11.1）。
5. **2-3 アプローチ提示**：trade-off 明示・各案に推奨答付き。**重要 / Hard to reverse な判断（DB / 認証 / 言語等）は Voting オプション**（3 サブで同タスク並列、合意形成）。
6. **Design セクション提示**：Goal / User Stories / Approach / Out-of-Scope / Open Questions。
7. **User approval 待ち**：明示的 OK 前に spec を書かない。**load-bearing reason で却下されたら**「ADR に Considered / Rejected で残しますか？」と提案。**Foundational ADR**（常時適用）なら **CLAUDE.md 要約 1 行も提案**（spec 6.6）。
8. **Spec 書き → 4 段階 Self-Review**：placeholder scan / internal consistency / scope check / ambiguity check。**重要 spec は fresh subagent critique オプション**：別 subagent に spec をペーストして「4 段階で穴を探せ」と投げる（GateGuard 精神 +2.25）。
9. **User review → `writing-plans` 起動**。それ以外への遷移禁止。

ストックした CONTEXT.md 候補 / 提案された ADR は user review 時に「これも反映しますか？」と確認。

## grill-me 7 軸（質問の網羅）

目的 / ユーザー / スコープ / 制約 / 成功基準 / エッジケース / 後続影響。design 提示前に 7 軸カバー確認。

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "意図明確だから即実装" | HARD-GATE 違反、spec なしで writing-plans 流れる典型 |
| "並行質問の方が早い" | 回答品質を下げ決定木が解けない |
| "アプローチ 1 つで十分" | trade-off 不可視で後で覆る |
| "context 不足だが先に進む" | investigate-context スキップ言い訳 |
| "spec は後で清書" | 後では清書しない |
| "frontend-design に直接渡す" | 出口制限違反 |
| "CONTEXT.md ないから止める" | Lazy 違反、黙って続行 |
| "self-review で十分、bias は気のせい" | 自分の出力を自分で読むと盲点が残る。重要 spec は fresh critique 必須 |
| "ADR 提案は対話を遅らせる" | load-bearing reason の拒否は記録しないと将来再提案で同じ対話が起きる |

## Red Flags（即 STOP）

- 「じゃあ React Hook Form と Zod で…」等、技術選定にいきなり飛ぶ
- approval 前に code block を書こうとする
- 7 軸のうち 3 軸以上未確認のまま design 提示
- 重要判断で Voting も fresh critique もスキップ
- frontend-design / mcp-builder 等の実装系を呼ぼうとする

## Self-Review チェックリスト

- [ ] HARD-GATE を破っていない
- [ ] 9 ステップを順序通り通過
- [ ] 7 軸すべて質問でカバー
- [ ] 1 問ずつの原則を守った
- [ ] 2-3 アプローチを推奨答付きで提示、重要判断は Voting 検討
- [ ] CONTEXT.md 追加候補・ADR 提案・Foundational なら CLAUDE.md 二重化提案を user review 時に確認
- [ ] Spec 4 段階 self-review、重要 spec は fresh critique も実施
- [ ] 出口は writing-plans のみ
- [ ] Token < 500 words

## Related Skills

- 呼ぶ：`investigate-context`
- 呼ばれる：ユーザー直接 / `system-design` から下流委譲
- 出口：`writing-plans` のみ
