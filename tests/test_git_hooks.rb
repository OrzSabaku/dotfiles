# frozen_string_literal: true

require_relative "test_helper"

class GitHooksTest < RepositoryTest
  def setup
    super
    @env.merge!("GIT_CONFIG_GLOBAL" => File::NULL, "GIT_CONFIG_NOSYSTEM" => "1")
    @remote = @root / "remote.git"
    @log = @home / "tasks"
    tool("mise", <<~'RUBY')
      File.open("tasks", "a") { |file| file.puts ARGV.join(" ") }
      exit 1 if ARGV.last == ENV["FAIL_TASK"]
    RUBY
    git("init", "-b", "main")
    git("init", "--bare", @remote.to_s)
    git("config", "user.name", "Test")
    git("config", "user.email", "test@example.invalid")
    git("config", "core.hooksPath", (REPO / "scripts/hooks").to_s)
    write(@home / "file", "initial\n")
    git("add", "file")
    git("commit", "-m", "initial")
  end

  def test_commit_checks_only_staged_lines
    write(@home / "file", "staged\n")
    git("add", "file")
    write(@home / "file", "unfinished  \n")

    git("commit", "-m", "partial")

    assert_equal "staged\n", git("show", "HEAD:file")
  end

  def test_staged_whitespace_blocks_commit
    write(@home / "file", "trailing  \n")
    git("add", "file")

    _, _, status = Open3.capture3(@env, "git", "commit", "-m", "invalid", chdir: @home)

    refute_predicate status, :success?
    assert_equal "initial\n", git("show", "HEAD:file")
  end

  def test_push_checks_the_same_commit_once_for_multiple_branches
    git("push", @remote.to_s, "main", "main:other")

    assert_equal "run lint\nrun test\n", @log.read
  end

  def test_failed_tests_prevent_branch_creation
    @env["FAIL_TASK"] = "test"

    _, _, status = Open3.capture3(@env, "git", "push", @remote.to_s, "main", chdir: @home)

    refute_predicate status, :success?
    assert_empty git("ls-remote", "--heads", @remote.to_s)
  end

  def test_push_does_not_check_uncommitted_edits
    write(@home / "file", "work in progress\n")

    git("push", @remote.to_s, "main")

    refute_path_exists @log
  end

  private

  def git(*args)
    checked_command("git", *args, directory: @home)
  end
end
