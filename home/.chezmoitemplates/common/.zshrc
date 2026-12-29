# 個人用コマンドの検索パス
path=("$HOME/.local/bin" $path)

# History
() {
  local state_home=${XDG_STATE_HOME:-}
  [[ $state_home = /* ]] || state_home=$HOME/.local/state
  if [[ -d "$state_home/zsh" ]] || command mkdir -p -m 700 -- "$state_home/zsh"; then
    HISTFILE="$state_home/zsh/history"
  else
    HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
  fi
}
HISTSIZE=50000
SAVEHIST=50000

# 他の端末の履歴を取り込み，入力したコマンドもその都度追記する．
# SHARE_HISTORY が追記も担うため，公式の推奨どおり INC_APPEND_HISTORY は併用しない．
setopt SHARE_HISTORY
# 直前の重複だけを省く HIST_IGNORE_DUPS より範囲を広げ，同じコマンドは最新の1件を残す．
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS  # 余分な空白だけが違うコマンドを履歴で区別しない．
setopt HIST_IGNORE_SPACE   # 先頭に空白を付けた行をZshの履歴から除く．
setopt EXTENDED_HISTORY    # 履歴ファイルに開始時刻と実行時間の欄を持たせる．

# zcalc は履歴と .zcalcrc を同じ場所に探す．既存の設定があればそちらを優先する．
autoload -Uz zcalc
if [[ ! -e ${ZDOTDIR:-$HOME}/.zcalcrc ]] && functions -c zcalc _dotfiles_zcalc; then
  zcalc() {
    local ZDOTDIR=${HISTFILE:h}
    _dotfiles_zcalc "$@"
  }
fi

# ディレクトリ移動
setopt AUTO_CD            # コマンド名と衝突しないディレクトリには名前だけで移動する．
setopt AUTO_PUSHD         # cd のたびに移動元をスタックに積み，popd で戻れるようにする．
setopt PUSHD_IGNORE_DUPS  # 同じ場所を往復してもスタックに重複を残さない．
setopt CDABLE_VARS        # cd の移動先が見つからないときは，変数名などを ~名前 としても試す．

# ファイル名の展開
setopt EXTENDED_GLOB      # 除外（~）や繰り返し（#）をパターンに使えるようにする．
setopt GLOB_DOTS          # * などの対象に隠しファイルも含める．
setopt NUMERIC_GLOB_SORT  # file2 が file10 より先に並ぶようにする．
# 一致しないパターンをそのままコマンドに渡さず，入力ミスに気づけるよう NO_NOMATCH は指定しない．

# 対話入力と補完
setopt PROMPT_SUBST          # プロンプトの表示時に変数やコマンド置換を展開する．
setopt INTERACTIVE_COMMENTS  # コメントを含むコマンド例をそのまま貼り付けられるようにする．
setopt CORRECT               # コマンド名の誤入力には修正候補を示す．引数は対象外にする．
setopt NO_BEEP               # 補完できないときなどにベルを鳴らさない．
# 補完候補が複数あるときに一覧を表示する AUTO_LIST はZshの既定で有効．

# リダイレクト
setopt NO_CLOBBER    # > で既存ファイルを誤って上書きするのを防ぐ．
setopt APPEND_CREATE # NO_CLOBBER の下でも >> は初回の追記時にファイルを作れるようにする．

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
