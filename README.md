# dotfiles

## 導入

Gitの個人設定とnpmの認証設定を復号するため，[ageの秘密鍵](https://github.com/OrzSabaku/dotfiles/wiki/Chezmoi-Encryption)を `~/.config/chezmoi/key.txt` に用意してください．既存の `~/.config/git/config.private` と `~/.config/npm/npmrc` にローカルだけの変更があれば，適用前にリポジトリ外へ退避してください．

```sh
chezmoi init OrzSabaku
chezmoi diff
chezmoi apply --dry-run --verbose
chezmoi apply
```

- chezmoi の `.chezmoi.osRelease.id` で Omarchy と Fedora を自動判定します．それ以外の環境では適用を中止します．
- 以前 `[data.apps]` で無効にしたアプリの設定も配置対象になります．更新時は `chezmoi init` で設定を再生成し，適用前に差分を確認してください．
- パッケージ導入・ツール更新・ログインシェル変更は自動実行しません．

## 普段の操作

```sh
chezmoi edit ~/.config/starship.toml
chezmoi diff
chezmoi apply
```

- **原本の反映**: 管理元での編集（移動は `chezmoi cd`）や `git` で戻した変更は，`chezmoi diff` を確認してから `chezmoi apply` で反映します．リモート送信は手動です．
- **環境診断**: `mise -C "$HOME" run --skip-tools doctor` で管理ファイルの差分，必須CLI，Zsh，デスクトップを確認します（Rubyが必要）．`FAIL` があれば終了コードは1です．任意ツールの不足やセッションの制約は `SKIP` と表示します．`bwrap` が使えない場合，Zshはキャッシュの構文まで確認し，プラグインと補完の読み込みは省きます．
- **日常の更新**: `mise -C "$HOME" run --skip-tools update` で，グローバルのCLIツール，Zshプラグインと補完の順に更新します．`-C "$HOME"` でプロジェクトの同名タスクを避け，`--skip-tools` でタスク開始前の不足ツールの自動導入を省きます．OSパッケージの更新とdotfilesの取得・反映は別途行います．
  - 一括更新とZsh更新にはRubyが必要です．Rubyが未導入の場合は，先に `mise -C "$HOME" install ruby` を実行します．
  - CLIツールのみ：`mise -C "$HOME" run --skip-tools update:tools`
  - Zshプラグインと補完のみ：`mise -C "$HOME" run --skip-tools update:zsh`
- **Fedoraのアプリ導入**: `mise bootstrap --only files,packages --dry-run` で確認後，`--dry-run` を外して実行します．miseはVS Code，Teams for Linux，Unity Hubの `.repo` を管理し，既存の内容も更新します．ChatGPTは署名鍵とリポジトリを同梱する公式RPMから別途導入します．
- **実ファイル変更の取り込み**: 通常ファイルは `chezmoi re-add <パス>`，OS別テンプレートは `home/.chezmoitemplates/<環境>/` を直接編集します．
- **`modify_` テンプレート**: Codex・Amp・Pi・Discord は好みの項目だけ部分更新するため，`re-add` せず原本を編集します（認証情報・信頼設定・ウィンドウ状態は実ファイルに残ります）．
- **Gitの個人情報**: [個人設定](https://github.com/OrzSabaku/dotfiles/wiki/Git)は `chezmoi edit ~/.config/git/config.private` で編集します．
