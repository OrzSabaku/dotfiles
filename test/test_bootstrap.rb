# frozen_string_literal: true

require_relative "test_helper"

class BootstrapTest < RepositoryTest
  def setup
    super
    @key = write(@home / ".config/chezmoi/key.txt", "fixture", mode: 0o600)
    @mise = @home / ".config/mise"
    @calls = @root / "calls"
    @env["CALLS"] = @calls.to_s
    tool("chezmoi", <<~'STUB')
      File.open(ENV.fetch("CALLS"), "a") { |file| file.puts ARGV.join(" ") }
      if ARGV.first == "cat"
        puts "private fixture"
        exit 19 if ENV["BAD_KEY"]
      end
      # Mozcの処理と同様に，子プロセスからmiseのRubyが見えることを確認する．
      if ARGV == ["diff"]
        system("ruby", "-v", exception: true)
      end
    STUB
    tool("mise", <<~'STUB')
      File.open(ENV.fetch("CALLS"), "a") { |file| file.puts "mise #{ARGV.join(" ")}" }
      exit 23 if ARGV.first == "install" && ENV["FAIL_INSTALL"]
      puts ENV.fetch("TEST_RUBY") if ARGV == ["which", "ruby"]
    STUB
    tool("ruby", "exit 25")
    @env["TEST_RUBY"] = tool("ruby", 'exit 24 if ENV["FAIL_RUBY"]', directory: @root / "runtime").to_s
  end

  def test_missing_key_stops_before_initialization
    @key.unlink
    _, _, status = bootstrap

    refute_predicate status, :success?
    refute_path_exists @calls
  end

  def test_unusable_key_stops_before_deployment
    @env["BAD_KEY"] = "yes"
    _, _, status = bootstrap

    assert_equal 19, status.exitstatus
    refute_includes @calls.read, "apply"
  end

  def test_declining_mise_leaves_configuration_untouched
    stdout, _, status = bootstrap("n\n")

    refute_predicate status, :success?
    refute_includes stdout, "private fixture"
    refute_includes @calls.read.lines, "apply #{@mise}\n"
    refute_includes @calls.read, "install ruby"
  end

  def test_install_failure_allows_retry_before_full_deployment
    @env["FAIL_INSTALL"] = "yes"
    _, _, status = bootstrap

    assert_equal 23, status.exitstatus
    assert_includes @calls.read.lines, "apply #{@mise}\n"
    refute_includes @calls.read.lines, "diff\n"

    @env.delete("FAIL_INSTALL")
    _, stderr, status = bootstrap

    assert_predicate status, :success?, stderr
    assert_equal ["apply\n", "verify\n"], @calls.read.lines.grep(/\A(?:apply|verify)\n\z/)
  end

  def test_failed_ruby_check_stops_before_full_diff
    @env["FAIL_RUBY"] = "yes"
    _, _, status = bootstrap

    assert_equal 24, status.exitstatus
    refute_includes @calls.read.lines, "diff\n"
  end

  def test_eof_at_second_confirmation_skips_full_apply
    _, _, status = bootstrap("y\n")

    refute_predicate status, :success?
    assert_includes @calls.read.lines, "diff\n"
    refute_includes @calls.read.lines, "apply\n"
  end

  private

  def bootstrap(input = "y\ny\n")
    Open3.capture3(@env, RUBY, (REPO / "scripts/bootstrap.rb").to_s, stdin_data: input)
  end
end
