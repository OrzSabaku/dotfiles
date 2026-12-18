# frozen_string_literal: true

require_relative "zsh_plugin_helper"

class ZshAliasPluginsTest < ZshPluginTestCase
  def test_real_sheldon_template_preserves_upstream_aliases
    fixture = @root / "plugin"
    sources = {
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
    # 実際のTOMLをSheldon自身で解釈する．取得先だけをローカルのフィクスチャへ置き換える．
    configuration = (REPO / "home/dot_config/sheldon/plugins.toml").read.split("[plugins.", 2).first
    configuration += <<~TOML
      [plugins.fixture]
      local = #{fixture.to_s.to_json}
      use = ["plugins/git/git.plugin.zsh"]
      apply = ["omz-aliases"]
    TOML
    config = write(@root / "config/plugins.toml", configuration)
    rendered = checked_command(SHELDON, "--config-dir", config.dirname.to_s,
      "--data-dir", (@root / "data").to_s, "source")
    generated = write(@root / "generated.zsh", rendered)
    tool("docker", "exit 0\n")
    checked_command("zsh", "-f", "-c", <<~'ZSH', "test", generated.to_s)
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
end
