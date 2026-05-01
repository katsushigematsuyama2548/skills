---
name: retro
description: |
  気づいた瞬間に呼んで、改善を ~/.claude/ または プロジェクト .claude/ に反映する提案を出すスキル。
  TRIGGER when: 「あ、毎回失敗してる」「これ毎回手作業」「retro やろう」「振り返ろう」「気づきあった」「こうすればよかった」「同じ間違い繰り返してる」と発言があった時 / agent が同じ失敗を 2 回踏んだ自覚をした時
  SKIP: 作業中で気づきだけ残したい（メモして現タスク完了後に呼ぶ）、純粋なバグ修正（→ systematic-debugging）、新機能設計（→ brainstorming / system-design）
model: sonnet
execution: main
parallelization: none
---

## HARD-GATE（冒頭・必読）

1. **現在進行中の他タスクを中断して retro に流れない。** 作業中の気づきは 1 行メモだけ残し、現タスク完了後に呼び戻す。保存先：PJ なら `<pj>/.claude/memory/insights.md`、個人横断なら `~/.claude/memory/insights.md`（spec 7.1）。retro が現タスクを横取りしたら破棄してやり直す。
2. **気づきの根拠なしに `~/.claude/` / プロジェクト `.claude/` を改変しない。** Step 4 で必ず diff レベルの提案を出してユーザー承認を取る。承認前の編集は違反。
3. **個人横断 / プロジェクト固有の判定をユーザー確認せず勝手に決めない。** 迷ったら聞く（Step 2）。

違反したら破棄してやり直す。

## ワークフロー（5 ステップ）

### Step 1: 気づきの言語化（3 行）

- **何が**：observed な事象を 1 行
- **どんな状況で**：再現条件・頻度を 1 行
- **望ましかった姿との差分**：あるべき挙動との gap を 1 行

3 行に収まらない気づきは複数件に分割。

### Step 2: 影響範囲判定

- 「今回の PJ 固有のドメイン用語・統合相手・ビジネス制約」→ プロジェクト
- 「複数 PJ に共通する作業習慣・スキル使い方・エディタ操作」→ 個人横断
- **迷ったらユーザーに聞く**（勝手に決めない）

### Step 3: 反映先候補の特定（Lazy + 3 軸）

CONTEXT.md / docs/adr/ / .claude/knowledge/ の有無で判断材料を集める。**不在を flag せず**、無ければ新規作成提案。

**3 軸ルーティング**（spec 7.2）で knowledge 配置先を決める：

| 軸 | 内容 | 反映先 |
|---|---|---|
| WHAT | tech-stack / architecture / data-model | `knowledge/architecture.md` 等 |
| HOW | conventions / patterns / workflows | `knowledge/patterns.md` 等 |
| WHY | business-rules / constraints / integrations | `knowledge/business-rules.md` 等 |

| 範囲 | 候補先 |
|---|---|
| 個人横断 | `~/.claude/skills/` / `~/.claude/CLAUDE.md` / `~/.claude/decisions/YYYY-MM-DD-slug.md` / `~/.claude/CONTEXT.md` |
| PJ 固有 | `<pj>/.claude/skills/` / `<pj>/CLAUDE.md` / `<pj>/docs/adr/NNNN-slug.md` / `<pj>/CONTEXT.md` / `<pj>/.claude/knowledge/<topic>.md` |

### Step 4: 提案案を出す（diff レベル）

「どのファイルをどう変えるか」を具体的な before/after で提示。ユーザー承認を取るまで編集しない。

### Step 5: 反映 → writing-skills 連携

- スキル新規作成・改善 → `writing-skills` を起動（Iron Law: 圧力シナリオテストから始める）
- 知識追加（CONTEXT.md / knowledge）→ そのまま編集 or `wire-context` で整合チェック
- ADR 記録は下記の 3 条件をすべて満たす時のみ

## ADR 記録判定（mattpocock 流）

以下 **3 条件すべて**満たす時のみ ADR を作る。1 つでも欠けたらスキル本文 / CLAUDE.md / CONTEXT.md / knowledge に書く。

1. Hard to reverse（簡単に戻せない）
2. Surprising without context（文脈なしに見たら「なぜ？」となる）
3. Result of a real trade-off（本当の代替案を持って選んだ）

ユーザーが提案を **load-bearing reason** で却下した気づきも ADR 候補（spec 6.4）。単純拒否（「今は要らない」）は ADR にしない。

**Foundational ADR 二重化**（spec 6.6）：常時適用すべき決定（NativeWind 採用 / 認証戦略等）を ADR にしたら、**同時に CLAUDE.md にも要約 1 行を提案**する。wire-context が後で Drift を検出しないように。

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "セッション終了時にまとめれば十分" | 気づきは数分で記憶薄まる、即時呼出が必須 |
| "些細だから記録しない" | 「些細」基準の擦り合わせがないので過剰除去になる |
| "後で書こう" | 後では書かない（経験則） |
| "個人横断と PJ 固有の判断は曖昧でいい" | 反映先を間違えるとスキル全体の整合が壊れる |
| "ADR 規約 3 条件は厳しすぎる" | 緩めると mattpocock 流 lean ADR が崩壊 |
| "writing-skills を経由せずスキル直編集" | Iron Law（圧力シナリオから）違反 |

## Red Flags（STOP 条件）

考えたら即停止：

- 「次のセッションで retro やろう」と現セッションの気づきを破棄する
- Step 4 の diff 提示を飛ばしていきなりファイル編集
- 個人横断 / PJ 固有の判断をユーザー確認せず決める
- ADR 3 条件を確認せず ADR を作る
- 現タスクを中断して retro フローに入る（→ メモだけ残す）

## Self-Review チェックリスト

- [ ] description が TRIGGER/SKIP を含む
- [ ] description にワークフロー要約がない
- [ ] frontmatter 全フィールド埋まる
- [ ] HARD-GATE が冒頭にある
- [ ] 合理化封じ table がある
- [ ] 圧力シナリオ（3 回目の同じ修正依頼を「今は次タスク」で先送り）で PASS
- [ ] Token < 500 words

## Related Skills

- 呼ぶ可能性：`writing-skills`（スキル新規・改善）、`wire-context`（リンク整合チェック）、`investigate-context`（既存 context 確認）
- 呼ばれる元：ユーザー直接（気づき発生時）
