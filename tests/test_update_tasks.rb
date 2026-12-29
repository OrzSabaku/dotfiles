# frozen_string_literal: true

require_relative "chezmoi_helper"

class UpdateTasksTest < ChezmoiTestCase
  def setup
    super
    skip "mise is required" unless MISE
    ENV.each_key { |key| @env[key] = nil if key.start_with?("MISE_", "__MISE") }
    @env.merge!("MISE_OFFLINE" => "1", "MISE_AUTO_INSTALL" => "1", "MISE_TASK_RUN_AUTO_INSTALL" => "1",
      "REAL_MISE" => MISE)
    @project = @home / "project"
    write(@project / "mise.toml", "[tasks]\n\"update:tools\" = 'exit 42'\n")
    @env["MISE_TRUSTED_CONFIG_PATHS"] = @project.to_s
    @log = @home / "updates"
    tool("mise", <<~'RUBY')
      exec ENV.fetch("REAL_MISE"), *ARGV if ARGV.first == "run"
      abort ARGV.inspect unless ARGV == %w[upgrade --global] && Dir.pwd == Dir.home
      File.open("updates", "a") { |log| log.puts "tools" }
      exit 1 if ENV["FAIL_TOOLS"]
    RUBY
    tool("chezmoi", 'puts File.join(Dir.home, "dot files/home")')
    (@home / "dot files/home").mkpath
    tool("update-zsh-plugins.rb", <<~'RUBY', directory: @home / "dot files/scripts")
      File.open("updates", "a") { |log| log.puts "zsh" }
      exit 1 if ENV["FAIL_ZSH"]
    RUBY
  end

  def test_project_tasks_do_not_override_the_update_steps
    install_tasks("omarchy")

    checked_command(MISE, "run", "--skip-tools", "update", directory: @project)

    assert_equal "tools\nzsh\n", @log.read
  end

  def test_retry_from_project_only_runs_the_requested_global_task
    install_tasks("fedora")

    checked_command(MISE, "-C", @home.to_s, "run", "--skip-tools", "update:tools", directory: @project)

    assert_equal "tools\n", @log.read
  end

  def test_zsh_can_be_updated_without_upgrading_tools
    install_tasks("omarchy")

    checked_command(MISE, "-C", @home.to_s, "run", "--skip-tools", "update:zsh", directory: @project)

    assert_equal "zsh\n", @log.read
  end

  def test_failed_upgrade_still_runs_zsh_and_reports_only_the_failed_step
    install_tasks("fedora")
    @env["FAIL_TOOLS"] = "1"

    _, error, status = Open3.capture3(@env, MISE, "-C", @home.to_s, "run", "--skip-tools", "update", chdir: @project)

    refute_predicate status, :success?
    assert_equal "tools\nzsh\n", @log.read
    assert_includes error, '再実行: mise -C "$HOME" run --skip-tools update:tools'
    refute_includes error, '再実行: mise -C "$HOME" run --skip-tools update:zsh'
  end

  def test_both_failures_are_reported
    install_tasks("fedora")
    @env.merge!("FAIL_TOOLS" => "1", "FAIL_ZSH" => "1")

    _, error, status = Open3.capture3(@env, MISE, "-C", @home.to_s, "run", "--skip-tools", "update", chdir: @project)

    refute_predicate status, :success?
    assert_includes error, '再実行: mise -C "$HOME" run --skip-tools update:tools'
    assert_includes error, '再実行: mise -C "$HOME" run --skip-tools update:zsh'
  end

  private

  def install_tasks(profile)
    initialize_profile(profile)
    # 自動導入を試みるとオフラインで失敗する未導入のツールを用意する．
    write(@home / ".config/mise/config.toml", "[tools]\nnode = '99.99.99'\n")
    mise = @home / ".config/mise"
    (mise / "conf.d").mkpath
    chezmoi("apply", (mise / "conf.d/update.toml").to_s, (mise / "tasks").to_s)
  end
end
