# frozen_string_literal: true

require_relative "zsh_plugin_helper"

class ZshCompletionsTest < ZshPluginTestCase
  def test_generated_completions_are_registered_before_initialization
    # 実際の登録順を検証し，ネットワークや各CLIの実装には依存しない．
    tool("herdr", <<~'STUB')
      puts <<~'ZSH'
        #compdef herdr
        _herdr() { print -r -- 'herdr candidate'; }
        if [[ $funcstack[1] == _herdr ]]; then _herdr "$@"; fi
      ZSH
    STUB
    tool("lazygit", <<~'STUB')
      puts <<~'ZSH'
        #compdef lazygit
        _lazygit() { print -r -- 'lazygit candidate'; }
        compdef _lazygit lazygit
      ZSH
    STUB
    generated = @root / "generated completions"
    generated.mkpath
    generator = REPO / "home/dot_config/sheldon/generate-completions.zsh"
    # 導入していないCLIは省略できることも，この隔離したPATHで確認する．
    File.symlink(resolve_command("zsh"), @tools / "zsh")
    env = @env.merge("PATH" => @tools.to_s)
    checked_command("/usr/bin/zsh", generator.to_s, generated.to_s, env: env)

    assert_predicate (generated / "_herdr"), :file?
    refute_predicate (generated / "_gh"), :exist?

    fixture = write(@root / "plugin/src/_fixture", "#compdef fixture\n_arguments '*:file:_files'\n")
    configuration = (REPO / "home/dot_config/sheldon/plugins.toml").read.split("[plugins.zoxide]", 2).first
      .sub('github = "zsh-users/zsh-completions"', "local = #{fixture.dirname.dirname.to_s.to_json}")
    config = write(@root / "config/plugins.toml", configuration)
    write(@home / ".config/sheldon/completion-init.zsh",
      (REPO / "home/dot_config/sheldon/completion-init.zsh").read)
    rendered = checked_command(SHELDON, "--config-dir", config.dirname.to_s,
      "--data-dir", (@root / "data").to_s, "source")
    source = write(@root / "plugins.zsh", rendered)
    env = @env.merge("DOTFILES_ZSH_COMPLETIONS" => generated.to_s, "PATH" => "/usr/bin:/bin")
    # compinitの権限確認への応答は，この仮ホームの検証内だけで指定する．
    checked_pty_command("zsh", "-f", "-i", "-c", <<~'ZSH', "test", source.to_s, env: env, input: "y\n")
      [[ -t 0 && -t 1 && -t 2 ]] || exit 7
      original_fpath=("${fpath[@]}")
      autoload -Uz compaudit
      insecure_fpath=("${(@f)$(compaudit 2>/dev/null)}")
      # 実際の.zshrcと同じく，匿名関数内でキャッシュを評価する．
      () {
        local plugin_source=$(<"$1")
        eval "$plugin_source"
        for directory in "${original_fpath[@]}"; do
          # compinitが安全でない検索先を除外するのは正しい動作．
          (( ${insecure_fpath[(Ie)$directory]} )) && continue
          (( ${fpath[(Ie)$directory]} )) || exit 3
        done
        autoload -Uz is-at-least
        is-at-least 5.0 || exit 4
      } "$1"
      [[ $_comps[herdr] == _herdr && $_comps[fixture] == _fixture ]] || exit 1
      [[ $(_herdr) == 'herdr candidate' ]] || exit 2
      [[ $_comps[lazygit] == _lazygit ]] || exit 5
      [[ $(_lazygit) == 'lazygit candidate' ]] || exit 6
    ZSH
  end

  def test_generator_rejects_failed_empty_or_invalid_completion_output
    generator = REPO / "home/dot_config/sheldon/generate-completions.zsh"
    destination = @root / "completions"
    destination.mkpath
    File.symlink(resolve_command("zsh"), @tools / "zsh")
    env = @env.merge("PATH" => @tools.to_s)
    ["exit 23\n", "exit 0\n", "puts ')'\n"].each do |body|
      tool("herdr", body)
      _, _, status = Open3.capture3(env, "/usr/bin/zsh", generator.to_s, destination.to_s)

      refute_predicate status, :success?, body
    end
  end

  def test_completion_checks_accept_upstream_function_names
    checker = (REPO / "scripts/check-zsh-plugins.zsh").read
    preflight = checker.split("zmodload zsh/parameter", 2).first
    source = write(@root / "plugins.zsh", <<~'ZSH')
      compdef() { :; }
      fzf-tab-complete() { :; }
      globalias() { :; }
      _zsh_highlight() { :; }
      typeset -g FAST_HIGHLIGHT_VERSION=1.55
      fzf-history-widget() { :; }
      zle -N fzf-history-widget
      fpath+=(/fixture/zsh-completions/src)
    ZSH
    env = @env.merge("ZDOTDIR" => @root.to_s)
    command = ["zsh", "-f", "-i", "-c", preflight, "test", source.to_s, @root.to_s]
    checked_command(*command, env: env)
    source.write(source.read.sub("fzf-tab-complete() { :; }", ""))
    _, stderr, status = Open3.capture3(env, *command)

    refute_predicate status, :success?
    assert_includes stderr, "Missing plugin function: fzf-tab-complete"
  end
end
