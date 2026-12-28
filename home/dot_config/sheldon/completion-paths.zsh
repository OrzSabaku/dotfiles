# 更新スクリプトが検証した世代の補完を使う．未生成ならOS標準の補完を使う．
if [[ -n ${DOTFILES_ZSH_COMPLETIONS:-} ]]; then
    fpath=("$DOTFILES_ZSH_COMPLETIONS" $fpath)
fi
fpath+=("${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions")
typeset -gU fpath
