#!/bin/sh
# MISE description="導入済みの対象エージェントにAtuinとHerdrの連携を設定する"
# MISE dir="{{ env.HOME }}"
set -eu

# 設定ディレクトリは他のツールも作るため，対象を明示し，実行コマンドの有無で絞る．
for agent in codex opencode pi agy copilot; do
  command -v "$agent" >/dev/null || continue
  atuin_agent=$agent
  herdr_agent=$agent
  if [ "$agent" = agy ]; then
    atuin_agent=antigravity
    herdr_agent=antigravity-cli
  fi

  if command -v atuin >/dev/null; then
    # 既存のMCP設定には触れず，フックだけを導入する．
    atuin setup --only --agent-history --agents "$atuin_agent"
  fi
  if command -v herdr >/dev/null; then
    herdr integration install "$herdr_agent"
  fi
done
