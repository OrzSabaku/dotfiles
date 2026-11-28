# Personal interactive Bash settings; tool initialization belongs to the OS.
[[ -r "$HOME/.config/dotfiles/env.sh" ]] && source "$HOME/.config/dotfiles/env.sh"

_dotfiles_bash_history() {
    local state_home=${XDG_STATE_HOME:-}
    [[ $state_home = /* ]] || state_home=$HOME/.local/state
    if command mkdir -p -m 700 -- "$state_home/bash"; then
        HISTFILE="$state_home/bash/history"
    fi
}
_dotfiles_bash_history
unset -f _dotfiles_bash_history

HISTSIZE=50000
HISTFILESIZE=50000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
