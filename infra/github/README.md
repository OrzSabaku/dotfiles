# OpenTofu で GitHub の設定を確認する

`main.tf` の `data` ブロックで `OrzSabaku/dotfiles` の公開情報を読み取り，`output` で公開範囲，既定ブランチ，許可されたマージ方式を表示します．GitHub の設定を変更する `resource` はまだありません．

既存の設定を読み取るところから始め，ローカルの state と保存した plan の暗号化も試せるように OpenTofu を選びました．CLI のバージョンは `.tool-versions`，GitHub Provider のバージョンとチェックサムは `.terraform.lock.hcl` で固定します．

## 初回の確認

リポジトリのルートから実行します．公開情報の確認に GitHub のトークンは不要です．

```sh
cd infra/github
mise install opentofu
tofu fmt -check
tofu init -lockfile=readonly
tofu validate
TF_VAR_passphrase="$(openssl rand -hex 32)" tofu plan
```

最後のコマンドは，まだ state がないディレクトリで一度だけ使う鍵を生成します．この鍵で `apply` したり，plan を保存したりしないでください．

初回は `Changes to Outputs` に `+ repository` が表示されます．`+` は読み取った値をローカルの state に記録する予定を示します．GitHub にリポジトリを作成する操作はありません．

## state を保存して試す場合

復旧用に保管した専用のパスフレーズを `TF_VAR_passphrase` に設定し，毎回同じ値を使います．鍵を失うと state と保存した plan を復号できません．鍵はパスワードマネージャーなどで state と別に管理し，コマンド履歴に直接書かないでください．

`tofu plan` で出力以外の変更がないことを確認してから `tofu apply` を実行します．確認画面でも変更内容を確かめてください．再度 `tofu plan` を実行し，設定が変わっていなければ `No changes` と表示されます．

state と保存した plan は暗号化されますが，端末に表示する内容は平文です．実行ログを公開する前に内容を確認してください．このディレクトリでは Git に登録するファイルをルートの `.gitignore` で限定しています．
