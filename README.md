# dotfiles

## 導入

```sh
chezmoi init OrzSabaku
chezmoi diff
chezmoi apply --dry-run --verbose
chezmoi apply
```

- `init` で環境（`omarchy` / `fedora`）と管理対象アプリを選びます．選択は `~/.config/chezmoi/chezmoi.toml` に保存され，`chezmoi init --prompt` で選び直せます．
- パッケージ導入・ツール更新・ログインシェル変更は自動実行しません．

## 普段の操作

```sh
chezmoi edit ~/.config/starship.toml
chezmoi diff
chezmoi apply
```

- **原本の反映**: 管理元での編集（移動は `chezmoi cd`）や `git` で戻した変更は，`chezmoi diff` を確認してから `chezmoi apply` で反映します．リモート送信は手動です．
- **CLIツールの更新**: miseで管理するツールは `mise upgrade` で更新します．`gh` と `chezmoi` だけなら `mise upgrade gh chezmoi` です．
- **実ファイル変更の取り込み**: 通常ファイルは `chezmoi re-add <パス>`，OS別テンプレートは `home/.chezmoitemplates/<環境>/` を直接編集します．
- **`modify_` テンプレート**: Codex・Amp・Pi・Discord は好みの項目だけ部分更新するため，`re-add` せず原本を編集します（認証情報・信頼設定・ウィンドウ状態は実ファイルに残ります）．
- **Gitの個人情報**: 既定では `~/.config/git/config.private` を[マシンごとに設定](https://github.com/OrzSabaku/dotfiles/wiki/Git)します．[ageで暗号化して共有](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi-Encryption)する場合は，既存の `config.private` をリポジトリ外にバックアップしてから，鍵を準備し，`chezmoi init`（初期化済みなら `chezmoi init --prompt`）で有効にします．適用前に `chezmoi diff ~/.config/git/config.private` で差分を確認してください．
