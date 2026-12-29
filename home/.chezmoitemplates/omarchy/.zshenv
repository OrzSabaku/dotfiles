# 非対話シェルでも必要なOmarchy標準のPATH設定だけを読み込む．
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# 非対話シェルでもmiseの選択を使い，システム版Rubyとの混在を防ぐ．
if command -v mise >/dev/null 2>&1; then
  # 標準の配置では，Zshを起動するたびにmiseを実行せずにshimsを先頭に移す．
  if [[ -z ${MISE_SHIMS_DIR:-} && -z ${MISE_DATA_DIR:-} &&
        ${XDG_DATA_HOME:-$HOME/.local/share} == "$HOME/.local/share" ]]; then
    path=("$HOME/.local/share/mise/shims" "${path[@]}")
  else
    eval "$(mise activate zsh --shims)"
  fi
  typeset -U path
fi
