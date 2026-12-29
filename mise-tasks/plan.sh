#!/usr/bin/env bash
#MISE description=""
#MISE dir="infra/github"
set -euo pipefail

TF_VAR_passphrase=$(chezmoi decrypt ~/.local/share/dotfiles/opentofu/github.passphrase.age)
export TF_VAR_passphrase
GITHUB_TOKEN=$(gh auth token)
export GITHUB_TOKEN
tofu plan
