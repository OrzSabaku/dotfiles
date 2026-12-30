# dotfiles

Omarchy・Fedora用のchezmoi設定．

## 導入

前提：chezmoi 2.75.0以上（`recipientsFiles` など新しい設定キーを使うため，古い版では暗号化設定が無視されうる）とRuby（Mozc設定のmodifyスクリプトなどで使う）．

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
