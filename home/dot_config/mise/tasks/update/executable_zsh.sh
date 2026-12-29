#!/bin/sh
# MISE description="Zshプラグインと補完を更新する"
# MISE dir="{{ env.HOME }}"

source_dir=$(chezmoi source-path) || exit 1
exec "$source_dir/../scripts/update-zsh-plugins.rb"
