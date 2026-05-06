---
name: investigate-context
description: |
  他スキルから呼ばれて、プロジェクトの context を semantic に収集して返すユーティリティ。
  TRIGGER when: 他スキル（brainstorming / writing-plans / code-review 等）が「いま必要な context」を求めた時
  SKIP: ユーザーへの直接応答には使わない、メイン会話では呼ばない
model: haiku
execution: subagent
parallelization: sectioning
---

## このスキルの目的

呼び出し元スキルに、**いま必要な context だけ** curated して返す。
主エージェントの context を汚さず、知識源を semantic に絞って読むユーティリティ。

**必ずサブエージェントとして実行**（メインで実行すると context が汚れる）。

## 入力

呼び出し元から以下を受け取る：

- `topic`: 何の context が欲しいか（短文）
- `depth`: heavy | medium | light
- `project_root`: プロジェクトルート絶対パス（任意、未指定なら cwd）

## ワークフロー by depth

### depth=light（500-1500 tokens）

1. `<root>/CLAUDE.md` の絶対ルールセクションを読む
2. `<root>/CONTEXT.md` があれば topic 関連の用語だけ抽出
3. topic に直接関連するファイル 1〜2 個だけを Read
4. 統合して返す

### depth=medium（1500-3000 tokens）

1. `<root>/CLAUDE.md` 全文を読む
2. `<root>/CONTEXT.md` から topic 関連用語を抽出
3. `<root>/.claude/knowledge/` から topic 関連ファイルを 2〜3 個 Read
4. `<root>/.claude/skills/` 配下の SKILL.md から topic 関連の trigger / SKIP を確認（PJ 個別スキルの存在把握、spec §2 原則 3）
5. `<root>/docs/adr/` から関連 ADR を 1〜3 個 Read
6. `<root>/memory/` から関連メモを Read
7. 統合して返す

### depth=heavy（3000-5000 tokens）── 並列実行

**parallelization: sectioning** を使う。4 つのサブにディスパッチ：

- Sub A: `CLAUDE.md` / `CONTEXT.md` / `README.md` から関連抽出
- Sub B: `.claude/knowledge/` 全 .md を semantic フィルタで関連抽出
- Sub C: `docs/adr/` + `.claude/skills/` から関連 ADR と PJ 個別スキルを抽出（spec §2 原則 3：PJ に入ったら `.claude/skills` を読む）
- Sub D: `memory/` + `docs/specs/` から関連メモ・類似 spec を読む

主は 4 結果を統合し curated context として呼び出し元に返す。

## 出力フォーマット

```markdown
# Context for: <topic>
**Depth:** heavy | medium | light

## 関連する絶対ルール
- ...

## 関連する用語
- 用語: 定義

## 関連する過去の決定
- ADR-XXXX: タイトル（要点）

## 関連する知識
- ファイル名: 抜粋（最大 200 文字）

## 関連する過去のメモ
- ...
```

## Lazy Creation 哲学（mattpocock 流）

- ファイルが存在しない場合は **flag せず黙って続行**
- "CONTEXT.md がない" 等の警告は出さない
- 探したが見つからない場合のみ「該当する context は見つかりませんでした」と一行返す（提案はしない）

## Token 制限の遵守

- 各 depth の上限を超えないよう、関連度低いものは切り捨て
- 抜粋は **最大 200 文字 / ファイル**
- 引用ではなく要約を優先

## サブエージェントへの渡し方（heavy mode 内部並列）

spec 11.5.4 準拠（詳細は `system-design/references/subagent-dispatch.md`）：

- メインが対象ファイル本文を抜粋して **全文ペーストでサブに渡す**（サブに Read させない）
- サブはセッション履歴を継承しない（独立 context）
- サブ間で通信させない（星型トポロジー）
- 各サブは「topic と関連する箇所だけ要約抽出」を指示
- 出力フォーマット標準化：`## 関連抽出 / ## 抜粋（最大 200 文字）/ ## 信頼度`
- 統合（Reduce）はメインが担当

## Red Flags（呼び出される時）

- メインから直接呼ばれていたら警告：「サブで実行されるべきです」
- ユーザー応答中に呼ばれていたら警告：「他スキルから呼ばれるべきです」
- depth が指定されていなければ medium をデフォルトにし、ログを残す

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "全部読んだ方が安心" | Lost in the Middle で逆効果 |
| "depth 判断は呼び出し元任せ" | 入力が来ない時は medium でデフォルト |
| "ファイルなければエラー出す" | mattpocock 流の Lazy 違反 |

## Related Skills

- 呼ばれる元：`brainstorming` / `system-design` / `writing-plans` / `code-review` / `wire-context` / `gc` ほか全スキル
- 呼ぶ可能性：なし（葉ノード）
