# frozen_string_literal: true

require_relative "zsh_plugin_helper"

# CLIの補完出力をダミーで用意し，Zshで補完候補を取得できることと，不正な出力を拒否することを確かめる．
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
    source = render_plugins("zsh-completions" => fixture.dirname.dirname, "completion-paths" => nil,
      "completion-init" => nil, "generated-completion-scripts" => nil)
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

  def plugin_fixture
    write(@root / "plugins.zsh", <<~'ZSH')
      compdef() { :; }
      fzf-tab-complete() { :; }
      globalias() { :; }
      _zsh_highlight() { :; }
      typeset -g FAST_HIGHLIGHT_VERSION=1.55
      fzf-history-widget() { :; }
      zle -N fzf-history-widget
      fpath+=(/fixture/zsh-completions/src)
      git_current_branch() { :; }
      git_main_branch() { :; }
      clipcopy() { :; }
      alias g=git ga=git gst=git gd=git gcm=git gcmsg='git commit --message'
    ZSH
  end

  def test_doctor_checks_generated_completions_without_signing_a_commit
    source = plugin_fixture
    completions = @root / "completions"
    write(completions / "_mise", "#compdef mise\n")
    source.open("a") { |file| file.puts "typeset -gA _comps=(mise _mise)" }
    tool("git", 'abort "unexpected git invocation"')
    env = @env.merge("ZDOTDIR" => @root.to_s, "PATH" => @tools.to_s, "DOTFILES_ZSH_COMPLETIONS" => completions.to_s)
    command = [resolve_command("zsh"), "-fi", (REPO / "scripts/check-zsh-plugins.zsh").to_s, source.to_s, "--doctor"]
    checked_pty_command(*command, env: env)

    write(completions / "_missing", "#compdef missing\n")
    output, status = pty_command(*command, env: env)

    refute_predicate status, :success?
    assert_includes output, "Missing generated completion: missing"
  end

  def test_completion_checks_accept_upstream_function_names
    checker = REPO / "scripts/check-zsh-plugins.zsh"
    source = plugin_fixture
    tool("git", <<~'STUB')
      case ARGV.first
      when "init" then Dir.mkdir(ARGV.last)
      when "config" then puts "true"
      when "commit", "verify-commit" then exit 0
      else abort "unexpected git command"
      end
    STUB
    env = @env.merge("ZDOTDIR" => @root.to_s, "PATH" => @tools.to_s, "DOTFILES_ZSH_COMPLETIONS" => nil)
    command = [resolve_command("zsh"), "-f", "-i", checker.to_s, source.to_s, @root.to_s]
    checked_pty_command(*command, env: env)
    source.write(source.read.sub("fzf-tab-complete() { :; }", ""))
    output, status = pty_command(*command, env: env)

    refute_predicate status, :success?
    assert_includes(output, "Missing plugin function: fzf-tab-complete")
  end
end
