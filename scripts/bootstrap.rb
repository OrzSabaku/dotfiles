#!/usr/bin/env ruby
# frozen_string_literal: true

require "open3"

class Bootstrap
  def run
    abort "Run bootstrap without sudo." if Process.euid.zero?
    Dir.chdir(Dir.home)
    key = File.join(Dir.home, ".config/chezmoi/key.txt")
    abort "Prepare the age identity in #{key} first." unless File.file?(key) && File.readable?(key)
    # 鍵の妥当性は後段の復号確認で担保するため，権限の緩さは警告に留める．
    warn "Warning: #{key} is accessible by group or others; chmod 600 is recommended." if (File.stat(key).mode & 0o077) != 0
    check_chezmoi_version

    command("chezmoi", "init")
    # 鍵の取り違えを配置前に検出する．復号した個人設定は表示しない．
    capture("chezmoi", "cat", File.join(Dir.home, ".config/git/config.private"))
    deploy("mise configuration and install Ruby", File.join(Dir.home, ".config/mise"))
    command("mise", "install", "ruby")
    # mise環境全体を有効化すると，途中で別のchezmoiに切り替わる場合がある．
    ruby = capture("mise", "which", "ruby").strip
    abort "Cannot locate mise Ruby." unless ruby.start_with?("/") && File.executable?(ruby)
    ENV["PATH"] = "#{File.dirname(ruby)}:#{ENV.fetch("PATH")}"
    command(ruby, "-v")
    deploy("all dotfiles")
  rescue SystemCallError, RuntimeError => error
    warn error.message
    status = $?
    exit 1 if status.nil? || status.success?
    exit(status.exitstatus || 128 + status.termsig)
  rescue Interrupt
    exit 130
  end

  private

  # recipientsFilesに対応しない古いchezmoiでは暗号化設定が無視されうるため，配置前に止める．
  def check_chezmoi_version
    version = capture("chezmoi", "--version")[/\d+\.\d+\.\d+/]
    if version
      parts = version.split(".")
      return if parts[0].to_i > 2 || (parts[0].to_i == 2 && parts[1].to_i >= 75)
    end

    abort "chezmoi 2.75.0 or later is required (found #{version || "unknown"})."
  end

  def capture(*args)
    output, status = Open3.capture2(*args)
    exit(status.exitstatus || 128 + status.termsig) unless status.success?
    output
  end

  def command(*args)
    system(*args, exception: true)
  end

  def deploy(description, *targets)
    command("chezmoi", "diff", *targets)
    command("chezmoi", "apply", "--dry-run", "--verbose", *targets)
    print "Apply #{description}? [y/N] "
    $stdout.flush
    abort "Cancelled." unless $stdin.gets&.strip == "y"
    command("chezmoi", "apply", *targets)
    command("chezmoi", "verify", *targets)
  end
end

Bootstrap.new.run
