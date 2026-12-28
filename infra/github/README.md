# OpenTofu で GitHub の設定を確認する

`main.tf` の `data` ブロックで `OrzSabaku/dotfiles` の公開情報を読み取り，`output` で公開範囲，既定ブランチ，許可されたマージ方式を表示します．

`repository.tf` では公開範囲，説明，トピック，Wiki，マージ方式などを管理します．既定ブランチは参照だけにとどめます．`dependabot.tf` では同じリポジトリの脆弱性アラートとセキュリティ更新を有効に保ちます．

既存の設定を読み取るところから始め，ローカルの state と保存した plan の暗号化も試せるように OpenTofu を選びました．CLI のバージョンは `.tool-versions`，GitHub Provider のバージョンとチェックサムは `.terraform.lock.hcl` で固定します．

## 初回の確認

リポジトリのルートから実行します．構文の検証には GitHub のトークンも暗号鍵も不要です．

```sh
cd infra/github
mise install opentofu
tofu fmt -check
tofu init -lockfile=readonly
tofu validate
```

## 既存の設定を取り込む

`infra/github/` で実行します．セキュリティ更新の設定を参照できるアカウントで GitHub CLI にログインしておきます．

```sh
key="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/opentofu/github.passphrase.age"
```

既存の環境では暗号化済みの鍵ファイルと `terraform.tfstate` を復元してください．別の端末で新しい state を作ると，変更を同時に適用しても互いに検知できません．

初めて管理を始めるときだけ，専用のパスフレーズを生成し，chezmoi の age 受信者宛てに暗号化します．鍵ファイルと復号用の秘密鍵は別々に保管してください．

```sh
(
  set -eC -o pipefail
  umask 077
  test ! -e terraform.tfstate
  mkdir -p "$(dirname "$key")"
  openssl rand -hex 32 | chezmoi encrypt > "$key"
)
```

次の例ではサブシェル内だけで認証情報とパスフレーズを使います．

```sh
(
  set -e
  TF_VAR_passphrase=$(chezmoi decrypt "$key")
  GITHUB_TOKEN=$(gh auth token --hostname github.com)
  export TF_VAR_passphrase GITHUB_TOKEN
  tofu plan
)
```

初回はリポジトリ，脆弱性アラート，セキュリティ更新のうち，state に未登録のものだけが `import` として表示されます．`+ repository` は読み取った出力値を state に記録する予定を示します．

`0 to add, 0 to change, 0 to destroy` を確認したら，上の `tofu plan` を `tofu apply` に置き換えます．確認画面でも取り込み以外の変更がないことを確かめてから承認します．次の `tofu plan` では `No changes` と表示されます．

**`destroy` が表示されたら適用を中止してください．** `repository.tf` の `prevent_destroy` は，宣言が残っている間だけリポジトリの削除や再作成を防ぎます．取り込み後に古いブランチへ切り替えると，state にだけ残ったリポジトリが削除対象になるおそれがあります．

state と保存した plan は暗号化されますが，端末に表示する内容は平文です．実行ログを公開する前に内容を確認してください．このディレクトリでは Git に登録するファイルをルートの `.gitignore` で限定しています．
