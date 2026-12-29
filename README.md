# dotfiles

Omarchy・Fedora用のchezmoi設定．

## 導入

```sh
chezmoi init OrzSabaku
chezmoi diff
chezmoi apply --dry-run --verbose
chezmoi apply
```

[age鍵](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi-Encryption) · [Omarchy](https://github.com/OrzSabaku/dotfiles/wiki/Omarchy) · [Fedora](https://github.com/OrzSabaku/dotfiles/wiki/Fedora)

## コマンド逆引き

| 用途 | コマンド | 詳細 |
| --- | --- | --- |
| 原本を編集 | `chezmoi edit <target>` | [chezmoi](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi) |
| 差分・反映 | `chezmoi diff` · `chezmoi apply` | [chezmoi](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi) |
| 環境診断 | `mise -C "$HOME" run --skip-tools doctor` | [mise](https://github.com/OrzSabaku/dotfiles/wiki/Tools-and-Packages) |
| CLI・Zsh更新 | `mise -C "$HOME" run --skip-tools update` | [mise](https://github.com/OrzSabaku/dotfiles/wiki/Tools-and-Packages) |
| 実ファイルを取り込み | `chezmoi re-add <target>` | [chezmoi](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi) |
| Fedoraパッケージ | `mise bootstrap --only files,packages --dry-run` | [Fedora](https://github.com/OrzSabaku/dotfiles/wiki/Fedora) |

[Wiki](https://github.com/OrzSabaku/dotfiles/wiki)
