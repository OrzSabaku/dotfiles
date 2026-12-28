# autoload用の関数ファイルではなく，compdefを実行するCLIの出力を読む．
if [[ -n ${DOTFILES_ZSH_COMPLETIONS:-} ]]; then
    for completion_script in "$DOTFILES_ZSH_COMPLETIONS"/*.zsh(N); do
        source "$completion_script"
    done
fi
