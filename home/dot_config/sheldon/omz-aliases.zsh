# Selected Oh My Zsh dependencies and aliases; $1 is its repository directory.
() {
    local omz_dir=$1
    autoload -Uz is-at-least
    zmodload zsh/parameter
    zstyle ':omz:alpha:lib:git' async-prompt no
    source "$omz_dir/lib/clipboard.zsh"
    source "$omz_dir/lib/git.zsh"
    # Retire the old Omarchy Git shortcuts; upstream names now take precedence.
    unalias g gcm gcam gcad 2>/dev/null || true
    source "$omz_dir/plugins/git/git.plugin.zsh"
    if (( $+commands[eza] )); then
        zstyle ':omz:plugins:eza' dirs-first yes
        zstyle ':omz:plugins:eza' icons yes
        zstyle ':omz:plugins:eza' git-status yes
        zstyle ':omz:plugins:eza' show-group yes
        zstyle ':omz:plugins:eza' time-style long-iso
        zstyle ':omz:plugins:eza' color-scale all
        # 未設定のスタイルを調べるzstyleの終了値で検証時のERR_EXITが発動するのを防ぐ．
        source "$omz_dir/plugins/eza/eza.plugin.zsh" || return 1
    fi

    # Dockerとnpmが参照するキャッシュをOh My Zsh本体の初期化なしで指定する．
    typeset -g ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/ohmyzsh"
    if (( $+commands[docker] )); then
        fpath=("$ZSH_CACHE_DIR/completions" $fpath)
        source "$omz_dir/plugins/docker/docker.plugin.zsh"
        source "$omz_dir/plugins/docker-compose/docker-compose.plugin.zsh"
    fi
    if (( $+commands[npm] )); then
        source "$omz_dir/plugins/npm/npm.plugin.zsh"
    fi
    if (( $+commands[ruby] )); then
        source "$omz_dir/plugins/ruby/ruby.plugin.zsh"
    fi
    if (( $+commands[pacman] )); then
        source "$omz_dir/plugins/archlinux/archlinux.plugin.zsh"
    fi
    if (( $+commands[systemctl] )); then
        source "$omz_dir/plugins/systemd/systemd.plugin.zsh"
    fi

    # uvとOpenCodeの補完は更新時に生成するため，起動時に再生成するプラグインは避ける．
    if (( $+commands[uv] )); then
        alias uvr='uv run'
    fi
    if (( $+commands[opencode] )); then
        alias opc='opencode' opcc='opencode --continue' opcr='opencode run'
    fi
    # Bundlerプラグインによるrakeやirbの自動置き換えを避ける．
    if (( $+commands[bundle] )); then
        alias be='bundle exec'
    fi
    # Register Space expansion before autosuggestions and highlighting wrap widgets.
    source "$omz_dir/plugins/globalias/globalias.plugin.zsh"
} "$1"
