terraform {
  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }

  encryption {
    key_provider "pbkdf2" "local" {
      passphrase = var.passphrase
    }
    method "aes_gcm" "local" {
      keys = key_provider.pbkdf2.local
    }
    state {
      method   = method.aes_gcm.local
      enforced = true
    }
    plan {
      method   = method.aes_gcm.local
      enforced = true
    }
  }
}

variable "passphrase" {
  type      = string
  sensitive = true
}

data "github_repository" "dotfiles" {
  full_name = "OrzSabaku/dotfiles"
}

output "repository" {
  value = {
    visibility         = data.github_repository.dotfiles.visibility
    default_branch     = data.github_repository.dotfiles.default_branch
    allow_merge_commit = data.github_repository.dotfiles.allow_merge_commit
    allow_rebase_merge = data.github_repository.dotfiles.allow_rebase_merge
    allow_squash_merge = data.github_repository.dotfiles.allow_squash_merge
  }
}
