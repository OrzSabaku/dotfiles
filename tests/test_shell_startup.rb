# frozen_string_literal: true

require_relative "chezmoi_helper"

# 両OSの設定でBashとZshを起動し，旧設定を残したままXDG配下の設定と履歴保存先を使えることを確かめる．
class ShellStartupTest < ChezmoiTestCase
  def test_omarchy_noninteractive_zsh_prefers_shims_without_starting_mise
    skip "zsh is required" unless resolve_command("zsh")
    deploy_shells("omarchy")
    @env.merge!("XDG_DATA_HOME" => nil, "MISE_DATA_DIR" => nil, "MISE_SHIMS_DIR" => nil)
    tool("mise", <<~'RUBY')
      File.write(File.join(ENV.fetch("HOME"), "mise-called"), "yes")
      puts 'export PATH="$HOME/.local/share/mise/shims:$PATH"'
    RUBY
    tool("ruby", 'puts "inherited"')
    tool("ruby", 'puts "shim"', directory: @home / ".local/share/mise/shims")

    assert_equal "shim\n", checked_command("zsh", "-dc", "ruby")
    refute_path_exists @home / "mise-called"
  end

  def test_omarchy_noninteractive_zsh_respects_custom_shims
    skip "zsh is required" unless resolve_command("zsh")
    deploy_shells("omarchy")
    @env["MISE_SHIMS_DIR"] = (@root / "custom-shims").to_s
    tool("mise", %q(puts 'export PATH="$MISE_SHIMS_DIR:$PATH"'))
    tool("ruby", 'puts "custom"', directory: @root / "custom-shims")

    assert_equal "custom\n", checked_command("zsh", "-dc", "ruby")
  end

  %w[omarchy fedora].each do |profile|
    define_method("test_#{profile}_apply_preserves_legacy_zshrc") do
      initialize_encrypted_profile(profile)
      legacy = write(@home / ".zshrc", "exit 42\n")
      chezmoi("apply")

      assert_equal "exit 42\n", legacy.read
    end

    define_method("test_#{profile}_shell_syntax") do
      skip "zsh is required" unless resolve_command("zsh")
      deploy_shells(profile)
      checked_command("bash", "-n", (@home / ".config/bash/bashrc").to_s)
      checked_command("zsh", "-n", (@home / ".config/zsh/.zshrc").to_s)
    end

    define_method("test_#{profile}_bash_history") do
      deploy_shells(profile)
      checked_pty_command("bash", "-ic", <<~'BASH')
        [[ $HISTFILE == "$XDG_STATE_HOME/bash/history" ]] || { echo "Bash HISTFILE=$HISTFILE" >&2; exit 1; }
      BASH
    end

    define_method("test_#{profile}_zsh_startup") do
      skip "zsh is required" unless resolve_command("zsh")
      deploy_shells(profile)
      # ホストのzshrcが起動するcompinitの確認待ちを避け，仮ホームの設定を検証する．
      checked_pty_command("zsh", "-d", "-ic", <<~'ZSH')
        [[ $HISTFILE == "$XDG_STATE_HOME/zsh/history" ]] || { print -u2 "Zsh HISTFILE=$HISTFILE"; exit 1; }
        [[ $ZDOTDIR == "$HOME/.config/zsh" ]] || { print -u2 "ZDOTDIR=$ZDOTDIR"; exit 1; }
        zsh -c '
          [[ $ZDOTDIR == "$HOME/.config/zsh" && ${parameters[ZDOTDIR]} != *export* ]] ||
            { print -u2 "child ZDOTDIR=$ZDOTDIR (${parameters[ZDOTDIR]})"; exit 1; }
        '
      ZSH
    end
  end

  private

  def deploy_shells(profile)
    initialize_profile(profile)
    %w[mise sheldon starship].each { |name| tool(name, "exit 0") }
    %w[.zshrc .config/dotfiles/bash.sh .config/dotfiles/zsh.zsh].each do |name|
      write(@home / name, "echo 'loaded legacy file: ~/#{name}' >&2; exit 42\n")
    end
    targets = %w[.bashrc .zshenv .config/bash .config/zsh]
    chezmoi("apply", *targets.map { |name| (@home / name).to_s })
    @env.merge!("ZDOTDIR" => nil, "HISTFILE" => nil)
  end
end
