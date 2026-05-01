---
name: gc
description: |
  ~/.claude/usage.jsonl を解析して陳腐化したスキル / knowledge / ADR を検出し、削除提案 PR を 1 ファイル 1 PR で GitHub に作成する。
  TRIGGER when: 「gc」「陳腐化検出」「使ってないスキル削除」「knowledge 整理」「月次クリーンアップ」と発言があった時 / 月次メンテ / Phase 完了時の総点検
  SKIP: 個別ファイルの即時削除（ユーザーが直接実行）、新規追加（→ writing-skills / retro）、リンク切れ修復（→ wire-context）
model: haiku
execution: subagent
parallelization: none
---

## HARD-GATE（破ったらやり直し）

1. **自動削除しない。必ず PR 経由でユーザー判断を仰ぐ**（PR マージ = 削除承認、クローズ = 保持）
2. **1 ファイル 1 PR の粒度を絶対に破らない**（バルク PR 禁止：部分承認できなくなる）
3. **usage.jsonl を読まずに削除候補を推測しない**（証拠がなければ提案しない）
4. **直接 `rm` / `git rm` を実行しない**（ブランチ作成 → 削除 → PR、の経路のみ）

## 入力

- `usage_log`: `~/.claude/usage.jsonl` の絶対パス（必須）
- `scope`: `global`（~/.claude/）/ `project`（PJ .claude/）/ `both`（デフォルト both）
- `period_days`: 集計期間（デフォルト 90 日、ユーザー指定可）

## ワークフロー

### 1. usage.jsonl を読む
- 存在しなければ「usage.jsonl が見つからないため gc を skip」を 1 行返して exit（Lazy）
- 行数が多ければ近 `period_days` 分のみ抽出
- type 別に集計：`skill_load` / `tool_use`（`name:Read` の `path` 含む）

### 2. 検出パターン（spec 5.5 準拠）

| 検出 | 条件 | アクション |
|---|---|---|
| 未使用スキル | `skill_load` が `period_days` 以上ない | 削除提案 |
| 未読 knowledge | `tool_use:Read` の path が `period_days` 以上未出現 | 削除 or 統合提案 |
| superseded ADR | `Status: superseded` を grep で検出 | `docs/adr/archive/` へ移動提案 |
| undertrigger スキル | activation-rules.json に triggers 定義あり、`skill_load` が `period_days` で 0 or 1 件以下 | description / triggers 見直し提案 |
| 重複 knowledge | ファイル名 + 1 行目のセマンティック類似度が高い | merge candidate として統合提案 |

### 3. 誤検出ガード（候補から除外）

- 直近 7 日に新規作成されたファイル（**mtime ベース**：`stat -f %m` / `find -newermt`）
- `_archive/` / `_staged/` 配下
- 冒頭に `<!-- keep -->` コメントを含むファイル

skill_call（呼出ネットワーク）は usage.jsonl に記録されないため集計対象外。`skill_load` と `tool_use` の 2 種のみで判定する。

### 4. PR 作成（候補ごとに独立）

各 candidate につき：
1. branch を作成（例：`gc/remove-<slug>`）
2. 該当ファイルを 1 件だけ削除 / 移動
3. `gh pr create` で PR を 1 件作成
4. PR タイトル：`gc: <reason> <file>`
5. PR body に必ず含める：
   - 使用ログ抜粋（最終アクセス日 / 呼出回数 / 参照ネットワーク内位置）
   - 「マージ = 削除承認、クローズ = 保持」明記
6. PR ラベル：`gc`

### 5. 失敗ハンドリング

- 1 PR 失敗 → 残りは続行
- 全件失敗 → ユーザーへ 1 通レポート（候補リスト + 失敗理由）

## 合理化封じ Table

| 言い訳 | 実態 |
|---|---|
| "未使用 = 削除して良い" | ユーザーが意図的に温存している可能性。PR 経由必須 |
| "バルクで 1 PR にすれば速い" | 1 ファイル 1 PR を破ると部分承認できず、結局全件 close される |
| "90 日は短すぎ / 長すぎ" | 90 日固定が default。ユーザー指定で変更可 |
| "PR 作成は重いから直接削除" | 不可逆操作の自動実行は HARD-GATE 違反 |
| "重複検出は曖昧だから飛ばす" | merge candidate として PR で問えば良い |
| "usage.jsonl ない → 推測で出す" | Lazy 違反。1 行レポートで黙って exit |

## Red Flags（考えたら STOP）

- usage.jsonl を読まずに削除候補を「推測」で出す
- 直接 `rm` / `git rm` を実行
- 1 PR にバルク
- 直近 7 日のファイルを候補に含める
- "ユーザー確認なしでアーカイブだけならいい" → アーカイブ移動も PR 経由

## Self-Review チェックリスト

- [ ] HARD-GATE 4 項目を破っていない
- [ ] 候補ごとに別 branch / 別 PR
- [ ] PR body に使用ログ抜粋と「マージ = 削除承認」が入っている
- [ ] 誤検出ガード 3 種を全候補に適用した
- [ ] usage.jsonl が無い場合に黙って exit した
- [ ] Token 上限以内

## Related Skills

- 呼ぶ可能性：`investigate-context`（候補ファイルの周辺 context 取得）
- 呼ばれる元：月次メンテ / Phase 完了時の総点検
