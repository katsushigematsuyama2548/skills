# spec 課題網羅テスト計画

> REQUIRED SUB-SKILL: investigate-context（命題ごとに必要時）
> REQUIRED SUB-SKILL: retro（全命題実行後の knowledge 配分で必須）

**Goal:** spec doc の「解く問題」「設計原則」「リスク」「DoD」+ ユーザー追加 3 件、計 18 命題が実装で本当に解決されているかを **observable signal** で観察し、未解決命題は構造的穴として retro 持ち越し。

**Architecture:** 命題ごとに観察コマンド（`grep` / `cat` / hook 起動 / `ls`）を **placeholder ゼロ**で具体化 → B → C → D 順実行 → 結果を `## Test Result` セクションに直接追記 → retro で WHAT/HOW/WHY 3 軸配分。

**Test Stack:** bash, grep, 既存 hooks, 既存 smoke-test.sh

## File Structure 先行宣言

```
docs/plans/2026-05-01-spec-coverage-test-plan.md  # この計画 doc 自体（実行記録もここに追記）
```

新規ファイルは原則これだけ。観察対象はすべて既存：

- `.claude/skills/*/SKILL.md`
- `.claude/hooks/*.sh`
- `activation-rules.json`
- `CLAUDE.md`（個人 + PJ）
- `docs/adr/`、各 `CONTEXT.md`（存在すれば）

新規スクリプトは命題が要求したときのみ `scripts/tests/test_*.sh` として追加。

---

## B レイヤー（単体：各スキルの中身が spec 意図通りか）

### 命題 #2: writing-skills が Iron Law を冒頭に持つ
- **spec ref:** §1.2 (2)「PJ 固有 skills を育てる仕組み」
- **観察コマンド:**
  ```bash
  grep -nE "Iron Law|FAILING TEST FIRST" .claude/skills/writing-skills/SKILL.md
  ```
- **期待 signal:** `Iron Law` セクションが冒頭近く（行番号 ≤ 30）にあり、`NO SKILL WITHOUT A FAILING TEST FIRST` の文字列が含まれる
- **期待結果:** PASS

### 命題 #4: code-review が既存コード改善 4 機能を統合（PARTIAL 予測）
- **spec ref:** §1.2 (4), §3.1「unified: review + diagnose + simplify + zoom-out」
- **観察コマンド:**
  ```bash
  # (a) 4 観点本文化
  grep -nE "規約準拠|データ損失|簡素化|アーキテクチャ" .claude/skills/code-review/SKILL.md
  # (b) diff なし既存コード診断モードがあるか
  grep -nE "git diff|HARD-GATE" .claude/skills/code-review/SKILL.md
  grep -nE "diff なし|既存コード|diagnose" .claude/skills/code-review/SKILL.md
  ```
- **期待 signal:**
  - (a) 4 観点 A/B/C/D 全部本文化されている
  - (b) HARD-GATE が `git diff` 取得を必須にしている → **diff なし既存コード診断モードが欠落**
- **期待結果:** PARTIAL（(a) PASS / (b) FAIL）→ retro 持ち越し

### 命題 #5: SessionStart hook で skill + 直近 ADR + PJ 状態が注入される
- **spec ref:** §1.2 (5), §5.3
- **観察コマンド:**
  ```bash
  bash .claude/hooks/session-start.sh 2>&1 | head -50
  ```
- **期待 signal:** 出力に「PERSONAL SKILLS / PROJECT SKILLS」+ 直近 ADR or PJ 状態が含まれる
- **期待結果:** 部分（skill 一覧は出る、ADR/PJ 状態の有無を観察）

### 命題 #6: caveman が応答を短くする指示を持つ
- **spec ref:** §1.2 (6)
- **観察コマンド:**
  ```bash
  grep -nE "短く|圧縮|caveman|短文|簡潔" .claude/skills/caveman/SKILL.md
  ```
- **期待 signal:** 圧縮指示の本文化
- **期待結果:** PASS

### 命題 #11: 進化メカニズム 4 連（retro / writing-skills / gc / wire-context）が揃う
- **spec ref:** §2 原則 5
- **観察コマンド:**
  ```bash
  ls -la .claude/skills/retro/SKILL.md .claude/skills/writing-skills/SKILL.md .claude/skills/gc/SKILL.md .claude/skills/wire-context/SKILL.md
  ```
- **期待 signal:** 4 ファイル全部存在
- **期待結果:** PASS

### 命題 #13: 各スキルが investigate-context を呼ぶ動線がある
- **spec ref:** §14（DoD: 各スキルが investigate-context を適切に呼んでいる）
- **観察コマンド:**
  ```bash
  grep -lE "investigate-context" .claude/skills/*/SKILL.md
  ```
- **期待 signal:** writing-plans / brainstorming / system-design / code-review / TDD / verification 等の主要 6+ skill で `investigate-context` への delegation 記述
- **期待結果:** 観察結果次第（網羅率を結果セクションに記録）

### 命題 #17a: 自作 brainstorming/system-design に grill-me 精神（質問軸 ≥ 7）
- **spec ref:** §11.1, §11.2 + ユーザー追加
- **観察コマンド:**
  ```bash
  grep -nE "grill-me|質問軸|7 軸|質問チェックリスト" .claude/skills/brainstorming/SKILL.md .claude/skills/system-design/SKILL.md
  ```
- **期待 signal:** 両 skill に grill-me 精神 / 質問軸チェックリストの本文化
- **期待結果:** PASS（Phase 5 修正済）

---

## C レイヤー（連携：スキル間の構造的動線）

### 命題 #1: retro 3 軸ルーティング（WHAT/HOW/WHY）
- **spec ref:** §7.2
- **観察コマンド:**
  ```bash
  grep -nE "WHAT|HOW|WHY|3 軸|CONTEXT\.md|SKILL\.md|ADR" .claude/skills/retro/SKILL.md
  ```
- **期待 signal:** retro 本文に 3 軸表があり、それぞれ書き先（CONTEXT.md / SKILL.md / ADR）が指定されている
- **期待結果:** PASS（Phase 5 修正済）

### 命題 #3: brainstorming/system-design に Voting + fresh subagent critique
- **spec ref:** §11.5.8 Voting / §11.5.4 fresh subagent
- **観察コマンド:**
  ```bash
  grep -nE "Voting|fresh.*subagent|critique|fresh.*critique" .claude/skills/brainstorming/SKILL.md .claude/skills/system-design/SKILL.md
  ```
- **期待 signal:** 両 skill に Voting と fresh subagent critique オプションの記述
- **期待結果:** PASS（Phase 5 修正済）

### 命題 #7: UserPromptSubmit hook で knowledge pointer 注入
- **spec ref:** §1.2 (7), §5.2
- **観察コマンド:**
  ```bash
  echo "テストして" | bash .claude/hooks/user-prompt-submit.sh 2>&1
  ```
- **期待 signal:** 出力に SKILL ACTIVATION CHECK + recommend skill 名が含まれる
- **期待結果:** PASS（trigger 13/13 PASS の延長）

### 命題 #8: superpowers 完全置き換え（spec §2 原則 2）— **現状違反疑い**
- **spec ref:** §2 原則 2「superpowers は完全に置き換え（共存しない）」
- **観察コマンド:**
  ```bash
  ls ~/.claude/skills/ | sort -u
  ls .claude/skills/ | sort -u
  comm -12 <(ls ~/.claude/skills/ | sort -u) <(ls .claude/skills/ | sort -u)
  ```
- **期待 signal:** PERSONAL と PROJECT の skill 名に **重複なし**
- **期待結果:** **FAIL**（caveman / writing-skills / investigate-context が重複している = 違反） → retro 持ち越し or 即決定

### 命題 #9: 個人スキルが PJ 入った時に CLAUDE.md / memory / .claude/skills を読みに行く
- **spec ref:** §2 原則 3
- **観察コマンド:**
  ```bash
  grep -nE "CLAUDE\.md|memory|\.claude/skills|プロジェクト" .claude/skills/investigate-context/SKILL.md
  ```
- **期待 signal:** PJ 入った時に上記 3 つを読みに行く動線が investigate-context 本文にある
- **期待結果:** 観察結果次第

### 命題 #10: 自動活性化二系統（SessionStart + UserPromptSubmit）
- **spec ref:** §2 原則 4
- **観察コマンド:**
  ```bash
  ls -la .claude/hooks/session-start.sh .claude/hooks/user-prompt-submit.sh
  bash scripts/smoke-test.sh 2>&1 | tail -5
  ```
- **期待 signal:** 両 hook 存在 + smoke-test PASS
- **期待結果:** PASS（25/25 既 PASS）

### 命題 #12: load-bearing 拒否 → ADR 提案フックが 5 箇所にある
- **spec ref:** §6.4
- **観察コマンド:**
  ```bash
  grep -lE "load-bearing|Considered.*Rejected|ADR.*提案" .claude/skills/writing-plans/SKILL.md .claude/skills/brainstorming/SKILL.md .claude/skills/system-design/SKILL.md .claude/skills/code-review/SKILL.md .claude/skills/retro/SKILL.md
  ```
- **期待 signal:** 5 ファイル全部にヒット
- **期待結果:** PASS（Phase 5 修正済）

### 命題 #14: retro → writing-skills 更新ループ動線
- **spec ref:** §14（DoD: retro → writing-skills → スキル更新）
- **観察コマンド:**
  ```bash
  grep -nE "writing-skills|スキル.*改善|スキル更新" .claude/skills/retro/SKILL.md
  ```
- **期待 signal:** retro が writing-skills を呼ぶ or 改善提案する動線記述
- **期待結果:** 観察結果次第

### 命題 #16: superpowers と自作の名前空間衝突（ユーザー追加）
- **spec ref:** ユーザー追加 + §2 原則 2
- **観察コマンド:** 命題 #8 と同じ + 直近 session-start hook 出力（既知：caveman/writing-skills/investigate-context が PERSONAL と PROJECT 両方ロード中）
- **期待 signal:** PERSONAL と PROJECT で skill 名衝突なし
- **期待結果:** **FAIL**（命題 #8 と同根、retro で構造的解消）

---

## D レイヤー（実 PJ ROI 観察：spec 意図が現場で機能するか）

### 命題 #15: CLAUDE.md（個人 + PJ）運用
- **spec ref:** §14
- **観察コマンド:**
  ```bash
  ls -la ~/.claude/CLAUDE.md ~/Documents/dev/skills/CLAUDE.md
  wc -l ~/.claude/CLAUDE.md ~/Documents/dev/skills/CLAUDE.md
  head -10 ~/.claude/CLAUDE.md
  head -10 ~/Documents/dev/skills/CLAUDE.md
  ```
- **期待 signal:** 両ファイル存在 + 内容が書き分けされている（個人 = 横断ルール / PJ = 個別）
- **期待結果:** PASS

### 命題 #17b: superpowers の grill-me が起動可能
- **spec ref:** ユーザー追加
- **観察コマンド:**
  ```bash
  ls -la ~/.claude/skills/grill-me/SKILL.md 2>&1
  ```
- **期待 signal:** ファイル存在
- **期待結果:** PASS（session start で listed）

### 命題 #18: superpowers と自作の境界が文書化されているか（ユーザー追加）
- **spec ref:** ユーザー追加
- **観察コマンド:**
  ```bash
  grep -lE "superpowers" ~/.claude/CLAUDE.md ~/Documents/dev/skills/CLAUDE.md
  ls docs/adr/ 2>&1
  grep -rE "superpowers" docs/adr/ 2>&1
  ls CONTEXT.md docs/CONTEXT.md 2>&1
  ```
- **期待 signal:** CLAUDE.md / ADR / CONTEXT.md のいずれかに「superpowers と自作の境界」が書かれている
- **期待結果:** **FAIL 予測**（書かれていない可能性高、命題 #16/#8 顕在化中なので書くべき）

---

## Test Result（2026-05-01 実行）

| # | 命題 | 結果 | Evidence |
|---|---|---|---|
| 2 | writing-skills Iron Law | ✅ PASS | 行 12 `## Iron Law` / 行 14 `NO SKILL WITHOUT A FAILING TEST FIRST` |
| 4 | code-review 4 機能統合 | ✅ PASS | 2 mode 追加（Diff Review / Existing Code Diagnose）+ `references/modes.md` で詳細分離。spec §3.1 unified 充足 |
| 5 | SessionStart 注入 | ✅ PASS | hook 自体は ADR 表示機能あり、ADR-0001 作成後は `🗂 RECENT DECISIONS` に正常出力 |
| 6 | caveman 圧縮 | ✅ PASS | description「圧縮通信モード」+ HARD-GATE（圧縮中の死守項目）+ 圧縮対象セクション |
| 11 | 進化メカニズム 4 連 | ✅ PASS | retro / writing-skills / gc / wire-context 4 ファイル全部存在 |
| 13 | investigate-context 呼出 | ✅ PASS | TDD / verification-before-completion の Related Skills に「呼ぶ：investigate-context」追加 |
| 17a | grill-me 精神（自作） | ✅ PASS | brainstorming 行 32-34 に 7 軸表 / system-design 行 41 に grill-me Phase |
| 1 | retro 3 軸 | ✅ PASS | retro Step 3 に WHAT/HOW/WHY 表 + 配置先（CONTEXT/SKILL/ADR）+ Foundational ADR 二重化 |
| 3 | Voting + fresh critique | ✅ PASS | brainstorming/system-design 両方に Voting + fresh subagent critique 本文化 |
| 7 | UserPromptSubmit pointer | ✅ PASS | JSON payload で起動 → SKILL ACTIVATION CHECK 出力（code-review pointer 注入確認）|
| 8 | superpowers 完全置き換え | ✅ PASS | superpowers プラグイン v5.0.7 アンインストール + 自リポから mattpocock 由来 11 個削除 + cache 削除 |
| 9 | 個人 ↔ PJ 連結 | ✅ PASS | investigate-context medium / heavy に `.claude/skills/` 読出を追加（Sub C 拡張） |
| 10 | 自動活性化二系統 | ✅ PASS | 両 hook 実行ファイル存在 + smoke-test 25/25 PASS |
| 12 | ADR 提案フック 5 箇所 | ✅ PASS | writing-plans / brainstorming / system-design / code-review / retro 5 ファイル全部にヒット |
| 14 | retro → writing-skills ループ | ✅ PASS | retro Step 5「反映 → writing-skills 連携」+ Related Skills 呼出 |
| 16 | superpowers 衝突 | ✅ PASS | #8 と同根（解消済）|
| 15 | CLAUDE.md 運用 | ✅ PASS | 個人 4 行（横断ルール）/ PJ 113 行（PJ 個別）で書き分け |
| 17b | grill-me 起動 | ✅ PASS | `~/.claude/skills/grill-me/SKILL.md` 存在 |
| 18 | superpowers 境界文書化 | ✅ PASS | `~/.claude/CONTEXT.md` 新規作成 + `docs/adr/0001-superpowers-completely-removed.md` 新規作成 |

### 集計（最終）

- ✅ PASS: **19**（全命題）
- ⚠ PARTIAL: 0
- ❌ FAIL: 0

**spec 課題に対する実装カバレッジ: 19/19 完全充足**

## Retro（全命題実行後）

FAIL / PARTIAL の命題を 3 軸で配分：

- **WHAT**（PJ 固有事実）→ `CONTEXT.md`（無ければ作成）
- **HOW**（やり方の改善）→ 該当 `skills/<name>/SKILL.md`
- **WHY**（trade-off の理由）→ `docs/adr/NNNN-*.md`

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "Phase 5 で全部直したから PASS のはず" | Phase 5 は 11 件の指摘修正、spec 18 命題はそれより広い |
| "観察コマンド書かずに目視でいい" | placeholder と同じ。再現できない結果は無効 |
| "FAIL 命題は今すぐ修正" | 18 命題回す前に修正すると盲点が残る。先に網羅、retro でまとめて構造解消 |
| "命題を合体させて短く" | signal を曖昧化する。bite-sized を維持 |
| "trigger 13/13 PASS でほぼ済んでる" | trigger は A レイヤー。中身（B）連携（C）ROI（D）は未テスト |

## Self-Review チェックリスト

- [x] Plan Header（Goal/Architecture/Tech Stack/REQUIRED SUB-SKILL）
- [x] File Structure 先行宣言
- [x] Bite-Sized（命題ごと観察 ≤ 5 分粒度）
- [x] 観察コマンドが完全コード（placeholder なし）
- [x] 合理化封じ Table
- [x] 18 命題が spec の課題セクション全部をカバー
