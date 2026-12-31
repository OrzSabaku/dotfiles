#!/usr/bin/env bash
set -euo pipefail
[[ $HOME == /home/tester && $EUID != 0 && -d /tmp/home ]]
actual=$(chezmoi execute-template '{{ .chezmoi.osRelease.id }}')
if [[ $actual != "$1" ]]; then
  echo "OS判定: 期待値=$1，実際=$actual" >&2
  exit 1
fi

source_dir=$HOME/.local/share/chezmoi
mkdir -p "$HOME/.local/share" "$HOME/.config/chezmoi"
mv /tmp/home "$source_dir"
chezmoi init

# テスト環境の鍵だけでGitとnpmのダミー設定を復号できるようにする．
for profile in fedora omarchy; do
  key="/tmp/$profile.key"
  if [[ $profile == "$1" ]]; then key=$HOME/.config/chezmoi/key.txt; fi
  chezmoi age-keygen --output "$key"
  name="recipients-$profile.txt"
  sed -n 's/^# public key: //p' "$key" > "$HOME/.config/chezmoi/$name"
  cp "$HOME/.config/chezmoi/$name" "$source_dir/dot_config/chezmoi/$name"
done
mkdir -p "$source_dir/dot_config/npm"
printf '[user]\n  name = Test\n' | chezmoi encrypt --output "$source_dir/dot_config/git/encrypted_private_config.private.age"
echo 'registry=https://example.test/' | chezmoi encrypt --output "$source_dir/dot_config/npm/encrypted_private_npmrc.age"

chezmoi apply --dry-run --no-tty
chezmoi apply --no-tty
chezmoi verify
bash -n "$HOME/.config/bash/bashrc"
zsh -n "$HOME/.config/zsh/.zshrc"
if [[ $1 == omarchy ]]; then
  grep -q 'pacman:nvim' "$HOME/.config/mise/config.toml"
else
  [[ $(dconf read /org/gnome/desktop/interface/color-scheme) == "'prefer-dark'" ]]
fi
echo "$1: OK"
