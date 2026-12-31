# frozen_string_literal: true

require_relative "test_helper"

class GitHooksTest < RepositoryTest
  # 単純な繰り返しは検出対象外になるため，固定シードで架空の値を作る．
  TEST_TOKEN = "ghp_" + Random.new(91).bytes(18).unpack1("H*")

  def setup
    super
    @env.merge!("GIT_CONFIG_GLOBAL" => File::NULL, "GIT_CONFIG_NOSYSTEM" => "1")
    @env["TEST_GITLEAKS"] = resolve_command("gitleaks")
    @remote = @root / "remote.git"
    @log = @home / "tasks"
    tool("mise", <<~'RUBY')
      if ARGV == ["which", "gitleaks"]
        puts ENV.fetch("TEST_GITLEAKS")
        exit
      end
      File.open("tasks", "a") { |file| file.puts ARGV.join(" ") }
      abort "locale is not UTF-8: #{Encoding.find('locale')}" unless Encoding.find("locale") == Encoding::UTF_8
      exit 1 if ARGV.last == ENV["FAIL_TASK"]
    RUBY
    git("init", "-b", "main")
    git("init", "--bare", @remote.to_s)
    git("config", "user.name", "Test")
    git("config", "user.email", "test@example.invalid")
    write(@home / "file", "initial\n")
    git("add", "file")
    git("commit", "-m", "initial")
    git("config", "core.hooksPath", (REPO / "scripts/hooks").to_s)
  end

  def test_staged_token_blocks_commit_without_printing_its_value
    write(@home / "file", "token=#{TEST_TOKEN}\n")
    git("add", "file")
    write(@home / "file", "clean\n")

    output, error, status = Open3.capture3(@env, "git", "commit", "-m", "secret", chdir: @home)

    refute_predicate status, :success?
    refute_includes output + error, TEST_TOKEN
    assert_equal "initial\n", git("show", "HEAD:file")
  end

  def test_encrypted_config_can_be_committed_with_an_unstaged_token
    encrypted = "encrypted_private_npmrc.age"
    FileUtils.cp(REPO / "home/dot_config/npm" / encrypted, @home)
    git("add", encrypted)
    write(@home / "file", "token=#{TEST_TOKEN}\n")

    git("commit", "-m", "encrypted config")

    assert_equal encrypted, git("diff", "--name-only", "HEAD^", "HEAD").strip
  end

  def test_install_replaces_worktree_override_without_changing_shared_hooks
    skip "mise is required" unless MISE
    git("config", "extensions.worktreeConfig", "true")
    git("config", "--local", "core.hooksPath", "shared-hooks")
    git("config", "--worktree", "core.hooksPath", "old-hooks")
    FileUtils.cp(REPO / "mise.toml", @home)
    @env["MISE_TRUSTED_CONFIG_PATHS"] = @home.to_s

    checked_command(MISE, "run", "hooks:install", directory: @home)

    assert_equal "scripts/hooks", git("config", "--get", "core.hooksPath").strip
    assert_equal "shared-hooks", git("config", "--local", "--get", "core.hooksPath").strip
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

  def test_push_runs_tasks_in_utf8_locale_despite_c_locale_git_environment
    env = @env.merge("LANG" => "C", "LC_ALL" => "C", "LC_MESSAGES" => "C")

    _, error, status = Open3.capture3(env, "git", "push", @remote.to_s, "main", chdir: @home)

    assert_predicate status, :success?, error
    assert_equal "run lint\nrun test\n", @log.read
  end

  def test_push_does_not_check_uncommitted_edits
    write(@home / "file", "work in progress\n")

    git("push", @remote.to_s, "main")

    refute_path_exists @log
  end

  def test_push_skips_checks_when_a_staged_addition_is_deleted_from_disk
    file = write(@home / "new.sh", "echo new\n")
    git("add", "new.sh")
    file.unlink

    git("push", @remote.to_s, "main")

    refute_path_exists @log
  end

  private

  def git(*args)
    checked_command("git", *args, directory: @home)
  end
end
