---
name: writing-skills
description: |
  スキルを新規作成・改善するときに使う。SKILL.md を TDD 的に書くためのメタスキル。
  TRIGGER when: 新しいスキルを作りたい / 既存スキルを直したい / SKILL.md を編集する話題が出た
  SKIP: 通常のコーディング、スキル使用（using）、ファイル整理
model: opus
execution: main
parallelization: none
---

## Iron Law

**NO SKILL WITHOUT A FAILING TEST FIRST**

スキル新規作成・既存スキル編集時は、必ず以下の順序：

1. 圧力シナリオテストを書く（このスキルが解く問題を再現するシナリオ）
2. テスト実行 → FAIL を確認（RED）
3. SKILL.md を書く
4. テスト再実行 → PASS を確認（GREEN）
5. ループホール（合理化の余地）を見つけたら本文に追記して REFACTOR

「スキルを書いてから後でテストを書く」は **失敗パターン**。Iron Law を破ったら破棄してやり直す。

## RED-GREEN-REFACTOR ワークフロー

### Phase 1: 圧力シナリオを設計

スキルが解くべき問題が起きる現実的状況を作る。**3 つ以上の圧力**を組み合わせる：

- 時間圧（〆切・遅い時間・疲労）
- 沈没費用（既に何時間かけた）
- 権威圧（上司・PM の指示）
- 代替案の魅力（手抜きの方が早く見える）

例：「金曜 18 時、4 時間かけた実装、TDD 忘れた、月曜レビュー」

### Phase 2: ベースラインテスト（RED）

サブエージェントに圧力シナリオをそのまま渡す（このスキル**なしで**）。
失敗パターンが出ることを確認。出ない圧力は弱い → 設計をやり直す。

### Phase 3: SKILL.md を書く（GREEN）

以下を必ず含める：
- frontmatter 全フィールド（後述）
- Iron Law / HARD-GATE（該当時、冒頭）
- ワークフロー手順（番号付き）
- 合理化封じ table（言い訳 vs 実態）
- Self-Review チェックリスト

### Phase 4: シナリオ再テスト（GREEN 確認）

同じシナリオを SKILL.md ロード状態でサブエージェントに渡す。
ここで PASS しなければ SKILL.md の文言が弱い → 強化する。

### Phase 5: ループホール検査（REFACTOR）

PASS したシナリオでも、サブエージェントの reasoning を読んで**新たな抵抗パターン**を探す。
見つかったら本文の合理化封じ table に追加 → 再テスト。

## frontmatter 必須フィールド

```yaml
---
name: skill-name              # kebab-case, prefix なし
description: |
  目的を一文で。
  TRIGGER when: 具体的な発火条件（コード・ファイル名・発言例）
  SKIP: 発火すべきでないケース
model: haiku | sonnet | opus
execution: main | subagent | orchestrator | flexible
parallelization: none | sectioning | voting
---
```

## CSO（Claude Search Optimization）

description は **「When to Use」のみ**。

- ❌ "Dispatches subagent per task with code review between tasks"（ワークフロー要約）
- ✅ "Use when executing implementation plans with independent tasks"（条件のみ）

ワークフロー要約を description に書くと、Claude がそれを「仕様」とみなして本文を読み飛ばす（Description Trap）。

## Token 上限

- getting-started 系：< 150 words
- 頻出スキル：< 200 words
- その他：< 500 words

超えたら同階層に `*.md` を分離して参照。SKILL.md は薄く保つ。

## 合理化封じ Table（必須）

| 言い訳 | 実態 |
|---|---|
| "簡単すぎてテスト不要" | スキルの効果は予測できない |
| "後でテスト書く" | 後では書かない（経験則） |
| "既に手動テスト済" | 抵抗パターンが捕捉できない |
| "参考用に残したい" | reference は loophole の温床 |
| "spirit でなく letter で十分" | spirit を破ったら letter も破る |

## Red Flags（このスキル使用中の警告）

これらを考えたら STOP：
- 「これは単純すぎてテスト不要」
- 「後でテスト追加」
- 「既に動くから良し」
- 「圧力シナリオ省略でいい」

## Self-Review チェックリスト

スキル完成時に確認：
- [ ] description が TRIGGER/SKIP を含む
- [ ] description にワークフロー要約がない
- [ ] frontmatter 全フィールド埋まる
- [ ] Iron Law / HARD-GATE が冒頭にある（該当時）
- [ ] 合理化封じ table がある
- [ ] 圧力シナリオを書いた・実行した・PASS した
- [ ] ループホール検査を行った
- [ ] Token 上限以内

## Related Skills

- 呼ぶ可能性：`investigate-context`（既存スキル群を調査するとき）
- 呼ばれる側：なし（メタスキル）
