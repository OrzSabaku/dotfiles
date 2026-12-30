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
    @log = @home / "integrations"
    record = 'File.open("integrations", "a") { |log| log.puts [File.basename($PROGRAM_NAME), *ARGV].join(" ") }'
    tool("atuin", record)
    tool("herdr", record)
  end

  def test_only_installed_agents_on_the_list_receive_integrations
    tool("opencode", "")
    tool("omp", "")
    (@home / ".codex").mkdir

    checked_command(@task.to_s, directory: @home)

    assert_equal <<~LOG, @log.read
      atuin setup --only --agent-history --agents opencode
      herdr integration install opencode
    LOG
  end

  def test_empty_selection_never_runs_unrestricted_setup
    checked_command(@task.to_s, directory: @home)

    refute_path_exists @log
  end

  def test_atuin_is_optional
    tool("codex", "")
    (@tools / "atuin").unlink

    checked_command(@task.to_s, directory: @home)

    assert_equal "herdr integration install codex\n", @log.read
  end
end
