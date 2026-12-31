#!/usr/bin/env ruby
# frozen_string_literal: true

require "open3"
require_relative "setup-zsh"

class Doctor
  def run(os)
    @failed = false
    desktop = { "omarchy" => %w[expac hyprctl], "fedora" => %w[dnf dconf] }.fetch(os)
    required = ZshSetup::DEPENDENCIES + ["git"] + desktop
    missing = required.reject { |name| available?(name) }
    if missing.empty?
      puts "OK   必須CLI（#{os}）"
    else
      missing.each { |name| fail_check("必須CLI: #{name}", "command -v #{name}") }
    end
    puts "SKIP Docker（任意，未導入）" unless available?("docker")
    check_files unless missing.include?("chezmoi")
    check_herdr
    check_plugins unless missing.include?("zsh")
    check_desktop(os) unless missing.include?(desktop.last)
    !@failed
  end

  private

  def fail_check(name, hint)
    @failed = true
    puts "FAIL #{name} → #{hint}"
  end

  def available?(name)
    ENV.fetch("PATH").split(File::PATH_SEPARATOR).any? do |dir|
      path = File.join(dir, name)
      File.file?(path) && File.executable?(path) &&
        (!dir.end_with?("/mise/shims") || succeeds?("mise", "which", name))
    end
  end

  def succeeds?(*command)
    system(*command, in: File::NULL, out: File::NULL, err: File::NULL)
  end

  def capture_output(*command)
    # 差分本文，復号エラー，端末固有のパスは診断結果に含めない．
    # @sg-ignore
    output, status = Open3.capture2(*command, err: File::NULL)
    output if status.success?
  rescue SystemCallError
    nil
  end

  def check_files
    output = capture_output("chezmoi", "status", "--exclude", "scripts", "--no-tty", "--no-pager", "--color=false")
    if output.nil?
      fail_check("chezmoiの状態を取得できません", "chezmoi status --exclude scripts")
    elsif output.empty?
      puts "OK   chezmoi 管理ファイル"
    else
      fail_check("chezmoi 管理ファイルの差分（#{output.lines.size}件）", "chezmoi status --exclude scripts")
    end
  end

  def check_herdr
    agents = ENV.fetch("DOTFILES_HERDR_AGENTS", "").split.map { |entry| entry.split(":", 2) }
    agents.select! { |command, _| available?(command) }
    return if agents.empty?
    return puts "SKIP Herdr（任意，未導入）" unless available?("herdr")

    output = capture_output("herdr", "integration", "status")
    return fail_check("Herdrの連携状態を取得できません", "herdr integration status") unless output

    # CLI出力に含まれる配置先のパスは表示しない．
    states = output.scan(/^[ \t]*([\w-]+): (current|outdated|not installed)\b/).to_h
    agents.each do |command, integration|
      case states[integration]
      when "current"
        puts "OK   Herdr（#{command}）"
      when "outdated", "not installed"
        fail_check("Herdr（#{command}，未導入または旧版）", "mise run --global agents:setup")
      else
        fail_check("Herdr（#{command}，状態不明）", "herdr integration status")
      end
    end
  end

  def check_plugins
    cache = ENV["XDG_CACHE_HOME"].to_s
    cache = File.join(Dir.home, ".cache") if cache.empty?
    source = File.join(cache, "dotfiles/sheldon.zsh")
    unless File.file?(source) && File.readable?(source) && File.size?(source) && succeeds?("zsh", "-fn", source)
      return fail_check("Sheldonキャッシュ", 'zsh -fn "${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/sheldon.zsh"')
    end

    # compinitなどの書き込みは一時領域に限定し，隔離できない環境での直接実行は避ける．
    sandbox = %w[bwrap --unshare-all --die-with-parent --ro-bind / / --proc /proc --dev /dev --tmpfs /run]
    unless succeeds?(*sandbox, "/bin/true")
      puts "SKIP Zshプラグイン・補完の読み込み（bwrapで隔離できません）"
      return
    end
    # 空のキャッシュではハイライト用テーマの取得が走るため，既存テーマだけ読み取り専用で見せる．
    sandbox.push("--ro-bind-try", File.join(cache, "fsh"), "/run/fsh")
    checker = File.join(__dir__, "check-zsh-plugins.zsh")
    env = { "ZDOTDIR" => "/run", "XDG_CACHE_HOME" => "/run", "XDG_STATE_HOME" => "/run",
      "TMPDIR" => "/run", "TERM" => "xterm-256color", "DOTFILES_ZSH_COMPLETIONS" => nil }
    if succeeds?(env, *sandbox, "zsh", "-fi", checker, source, "--doctor")
      puts "OK   Zshプラグイン・補完の読み込み"
    else
      fail_check("Zshプラグイン・補完の読み込み", "ls -l ~/.config/sheldon")
    end
  end

  def check_desktop(os)
    if os == "omarchy"
      if ENV["HYPRLAND_INSTANCE_SIGNATURE"].to_s.empty? || !succeeds?("hyprctl", "version")
        return puts "SKIP Hyprland（セッションに接続できません）"
      end
      output = capture_output("hyprctl", "configerrors")
      return fail_check("Hyprland設定", "hyprctl configerrors") unless output && output.strip.empty?

      puts "OK   Hyprland設定"
    elsif ENV["DBUS_SESSION_BUS_ADDRESS"].to_s.empty?
      puts "SKIP GNOME（セッションバスなし）"
    elsif succeeds?("dconf", "read", "/org/gnome/desktop/interface/color-scheme")
      puts "OK   dconfの読み取り"
    else
      fail_check("dconfの読み取り", "dconf read /org/gnome/desktop/interface/color-scheme")
    end
  end
end

exit(Doctor.new.run(ARGV.fetch(0)))
