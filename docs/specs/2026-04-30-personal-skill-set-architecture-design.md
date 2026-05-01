# 個人カスタム Claude Code スキルセット アーキテクチャ設計

- **Date**: 2026-04-30（最終更新 2026-05-01）
- **Status**: Approved
- **Scope**: 全体アーキテクチャ（個別スキルの中身は別 spec）

### 改訂履歴
- 2026-04-30：初版
- 2026-05-01：使用ログ駆動の gc 設計（5.5）、サブエージェント全体戦略（11.5）追加
- 2026-05-01：並列実行戦略（11.5.8）追加、Sectioning/Voting パターン明記
- 2026-05-01：Phase 1 Skills 実装結果を反映 — 11.5.2 / 11.5.5 のモデル・実行場所を更新（brainstorming/writing-plans を opus、TDD を sonnet/flexible、verification を flexible）、5.1 priority サンプルを high に統一
- 2026-05-01：Phase 2 Skills 実装結果を反映 — 11.5.7 の parallelization フィールドに `flexible` 値を追加（subagent-driven-development の依存解析駆動な切替に対応）
- 2026-05-01：Phase 3 進化メカニズム実装結果を反映 — 5.5 から `skill_call` イベントを削除（hook 仕様上、呼出元スキル名が取得不能のため）、`tool_use`（Read 以外）の記録対象を追加
- 2026-05-01：Phase 4 仕上げを反映 — 5.1 に priority レベル使い分け表追加（critical = verification/TDD、high = 主要、medium = 補助）、10.4 に references/ 規約追加、caveman 完成で 14 スキル全実装
- 2026-05-01：リポジトリ構造を `.claude/` 配下集約に修正（Section 9）

---

## 1. 目的とスコープ

### 解く問題

superpowers / mattpocock/skills / 既存個人スキルの強みを統合し、各々の弱点を補完した **個人最適化スキルセット** を構築する。

### 既存スキルセットの弱点（解決対象）

1. **ドメイン知識の蓄積・利用が弱い**（superpowers）
   - references/ ほぼゼロ、知識を貯める仕組みがない
2. **PJ 固有の skills/rules/hooks/agent を育てる仕組みがない**（superpowers）
   - 進化の手段が手動の writing-skills に限られる
3. **brainstorming の質問が浅い**（superpowers）
   - 1 機能レベル専用で、PRD レベルの構想に対応できない
4. **既存コード改善スキルが弱い**（superpowers）
   - mattpocock の diagnose / improve-codebase-architecture / zoom-out 相当が欠落
5. **SessionStart での情報注入が貧弱**（superpowers）
   - 「使えるスキル一覧」だけで、ADR・PJ 状態などが入らない
6. **caveman 的な効率化スキルがない**（superpowers）
7. **CLAUDE.md に書いても参照されない**（共通の課題）
   - キーワードマッチングだけでは semantic に拾えない
   - 知識の存在と発火が結合していない

### スコープ外（このスペックでは扱わない）

- 個別スキル（14 個）の内部仕様：別 spec で個別に設計
- Phase 2 以降のチューニング：実使用後にフィードバックで決定

---

## 2. 設計原則

### 原則 1：個人最強を目指す（汎用性は捨てる）

- 公開しない前提。FlashGuard など実プロジェクトに最適化
- 命名・記述は日本語 OK
- 後から汎用化することは可能だが、最初から汎用化はしない

### 原則 2：superpowers は完全に置き換え（共存しない）

- superpowers プラグインをアンインストール
- 全プロセススキルを自分版で書き直す
- 名前空間衝突を避けるため、自分版は無印（`brainstorming`）で公開

### 原則 3：階層構造で個人 ↔ プロジェクトを連結

- 個人スキル（`~/.claude/skills/`）= プロジェクト非依存・汎用的
- プロジェクト個別（`<project>/.claude/`）= 個別の knowledge / skills / rules / hooks
- 個人スキルは「プロジェクトに入ったら CLAUDE.md / memory / .claude/skills を読みに行く」

### 原則 4：自動活性化を二系統で確実に

- SessionStart フック → 「使えるスキル一覧 + 直近 ADR + PJ 情報」を毎回 ambient 注入
- UserPromptSubmit フック + activation-rules.json → プロンプト内容に応じた動的活性化

### 原則 5：進化を仕組みに組み込む

- `retro` = **気づいた瞬間に** 呼ぶスキル（セッション終了時ではない）
- `writing-skills` = retro で抽出した知見をスキルに反映
- `gc` = 月次の陳腐化検出
- `wire-context` = リンク整合性の監査・修復

---

## 3. 14 コアスキル

### 3.1 スキルリスト

| 層 | スキル | 役割 |
|---|---|---|
| プロセス（7） | `system-design` | プロジェクト/PRD レベルの対話的設計 |
| | `brainstorming` | 機能レベルの対話的設計 |
| | `writing-plans` | 詳細実装計画 |
| | `test-driven-development` | TDD 強制 |
| | `systematic-debugging` | 根本原因調査 |
| | `verification-before-completion` | 証拠ベースの完了確認 |
| | `subagent-driven-development` | 並列サブエージェント実行 |
| 改善（1） | `code-review` | unified: review + diagnose + simplify + zoom-out |
| ワークフロー（2） | `retro` | 気づいた瞬間の即時呼出（改善点抽出） |
| | `caveman` | 圧縮コミュニケーションモード |
| メタ（4） | `writing-skills` | スキル作成・改善 |
| | `gc` | 陳腐化検出・削除提案 |
| | `wire-context` | リンク整合性の監査・修復 |
| | `investigate-context` | semantic な context 収集（他スキルから呼ばれる） |

### 3.2 スキル間の依存ルール

```
依存関係グラフ:

system-design ──┬─→ brainstorming
                │       ↓
                │   writing-plans
                │       ↓
                │   test-driven-development
                │       ↓
                │   verification-before-completion
                │
                └─→ ADR / CONTEXT.md 作成

すべてのスキル ──→ investigate-context（必要に応じて）

writing-skills は独立（他スキルを書く側）
retro / wire-context / gc は独立（メンテナンス）
```

### 3.3 強制ルール（HARD-GATE）

- `brainstorming` の出口は `writing-plans` のみ
- `writing-plans` の出口は `test-driven-development` または `subagent-driven-development` のみ
- `test-driven-development` の出口は `verification-before-completion` のみ
- ショートカットを物理的に塞ぐ（superpowers の哲学を継承）

### 3.4 スキルの責任分担：知識の作成・参照・修復

| アクション | 担当スキル |
|---|---|
| ADR / CONTEXT.md / 知識を **作成** | `system-design` / `brainstorming`（対話中に提案） |
| 知識を **参照**（runtime） | `investigate-context` |
| リンク整合性を **監査・修復** | `wire-context` |
| 古い知識を **削除** | `gc` |

---

## 4. 3 層 Context ハンドリング

### 4.1 役割分担

| 層 | 仕組み | 担当 | 内容 |
|---|---|---|---|
| Layer 1: Static | activation-rules.json | UserPromptSubmit hook | スキルのみ・キーワード/正規表現で活性化 |
| Layer 2: Semantic | `investigate-context` スキル | 他スキルから呼出 | 知識ファイル + ADR を semantic に検索 |
| Layer 3: Ambient | SessionStart hook | セッション開始時 | スキル一覧・直近 ADR・PJ 情報 |

**重要**：3 層が役割分担し、重複しない設計。

### 4.2 注入の原則：**ポインタのみ、内容は on-demand**

UserPromptSubmit hook が注入するのは **スキル名と参照ヒントだけ**。内容は注入しない。

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SKILL ACTIVATION CHECK

⚠️ CRITICAL SKILLS (REQUIRED):
  → brainstorming
  → investigate-context

📚 RECOMMENDED SKILLS:
  → writing-plans

ACTION: Use Skill tool to invoke critical skills BEFORE responding
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

理由：
- 内容を毎ターン注入すると Lost in the Middle で性能低下
- パスだけなら数十トークン、無視可能
- Claude が必要なら Read で読みに行く（自然な省略動作）

### 4.3 各スキルの Context 量（推奨）

呼び出し元スキルが `investigate-context --depth=<level>` で指定する：

| 深さ | tokens | 適用スキル | 内容 |
|---|---|---|---|
| Heavy | 3000-5000 | system-design / code-review | 全プロジェクト状態、既存 ADR、規約全部 |
| Medium | 1500-3000 | brainstorming / writing-plans / systematic-debugging | 関連エリアの ADR・規約・パターン |
| Light | 500-1500 | TDD / verification | 対象モジュールの周辺だけ |
| None | 0 | caveman | 不要 |

### 4.4 Context Propagation

毎スキルで `investigate-context` を呼ぶと冗長。アーティファクト経由で伝播：

```
system-design (heavy 調査) → PRD.md（context 参照を埋め込む）
   ↓
brainstorming → PRD.md を読む + 不足分だけ medium 補完 → spec.md
   ↓
writing-plans → spec.md + ファイル構造のみ medium 補完 → plan.md
   ↓
TDD → plan.md のタスク + 対象モジュール周辺のみ light 補完 → 実装
   ↓
code-review → 変更ファイル + 規約全体（heavy） → レビュー
```

---

## 5. 自動活性化インフラ

### 5.1 activation-rules.json スキーマ

```json
{
  "version": "1.0",
  "skills": {
    "system-design": {
      "priority": "high",
      "triggers": {
        "keywords": ["プロジェクト構想", "PRD", "全体設計", "アーキテクチャ"],
        "intentPatterns": [
          "(プロジェクト|アプリ|システム).*?(構想|設計)",
          "全体.*?(見直|再設計)"
        ]
      }
    },
    "brainstorming": {
      "priority": "high",
      "triggers": {
        "keywords": ["新機能", "設計", "ブレスト", "feature"],
        "intentPatterns": [
          "(作|追加|実装).*?(したい|してほしい|お願い)",
          "新しい.*?(機能|画面|コンポーネント)"
        ]
      }
    }
    // ... 14 スキル分
  }
}
```

**重要**：knowledge / decisions のセクションは持たない。スキルのみ。

#### priority レベルの使い分け

| priority | 意味 | 該当スキル |
|---|---|---|
| `critical` | HARD-GATE 強制ゲートを持つ手続きで、スキップさせない | verification-before-completion / test-driven-development |
| `high` | ユーザープロンプトに直接マッチする主要スキル | system-design / brainstorming / writing-plans / code-review / systematic-debugging / subagent-driven-development / retro / writing-skills / caveman |
| `medium` | 補助・低頻度・他スキルから内部呼出 | wire-context / gc / investigate-context |
| なし | （未使用、将来用）| - |

**運用ルール**：
- 新規スキル追加時はまず `high` で開始し、retro / wire-context / gc の判断で再分類
- `critical` への昇格は ADR 候補（実害が出た loophole への対抗）

### 5.2 UserPromptSubmit hook の動作

```
1. ユーザープロンプトを受け取る
2. activation-rules.json を読む
3. プロンプトをマッチング（キーワード + 正規表現）
4. マッチしたスキルを priority 別に分類
5. context に「スキル名のみ」を注入
6. Claude に渡す
```

### 5.3 SessionStart hook の動作

```
1. プロジェクトルートを検出
2. ~/.claude/skills/ のスキル一覧を列挙
3. <project>/.claude/skills/ があれば加える
4. CLAUDE.md / memory/MEMORY.md の主要トピックを抽出
5. <project>/docs/adr/ から直近 3 件の ADR タイトルを抽出
6. ambient な「セッション開始 brief」として context 注入
```

注入例：
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SESSION CONTEXT

🛠 AVAILABLE SKILLS:
  Process: system-design, brainstorming, writing-plans, ...
  Improvement: code-review
  Workflow: retro, caveman
  Meta: writing-skills, gc, wire-context, investigate-context

🗂 RECENT DECISIONS (last 3):
  → docs/adr/0058 翻訳キー階層 (2026-02-20)
  → docs/adr/0057 オフライン同期 (2026-02-15)
  → docs/adr/0056 RLS パターン統一 (2026-02-10)

📋 PROJECT TYPE: React Native + Expo + Supabase
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### 5.4 description ↔ activation-rules.json の同期

各スキルの SKILL.md `description` のキーワードと `activation-rules.json` のキーワードは **同期させる**。`wire-context` が定期的に同期チェック。

### 5.5 使用ログ（gc 連携の基盤）

既存の `~/.claude/hooks/log-skill-usage.sh` パターンを拡張し、`gc` の判断材料として使用ログを蓄積する。

#### 仕組み

```
PreToolUse hook  ─→ Skill 読み込み・ツール使用前を記録
PostToolUse hook ─→ Read で読んだファイルパスを記録
                        ↓
~/.claude/usage.jsonl に追記
                        ↓
gc が読み込んで陳腐化検出
```

#### 記録対象

| イベント | 記録内容 |
|---|---|
| Skill 読み込み | スキル名・タイムスタンプ |
| Read ツール使用 | ファイルパス・タイムスタンプ |
| ADR / knowledge ファイル参照 | パス・タイムスタンプ |
| その他のツール使用（Read 以外）| ツール名・タイムスタンプ |

スキル間呼び出し（`from` → `to`）は Claude Code の hook 仕様上、呼出元スキル名が hook input に含まれないため記録不可。`gc` は `skill_load` の有無のみで「使った／使ってない」を判定する。呼出ネットワーク可視化が必要になったら別レイヤ（各スキル本文に jsonl 書き込み指示を入れる等）で後付けする方針。

#### gc の検出パターン

| 検出 | アクション |
|---|---|
| 90 日未使用のスキル | 削除提案 |
| 90 日未読の knowledge ファイル | 削除提案 or 統合提案 |
| Status: superseded な ADR | アーカイブ提案 |
| activation-rules.json でトリガー定義されているが呼ばれていないスキル | description / triggers 見直し提案（undertrigger 検出） |
| 重複度の高い knowledge ファイル | 統合提案 |

#### usage.jsonl のフォーマット

```jsonl
{"type":"skill_load","name":"brainstorming","ts":"2026-04-30T10:23:15Z"}
{"type":"tool_use","name":"Read","path":".claude/knowledge/i18n.md","ts":"2026-04-30T10:24:02Z"}
{"type":"tool_use","name":"Bash","ts":"2026-04-30T10:24:30Z"}
```

→ `gc` がこの JSONL を集計し、最終アクセス日・呼出頻度を可視化。参照ネットワーク（呼出元 → 呼出先）は hook 仕様上記録不可なので集計対象外。

---

## 6. ADR 規約（mattpocock 流）

### 6.1 フォーマット（ミニマル）

```md
# {タイトル}

{1-3 文：context、決定、理由}
```

オプション section（必要時のみ）：
- `Status:` proposed / accepted / deprecated / superseded by ADR-NNNN
- `Considered Options:` 検討した代替案
- `Consequences:` 非自明な下流効果

### 6.2 記録基準（3 条件すべて満たす時のみ）

1. **Hard to reverse**：簡単に戻せない
2. **Surprising without context**：文脈なしに見たら「なぜこうした？」となる
3. **Result of a real trade-off**：本当の代替案があり、理由を持って選んだ

### 6.3 配置

- プロジェクト個別：`<project>/docs/adr/NNNN-slug.md`
- 個人横断：`~/.claude/decisions/YYYY-MM-DD-slug.md`
- Lazy creation：必要になるまで作らない

### 6.4 ADR 提案タイミング

ユーザーが **load-bearing reason**（重みのある理由）で提案を拒否したとき、各スキルが尋ねる：

> "Want me to record this as an ADR so future architecture reviews don't re-suggest it?"

単純拒否（「やめておこう」「今は要らない」）には聞かない。

### 6.5 コンフリクト検出

各スキルの出力が既存 ADR と矛盾する場合、明示的にフラグを立てる：

> _Contradicts ADR-0007 (event-sourced orders) — but worth reopening because…_

### 6.6 Foundational ADR の二重化

「いつでも適用されるべき決定」（例：「NativeWind 採用」）は：
- ADR としても `docs/adr/` に残す（履歴として）
- **同時に CLAUDE.md にも要約を書く**（ルールとして常時 context 載せ）

`wire-context` が両者の整合性を監査。

---

## 7. ドメイン知識構造（3 軸 + Lazy Creation）

### 7.1 ディレクトリ構成

```
<project>/
├── CLAUDE.md                       # 絶対ルール（短く・30 行以内）
├── CONTEXT.md                      # 用語集（mattpocock 流、Lazy）
├── README.md                       # 人間向け概要
│
├── docs/
│   ├── adr/                        # 意思決定の歴史
│   │   └── 0001-foo.md
│   └── specs/                      # 機能仕様
│       └── 2026-04-30-bar-design.md
│
├── .claude/
│   ├── knowledge/                  # ドメイン知識（Lazy、必要分だけ）
│   │   ├── tech-stack.md          # WHAT
│   │   ├── architecture.md        # WHAT
│   │   ├── data-model.md          # WHAT
│   │   ├── conventions.md         # HOW
│   │   ├── patterns.md            # HOW
│   │   ├── workflows.md           # HOW
│   │   ├── business-rules.md      # WHY
│   │   ├── constraints.md         # WHY
│   │   └── integrations.md        # WHY
│   │
│   ├── runbooks/                   # 運用手順（Lazy）
│   ├── skills/                     # PJ 固有スキル（Lazy）
│   ├── hooks/                      # PJ 固有フック（Lazy）
│   ├── activation-rules.json       # PJ 個別の発火ルール（Lazy）
│   └── memory/                     # スキルが書き戻すメモ
│       └── insights.md
```

### 7.2 3 軸分類

| 軸 | 役割 | ファイル例 |
|---|---|---|
| **WHAT** | 構造・技術の事実 | tech-stack, architecture, data-model |
| **HOW** | やり方・規約・パターン | conventions, patterns, workflows |
| **WHY** | 文脈・制約・ルール | business-rules, constraints, integrations |

新しい知識を追加するとき「これは WHAT? HOW? WHY?」で配置先が決まる。

### 7.3 Lazy Creation 原則

最初は CLAUDE.md だけでスタート。以下が起きたら追加：

| 状況 | 作るファイル |
|---|---|
| 用語の混乱が起きた | CONTEXT.md |
| 重要な決定をした | docs/adr/0001-xxx.md |
| 同じパターンを 2 回以上書いた | .claude/knowledge/patterns.md |
| 新人（or 自分）が同じ質問を 2 回した | .claude/knowledge/<topic>.md |

→ 空のディレクトリは作らない。**情報が出てきたら作る**。

### 7.4 個人グローバル側

```
~/.claude/
├── CLAUDE.md                       # 個人グローバル横断ルール
├── CONTEXT.md                      # 複数 PJ 共通用語
├── decisions/                      # 個人グローバル ADR
│   └── 2026-04-30-skill-set-architecture.md
├── memory/
│   └── insights.md
├── skills/                         # → ~/Documents/dev/skills/skills/ への symlink
├── hooks/                          # → ~/Documents/dev/skills/hooks/ への symlink
└── activation-rules.json           # → symlink
```

---

## 8. CLAUDE.md テンプレート

### 8.1 PJ 個別 CLAUDE.md（≤ 30 行）

```md
# CLAUDE.md

## プロジェクト
[プロジェクト名] - [一文で目的]
スタック: [主要技術]

## 絶対ルール（守らないと壊れる）
1. [例] スタイリングは NativeWind のみ
2. [例] DB アクセスは Drizzle 経由のみ
3. [例] i18n キーは階層構造に従う

## 知識参照（読むとき）
- 用語 → CONTEXT.md
- 決定 → docs/adr/
- 詳細 → .claude/knowledge/
- スキル記憶 → memory/

## 知識記載（書くとき）
- 専門用語が出てきた → CONTEXT.md に追記
- 後戻りできない判断をした → docs/adr/NNNN-slug.md（1〜3 文）
- 同じパターンを 2 回以上書いた → .claude/knowledge/patterns.md
- 規約として定着しそう → .claude/knowledge/conventions.md
- ビジネス制約・ドメインルールに気づいた → .claude/knowledge/business-rules.md
- 同じ手順を 2 回以上実行した → .claude/runbooks/<task>.md
- 整理しきれない気付き → memory/insights.md

## 開発フロー
新機能: brainstorming → writing-plans → TDD → verify
バグ: systematic-debugging → TDD → verify
```

### 8.2 設計の意図

- **20〜30 行に収める**：Lost in the Middle 防止
- **絶対ルール 5〜10 個まで**：それ以上は `.claude/knowledge/conventions.md` に分離
- **断定形**：「〜のみ」「〜禁止」で書き、説明は省く
- **観察的トリガー**：「専門用語が出てきた」のように work flow 中の自然な瞬間で発火

### 8.3 個人グローバル CLAUDE.md（同構造）

```md
## 知識記載（個人グローバル）
- 複数 PJ 共通の用語 → ~/.claude/CONTEXT.md
- 複数 PJ 横断の決定 → ~/.claude/decisions/YYYY-MM-DD-slug.md
- 個人スキル開発の知見 → ~/Documents/dev/skills/docs/adr/
- 一時メモ → ~/.claude/memory/insights.md
```

---

## 9. リポジトリ構造

```
~/Documents/dev/skills/             # Git 管理する開発リポ
├── CLAUDE.md                       # スキル開発時の規約
├── README.md                       # スキル一覧
├── .gitignore                      # 環境固有ファイル除外
│
├── .claude/                        # ★ ~/.claude/ にミラーされる全部
│   │                               #   install.sh が .claude/* → ~/.claude/* を symlink
│   │
│   ├── skills/                     # 14 スキル本体
│   │   ├── system-design/SKILL.md
│   │   ├── brainstorming/SKILL.md
│   │   ├── writing-plans/SKILL.md
│   │   ├── test-driven-development/SKILL.md
│   │   ├── systematic-debugging/SKILL.md
│   │   ├── verification-before-completion/SKILL.md
│   │   ├── subagent-driven-development/SKILL.md
│   │   ├── code-review/SKILL.md
│   │   ├── retro/SKILL.md
│   │   ├── caveman/SKILL.md
│   │   ├── writing-skills/SKILL.md
│   │   ├── gc/SKILL.md
│   │   ├── wire-context/SKILL.md
│   │   └── investigate-context/SKILL.md
│   │
│   ├── hooks/                      # フック実体
│   │   ├── session-start.sh
│   │   └── user-prompt-submit.sh
│   │
│   └── activation-rules.json
│
├── templates/                      # 他 PJ に展開する雛形
│   ├── CLAUDE.md.template
│   ├── claude-dir/                 # .claude/ 構造ひな型
│   ├── CONTEXT.md.template
│   └── adr/0001-template.md
│
├── docs/
│   ├── adr/                        # このリポ自体の設計 ADR
│   ├── plans/                      # 実装プラン
│   └── specs/                      # 設計 spec
│
└── scripts/
    ├── install.sh                  # .claude/* → ~/.claude/* を symlink + フック登録
    └── init-project.sh             # 新規 PJ に templates/ を展開
```

### リポ構造の設計意図（2026-05-01 改訂）

`.claude/` 配下に「~/.claude/ にインストールされる全コンテンツ」を集約する。
これにより：
- repo の `.claude/` と installed `~/.claude/` の構造が**一対一でミラー**する
- `install.sh` のロジックが単純（`.claude/*` をループして symlink するだけ）
- repo メタデータ（README / CLAUDE.md / docs / scripts）と install 対象が物理的に分離
- 既存の `.claude/skills/` にあった mattpocock symlink 群とも自然に共存（`.gitignore` で個別除外）

---

## 10. 命名規約

### 10.1 スキル名

- ディレクトリ名 = スキル名 = kebab-case
- prefix なし（`brainstorming`、NOT `personal:brainstorming`）
- 動詞ベース、用途が一目で分かる名前
- 6〜25 文字目安

### 10.2 SKILL.md 構造

```yaml
---
name: skill-name
description: |
  スキルの目的を一文で。
  TRIGGER when: 具体的な発火条件（コード・ファイル名・発言例）
  SKIP: 発火すべきでないケース
---

## 目的
## 前提
## ワークフロー
## 質問チェックリスト（grill-me 精神、対話型のみ）
## 成果物
## ADR 記録判定
## コンフリクト検出
```

- 本文は 100 行以内目標
- 超える場合は同階層に `*.md` を分離して参照
- description はワークフロー要約を書かない（Description Trap）

### 10.3 ADR ファイル名

- プロジェクト：`docs/adr/0001-event-sourced-orders.md`（連番）
- 個人：`~/.claude/decisions/2026-04-30-skill-set-architecture.md`（日付）

### 10.4 references/ 規約（補助ドキュメントの置き場）

スキルが参照する補助ドキュメント（cookbook / cheatsheet / 規約サンプル / 検出パターン集など）は、各スキルディレクトリ直下の `references/` に置く。

```
.claude/skills/<skill-name>/
├── SKILL.md
├── references/                    # Lazy: 必要なスキルだけ作る
│   ├── <topic>.md                 # 単体ドキュメント
│   └── ...
└── scripts/                       # 決定論的処理（既存規約）
```

**規約**：
- **Lazy creation**：必要になるまで作らない。空ディレクトリで pre-create しない
- **SKILL.md からの参照**：`see references/<topic>.md` の形でリンク。SKILL.md 本文を膨らませず progressive disclosure
- **PJ knowledge との境界**：`<project>/.claude/knowledge/` は **プロジェクト固有のドメイン知識**（API 仕様 / ビジネスルール）。`references/` は **スキルの汎用知識**（cookbook / cheatsheet）で全 PJ で共有
- **配置候補**（Phase 4 時点の想定）：
  - `code-review/references/` — 規約準拠チェックの観点リスト、よくある違反パターン
  - `systematic-debugging/references/` — 仮説立案テンプレ、検証コードのスニペット
  - `system-design/references/` — Out of Scope のチェック項目集
  - `writing-skills/references/` — 圧力シナリオの典型例
- **gc 連携**：`tool_use:Read` で 90 日参照されない references/ ファイルは gc が削除提案
- **wire-context 連携**：references/ 内のリンク切れも Sub D で監査対象

新規 PJ には `templates/` から雛形展開しない（references/ はスキル個別の知識なのでプロジェクト雛形に含めない）。

---

## 11. grill-me 精神の組み込み（system-design / brainstorming）

### 11.1 対話ループ

```
1. 質問 → 回答 → 「もう質問はない」と思う
2. 自問：「これ以上聞くことは本当にない？」
   → ある場合：もう 3 問追加
3. 出てきた load-bearing reason を ADR 候補として記録
4. CONTEXT.md にない用語を追加候補としてストック
5. セッション終了時：
   - ADR にすべき決定があるか提案
   - CONTEXT.md に追加すべき用語があるか提案
6. ユーザー承認 → ADR / CONTEXT.md 更新
```

### 11.2 質問軸チェックリスト（最低 7 軸）

各軸で 2 問以上聞くまで「質問終了」と判断しない：

- [ ] 目的：なぜこれが必要？
- [ ] 制約：技術・予算・期限・人員
- [ ] ユーザー：誰が使う？どう使う？
- [ ] 運用：保守・運用・モニタリング
- [ ] セキュリティ：認証・認可・データ保護
- [ ] パフォーマンス：応答速度・スケール
- [ ] エッジケース：失敗時・例外時

→ 「とにかく質問する」を構造化することで、grill-me の長所を取り込みつつ仕組みで担保。

---

## 11.5 サブエージェント戦略

superpowers のサブエージェントパターンを参考に、14 スキル全体での使い分けを定める。

### 11.5.1 基本判断軸

| 観点 | メインエージェント適 | サブエージェント適 |
|---|---|---|
| 対話性 | 対話あり | 独立タスク |
| context | ユーザーとの履歴必要 | 独立 context が望ましい |
| 重さ | 軽い | 重い（Read 大量・semantic 検索） |
| 並列性 | 不要 | 並列で得する |
| 検証 | 自己検証で OK | 独立した目が必要 |

### 11.5.2 14 スキル × サブエージェント方針

| スキル | 実行場所 | 理由 | 推奨モデル |
|---|---|---|---|
| `system-design` | メイン（heavy 時はサブ並列）| ユーザーとの濃密対話 + 視点別並列検討 | opus |
| `brainstorming` | メイン | ユーザーとの濃密対話・7 軸質問の網羅性が要る | opus |
| `writing-plans` | メイン（大型のみサブ） | 構造化と抜け漏れ検出を重視 | opus |
| `test-driven-development` | flexible（メインからも sub-driven 各サブからも呼ばれる） | 実装フェーズの汎用ゲート | sonnet |
| `systematic-debugging` | **サブ並列（仮説別）** | A/B/C を並列検証で時間短縮 | sonnet |
| `verification-before-completion` | flexible（メインの完了直前 / サブからの `[completed]` 受信時） | コマンド実行と一致確認、再利用性重視 | sonnet |
| `subagent-driven-development` | メイン+サブ | 自身がコントローラー | mixed |
| `code-review` | **サブ並列（4 観点）** | 独立した目（GateGuard +2.25）+ 多角的視点 | opus |
| `retro` | メイン | 即時・対話的 | sonnet |
| `caveman` | メイン | 圧縮処理だけ | sonnet/haiku |
| `writing-skills` | メイン | 対話的にスキル設計 | sonnet/opus |
| `gc` | サブ | usage.jsonl 解析が重い | haiku |
| `wire-context` | サブ | 全 ADR/knowledge スキャンが重い | sonnet |
| `investigate-context` | **サブ（必須）** ※heavy は並列 | 主 context を汚さず curated 結果のみ返す | haiku |

### 11.5.3 最重要原則：`investigate-context` は必ずサブエージェント

```
❌ メインで investigate-context を実行：
   主 context が CLAUDE.md / 知識 / ADR で膨れる
   → Lost in the Middle で他スキルの質が落ちる

✅ サブで investigate-context を実行：
   サブが独立 context で全部読む
   curated な結果（500-3000 tokens）だけ主に返す
   → 主の context は綺麗なまま
```

→ Section 4.2「ポインタのみ注入」と完全に整合。

### 11.5.4 サブエージェントへの context 渡し方（superpowers 流）

```
❌ Bad
「plan.md を読んで Task 3 を実装して」

✅ Good
「以下が Task 3 の全文です：[全文ペースト]
 実装ガイドライン：[該当部分のみ]
 アーキテクチャ文脈：[該当部分のみ]
 報告形式：Status (DONE/BLOCKED) + 変更ファイル + 自己レビュー結果」
```

**原則**：サブにファイルを読ませず、コントローラー（メイン）が必要な全文を組み立てて渡す。サブにセッション履歴は継承させない。

### 11.5.5 モデル選択戦略

```
haiku  : implementer / investigate-context / gc
         （機械的・並列性高・大量処理）

sonnet : debugging / TDD / verification / retro /
         caveman / wire-context
         （日常的な開発タスク）

opus   : code-review / system-design / brainstorming /
         writing-plans / writing-skills
         （設計判断・品質審査・アーキテクチャ・構造化）
```

各スキルの SKILL.md frontmatter で `model: <alias>` を指定。

### 11.5.6 実行パターン分類

```
┌───────────────────────────────────────────────────┐
│ パターン 1：純メイン（対話主体）                    │
│   system-design / brainstorming / writing-plans   │
│   verification / retro / caveman / writing-skills │
│   → ユーザー対話が主、サブ呼ばない                 │
├───────────────────────────────────────────────────┤
│ パターン 2：純サブ（他スキルから呼ばれる）          │
│   investigate-context                             │
│   → 必ずサブで実行、curated 結果を返す             │
├───────────────────────────────────────────────────┤
│ パターン 3：オーケストレーター + サブ群              │
│   subagent-driven-development                     │
│   test-driven-development（per タスクサブ）        │
│   → メインがコントローラー、サブが実行（逐次）      │
├───────────────────────────────────────────────────┤
│ パターン 4：独立サブで実行                          │
│   gc / wire-context                               │
│   → 重い・独立性必要・サブで完結（単独）           │
├───────────────────────────────────────────────────┤
│ パターン 5：並列分解 + 統合（Parallelization）      │
│   code-review / systematic-debugging /            │
│   investigate-context (heavy) /                   │
│   system-design (PRD heavy phase)                 │
│   → 観点・仮説・ソースを独立サブで並列実行          │
│     主が結果を統合（map-reduce）                   │
└───────────────────────────────────────────────────┘
```

### 11.5.7 SKILL.md での記述ルール

各スキルの SKILL.md frontmatter にサブエージェント要否を明示：

```yaml
---
name: investigate-context
description: |
  ...
  TRIGGER when: 他スキルが context を必要とした時
  SKIP: ユーザーへの直接応答に使わない
model: haiku
execution: subagent          # 必ずサブで実行
parallelization: sectioning  # heavy mode 時にソース別並列
---
```

#### `execution` フィールド
- `main` : メインのみ
- `subagent` : サブのみ
- `orchestrator` : メインがコントローラー、内部でサブを束ねる
- `flexible` : スキル内のロジックで判断

#### `parallelization` フィールド
- `none` : 並列しない（デフォルト）
- `sectioning` : 独立サブタスクを並列実行→統合
- `voting` : 同タスクを複数回実行→合意形成
- `flexible` : スキル内のロジックで判断（依存解析の結果やユーザー承認に応じて none / sectioning を切替）

---

## 11.5.8 並列実行戦略（Parallelization）

### Sectioning：独立タスクを並列分解

各サブエージェントが **異なる観点・スコープ** を担当し、結果を主が統合。

#### `code-review` での適用例

```
変更ファイル + 規約コンテキストを準備
        ↓
4 つの並列サブエージェントにディスパッチ:
  ┌─────────────────────────────────────────┐
  │ Sub A: 規約準拠レビュー (model: opus)    │
  │ Sub B: バグ・データ損失リスク (opus)     │
  │ Sub C: 冗長・簡素化機会 (sonnet)         │
  │ Sub D: アーキテクチャ・大局視点 (opus)   │
  └─────────────────────────────────────────┘
        ↓ 各サブが独立 context で分析
        ↓ 主に結果を返す
主：4 結果を統合し、Critical/Important/Minor で分類してレポート
```

#### `systematic-debugging` での適用例

```
バグ症状を確認 → 仮説 A / 仮説 B / 仮説 C を立てる
        ↓
3 つの並列サブエージェントにディスパッチ:
  Sub A: 仮説 A の検証コード作成→実行
  Sub B: 仮説 B の検証コード作成→実行
  Sub C: 仮説 C の検証コード作成→実行
        ↓
主：「どの仮説が正解か」を判定し、修正 plan を作る
```

#### `investigate-context` (heavy mode) での適用例

```
heavy depth が指定された
        ↓
4 つの並列サブエージェントにディスパッチ:
  Sub A: CLAUDE.md / CONTEXT.md を読んで関連抽出
  Sub B: .claude/knowledge/ から semantic に絞って読む
  Sub C: docs/adr/ から関連 ADR を絞って読む
  Sub D: memory/ から関連メモを抽出
        ↓
主（呼び出し元スキル）：4 結果を統合し curated context を返す
```

#### `system-design` (PRD heavy phase) での適用例

```
プロジェクト全体構想の発散フェーズ
        ↓
4 つの視点で独立検討:
  Sub A: technical 視点（アーキテクチャ・スタック）
  Sub B: business 視点（収益性・ステークホルダー）
  Sub C: UX 視点（ユーザー体験・導線）
  Sub D: ops 視点（運用・モニタリング・保守）
        ↓
主：4 視点の差分・矛盾・補完関係を整理し PRD に統合
```

### Voting：同タスクを複数実行→合意形成

重要な判断（アーキテクチャ選定など）で確度を上げる時に使う。

```
重要設計判断（例：DB に Postgres vs MongoDB）
        ↓
3 つの並列サブエージェントに同タスクをディスパッチ:
  Sub A: 評価依頼（model: opus）
  Sub B: 評価依頼（model: opus、context 追加）
  Sub C: 評価依頼（model: sonnet）
        ↓
主：3 結果が一致するか確認
  - 全員一致 → 合意・決定
  - 不一致 → 違いを比較してユーザーに提示
```

→ Voting は **system-design / brainstorming の重要判断時** にオプション利用。標準動作ではない。

### サブへの分割粒度の原則

| 粒度 | 適している | 避けるべき |
|---|---|---|
| 観点別（Sectioning） | code-review の 4 軸 | 仕事が密結合な場合 |
| 仮説別（Sectioning） | debugging の 3 仮説 | 仮説間に強い依存 |
| ソース別（Sectioning） | investigate-context の各ソース | ソース横断推論が必要 |
| モデル別（Voting） | 重要判断 | 通常の処理（コスト高） |

### 統合（Reduce）の責任

- **統合は呼び出し元スキル（メイン or オーケストレーター）が担当**
- サブエージェント同士は通信しない（superpowers の星型トポロジー踏襲）
- サブの出力フォーマットは事前に標準化しておく（13.2 未確定事項で言及済み）

### 並列のオーバーヘッド注意点

```
❌ 並列化を乱用しない
   - 単純なタスクで並列化すると分割・統合のコストが上回る
   - サブエージェント呼出にトークンコストが乗る
   - 並列実行はモデル推論の同時実行で課金

✅ 並列化が報われる条件
   - 各サブの仕事が 30 秒以上かかる重さ
   - 結果が独立している（依存ない）
   - 観点・仮説・ソースが明確に分割可能
   - 主の context を汚したくない（heavy 処理）
```

---

## 12. 実装フェーズ

### Phase 1：基盤 + 賢い MVP（8〜13 セッション）

**目的**：context-aware で自動活性化する TDD ワークフローを最初から成立させる。

**作るもの**：
- リポジトリ初期セットアップ（CLAUDE.md / README / scripts）
- スキル 7 個：`writing-skills` / `investigate-context` / `system-design` / `brainstorming` / `writing-plans` / `test-driven-development` / `verification-before-completion`
- インフラ：`activation-rules.json` / 2 hooks
- templates/

**完了時点で動くこと**：
- 自動活性化された TDD ワークフロー（system-design → brainstorming → plans → TDD → verify）
- semantic context 収集
- ADR 自動記録の流れ

### Phase 2：品質・大型実装サポート（3〜5 セッション）

- `code-review`（unified）
- `systematic-debugging`
- `subagent-driven-development`

### Phase 3：進化メカニズム（3〜4 セッション）

- `retro`（即時呼び出し型）
- `wire-context`（監査・修復）
- `gc`（陳腐化検出）
- 使用ログ拡張（PreToolUse / PostToolUse hook 追加で `usage.jsonl` を充実）
- `gc` と `usage.jsonl` の連携実装

### Phase 4：仕上げ（2〜3 セッション）

- `caveman`
- Phase 1〜3 で発見した不足の補完
- activation-rules.json チューニング
- references/ 充実

### 全体目安

合計 14 スキル / 4 フェーズ / 16〜25 セッション。

---

## 13. リスクと未確定事項

### 13.1 既知のリスク

1. **superpowers 完全置き換えのコスト**
   - 14 スキル全てを書き直す工数が大きい
   - Phase 1 が動くまで現行 superpowers との並行運用が必要かも
2. **investigate-context の semantic 検索の精度**
   - Claude の文脈理解に依存
   - 関連 context の取りこぼし or 過剰取得の懸念
3. **activation-rules.json のメンテナンス**
   - キーワード追加忘れで undertrigger
   - `wire-context` で監査するが、レイテンシが高い

### 13.2 未確定事項（次フェーズで決定）

- 各スキルの SKILL.md 詳細（個別 spec で決める）
- hook の実装言語（shell / TypeScript / Python）
- references/ を持つべきスキルの選定
- Phase 1 の具体的な着手順序（writing-skills を最初に書くか etc.）
- usage.jsonl のローテーション戦略（サイズ肥大対策）
- サブエージェント間の通信規約（report 形式の標準化）

---

## 14. 完了条件（Definition of Done）

### Phase 1 完了の判定

- [ ] `~/Documents/dev/skills/` で 7 スキルが書かれている
- [ ] `scripts/install.sh` で `~/.claude/` に展開できる
- [ ] hooks が動いている（プロンプト送信 → スキル名注入）
- [ ] 1 つの実機能を Phase 1 ワークフローだけで完成できる
- [ ] ADR が自動記録される
- [ ] superpowers プラグインがアンインストールできる

### スキルセット全体完了の判定

- [ ] 14 スキル全てが書かれている
- [ ] 各スキルが investigate-context を適切に呼んでいる
- [ ] retro → writing-skills → スキル更新のループが回せる
- [ ] gc / wire-context が定期的に走っている
- [ ] CLAUDE.md（個人 + PJ）が運用されている

---

## 付録 A：参照リポジトリ・原典

| リポジトリ | 採用要素 |
|---|---|
| `obra/superpowers` | プロセス強制設計、HARD-GATE、合理化封じパターン |
| `anthropics/skills` | description 設計、TRIGGER/SKIP パターン |
| `mattpocock/skills` | ADR 軽量化、CONTEXT.md、grill-me 精神、code-review unified |
| `diet103/claude-code-infrastructure-showcase` | UserPromptSubmit + activation-rules.json パターン |
| `glittercowboy/taches-cc-resources` | wire-context / gc のヒント（メタスキル） |

## 付録 B：ベンチマーク背景

- ペルソナだけは効かない（EMNLP 2024）
- コンテキスト精製：Lost in the Middle で 30%+ 性能低下
- 事前構造化：Harness 実験で +60% 品質向上（49.5 → 79.3）
- 独立クロスバリデーション：GateGuard で +2.25
- 行動プロトコルが重要（ペルソナ ≠ 役割の定義 + 報告フォーマット）
