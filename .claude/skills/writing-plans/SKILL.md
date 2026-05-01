---
name: writing-plans
description: |
  spec doc を実装可能な詳細プランに落とし込む。bite-sized step + 完全コード例で「あとは TDD でいい感じに」を阻止する。
  TRIGGER when: spec doc 完成後にプランを書く / 実装計画を立てたい / 次のステップを決めたい / spec を渡されて手を動かす前
  SKIP: spec 未完成（→ brainstorming/system-design）、既にプランがあって実装中（→ TDD）
model: opus
execution: main
parallelization: none
---

## Iron Rule: NO PLACEHOLDERS

以下を plan に書いた瞬間、その plan は破棄してやり直し：

- `TBD` / `TODO` / `後で実装` / `適切なエラー処理` / `上と同じ` / `...` / `など`
- 「型は適切に」「テストは網羅的に」「ここに API 実装」のような抽象語
- step に**完全なコード例**がない

placeholder は「考えていない」のサイン。考えていない plan は実装できない。

## HARD-GATE: 入力検証

開始前に必ず確認：

- [ ] spec doc のファイルパスを受け取った
- [ ] spec を Read した
- [ ] spec に未確定箇所（"TBD"・空セクション・矛盾）がない

未確定なら **brainstorming / system-design に差し戻す**。plan で埋めようとしない。

技術選定・構造選定で **ユーザーが load-bearing reason で代替案を却下した時**は「ADR に Considered / Rejected で残しますか？」と提案（spec 6.4）。

## ワークフロー

### Phase 1: Plan Header（必須テンプレ）

```markdown
# <タイトル> Implementation Plan

> REQUIRED SUB-SKILL: test-driven-development（実装フェーズで必須）
> REQUIRED SUB-SKILL: verification-before-completion（完了主張の前に必須）

**Goal:** <1 文>
**Architecture:** <2-3 文>
**Tech Stack:** <列挙>
```

### Phase 2: File Structure 先行宣言

実装ステップに入る前に、**全ファイルの一覧と責任**を確定：

```
project/
├── path/to/file_a.ts    # 責任: ...
└── path/to/file_b.ts    # 責任: ...
```

責任が書けない = 設計が固まっていない → brainstorming に戻る。

### Phase 3: Bite-Sized Steps（1 ステップ 2-5 分）

最小単位は **「test 書く → fail 確認 → 実装 → pass 確認 → commit」**。各 step に：

1. 編集対象ファイルパス（絶対）
2. **完全なコード例**（diff or 全文、抜粋禁止）
3. 実行コマンドと期待出力
4. commit メッセージ

「API を実装」「エラー処理を追加」のような粒度は **必ず分解**。

### Phase 4: 3 段階 Self-Review

plan 完成時に順に実行：

1. **Spec Coverage Scan**: spec の各 requirement に対応 task があるかマッピング表で確認
2. **Placeholder Scan**: 上記禁止語を grep。1 件でもヒット → 該当 step を完全化
3. **Type Consistency**: 型・関数シグネチャ・ファイルパスが全 step で一致

## 出力

`docs/plans/YYYY-MM-DD-<slug>.md`（個人 PJ）/ プロジェクト規約があればそれに従う。

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "あとは TDD でいい感じに" | TDD に渡す材料がないだけ |
| "この粒度で十分伝わる" | 自分が今分かるだけ。実装エージェントは詰まる |
| "完全なコードは冗長" | 抜粋は placeholder と同罪 |
| "spec の曖昧さは plan で埋める" | 曖昧さは brainstorming に返す。plan で勝手に決めない |
| "ファイル構造は実装しながら決める" | 構造未定 = 設計未完。先行宣言なしは禁止 |
| "review 1 回でいい" | 3 段階各々が違う失敗を捕える |

## Red Flags（STOP）

- 「spec が長いから要点だけ拾う」
- 「step を 1 つにまとめた方がスマート」
- 「型は実装時に決まる」
- 「完了後にまとめて commit」

## Self-Review チェックリスト

- [ ] description が TRIGGER/SKIP のみ（ワークフロー要約なし）
- [ ] frontmatter 全フィールド埋まる
- [ ] Iron Rule / HARD-GATE が冒頭にある
- [ ] Plan header テンプレ（Goal/Architecture/Tech Stack/REQUIRED SUB-SKILL）を含む
- [ ] File Structure 先行宣言の指示がある
- [ ] Bite-Sized 5 ステップ最小単位を明示
- [ ] 3 段階 self-review（coverage/placeholder/type）を含む
- [ ] 合理化封じ table がある
- [ ] Token 上限（< 500 words 本文）以内

## Related Skills

- 呼ぶ：`investigate-context`（spec 周辺の context 収集 / Lazy: 不在を flag しない）
- 前段：`brainstorming` / `system-design`（spec doc 作成元）
- 後段：`test-driven-development` / `verification-before-completion`（plan 内で REQUIRED 宣言）
