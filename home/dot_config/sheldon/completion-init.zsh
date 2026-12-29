# Initialize completion after all completion paths have been registered.
autoload -Uz compinit
() {
    local cache_home=${XDG_CACHE_HOME:-} dump=zcompdump
    [[ $cache_home = /* ]] || cache_home=$HOME/.cache
    if [[ -n ${DOTFILES_ZSH_COMPLETIONS:-} ]]; then
        # ファイル数が同じでも補完の登録先は変わるため，世代ごとにdumpを分ける．
        dump+="-${DOTFILES_ZSH_COMPLETIONS:h:t}"
    fi
    if [[ -d "$cache_home/zsh" ]] || command mkdir -p -m 700 -- "$cache_home/zsh"; then
        compinit -d "$cache_home/zsh/$dump"
    else
        compinit -D
    fi
}
if (( $+commands[fzf] )); then
    source <(fzf --zsh)
fi
# fzf-tabが候補選択を担当するため，標準の選択メニューは使わない．
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:processes' command 'ps x -o pid,s,args'
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':fzf-tab:*' switch-group '<' '>'
