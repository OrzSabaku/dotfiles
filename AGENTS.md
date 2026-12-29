# このリポジトリで作業するエージェントへ

## 目的とユーザーの方針

Fedora由来のdotfilesを，Omarchyでも安全に使い，普段の操作を揃えるリポジトリです．
OSに依存しない設定は積極的に共通化し，OS固有の初期化・デスクトップ連携だけを分離してください．
単なる移行の経緯を理由に設定を分けたり，同じ値を複製したりしないでください．
ユーザーは復旧の手間と既存環境との競合を懸念しています．動作を保ち，戻せる変更を優先します．

このプロジェクトでは，技術を学び，実際に試すことも目的です．
個人のdotfilesには大掛かりに見える仕組みも，学べることがあれば積極的に提案し，導入を進めてください．
規模や手間だけを理由に見送らず，何を学べるか，どう検証し，元に戻せるかを具体的に示してください．

後方互換性の維持で保守の手間が増える場合は，原則として古いバージョンや設定のサポートを終了してください．
互換性のための分岐を追加したり残したりする前に，現在の利用環境で本当に必要かを確認してください．

## 構成

原本の場所は `chezmoi source-path` で確認してください．このリポジトリでは `home/` が表示されます．

- `home/`: chezmoiのsource state．`.chezmoiroot` でこのディレクトリを指定します．
- `home/dot_config/`: OSに依存しない設定と，条件付きで配置するOS固有設定．
- `home/.chezmoitemplates/<環境>/`: `.zshrc` など，同じ配置先で内容が異なるOS別設定．
- `home/.chezmoiignore`: OS固有の配置対象を指定します．共通設定をOS別に複製しないでください．
- `home/.chezmoi.toml.tmpl`: 初期化時に暗号化設定を生成します．OSの判定には `.chezmoi.osRelease.id` を使います．
- `experiments/`: 通常の導入対象に含めない実験用設定．
- `scripts/`: Rubyで書くセットアップ・プラグイン更新．Zshの状態検証はZshに残します．
- `tests/`: Minitestによる仮ホームへの配置と，スクリプト・シェル・Git設定の検証．

`dot_` は先頭の `.`，`private_` は非公開権限，`executable_` は実行権限，`empty_` は空ファイルの配置を表します．
`exact_` や `.chezmoiremove` で管理外ファイルを消す構成は使わないでください．
なおファイル名は，上記chezmoiの規則に反しない限り，慣習となっている命名規則に従います．

## 境界と設計ルール

設定・スクリプト・文書に，ユーザー名を含むホームのパスなど，端末固有の絶対パスを直接書かないでください．
ホームの参照には，対象のツールが展開できる `~` や `$HOME` を使います．絶対パスが必要な場合は，配置時または実行時にその端末のホームから組み立ててください．

- **役割分担**: 設定ファイルの配置・部分更新・OS差分はchezmoi，ツール・環境変数・タスク・パッケージ導入の宣言はmiseで管理します．
- **配置と残存ファイル**: 実環境には通常ファイルを配置します．対象外化やOS切替で既存ファイルは削除されないため，切替時は残存ファイルを確認してください．OS別テンプレートは `home/.chezmoitemplates/<環境>/` を直接編集します．
- **ホーム内の保存先**: 設定・データ・状態・キャッシュの保存先は，適用できる範囲で XDG Base Directory Specification に従います．既存ファイルは，ツールが保存先の変更を公式にサポートし，普段使うすべての起動方法で新しい保存先が使われ，バックアップの整理などの利点がある場合に限り，個別に移してください．起動やツールの検出，認証に関わる配置は，ツールや OS の既定を尊重します．ホーム直下の項目を減らすだけの一括移行は行いません．
- **シェル（Bash / Zsh）**:
  - シェルごとの共通設定は `home/.chezmoitemplates/common/{.bashrc,.zshrc}` に置き，配置時にOS別設定と結合します．対話設定は `~/.config/bash/bashrc` と `~/.config/zsh/.zshrc` に集約し，ホーム直下には起動に必要な処理だけを置きます．Bash固有のrc・関数群をZshへ読み込まないでください．
  - OmarchyはZshを主シェルとし，Bash設定は復旧用に残します．実環境の状態は `command -v zsh` と `getent passwd` で確認してください．
- **Zshプラグイン・補完（Sheldon）**:
  - プラグイン，補完の検索先・初期化順，fzf・zoxide・Atuinの連携は `home/dot_config/sheldon/plugins.toml` に集約します．
  - CLI補完は `home/dot_config/sheldon/generate-completions.zsh` にまとめ，`scripts/update-zsh-plugins.rb` で未公開世代に生成・検証してから切り替えます（`_名前` はfpath，`名前.zsh` はcompinit後にsource）．未導入CLIは省略し，導入済みCLIの生成失敗時は以前のキャッシュと補完を保持します．
  - Zsh起動時は検証済みキャッシュを使うため，TOML編集だけでは既存環境へ反映されません．
  - Git・Docker・ComposeのエイリアスはOh My Zshの選択ファイルを使用し，自前の旧Git短縮形は維持せず，上流エイリアス（`gwip` 等）も独自に除去・改変しないでください．
- **Ghostty**: 両OSの設定を `home/dot_config/ghostty/config.tmpl` に集約し，Omarchyの生成テーマは存在するときだけ読み込みます．
- **miseとパッケージ管理**:
  - `.chezmoitemplates/common/config/mise/` の `tools.toml` に両OSのツール一覧を集約し，`bootstrap.toml` にFedoraのパッケージ導入設定を置きます．OS別にツール一覧を複製したり，手書きの除外一覧を持ったりしません．
  - `dot_config/mise/config.toml.tmpl` はOS別の振り分けを担当します．環境変数，単一コマンドのタスク，mise自体の設定は `dot_config/mise/conf.d/` に用途ごとに分けます．
  - miseのTOMLに制御処理を埋め込まず，複数の処理を組み合わせるタスクは `dot_config/mise/tasks/` に置きます．状態管理や失敗の集計にはRuby，短いコマンドの連携にはシェルを使います．
  - `[runtimes]` は常にmise管理です．Omarchy標準CLIは `expac` のローカルProvides情報から `[bootstrap.packages]` へ振り分けます．`chezmoi apply` や `mise install` からOSパッケージを自動導入せず，更新もOmarchyに任せます．
- **ツールの更新**: 普段使うツールは `gh`・`chezmoi` も含めて `latest` を指定し，miseで直接更新します．CIのテスト用バージョンは別に管理します．
- **OpenCode V2**: `~/.config/opencode/` の `AGENTS.md` と `opencode.json` だけを管理します．初回適用前に既存の指示や設定との差分を確認してください．`cli.json`，プラグイン，認証情報は管理対象外です．OpenCodeは `~/.agents/skills/` を標準で読み込み，`~/.claude/skills/` の同名IDも後者優先で重複排除するため，`~/.config/opencode/skills/` へ管理対象を広げません．
- **AIエージェントのSkills**:
  - 共通Skillsの原本は `home/dot_agents/skills/<名前>/` に置き，`~/.agents/skills/<名前>/` へ通常ファイルとして配置します（OpenCode・Codex・Antigravity・Amp・Piが標準で参照します）．
  - `~/.agents/skills/` と `~/.codex/skills/` の両方に実体を置くとCodexで重複登録されるため，`~/.codex/skills/` へは複製しません．
  - `~/.agents/skills/` を自動読み込みしないClaude Code向けには，`home/dot_claude/skills/symlink_<名前>.tmpl` で `~/.agents/skills/<名前>` への個別シンボリックリンクを配置します．
  - `~/.agents/skills/` と `~/.claude/skills/` には `omarchy*` や手動導入・同期済み（`synced/` 等）の管理外Skillsが混在するため，ディレクトリ単位のシンボリックリンク，`exact_`，`.chezmoiremove` は使いません．管理対象から外すときは `chezmoi destroy` で明示的に削除します．
  - 外部Skillsを取り込む場合は配布元の `LICENSE` または `SKILL.md` の `license` を確認し，再配布と改変が許可されたものだけを採用してライセンス表記を保持します．更新時は自動取得や無確認適用を行わず，`git diff` と `chezmoi diff` で `SKILL.md`・`scripts/`・動的コマンドやフックの変更を確認してから取り込みます．
- **Neovim・実験用設定**: 通常の `nvim` は共通LazyVimとし，Omarchy側にはテーマ一覧・再読み込みだけを追加します．実験用設定は `experiments/` に置き，通常導入へ含めません（旧 `nvim-personal` のリンク・関数は復活させないでください）．

## 安全に変更する

1. 作業前に `git status`，実ファイル，リンク先，読み込み順を確認し，ユーザーの未コミット変更を保護してください．
2. 内容を変える作業と配置を変える作業を区別し，配置変更では移行前後の内容・権限を比較してください．
3. 適用前に `chezmoi diff` と `chezmoi apply --dry-run --verbose` で確認してください．
4. 安全機構はchezmoi標準を使います．通常の適用で `--force` を使わず，競合は差分を確認して解消してください．独自インストーラーや毎回のバックアップ処理を再実装しないでください．
5. 秘密鍵，履歴，キャッシュ，ブラウザー状態，生成テーマは管理対象外です．Gitの共有設定は `home/dot_config/git/config` に置きます．名前・メール・署名鍵のパス・認証ヘルパーには `git config --global` を使わず，`~/.config/git/config.private` に分けます．このファイルと `~/.config/npm/npmrc` は `chezmoi edit` で編集し，原本にはage暗号文だけを保存します．配置先の権限は `600` とし，その他の認証情報は管理対象外にします．
6. Omarchy本体 `/usr/share/omarchy/` は編集しません．標準設定への参照を維持し，利用可能なOmarchyスキルがある場合はデスクトップ・端末・Omarchy設定の作業で使用してください．
7. 過去を見るだけなら `git show` を使います．Gitで原本を戻しても実環境は変わらず，反映にはchezmoiの適用が必要です．
8. 必要な変更は認められた範囲で進め，通常の可逆的な作業のたびに確認を求める必要はありません．依頼範囲を超えるツール導入や，設定全体のリセットを勝手に行わないでください．

## コマンドと検証

テストは実装の詳細ではなく，振る舞いと結果を確かめます．内部の構造を変えただけで壊れず，振る舞いが変わったときに失敗するテストを目指してください．追加・変更の前に，保証する振る舞いと保証しない範囲を明確にし，壊れたときに困る振る舞いと安全性を優先します．

- テスト名は確かめる振る舞いを表し，一つのテストでは一つの振る舞いを，準備・操作・確認の流れが読み取れる形で検証します．
- テスト本体だけを読んで意図と期待値が分かるようにし，分岐やループ，期待値を組み立てる計算を持ち込まないでください．共通化は読みやすさを優先し（DAMP: Descriptive And Meaningful Phrases），実装の詳細や期待値をヘルパーに隠さないようにします．失敗時は期待値，実際の値，原因が分かるようにしてください．
- 実環境ではなく一時的なホームで実行し，実行順や外部環境に依存せず，同じ入力で同じ結果になるようにします．管理外データ・認証情報の保持，OS別の配置範囲，失敗時に既存環境を壊さないことを優先します．
- 管理ファイル数，設定値・ツール一覧の写し，原本との単純な一致は固定しません．外部ツール自体の標準動作を確かめるだけのテストは不要です．空白や改行は，既存の内容を保持することが仕様である部分更新の場合を除き，固定しません．
- 変換処理は小さな入力例と期待する結果で検証し，現在の設定一覧から期待値を組み立てて実装を再現しないでください．
- テストの準備・実行には標準ライブラリとMinitestを優先します．共通ヘルパーやコマンド実行・結果のラッパーは，隔離・診断・繰り返しの準備を読みやすくする場合だけ必要最小限にし，汎用的なテスト基盤や実装を隠す過剰な抽象化は作らないでください．特定の実行APIや戻り値の形には縛られません．

テスト方針は Kent Beck の [Test Desiderata](https://kentbeck.github.io/TestDesiderata/)，Google の [『Software Engineering at Google』第12章 Unit Testing](https://abseil.io/resources/swe-book/html/ch12.html)，[xUnit Test Patterns](http://xunitpatterns.com/) の考え方を基準にします．ただし，このリポジトリは納品する営利プロジェクトではなく，個人のdotfilesなので，ここに挙げたソフトウェア開発のベストプラクティスは目安であり，必ずしもそれらにとらわれる必要はありません．

```sh
chezmoi diff
chezmoi apply --dry-run --verbose
chezmoi apply
chezmoi verify
bundle exec rake test
git diff --check
```

- chezmoi構成変更ではrakeでテストを実行します．テストは仮ホームを使い，実環境に導入しません．
- テンプレートはOmarchy・Fedoraの両方を検証し，権限と管理外ファイルの保持も確認します．
- Rubyスクリプトは `ruby -c <ファイル>`，`bundle exec rake test`，`bundle exec rubocop --cache false` で検証します．パッケージ導入や `chsh` の実行はモックに置き換えます．
- シェル変更は構文検証と新しいシェルでの起動確認を行います．Zsh未導入なら未検証と明示してください．
- Ghosttyは `ghostty +validate-config` で確認します．
- Hyprland Lua変更後は `hyprctl reload`，`hyprctl configerrors` で確認します．エージェント環境ではソケット接続が失敗した実績があるため，成功したと扱わず制約を報告してください．
- Neovim変更は共通設定単独とOmarchy追加設定ありの両方を確認します．起動確認だけのために，プラグイン取得や外部ツール導入を発生させないでください．
- `chezmoi apply` からパッケージ導入，mise更新，ログインシェル変更を自動実行しないでください．

## Rubyの開発

- Rubyは最新安定版を使い，CIと静的解析の対象バージョンは `.ruby-version` に揃えます．
- スクリプトの実行にも外部gemを利用できます．標準ライブラリや既存ツールで実現できる範囲を確認し，実装や保守が簡単になる場合に採用します．
- gemは `Gemfile` と `Gemfile.lock` で管理し，実行時の依存と開発・テスト用の依存を分けます．テストはMinitestで書きます．
- 実行時の依存を追加したら，初回導入と普段の起動方法で必要なgemを利用できることを確認し，導入手順を更新します．
- Linux x86_64用バイナリは `.github/workflows/native-scripts.yml` でビルドします．ローカル用のビルドタスクや実行モード切り替えは追加しないでください．
- ネイティブ版の検証はCIのビルド後に `bundle exec ruby -Itests tests/native_test.rb` を明示的に実行します．
- 開発手順は [WikiのRubyスクリプトの開発](https://github.com/OrzSabaku/dotfiles/wiki/Ruby-Development) を参照してください．

## 文書の運用

- **`README.md`**: 入口・構成の概観・高頻度コマンド・Wikiや局所READMEへのリンクに絞ります．初回やOS別の詳細手順，個別の内部仕様を追記しないでください．
- **GitHub Wiki**: 詳細手順・OS別設定・ツール連携の仕組み・補足メモの正本です．`docs/` などに同じ文書を複製しないでください．Wikiへの送信・編集は明示的な依頼がある場合だけ行います．
- **`AGENTS.md`**: エージェントが守るべき境界・禁止事項・検証方針に絞ります．READMEやWikiと使い方説明を重複させないでください．
- **局所README**（`experiments/README.md` など）: そのディレクトリ内で完結する使い方や前提を書きます．

## Zshの初回導入

通常のユーザー端末で `~/.local/share/chezmoi/scripts/setup-zsh.rb` を実行します．
パッケージ導入，chezmoi初期化，生成内容の構文検証，適用，プラグイン取得，起動テストの後に `chsh` する順序（途中で失敗したらログインシェルを変更しない）を維持してください．
エージェント環境では `sudo` が制限される場合があります．導入済みかは現在の実環境で確認してください．

## Omarchyプラグイン

- `dotfiles.idle` と `dotfiles.notifications` はそれぞれ独立した公開リポジトリで開発します．プラグインの開発用サブモジュール・公開用スクリプト・プラグイン本体のテストはdotfilesに置きません．
- 実環境は `~/.config/omarchy/plugins/<ID>/` 内の独立したGitリポジトリから読み込み，`omarchy plugin add`・`omarchy plugin update` で管理します．実行用コードをdotfilesからリンクしないでください．
- dotfilesでは有効化状態と標準コマンドによる導入手順だけを管理し，独自の有効化ヘルパーは必須にしません．
- 2件ともMarketplace掲載済みです．コード変更は各リポジトリを別途チェックアウトして行い，実環境への反映には公開後に `omarchy plugin update` と必要なシェル再起動を使います．
