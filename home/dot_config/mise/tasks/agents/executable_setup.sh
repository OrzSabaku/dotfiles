#!/bin/sh
# MISE description="導入済みの対象エージェントにAtuinとHerdrの連携を設定する"
# MISE dir="{{ env.HOME }}"
set -eu

# 設定ディレクトリは他のツールも作るため，対象を明示し，実行コマンドの有無で絞る．
for agent in codex opencode pi; do
  command -v "$agent" >/dev/null || continue
  if command -v atuin >/dev/null; then
    # MCP設定はchezmoiで管理する．
    atuin setup --only --agent-history --agents "$agent"
  fi
  if command -v herdr >/dev/null; then
    herdr integration install "$agent"
  fi
done
