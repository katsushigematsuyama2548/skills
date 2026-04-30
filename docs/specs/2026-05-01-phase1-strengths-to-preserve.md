# Phase 1 で継承すべき既存スキルの強み

- **Date**: 2026-05-01
- **Purpose**: writing-plans でこの文書を参照しながら Phase 1 詳細設計を作る
- **Source**: superpowers v5.0.7 / mattpocock/skills（並列調査結果）

---

## superpowers から継承する強み

### writing-skills

**Iron Law**：`NO SKILL WITHOUT A FAILING TEST FIRST`

- スキル新規作成・編集時は失敗テストを先に書く
- RED-GREEN-REFACTOR をスキル文書自体に適用
- 圧力シナリオテスト：時間/沈没費用/権威/疲労の3+組み合わせで現実的失敗を引き出す
- 合理化テーブル：ベースラインで観察した抵抗を「言い訳 vs 実態」表で全捕捉

**CSO（Claude Search Optimization）**：
- description は「When to Use」のみ。「What it does」を含めない（Description Trap 防止）
- 「code review between tasks」と書いたら 1 回しかレビューしない事例あり

**Token 効率化**：
- getting-started < 150 words
- 頻出スキル < 200 words
- その他 < 500 words
- 詳細は別ファイル化（progressive disclosure）

**継承必須**：
- ✅ Iron Law を自分版 writing-skills の冒頭に明示
- ✅ 圧力シナリオテストの概念
- ✅ CSO ルールを description 規約に組込
- ✅ Token 上限規約

---

### brainstorming

**HARD-GATE**：
> Do NOT invoke any implementation skill, write any code, scaffold any project, or take any implementation action until you have presented a design and the user has approved it.

**出口制限**：brainstorming → spec doc → writing-plans のみ。frontend-design, mcp-builder 等への直接遷移禁止。

**スコープ分解前フェーズ**：複数独立サブシステム検出時は、詳細質問する前にプロジェクト分解を提案。

**9 ステップ checklist**：
1. context 探索
2. visual companion offer（独立 message）
3. 1 問ずつ質問
4. 2-3 アプローチ提示
5. design セクション提示
6. user approval
7. spec 書き
8. self-review
9. user review → writing-plans 起動

**Spec self-review 4 段階**：
- placeholder scan（TBD/TODO）
- internal consistency
- scope check
- ambiguity check

**継承必須**：
- ✅ HARD-GATE 明文化
- ✅ 出口の制限（writing-plans のみ）
- ✅ スコープ分解先行
- ✅ 9 ステップ checklist
- ✅ Spec 4 段階 self-review

---

### writing-plans

**No Placeholders Iron Rule**：
- TBD / TODO / "後で実装" / "適切なエラー処理" / "上と同じ" は禁止
- 各ステップに完全なコード例必須

**Bite-Sized Granularity**：
- 各ステップは 2〜5 分
- 「test 書く → fail 確認 → 実装 → pass 確認 → commit」が最小単位

**3 段階 self-review**：
- spec coverage scan（各 requirement に task が対応）
- placeholder scan
- type consistency

**File Structure 先行宣言**：
- 実装 task 前にファイル一覧と責任を確定
- デコンポジション決定をロックする

**Plan header 必須**：
- Goal（1 文）
- Architecture（2-3 文）
- Tech Stack
- "REQUIRED SUB-SKILL" 宣言

**継承必須**：
- ✅ No Placeholders Rule
- ✅ Bite-Sized Granularity
- ✅ File Structure 先行宣言
- ✅ Plan header テンプレ
- ✅ 3 段階 self-review

---

### test-driven-development

**Iron Law**：`NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST`

**Code before test → Delete it**：「reference として保つ」「適応させる」も禁止

**合理化防止 8 項目**：
- "単純すぎる"
- "後でテスト書く"
- "既に手動テスト済"
- "スプリントで削除は無駄"
- "spirit vs letter"
- "keep as reference"
- 等を全て封じる table

**Red Flags リスト**：
- Code before test
- Test after implementation
- Test passes immediately
- Can't explain why test failed
→ 該当時に自動 STOP

**Edge Case Discovery**：Tests-first だから edge case 発見前にテスト書ける（Tests-after は記憶のあるものだけ検証）

**継承必須**：
- ✅ Iron Law
- ✅ "Delete means delete"
- ✅ 合理化防止 8 項目
- ✅ Red Flags STOP メカニズム
- ✅ Edge Case Discovery の論理

---

### verification-before-completion

**Iron Law**：`NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE`

**Gate Function 5 ステップ**：
1. IDENTIFY：何が証拠になるか
2. RUN：fresh コマンド実行
3. READ：full output 読み
4. VERIFY：claim と output の一致確認
5. THEN claim

**Red Flags STOP**：
- "should" / "probably" / "seems" を使いたくなる
- 検証前に満足感を表明
- Agent の成功 report を信用
→ 該当時に STOP

**Common Failures table**：
- Tests pass → 0 failures 出力必須
- Linter clean → 0 errors 必須
- 各 claim に対する necessary&sufficient condition 明示

**Agent Delegation Trap**：
- Agent reports success ≠ verify
- VCS diff → changes check → actual state report mandatory

**継承必須**：
- ✅ Iron Law
- ✅ Gate Function 5 ステップ
- ✅ Red Flags STOP
- ✅ Common Failures table
- ✅ Agent Delegation Trap 警告

---

## mattpocock から取り込む強み

### grill-me 精神

- **「一つずつ質問」の厳密化**：並行複数質問を避け、フィードバック→次へと直列化
- **コードベース探索を質問の代替に**：仮説でなく事実から進む
- **決定木の完全トレース**：依存関係を明示的に解く（「この決定が先」という順序付け）
- **推奨答の提供**：質問だけでなく「こう考えるべき」を示す

**継承先**：brainstorming / system-design

---

### tdd（mattpocock 版）

- **Vertical slices の厳密化**：「全テスト→全実装」の水平スライスを明確に禁止
- **Deep modules の追求**：interface design 原則を計画フェーズで適用
- **Tests as specs**：テスト名がそのまま仕様文書になる
- **Refactoring を RED-GREEN の後に限定**

**継承先**：自分版 test-driven-development（superpowers と統合）

---

### to-prd

- **「インタビューするな」**：既存コンテキストから合成（system-design とは違う）
- **固定テンプレート**：Problem → Solution → User Stories → Implementation Decisions → Testing Decisions → Out of Scope
- **User Stories は LONG numbered list**
- **Implementation Decisions は具体ファイル名を含めない**：設計本質のみ

**継承先**：system-design（出力形式の参考）

---

### grill-with-docs

- **Lazy creation**：ファイル不在時は黙って続行、flag しない
- **CONTEXT.md への inline 更新**：用語が解けたら即記録
- **ADR 3 条件**：Hard to reverse + Surprising + Real trade-off
- **Code-Doc コンフリクト検出**：「コードは全キャンセルだが、ユーザーは部分キャンセルと言った」を表面化
- **Scenario-driven stress test**：edge case で概念の境界を検証

**継承先**：brainstorming / system-design / wire-context

---

### ADR-FORMAT.md

- **Minimal ADR**：1 段落でも OK
- **Optional sections only when value**：Status / Considered Options / Consequences は本当に必要な時だけ
- **What qualifies**：
  - アーキテクチャ形状
  - 統合パターン
  - Lock-in technology
  - 境界決定
  - Deliberate deviation
  - 制約
  - Rejected alternatives（非自明な拒否理由）

**継承先**：spec の ADR 規約（既に Section 6 で取り込み済み）

---

### setup-matt-pocock-skills

- **Bootstrap 的思考**：既存の痕跡（git remote / AGENTS.md / CONTEXT.md の有無）を読む
- **「決定は一度だけじゃなく後で再利用」**：プロジェクト config を外部化

**継承先**：scripts/init-project.sh

---

## Phase 1 詳細設計に反映する原則

writing-plans でこの文書を参照しながら、各スキル SKILL.md に以下を必ず組込：

1. **Iron Law を冒頭に明示**（brainstorming/writing-plans/TDD/verification）
2. **HARD-GATE と出口制限**（brainstorming → writing-plans のみ等）
3. **合理化封じテーブル**（"言い訳 vs 実態"）
4. **Red Flags STOP リスト**
5. **Self-review チェックリスト**（spec/plan/implementation 別）
6. **Bite-Sized step granularity**（writing-plans）
7. **CSO ルール**（description は「When to Use」のみ）
8. **Token 上限**（500 words 目安、超えたら別ファイル）
9. **Lazy creation 哲学**（mattpocock 流）
10. **Vertical slices**（TDD）
11. **「一つずつ」原則**（brainstorming/system-design）
12. **Agent Delegation Trap 警告**（verification）

---

これら 12 原則を Phase 1 で書く 7 スキルすべてに浸透させる。1 つでも漏れたら強みが失われる。
