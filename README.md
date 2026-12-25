# dotfiles

## 導入

Gitの個人設定とnpmの認証設定を復号するため，[ageの秘密鍵](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi-Encryption)を `~/.config/chezmoi/key.txt` に用意してください．既存の `~/.config/git/config.private` と `~/.config/npm/npmrc` にローカルだけの変更があれば，適用前にリポジトリ外へ退避してください．

```sh
chezmoi init OrzSabaku
chezmoi diff
chezmoi apply --dry-run --verbose
chezmoi apply
```

- `init` で環境（`omarchy` / `fedora`）を選びます．選択は `~/.config/chezmoi/chezmoi.toml` に保存され，`chezmoi init --prompt` で選び直せます．
- 以前 `[data.apps]` で無効にしたアプリの設定も配置対象になります．更新時は `chezmoi init` で設定を再生成し，適用前に差分を確認してください．
- パッケージ導入・ツール更新・ログインシェル変更は自動実行しません．

## 普段の操作

```sh
chezmoi edit ~/.config/starship.toml
chezmoi diff
chezmoi apply
```

- **原本の反映**: 管理元での編集（移動は `chezmoi cd`）や `git` で戻した変更は，`chezmoi diff` を確認してから `chezmoi apply` で反映します．リモート送信は手動です．
- **CLIツールの更新**: miseで管理するツールは `mise upgrade` で更新します．`gh` と `chezmoi` だけなら `mise upgrade gh chezmoi` です．
- **Fedoraのアプリ導入**: RPM Fusionと外部リポジトリを[準備](home/.chezmoitemplates/fedora/setup-repositories.rb.tmpl)し，`mise bootstrap packages apply --manager dnf --dry-run` で確認後，`--dry-run` を外して実行します．COPRはmiseが有効化します．
- **実ファイル変更の取り込み**: 通常ファイルは `chezmoi re-add <パス>`，OS別テンプレートは `home/.chezmoitemplates/<環境>/` を直接編集します．
- **`modify_` テンプレート**: Codex・Amp・Pi・Discord は好みの項目だけ部分更新するため，`re-add` せず原本を編集します（認証情報・信頼設定・ウィンドウ状態は実ファイルに残ります）．
- **Gitの個人情報**: [個人設定](https://github.com/OrzSabaku/dotfiles/wiki/Git)は `chezmoi edit ~/.config/git/config.private` で編集します．
