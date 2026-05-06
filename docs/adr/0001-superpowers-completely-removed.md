# ADR-0001: superpowers との完全分離（共存しない）

## Decision

superpowers プラグイン本体（`superpowers@claude-plugins-official` v5.0.7）を `/plugin` 経由でアンインストールし、`~/.claude/plugins/cache/claude-plugins-official/superpowers` も削除。さらに自リポ内に残っていた mattpocock 由来 11 スキル（`diagnose` / `grill-me` / `grill-with-docs` / `improve-codebase-architecture` / `setup-matt-pocock-skills` / `tdd` / `to-issues` / `to-prd` / `triage` / `write-a-skill` / `zoom-out`）を削除し、自作 14 スキルのみで運用する。

## Why

spec §2 原則 2「superpowers は完全に置き換え（共存しない）」を字面通り遵守するため。共存させると同名 skill の名前空間衝突・起動曖昧性・維持コスト 2 倍化が起きる。`grill-me` 精神等の概念は自作 `brainstorming` / `system-design` に組み込み済。代償として superpowers 固有の 4 機能（`using-superpowers` / `receiving-code-review` / `finishing-a-development-branch` / `using-git-worktrees`）を諦めた。これらが必要になった時点で自作する判断。
