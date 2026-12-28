[[ -r "$HOME/.atuin/bin/env" ]] && source "$HOME/.atuin/bin/env"
if (( $+commands[atuin] )); then
    eval "$(ATUIN_NOBIND=true atuin init zsh)"
fi
