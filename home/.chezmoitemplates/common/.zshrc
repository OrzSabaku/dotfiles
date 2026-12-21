# 個人用コマンドの検索パス
path=("$HOME/.local/bin" $path)

# History
() {
  local state_home=${XDG_STATE_HOME:-}
  [[ $state_home = /* ]] || state_home=$HOME/.local/state
  if command mkdir -p -m 700 -- "$state_home/zsh"; then
    HISTFILE="$state_home/zsh/history"
  else
    HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
  fi
}
HISTSIZE=50000
SAVEHIST=50000

setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_IGNORE_SPACE
setopt EXTENDED_HISTORY

# zcalc は履歴と .zcalcrc を同じ場所に探す．既存の設定があればそちらを優先する．
autoload -Uz zcalc
if [[ ! -e ${ZDOTDIR:-$HOME}/.zcalcrc ]] && functions -c zcalc _dotfiles_zcalc; then
  zcalc() {
    local ZDOTDIR=${HISTFILE:h}
    _dotfiles_zcalc "$@"
  }
fi

# cd
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt CDABLE_VARS
# glob
setopt EXTENDED_GLOB
setopt GLOB_DOTS
setopt NUMERIC_GLOB_SORT
# prompts
setopt PROMPT_SUBST
setopt INTERACTIVE_COMMENTS

# complete
setopt CORRECT
setopt AUTO_LIST
setopt NO_BEEP
# setopt NO_NOMATCH ← していするな

# redirect
setopt NO_CLOBBER
setopt APPEND_CREATE

setopt EXTENDED_GLOB

# 有効にしたオプションは`setopt`で確認できます

# keybind
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey "^P" up-line-or-beginning-search
bindkey "^N" down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search

WORDCHARS='*?_-.[]~=&;!#$%^(){}<>'

# Tools

if command -v mise >/dev/null 2>&1; then eval "$(mise activate zsh)"; fi
if command -v starship >/dev/null 2>&1; then eval "$(starship init zsh)"; fi
# Use the last validated source. Plugin downloads/updates are explicit so a
# network or upstream failure cannot break every newly opened terminal.
() {
  local plugin_source=''
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/sheldon.zsh"
  if [[ -r "$cache" ]]; then
    plugin_source=$(<"$cache")
  elif command -v sheldon >/dev/null 2>&1; then
    plugin_source=$(sheldon source) || plugin_source=''
  fi
  eval "$plugin_source"
}
# ツールがPATHを追加した後で，重複を取り除く．
typeset -U path

# コマンドを実行する前に，インストール済みか確認する．
exists() {
  local command="$1"
  if ! (( ${+commands[$command]} )); then
    print -u2 -- "Error: ${command} がインストールされていません．"
    return 1
  fi
}

# Yaziで最後に開いていたディレクトリへ移動する．
y() {
  local tmp cwd
  tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [[ "$cwd" != "$PWD" && -d "$cwd" ]] && builtin cd -- "$cwd"
  command rm -f -- "$tmp"
}

# Omarchy の圧縮定義は Zsh でも直接使える（decompress は alias）．
# 他の関数は Bash の構文・配列を使うので，呼び出す時だけ Bash に渡す．
() {
  local dir="${OMARCHY_PATH:-/usr/share/omarchy}/default/bash/fns" group name
  [[ -r "$dir/compression" ]] && source "$dir/compression"
  for group name in \
    drives iso2sd drives format-drive \
    tmux tdl tmux tds tmux tdlm tmux tsl \
    herdr hdl herdr hds herdr hdlm herdr hsl \
    rsyncing rsw rsyncing lsw rsyncing dsw \
    ssh-port-forwarding fip ssh-port-forwarding dip ssh-port-forwarding lip \
    ssh-reconnect ssh; do
    [[ -r "$dir/$group" ]] || continue
    functions[$name]="command bash -c 'source \"\$1\" || exit; shift; \"\$@\"' omarchy ${(q)dir}/${group} ${name} \"\$@\""
  done
}

totp-add() {
    grim -g "$(slurp)" - |
        zbarimg --quiet --raw - |
        ykman oath accounts uri
}

totp() {
    ykman oath accounts code "$@"
}

ipinfo() {
  curl --silent https://ipinfo.io/json | jq "${1:-.}"
}

rdaporg() {
  local ip="${1:?Please specify the target global IP address.}"
  curl --silent --location "https://rdap.org/ip/${ip}"
}
