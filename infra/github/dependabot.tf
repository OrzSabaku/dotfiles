provider "github" {
  owner = "OrzSabaku"
}

resource "github_repository_dependabot_security_updates" "dotfiles" {
  repository = data.github_repository.dotfiles.name
  enabled    = true
}

# 既存の設定を初回の plan で確認し，apply で state に登録する．
import {
  to = github_repository_dependabot_security_updates.dotfiles
  id = "dotfiles"
}
