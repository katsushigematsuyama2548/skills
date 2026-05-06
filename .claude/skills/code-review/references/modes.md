# code-review の 2 Mode 詳細

`SKILL.md` の Mode 表と起動条件分岐から呼ばれる。

## Diff Review Mode（標準）

PR / commit / マージ前確認で発火。

### Phase 0: 入力収集

1. `git diff --name-only <base>..HEAD` で変更ファイル列挙
2. 各ファイルの完全 diff を取得（`git diff <base>..HEAD -- <file>`）
3. `investigate-context` を depth=heavy で呼び、規約 context を curated に取得
4. 起動条件分岐を判定（3 行以下 1 ファイル → メイン直接 / それ以外 → 4 サブ並列）

### サブへの渡し方

各サブには以下をペーストして渡す（Read させない）：

- 全 diff（ファイルごとに区切る）
- 変更ファイルのフルパス一覧
- 規約 context 抜粋（CLAUDE.md / ADR / knowledge から該当箇所のみ）

## Existing Code Diagnose Mode

「この既存コード診断して」「improve / refactor 候補を見つけて」「diagnose」「simplify」「zoom-out」相当の依頼で発火。spec §3.1「unified: review + diagnose + simplify + zoom-out」の diagnose 系。

### Phase 0: 入力収集

1. ユーザー指定の対象ファイル / ディレクトリを Read で全文取得
2. 関連ファイル（import 元 / 呼び出し元）も列挙して Read
3. `investigate-context` を depth=heavy で呼び、規約 context を取得
4. 起動条件分岐は不要（必ず 4 サブ並列、対象規模が小さい時は B/C のみに絞る運用）

### サブへの渡し方

各サブに以下をペーストして渡す：

- 対象ファイル全文
- 関連ファイル抜粋（import / 呼出先）
- 規約 context 抜粋

## 共通：4 観点（A/B/C/D）

両 mode で同じ観点。`SKILL.md` の Phase 1 表を参照。
