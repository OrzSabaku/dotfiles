provider "github" {
  owner = "OrzSabaku"
}

resource "github_repository" "dotfiles" {
  name         = "dotfiles"
  visibility   = "public"
  description  = "OmarchyおよびFedoraを管理するdotfiles．以下のリンクは自作の言語統計．"
  homepage_url = "https://tinyurl.com/REPOLANGUAGES"
  topics       = ["config", "dotfiles", "fedora", "linux", "omarchy"]

  has_issues   = true
  has_projects = true
  has_wiki     = true

  allow_merge_commit     = true
  allow_rebase_merge     = true
  allow_squash_merge     = true
  delete_branch_on_merge = false

  # Rを除いたCUDの振る舞い
  lifecycle {
    # 削除や削除を伴う計画の再作成を拒否する
    prevent_destroy = true
  }
}

import {
  to = github_repository.dotfiles
  id = "dotfiles"
}
