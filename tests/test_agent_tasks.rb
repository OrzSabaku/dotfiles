# frozen_string_literal: true

require_relative "chezmoi_helper"

class AgentTasksTest < ChezmoiTestCase
  def setup
    super
    initialize_profile("omarchy")
    @task = @home / ".config/mise/tasks/agents/setup.sh"
    @task.dirname.dirname.mkpath
    chezmoi("apply", @task.dirname.to_s)
    @env["PATH"] = @tools.to_s
    File.symlink("/bin/sh", @tools / "sh")
    @log = @home / "integrations"
    record = 'File.open("integrations", "a") { |log| log.puts [File.basename($PROGRAM_NAME), *ARGV].join(" ") }'
    tool("mise", record)
    tool("herdr", record)
  end

  def test_only_installed_agents_on_the_list_receive_integrations
    tool("opencode", "")
    tool("omp", "")
    (@home / ".codex").mkdir

    checked_command(@task.to_s, directory: @home)

    assert_equal <<~LOG, @log.read
      mise exec -- atuin setup --only --agent-history --agents opencode
      herdr integration install opencode
    LOG
  end

  def test_empty_selection_never_runs_unrestricted_setup
    checked_command(@task.to_s, directory: @home)

    refute_path_exists @log
  end

  def test_antigravity_uses_each_integrations_own_identifier
    tool("agy", "")

    checked_command(@task.to_s, directory: @home)

    assert_equal <<~LOG, @log.read
      mise exec -- atuin setup --only --agent-history --agents antigravity
      herdr integration install antigravity-cli
    LOG
  end

  def test_copilot_receives_both_integrations
    tool("copilot", "")

    checked_command(@task.to_s, directory: @home)

    assert_equal <<~LOG, @log.read
      mise exec -- atuin setup --only --agent-history --agents copilot
      herdr integration install copilot
    LOG
  end

  def test_failure_does_not_stop_remaining_integrations
    tool("codex", "")
    tool("opencode", "")
    tool("mise", <<~'RUBY')
      File.open("integrations", "a") { |log| log.puts [File.basename($PROGRAM_NAME), *ARGV].join(" ") }
      exit 1 if ARGV.include?("codex")
    RUBY

    _stdout, stderr, status = Open3.capture3(@env, @task.to_s, chdir: @home)

    refute_predicate status, :success?
    assert_includes stderr, "codex(atuin)"
    assert_equal <<~LOG, @log.read
      mise exec -- atuin setup --only --agent-history --agents codex
      herdr integration install codex
      mise exec -- atuin setup --only --agent-history --agents opencode
      herdr integration install opencode
    LOG
  end

  def test_mise_is_optional
    tool("codex", "")
    (@tools / "mise").unlink

    checked_command(@task.to_s, directory: @home)

    assert_equal "herdr integration install codex\n", @log.read
  end
end
