# dotfiles

Omarchy・Fedora用のchezmoi設定．

## 導入

前提：`recipientsFiles` に対応したchezmoi 2.75.0以上と[age秘密鍵](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi-Encryption)（`~/.config/chezmoi/key.txt`）を用意します．

Rubyがない場合（Linux x86_64）は，miseを用意し，`chezmoi init OrzSabaku` で原本を取得します．`bootstrap` を含む `dotfiles-scripts-linux-x86_64.tar.gz` を検証・展開し，一般ユーザーで `./bootstrap` を実行します．

差分を確認し，mise設定の配置とRubyの導入，続いて全体の配置をそれぞれ `y` で承認します．中断後は同じコマンドで再開できます．差分には個人設定が含まれるため，端末出力を共有しないでください．

Rubyがある場合は次の手順で配置します．

```sh
chezmoi init OrzSabaku
chezmoi diff
chezmoi apply --dry-run --verbose
chezmoi apply
```

[age鍵](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi-Encryption) · [Omarchy](https://github.com/OrzSabaku/dotfiles/wiki/Omarchy) · [Fedora](https://github.com/OrzSabaku/dotfiles/wiki/Fedora)

## コマンド逆引き

作業場所：`chezmoi cd`

| 用途 | コマンド | 詳細 |
| --- | --- | --- |
| 原本を編集 | `chezmoi edit <target>` | [chezmoi](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi) |
| 差分・反映 | `chezmoi diff` · `chezmoi apply` | [chezmoi](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi) |
| 環境診断 | `mise run doctor` | [mise](https://github.com/OrzSabaku/dotfiles/wiki/Tools-and-Packages) |
| CLI・Zsh更新 | `mise run update` | [mise](https://github.com/OrzSabaku/dotfiles/wiki/Tools-and-Packages) |
| Atuin・Herdrのフックを設定 | `mise run --global agents:setup` | [対象一覧](home/.chezmoidata.toml)のうち，導入済みのものだけに適用．Atuin MCPはchezmoiで管理 |
| 実ファイルを取り込み | `chezmoi re-add <target>` | [chezmoi](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi) |
| Fedoraパッケージ | `mise bootstrap --only files,packages --dry-run` で確認し，`--dry-run` を外して再実行（外部リポジトリの配置も含む） | [Fedora](https://github.com/OrzSabaku/dotfiles/wiki/Fedora) |
| テスト・静的解析 | `mise run test` · `mise run lint` | [開発](https://github.com/OrzSabaku/dotfiles/wiki/Ruby-Development) |
| Gitフックを有効化 | `mise install gitleaks` · `mise run hooks:install` | [コミット前](scripts/hooks/pre-commit) · [プッシュ前](scripts/hooks/pre-push) |
| コンテナで配置検証 | `mise run test:fedora` · `mise run test:omarchy` | [コンテナ](tests/containers/) |
| 言語統計を生成 | `mise run language-stats` | `tmp/language-stats/LANGUAGES.md` |

`hooks:install` は `core.hooksPath` を上書きします．実行前に `git config --show-origin --get core.hooksPath` で元の値を控え，未設定なら `.git/hooks/` を確認してください．

[Wiki](https://github.com/OrzSabaku/dotfiles/wiki)
