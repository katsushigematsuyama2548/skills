---
name: wire-context
description: |
  知識・スキル・ADR・activation-rules.json のリンク整合性をサブで監査し、ドリフトと矛盾を検出して修復案を提示する。
  TRIGGER when: 「リンク整合性監査」「context 同期チェック」「wire-context」「ADR と CLAUDE.md ずれてないか」「スキル trigger と description ズレてないか」と発言があった時 / 月次メンテ / 大規模リファクタ後 / retro 後
  SKIP: 通常のコーディング、新規スキル作成（→ writing-skills）、ファイル削除提案（→ gc）、純粋な質問・調査
model: sonnet
execution: subagent
parallelization: sectioning
---

## HARD-GATE（冒頭で必ず守る）

1. **監査前にユーザーへ修復権限を明示確認**：「監査のみ」か「監査 + 修復提案」かを聞き、承認なしに編集しない。
2. **整合性問題を見つけても自動修復しない**：必ず diff を提示 → ユーザー承認 → 編集。承認スキップは違反。

破ったら即座に停止して報告。

## 入力

- `project_root`: プロジェクトルート絶対パス（任意、未指定なら cwd）
- 対象スコープ：`<root>/.claude/`（PJ 固有）と `~/.claude/`（個人横断）両方を選択可

## ワークフロー（4 軸 sectioning 並列）

監査前に対象ファイル一覧を main が enumerate し、各サブに以下の input をペーストして渡す（superpowers 流、サブに Read させない、独立 context、履歴非継承）：

```
## 監査軸
[A/B/C/D のいずれか + 対応 spec section]
## 入力ファイル本文
[該当ファイル全文をペースト]
## 観点ガイドライン
[各軸固有の検査項目]
## 報告フォーマット
[下記の OK/Drift/Conflict/Suggested Fix で返せ]
```

### Sub A: Description ↔ activation-rules.json 同期（spec 5.4）
- 各 SKILL.md の `description` の TRIGGER when 句のキーワードが `activation-rules.json` の `triggers.keywords` にあるか
- 逆方向（rules.json にあるが description にない）も検出

### Sub B: Foundational ADR ↔ CLAUDE.md 整合（spec 6.6）
- `docs/adr/` の「常時適用すべき」決定が CLAUDE.md にも要約されているか
- ADR が `Status: superseded` なのに CLAUDE.md に残っていないか

### Sub C: ADR 同士のコンフリクト（spec 6.5）
- ADR-A の決定が ADR-B と矛盾していないか
- `Status: superseded by ADR-NNNN` のチェーン整合
- 出力テンプレ：`_Contradicts ADR-NNNN — but worth reopening because…_`（spec 6.5）

### Sub D: knowledge ↔ CONTEXT.md ↔ ADR 循環参照（spec 拡張、retro 後の knowledge ネットワーク健全性）
- knowledge ファイル間の `[link](path)` が壊れていないか
- CONTEXT.md の用語が ADR / knowledge から参照可能か

### サブ出力フォーマット（標準化必須）
```
## OK
- <file:line> 概要
## Drift
- <file:line> 期待 vs 実態
## Conflict
- <file:line> 矛盾内容（Sub C は spec 6.5 テンプレ準拠）
## Suggested Fix
- <file:line> 修正案 diff
```

## 統合（Reduce、main 担当）

4 サブ結果を統合し severity 分類：

| Severity | 例 |
|---|---|
| Critical | 壊れたリンク、ADR 同士の決定矛盾 |
| Important | superseded ADR が CLAUDE.md に残存、description ↔ keywords 同期切れ |
| Minor | 用語の参照切れ、表記揺れ |

修復 diff を生成 → ユーザー提示 → **承認後のみ** 編集。

## Lazy Creation 哲学（mattpocock 流）

CONTEXT.md / docs/adr / activation-rules.json が **不在なら flag せず該当軸をスキップ**。warn しない。「ファイルがないので軸 X はスキップしました」を 1 行報告のみ。

## 頻度ガイドライン

- **月次メンテ**として定期実行
- **retro 後** / **大規模リファクタ後** に随時実行

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "監査は重いから後回し" | 後回しの蓄積で reading の context 汚染が進行する |
| "リンク切れは大したことない" | 後続スキルが古い前提で動いて壊れる |
| "Sub 並列はオーバーヘッド" | 4 軸が独立で並列で得する代表例（spec 11.5.8） |
| "自動修復で時短" | ユーザー確認なし変更は HARD-GATE 違反 |
| "Lazy だから不在 = 監査不要、警告出すべき" | Lazy 違反、不在は黙ってスキップ |

## Red Flags（STOP）

- 不在ファイルを警告として扱った
- 未承認で修復を実行した
- サブを並列起動せず逐次に流した（spec 11.5.8 違反、本スキルの存在意義の半分が消える）
- 4 軸のうち 1〜2 軸だけで完了報告した
- description の TRIGGER 句以外まで監査範囲を広げた（スコープ逸脱）

## Self-Review チェックリスト

- [ ] HARD-GATE をユーザーに提示し承認を得た
- [ ] 4 軸すべてを並列ディスパッチした
- [ ] サブにファイル一覧ではなく本文をペーストした
- [ ] サブ出力フォーマットが OK / Drift / Conflict / Suggested Fix で揃っている
- [ ] severity が Critical / Important / Minor で分類されている
- [ ] 修復は承認後にのみ実行した
- [ ] 不在ファイルを warn せずスキップした
- [ ] Token 上限以内（本文 < 500 words）

## Related Skills

- 呼ぶ可能性：`investigate-context`（軸別調査の補助）
- 呼ばれる元：`retro`（気づき発生時）/ 月次メンテのトリガー
- 隣接：`gc`（削除提案担当、本スキルは整合性のみ）
