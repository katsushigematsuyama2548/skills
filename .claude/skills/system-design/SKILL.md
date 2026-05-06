---
name: system-design
description: |
  PRD レベル（プロジェクト立ち上げ・大規模アーキテクチャ決定）をユーザーと対話しながら設計し、spec doc に落とすスキル。
  TRIGGER when: 「新規プロジェクト立ち上げ」「アーキテクチャを決めたい」「PRD を書きたい」「システム全体を設計したい」と発言があった時
  SKIP: 1 機能の追加（→ brainstorming）、実装中の判断（→ test-driven-development / verification-before-completion）、ライブラリ選定だけの局所判断
model: opus
execution: main
parallelization: sectioning
---

## HARD-GATE

**spec doc 承認まで implementation skill 起動・コード生成・scaffold 禁止。違反したら破棄してやり直し。**

## 出口制限

`writing-plans` または `brainstorming`（機能粒度に降りる時）のみ。`tdd` / 直接実装は禁止。

## ワークフロー

### Phase 0: context 収集
`investigate-context` を depth=medium で呼ぶ。Lazy: 不在を flag しない。

### Phase 1: scope 分解先行
複数独立サブシステムが見えたら、詳細質問の前に「N プロジェクトに分けて今回は X」を提案・承認。

### Phase 2: heavy mode 4 視点 sectioning（重要論点時のみ）

**heavy 発火条件**：User Stories 5 件超 / Implementation Decisions 4 領域超 / 複数ステークホルダー / lock-in 決定あり。それ未満は Phase 3 に直行。

詳細手順は `see references/subagent-dispatch.md`（spec 11.5.4 準拠：全文ペースト・履歴非継承・星型・出力フォーマット標準化）。4 サブの観点：

- Sub A: ビジネス（誰の何を解く・成功指標）
- Sub B: ユーザー（User Stories 素材・主要フロー）
- Sub C: 技術（制約・lock-in・統合・非機能）
- Sub D: 運用（デプロイ・監視・コスト）

主は 4 結果を統合し矛盾と未決を一覧化。

### Phase 3: grill-me 質問（直列・1 つずつ）

- 既存 context から合成できる事は質問しない
- 1 つずつ・推奨答付き・依存決定が先
- ユーザーが **load-bearing reason 付きで拒否**したら ADR 記録を提案：「ADR に Considered / Rejected / Real trade-off で残しますか？」
- ADR が**常時適用すべき決定**（NativeWind 採用等）なら **CLAUDE.md にも要約 1 行**を提案（spec 6.6 Foundational ADR 二重化）

### Phase 3.5: Voting オプション（重要判断時のみ）

DB / 認証基盤 / 言語選定など Hard to reverse な選択は、3 サブで Voting：同タスクを並列投入 → 全員一致なら確度高い決定 / 不一致ならユーザーへ違いを提示。標準動作にしない（コスト高）。

### Phase 4: spec doc を書く

```
# <Project Name> Spec
## Problem / Solution / User Stories（LONG numbered）/ Implementation Decisions（アーキ形状のみ・ファイル名なし）/ Testing Decisions / Out of Scope
```

### Phase 5: spec review

**self-review 4 段階**（メイン）：placeholder scan / internal consistency / scope check / ambiguity check。

**重要 spec の場合は fresh subagent critique** オプション：別 subagent に spec をペーストし「4 段階で穴を探せ」と投げる。書いた当人と別 context で bias 排除（GateGuard 精神 +2.25）。

### Phase 6: 出口
承認後のみ `writing-plans` 起動、機能粒度なら `brainstorming` へ。

## コンフリクト検出

`docs/adr/` の決定と spec が矛盾したら明示フラグ：「ADR-NNNN と矛盾。新 ADR で上書きか、決定撤回か」。

## 合理化封じ

| 言い訳 | 実態 |
|---|---|
| "MVP だから粗くていい" | 粗い spec は粗い実装を生む |
| "急ぎなので質問減らす" | 急ぎほど Out of Scope が事故の元 |
| "scaffold して感触" | HARD-GATE 違反 |
| "ADR は重い" | 3 条件揃ったら省略不可 |
| "推奨答は誘導" | 推奨答なしはインタビュー |
| "self-review で十分、bias は気のせい" | 自分の出力を自分で読むと盲点が残る。重要 spec は fresh critique 必須 |

## Red Flags STOP

- 「とりあえず scaffold」/ User Stories 空 / 質問省略 / 沈黙を勝手に埋める / self-review 1 段階のみ / heavy 条件満たすのに sectioning スキップ

## Self-Review

- [ ] HARD-GATE / 出口制限明示
- [ ] heavy 条件で sectioning した（該当時）
- [ ] grill-me + 「インタビューするな」両立
- [ ] ADR 提案・Foundational なら CLAUDE.md 二重化提案
- [ ] spec 4 段階 self-review 完了、重要 spec は fresh critique も実施
- [ ] Token < 500 words

## Related Skills

- 呼ぶ：`investigate-context` / `writing-plans` / `brainstorming`
- 呼ばれる：ユーザー直接 / `newproject`
- references: `references/subagent-dispatch.md`（Phase 2 詳細手順）
