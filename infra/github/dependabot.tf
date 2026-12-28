resource "github_repository_vulnerability_alerts" "dotfiles" {
  repository = github_repository.dotfiles.name
  enabled    = true
}

import {
  to = github_repository_vulnerability_alerts.dotfiles
  id = "dotfiles"
}

resource "github_repository_dependabot_security_updates" "dotfiles" {
  repository = github_repository.dotfiles.name
  enabled    = true

  # セキュリティ更新には脆弱性アラートが必要．
  depends_on = [github_repository_vulnerability_alerts.dotfiles]
}

# 既存の設定を初回の plan で確認し，apply で state に登録する．
import {
  to = github_repository_dependabot_security_updates.dotfiles
  id = "dotfiles"
}
