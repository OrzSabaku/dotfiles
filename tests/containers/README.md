# コンテナでの配置テスト

Linux x86_64のDocker環境で，リポジトリのルートから実行します．Omarchy用には，別リポジトリ `omarchy-container` でビルドした `omarchy-container:local` が必要です．

```sh
bash tests/containers/run.sh fedora
bash tests/containers/run.sh omarchy
```

ビルド時に依存パッケージを取得し，テスト時はネットワークを切ります．`home/` のうちGitの追跡対象だけをコピーし，暗号文はコンテナ内で一時鍵とダミーデータから生成します．新規ファイルを試す場合は先に `git add` してください．

OS情報を上書きせず，初期化，dry-run，配置，`chezmoi verify`，BashとZshの構文を確認します．Fedoraでは一時D-Busセッションでのdconfへの反映，Omarchyでは実際のパッケージ情報を使ったmise設定の生成も確認します．デスクトップの起動やプラグインの導入は対象外です．

## GitHub Actions

FedoraはPRとmainへのpushで実行します．Omarchyは `ghcr.io/orzsabaku/omarchy-container` を公開し，リポジトリ変数 `OMARCHY_IMAGE_DIGEST` に `sha256:…` を設定すると有効になります．ローカルでも同じ環境変数で配布版を選べます．
