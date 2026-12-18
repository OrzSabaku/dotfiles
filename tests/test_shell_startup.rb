# frozen_string_literal: true

require_relative "chezmoi_helper"

class ShellStartupTest < ChezmoiTestCase
  def test_shell_startup_ignores_legacy_files
    skip "zsh is required" unless resolve_command("zsh")
    %w[mise sheldon starship].each { |name| tool(name, "exit 0") }
    %w[omarchy fedora].each do |profile|
      initialize_encrypted_profile(profile)
      %w[bash.sh zsh.zsh].each do |name|
        write(@home / ".config/dotfiles" / name, "exit 42\n")
      end
      legacy = write(@home / ".zshrc", "exit 42\n")
      chezmoi("apply")

      assert_equal "exit 42\n", legacy.read
      checked_command("bash", "-n", (@home / ".config/bash/bashrc").to_s)
      checked_command("zsh", "-n", (@home / ".config/zsh/.zshrc").to_s)
      env = @env.merge("ZDOTDIR" => nil, "HISTFILE" => nil)
      checked_command("bash", "-ic", '[[ $HISTFILE == "$XDG_STATE_HOME/bash/history" ]]', env: env)
      checked_command("zsh", "-ic", <<~'ZSH', env: env)
        [[ $HISTFILE == "$XDG_STATE_HOME/zsh/history" ]] || exit 1
        [[ $ZDOTDIR == "$HOME/.config/zsh" ]] || exit 1
        zsh -c '[[ $ZDOTDIR == "$HOME/.config/zsh" && ${parameters[ZDOTDIR]} != *export* ]]'
      ZSH
      reset_home
    end
  end
end
