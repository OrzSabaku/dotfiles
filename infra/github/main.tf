# 上から順に実行するプログラムではない！！！

# OpenTofu自体の設定
# fork元のterraformに由来するブロック
terraform {
  # 依存するプロパイダを宣言
  required_providers {
    # githubはここでの「引数」であり，オブジェクトを代入している
    github = {
      # OpenTofu Resistoryの識別子
      source  = "integrations/github"
      version = "6.13.0"
    }
  }

  # この部分はOpenTofuオリジナルらしい
  # 将来的に機密情報を含む可能性がある
  # stateとplanを暗号化
  encryption {
    key_provider "pbkdf2" "local" {
      passphrase = var.passphrase
    }
    method "aes_gcm" "local" {
      keys = key_provider.pbkdf2.local
    }
    # OpenTofuが記録している管理状態
    state {
      method   = method.aes_gcm.local
      enforced = true
    }
    # 保存された変更計画
    plan {
      method   = method.aes_gcm.local
      enforced = true
    }
  }
}

# 外部から受け取る入力値
# passphraseが仮引数
# ブロック内部が属性，オプション
variable "passphrase" {
  type = string
  # 秘匿するらしい？よくわからん
  sensitive = true
}

locals {
  visibility_label   = data.github_repository.dotfiles.visibility == "public" ? "公開" : "非公開"
  repository_summary = "${data.github_repository.dotfiles.full_name} (${local.visibility_label}, ${data.github_repository.dotfiles.default_branch})"
}

variable "repository_full_name" {
  type        = string
  default     = "OrzSabaku/dotfiles"
  description = "リポジトリの完全修飾名"
}

# 外部システムから情報を取得
# github_repositoryなるプロパイダに，full_nameで指定した
# リポジトリの情報を取得し，dotfilesという名前で保存するよう指定
# resourceは，「この名前で公開リポジトリが存在するという条件を維持したい」という宣言であり，内容が異なる．
data "github_repository" "dotfiles" {
  full_name = var.repository_full_name
}

# 外部に公開する出力値
output "repository" {
  value = {
    visibility         = data.github_repository.dotfiles.visibility
    default_branch     = data.github_repository.dotfiles.default_branch
    allow_merge_commit = data.github_repository.dotfiles.allow_merge_commit
    allow_rebase_merge = data.github_repository.dotfiles.allow_rebase_merge
    allow_squash_merge = data.github_repository.dotfiles.allow_squash_merge
  }
}

/*
┌──────────────────────────────┐
│ OpenTofu                     │
│                              │
│  variable "passphrase"       │
│           │                  │
│           ▼                  │
│     暗号化設定               │
│           │                  │
│           ▼                  │
│     State / Plan             │
│                              │
│  GitHub Provider             │
│           │                  │
│           ▼                  │
│  data.github_repository      │
│           │                  │
│           ▼                  │
│  output.repository           │
└──────────────────────────────┘
*/

output "repository_description" {
  value       = data.github_repository.dotfiles.description
  description = "GitHubリポジトリの説明文"
}

output "repository_summary" {
  value       = local.repository_summary
  description = "リポジトリ概要"
}
