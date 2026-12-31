# frozen_string_literal: true

require_relative "zsh_plugin_helper"

# Sheldonが生成したコードをZshで読み込み，Omarchyの旧エイリアスよりOh My Zshの定義が優先されることを確かめる．
class ZshAliasPluginsTest < ZshPluginTestCase
  def setup
    super
    fixture = @root / "plugin"
    sources = {
      "plugins/eza/eza.plugin.zsh" => "alias ls='eza --icons=auto'\n",
      "plugins/globalias/globalias.plugin.zsh" => "globalias() { :; }\n",
      "lib/clipboard.zsh" => "clipcopy() { :; }\n",
      "lib/git.zsh" => "git_current_branch() { print main; }\ngit_main_branch() { print main; }\n",
      "plugins/git/git.plugin.zsh" => <<~'ZSH',
        alias gcm='git checkout $(git_main_branch)'
        alias gcmsg='git commit --message'
        alias gwip='git commit --no-gpg-sign'
        alias unsafe='git -c commit.gpgsign=false commit'
      ZSH
      "plugins/docker/docker.plugin.zsh" => "alias dps='docker ps'\n",
      "plugins/docker-compose/docker-compose.plugin.zsh" => "alias dcupd='docker compose up -d'\n"
    }
    sources.each { |name, content| write(fixture / name, content) }
    helper = REPO / "home/dot_config/sheldon/omz-aliases.zsh"
    write(@home / ".config/sheldon/omz-aliases.zsh", helper.read)
    @generated = render_plugins("ohmyzsh-aliases" => fixture)
  end

  def test_eza_replaces_existing_ls_when_installed
    tool("eza", "exit 0\n")

    assert_equal "eza --icons=auto", loaded_ls
  end

  def test_existing_ls_survives_without_eza
    assert_equal "ls --color=auto", loaded_ls
  end

  def test_real_sheldon_template_preserves_upstream_aliases
    tool("docker", "exit 0\n")
    checked_command("zsh", "-f", "-c", <<~'ZSH', "test", @generated.to_s, @tools.to_s)
      PATH=$2
      alias gcm='git commit -m'
      alias gcad='git commit -a --amend'
      source "$1"
      zmodload zsh/parameter
      [[ $aliases[gcm] == 'git checkout $(git_main_branch)' ]] || exit 1
      [[ $aliases[gcmsg] == 'git commit --message' ]] || exit 2
      (( ! ${+aliases[gcad]} )) || exit 3
      [[ $aliases[gwip] == 'git commit --no-gpg-sign' ]] || exit 6
      [[ $aliases[unsafe] == 'git -c commit.gpgsign=false commit' ]] || exit 7
      [[ $aliases[dps] == 'docker ps' && $aliases[dcupd] == 'docker compose up -d' ]] || exit 4
      (( ${+functions[git_current_branch]} && ${+functions[clipcopy]} && ${+functions[globalias]} )) || exit 5
    ZSH
  end

  private

  def loaded_ls
    checked_command("zsh", "-ef", "-c", <<~'ZSH', "test", @generated.to_s, @tools.to_s)
      PATH=$2
      alias ls='ls --color=auto'
      source "$1"
      print -rn -- "$aliases[ls]"
    ZSH
  end
end
