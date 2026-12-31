# このリポジトリで作業するエージェントへ

Fedora由来のdotfilesをOmarchyでも安全に使い，普段の操作を揃えるリポジトリです．
既存環境との競合を避け，動作を保ったまま元に戻せる変更を優先してください．

## 作業前の確認と安全な反映

1. `git status` で未コミットの変更を確認し，保護します．実ファイル，リンク先，読み込み順も確認してください．
2. `chezmoi source-path` で原本の場所を確認します．このリポジトリでは `home/` が表示されます．配置先を直接編集しないでください．
3. 内容の変更と配置の変更を分けます．配置を変える場合は，移行前後の内容と権限を比較してください．
4. `chezmoi diff` と `chezmoi apply --dry-run --verbose` で適用内容を確認します．競合は差分を見て解消し，通常の適用で `--force` を使わないでください．
5. `chezmoi apply` で反映し，`chezmoi verify` で確認します．Gitで原本を戻した場合も，実環境への反映には適用が必要です．過去の内容を見るだけなら `git show` を使います．

### 変更してよい範囲

- 依頼の範囲内で元に戻せる通常の作業は，その都度確認せずに進めてください．依頼外のツール導入や設定全体のリセットは行いません．
- chezmoi標準の安全機構を使います．独自インストーラーや毎回のバックアップ処理を作らず，`exact_` や `.chezmoiremove` で管理外ファイルを削除しないでください．
- `chezmoi apply` からパッケージ導入，mise更新，ログインシェル変更を自動実行しないでください．
- Omarchy本体の `/usr/share/omarchy/` は編集せず，標準設定への参照を維持します．デスクトップ・端末・Omarchy設定の作業では，利用可能なOmarchyスキルを使ってください．

### 個人設定と認証情報

- 秘密鍵，履歴，キャッシュ，ブラウザーの状態，生成テーマは管理対象外です．
- Gitの共有設定は `home/dot_config/git/config` に置きます．名前，メール，署名鍵のパス，認証ヘルパーは `~/.config/git/config.private` に分け，`git config --global` は使いません．
- `~/.config/git/config.private` と `~/.config/npm/npmrc` は `chezmoi edit` で編集します．原本にはage暗号文だけを保存し，配置先の権限は `600` にします．その他の認証情報は管理対象外です．

## 設計と配置

OSに依存しない設定は共通化し，OS固有の初期化とデスクトップ連携だけを分けます．移行の経緯だけを理由に設定を分けたり，同じ値を複製したりしないでください．

技術を学び，実際に試すことも目的です．規模や手間だけで見送らず，何を学べるか，どう検証し，元に戻せるかを示して導入を進めてください．
互換性のための分岐を追加・維持する前に，現在の環境で必要か確認します．保守の手間が増える場合は，原則として古いバージョンや設定のサポートを終了します．

### 原本の場所と役割

設定ファイルの配置・部分更新・OS差分はchezmoi，ツール・環境変数・タスク・パッケージ導入の宣言はmiseで管理します．

| 場所 | 役割 |
| --- | --- |
| `home/` | `.chezmoiroot` で指定したchezmoiの原本 |
| `home/dot_config/` | 共通設定と条件付きで配置するOS固有設定 |
| `home/.chezmoitemplates/<環境>/` | 同じ配置先で内容が異なるOS別設定．該当するテンプレートを直接編集する |
| `home/.chezmoiignore` | OS別の配置対象と除外条件 |
| `home/.chezmoi.toml.tmpl` | 初期化時の暗号化設定．OS判定には `.chezmoi.osRelease.id` を使う |
| `scripts/` | Rubyで書くセットアップとプラグイン更新．Zshの状態検証はZshに残す |
| `test/` | Minitestによる仮ホームへの配置とスクリプト・シェル・Git設定の検証 |
| `experiments/` | 通常の導入に含めない実験用設定 |

`dot_` は先頭の `.`，`private_` は非公開権限，`executable_` は実行権限，`empty_` は空ファイルの配置を表します．この規則の範囲で慣習的なファイル名を使います．
実環境には通常ファイルを配置します．管理対象から外したりOSを切り替えたりしても既存ファイルは残るため，切り替え時に確認してください．

### ホーム内のパス

- 設定・スクリプト・文書に端末固有の絶対パスを書かないでください．対象ツールが展開できる `~` や `$HOME` を使い，絶対パスが必要なら配置時または実行時に組み立てます．
- 設定・データ・状態・キャッシュは可能な範囲でXDG Base Directory Specificationに従います．起動・検出・認証に関わる配置はツールやOSの既定を尊重します．
- 既存ファイルの移行は，保存先の変更が公式にサポートされ，普段の全起動経路で使え，バックアップの整理などの利点がある場合に限ります．ホーム直下の項目を減らすためだけの一括移行は行いません．

## ツール別の方針

### AIエージェント

- グローバルの開発指示は `home/.chezmoitemplates/common/agent-instructions.md` に集約します．dotfiles固有の制約と検証方針はリポジトリ直下の `AGENTS.md` に記載します．
- Atuin・HerdrのフックとAtuin MCPの対象は `home/.chezmoidata.toml` で別々に指定します．コマンドの記録と履歴の参照を区別し，フックの追加だけでMCPの接続先を増やさないでください．
- フックは手動タスク `agents:setup`，MCPはchezmoiで管理します．対象を変更するときは，既存の接続が残るか削除されるかを確認し，他のサーバーや認証情報を保持してください．
- OpenCode V2の `~/.config/opencode/` では `AGENTS.md` と `opencode.json` だけを管理します．初回適用前に既存設定との差分を確認します．`cli.json`，プラグイン，認証情報は管理対象外です．OpenCodeは `~/.agents/skills/` を標準で読み込み，`~/.claude/skills/` の同名IDも後者優先で重複排除するため，`~/.config/opencode/skills/` へ管理対象を広げません．
- 共通Skillsの原本は `home/dot_agents/skills/<名前>/` に置き，`~/.agents/skills/<名前>/` へ通常ファイルとして配置します（OpenCode・Codex・Antigravity・Amp・Piが標準で参照します）．`~/.agents/skills/` と `~/.codex/skills/` の両方に実体を置くとCodexで重複登録されるため，`~/.codex/skills/` へは複製しません．
- `~/.agents/skills/` を自動読み込みしないClaude Code向けには，`home/dot_claude/skills/symlink_<名前>.tmpl` で `~/.agents/skills/<名前>` への個別シンボリックリンクを配置します．
- `~/.agents/skills/` と `~/.claude/skills/` には `omarchy*` や手動導入・同期済み（`synced/` 等）の管理外Skillsが混在するため，ディレクトリ単位のシンボリックリンク，`exact_`，`.chezmoiremove` は使いません．管理対象から外すときは `chezmoi destroy` で明示的に削除します．
- 外部Skillsを取り込む場合は配布元の `LICENSE` または `SKILL.md` の `license` を確認し，再配布と改変が許可されたものだけを採用してライセンス表記を保持します．更新時は自動取得や無確認適用を行わず，`git diff` と `chezmoi diff` で `SKILL.md`・`scripts/`・動的コマンドやフックの変更を確認してから取り込みます．

### miseとパッケージ管理

- `home/.chezmoitemplates/common/config/mise/` の `tools.toml` に両OSのツール一覧を集約し，`bootstrap.toml` にFedoraのパッケージ導入設定を置きます．OS別の一覧や手書きの除外一覧は作りません．
- `home/dot_config/mise/config.toml.tmpl` でOS別に振り分けます．環境変数，単一コマンドのタスク，mise自体の設定は同じディレクトリの `conf.d/` に用途別に置きます．
- 複数の処理を組み合わせるタスクは `home/dot_config/mise/tasks/` に置き，TOMLに制御処理を埋め込みません．状態管理や失敗の集計にはRuby，短いコマンドの連携にはシェルを使います．
- `[runtimes]` は常にmiseで管理します．Omarchy標準CLIは `expac` のローカルProvides情報を使って `[bootstrap.packages]` に振り分けます．`mise install` からOSパッケージを自動導入せず，更新もOmarchyに任せます．
- 普段使うツールは `gh`・`chezmoi` も含めて `latest` を指定し，miseで直接更新します．CIのテスト用バージョンは別に管理します．

### BashとZsh

- `home/.chezmoitemplates/common/{.bashrc,.zshrc}` の共通設定を配置時にOS別設定と結合します．対話設定は `~/.config/bash/bashrc` と `~/.config/zsh/.zshrc` に集約し，ホーム直下には起動に必要な処理だけを残します．
- Bash固有のrcや関数群をZshに読み込まないでください．Omarchyの主シェルはZshとし，Bashは復旧用に残します．実環境は `command -v zsh` と `getent passwd` で確認します．

#### Zshの初回導入

通常のユーザー端末で `~/.local/share/chezmoi/scripts/setup-zsh.rb` を実行します．
パッケージ導入，chezmoi初期化，生成内容の構文検証，適用，プラグイン取得，起動テストの順に進め，すべて成功してから `chsh` を実行します．
エージェント環境では `sudo` が制限される場合があるため，導入済みかは実環境で確認してください．

#### Sheldonと補完

- プラグイン，補完の検索先と初期化順，fzf・zoxide・Atuinの連携は `home/dot_config/sheldon/plugins.toml` に集約します．Zshは起動時に検証済みキャッシュを使うため，TOMLの編集だけでは既存環境に反映されません．
- CLI補完は `home/dot_config/sheldon/generate-completions.zsh` にまとめます．`_名前` を置くディレクトリは `fpath` に追加し，`名前.zsh` は `compinit` 後に `source` します．
- `scripts/update-zsh-plugins.rb` で新しいキャッシュと補完を生成・検証してから切り替えます．未導入CLIは省略し，導入済みCLIの生成に失敗した場合は以前のキャッシュと補完を保持します．
- Git・Docker・ComposeのエイリアスはOh My Zshから選んだファイルを使います．自作の旧Git短縮形は維持せず，`gwip` など上流のエイリアスも独自に除去・改変しません．

### GhosttyとNeovim

- Ghosttyの両OSの設定は `home/dot_config/ghostty/config.tmpl` に集約し，Omarchyの生成テーマは存在するときだけ読み込みます．
- 通常の `nvim` は共通のLazyVimを使い，Omarchyではテーマ一覧と再読み込みだけを追加します．旧 `nvim-personal` のリンクや関数は復活させないでください．

### Omarchyプラグイン

`dotfiles.idle` と `dotfiles.notifications` はMarketplace掲載済みです．それぞれ独立した公開リポジトリを別途チェックアウトして開発します．

- dotfilesで管理するのは有効化状態と標準コマンドによる導入手順だけです．開発用サブモジュール・公開用スクリプト・プラグイン本体のテストは置かず，独自の有効化ヘルパーを必須にしません．
- 実環境では `~/.config/omarchy/plugins/<ID>/` 内の独立したGitリポジトリから読み込みます．dotfilesから実行用コードをリンクしないでください．
- `omarchy plugin add` で導入し，変更の公開後は `omarchy plugin update` で反映します．必要に応じてシェルを再起動します．

### Rubyの開発

- 最新安定版を使い，CIと静的解析の対象バージョンを `.ruby-version` に揃えます．
- 標準ライブラリと既存ツールで実現できる範囲を確認し，実装や保守が簡単になる場合は外部gemを使えます．`Gemfile` と `Gemfile.lock` で管理し，実行時と開発・テスト用の依存を分けます．
- 実行時の依存を追加したら，初回導入と普段の起動方法で必要なgemを利用できることを確認し，導入手順を更新します．
- Linux x86_64用バイナリは `.github/workflows/native-scripts.yml` でビルドします．ローカル用のビルドタスクや実行モード切り替えは追加しません．

開発手順は[WikiのRubyスクリプトの開発](https://github.com/OrzSabaku/dotfiles/wiki/Ruby-Development)を参照してください．

## テストの設計

追加・変更の前に，保証する振る舞いと対象外の範囲を明確にします．管理外データ・認証情報の保持，OS別の配置範囲，失敗時に既存環境を壊さないことを優先します．

- Minitestと一時的なホームを使います．各テストは単独で実行でき，実行順や外部環境に依存しないようにします．パッケージ導入や `chsh` はモックに置き換えます．
- 一つのテストで一つの振る舞いを確かめます．テスト名で振る舞いを示し，本体から準備・操作・確認の流れと期待値を読み取れるようにします．失敗時には期待値，実際の値，原因が分かるようにしてください．
- テスト本体には分岐，ループ，期待値を組み立てる計算を持ち込みません．変換処理には小さな入力例と期待値を使い，現在の設定一覧から実装を再現しません．
- 外部から確認できる結果を検証し，内部構造や実行APIだけを変えてもテストが通るようにします．外部ツールの標準動作，管理ファイル数，設定値・ツール一覧の写し，原本との単純な一致は固定しません．
- 既存の内容を保持することが仕様の部分更新を除き，空白や改行は固定しません．
- 共通化より読みやすさを優先します（DAMP: Descriptive And Meaningful Phrases）．準備と実行には標準ライブラリとMinitestを優先し，ヘルパーは隔離・診断・繰り返しの準備が読みやすくなる範囲に絞ります．意図や期待値を隠す抽象化や汎用テスト基盤は作りません．

設計の参考資料は次のとおりです．個人のdotfilesでは，これらを目安として使います．

- Kent Beck [Test Desiderata](https://kentbeck.github.io/TestDesiderata/)
- Google [『Software Engineering at Google』第12章 Unit Testing](https://abseil.io/resources/swe-book/html/ch12.html)
- [xUnit Test Patterns](http://xunitpatterns.com/)

## 変更内容別の検証

変更に該当する項目を実行し，最後に `git diff --check` で差分を確認します．

| 変更対象 | 検証方法 |
| --- | --- |
| chezmoi構成 | `bundle exec rake test`．テンプレートはOmarchy・Fedoraの仮ホームで配置範囲，権限，管理外ファイルの保持を確認 |
| Rubyスクリプト | `ruby -c <ファイル>`，`bundle exec rake test`，`bundle exec rubocop --cache false` |
| Rubyネイティブ版 | CIでビルド後に `bundle exec ruby -Itest test/native_test.rb` を明示的に実行 |
| シェル | 構文検証と新しいシェルでの起動確認．Zsh未導入なら未検証と明記 |
| Ghostty | `ghostty +validate-config` |
| Hyprland Lua | `hyprctl reload`，`hyprctl configerrors`．ソケット接続に失敗した場合は成功扱いにせず，制約を報告 |
| Neovim | 共通設定単独とOmarchy追加設定ありの両方で確認．起動確認のためだけにプラグイン取得や外部ツール導入を発生させない |

## 文書の運用

- `README.md` は構成の概観，高頻度コマンド，Wikiや局所READMEへのリンクに絞ります．初回・OS別の詳細手順や個別の内部仕様は追記しません．
- GitHub Wikiを詳細手順，OS別設定，ツール連携の仕組み，補足メモの正本とします．`docs/` などに複製しません．Wikiの編集・送信は明示的な依頼がある場合だけ行います．
- `AGENTS.md` はエージェントが守るべき境界・禁止事項・検証方針に絞ります．READMEやWikiと使い方の説明を重複させないでください．
- `experiments/README.md` などの局所READMEには，そのディレクトリ内で完結する使い方や前提を書きます．
