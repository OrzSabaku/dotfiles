# frozen_string_literal: true

require_relative "chezmoi_helper"

class DoctorTest < ChezmoiTestCase
  def setup
    super
    @env.merge!("PATH" => @tools.to_s, "HYPRLAND_INSTANCE_SIGNATURE" => nil, "DBUS_SESSION_BUS_ADDRESS" => nil,
      "DOTFILES_HERDR_AGENTS" => nil)
    %w[git zsh sheldon starship mise fzf zoxide eza bat expac hyprctl].each { |name| tool(name, "exit 0") }
    tool("chezmoi", 'abort "unexpected command" unless ARGV.first == "status"')
    @cache = write(@root / "cache/dotfiles/sheldon.zsh", "# active generation\n")
  end

  def test_unavailable_session_and_optional_tools_do_not_fail_the_diagnosis
    output, error, status = run_script("doctor", "omarchy")

    assert_predicate status, :success?, error + output
    assert_includes output, "OK   chezmoi"
    assert_includes output, "SKIP Docker"
    assert_includes output, "SKIP Hyprland"
    assert_includes output, "SKIP Zsh"
  end

  def test_fedora_checks_dnf_and_dconf_instead_of_the_omarchy_desktop
    (@tools / "expac").unlink
    (@tools / "hyprctl").unlink
    tool("dnf", "exit 0")
    tool("dconf", 'exit(ARGV.first == "read")')
    @env["DBUS_SESSION_BUS_ADDRESS"] = "test"

    output, error, status = run_script("doctor", "fedora")

    assert_predicate status, :success?, error + output
    assert_includes output, "OK   dconf"
    refute_includes output, "Hyprland"
  end

  def test_missing_cli_and_cache_are_both_reported_without_rebuilding
    (@tools / "fzf").unlink
    @cache.unlink
    tool("sheldon", 'File.write(File.join(Dir.home, "rebuilt"), "yes")')

    output, _, status = run_script("doctor", "omarchy")

    assert_equal 1, status.exitstatus
    assert_includes output, "command -v fzf"
    assert_includes output, "FAIL Sheldon"
    refute_path_exists @cache
    refute_path_exists @home / "rebuilt"
  end

  def test_drift_is_reported_without_disclosing_the_raw_output_or_changing_files
    config = write(@home / ".config/example", "local preference")
    tool("chezmoi", 'puts " M secret-path"; warn "secret-value"')

    output, error, status = run_script("doctor", "omarchy")

    assert_equal 1, status.exitstatus
    assert_includes output, "差分（1件）"
    assert_includes output, "chezmoi status"
    refute_includes output + error, "secret"
    assert_equal "local preference", config.read
    assert_equal "# active generation\n", @cache.read
  end

  def test_chezmoi_error_is_not_mistaken_for_a_clean_home
    tool("chezmoi", 'abort "private diagnostic"')

    output, error, status = run_script("doctor", "omarchy")

    assert_equal 1, status.exitstatus
    assert_includes output, "状態を取得できません"
    refute_includes output + error, "private diagnostic"
  end

  def test_unlaunchable_chezmoi_does_not_interrupt_later_checks
    write(@tools / "chezmoi", "#!#{@root}/missing-interpreter\n", mode: 0o755)

    output, error, status = run_script("doctor", "omarchy")

    assert_equal 1, status.exitstatus
    assert_includes output, "FAIL chezmoi"
    assert_includes output, "chezmoi status --exclude scripts"
    assert_includes output, "SKIP Zsh"
    assert_includes output, "SKIP Hyprland"
    assert_empty error
  end

  def test_outdated_herdr_integration_is_reported_without_printing_its_path
    @env["DOTFILES_HERDR_AGENTS"] = "codex:codex pi:pi"
    tool("codex", "exit 0")
    tool("herdr", <<~'RUBY')
      abort unless ARGV == %w[integration status]
      puts "codex: outdated (v8 < v10) (/private/hook)"
      puts "pi: not installed (/private/pi)"
    RUBY

    output, error, status = run_script("doctor", "omarchy")

    assert_equal 1, status.exitstatus
    assert_includes output, "FAIL Herdr（codex，未導入または旧版）"
    refute_includes output, "Herdr（pi"
    refute_includes output + error, "/private/"
  end

  def test_doctor_task_runs_with_missing_tools_offline
    skip "mise is required" unless MISE
    @env["PATH"] = "#{@tools}:#{ENV.fetch("PATH")}"
    ENV.each_key { |key| @env[key] = nil if key.start_with?("MISE_", "__MISE") }
    @env.merge!("MISE_OFFLINE" => "1", "MISE_AUTO_INSTALL" => "1",
      "MISE_TRUSTED_CONFIG_PATHS" => @root.to_s)
    File.symlink(RUBY, @tools / "ruby")
    tool("bwrap", "exit 1")
    tool("agy", "exit 0")
    tool("herdr", <<~'RUBY')
      abort unless ARGV == %w[integration status]
      puts "antigravity-cli: current (v4) (/private/hook)"
      puts "codex: current (v10)"
      puts "copilot: current (v4)"
      puts "opencode: current (v13)"
      puts "pi: current (v9)"
    RUBY
    initialize_profile("omarchy")
    mise = @home / ".config/mise"
    (mise / "conf.d").mkpath
    write(mise / "config.toml", "[tools]\nnode = '99.99.99'\n")
    chezmoi("apply", (mise / "conf.d/doctor.toml").to_s, source: REPO)
    FileUtils.cp(REPO / "mise.toml", @root)

    output = checked_command(MISE, "run", "doctor", directory: @root)

    assert_includes output, "OK   必須CLI（omarchy）"
    assert_includes output, "OK   Herdr（agy）"
    assert_includes output, "SKIP Zsh"
  end
end
