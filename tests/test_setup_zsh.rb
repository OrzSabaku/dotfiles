# frozen_string_literal: true

require_relative "test_helper"

# Zshの導入手順をダミーコマンドで追い，起動確認に成功するまでログインシェルを変更しないことを確かめる．
class ZshSetupTest < RepositoryTest
  def test_environment_check_precedes_package_installation
    package = @root / "package-called"
    marker = @root / "chsh-called"
    tool("omarchy", "File.write(#{package.to_s.inspect}, 'called'); exit 23\n")
    tool("chsh", "File.write(#{marker.to_s.inspect}, 'called')\n")
    _, stderr, status = run_script("setup-zsh")

    if !Process.euid.zero? && File.readlines("/etc/os-release", chomp: true).include?("ID=omarchy")
      assert_equal 23, status.exitstatus, stderr
      assert_predicate package, :exist?
    else
      assert_equal 1, status.exitstatus, stderr
      assert_includes stderr, Process.euid.zero? ? "without sudo" : "Omarchy"
      refute_predicate package, :exist?
    end

    refute_predicate marker, :exist?
    assert_empty @home.children
  end

  def test_shell_change_waits_for_configuration_plugins_and_startup
    # 実際の導入を避け，処理順だけをダミーコマンドで検証する．
    %w[none packages init syntax apply plugins startup].each do |failure|
      Dir.mktmpdir("setup-case.", @root) do |directory|
        case_home = Pathname.new(directory)
        fixture_repo = case_home / "fixture-repo"
        scripts = fixture_repo / "scripts"
        FileUtils.mkdir_p(scripts)
        %w[id getent omarchy chezmoi zsh chsh update-zsh-plugins.rb].each do |name|
          tool(name, setup_stub, directory: name == "update-zsh-plugins.rb" ? scripts : @tools)
        end
        current_shell = write(case_home / "current-shell", "/bin/bash")
        env = @env.merge("HOME" => case_home.to_s, "FAIL_STAGE" => failure, "TEST_REPO" => fixture_repo.to_s)
        _, stderr, status = Open3.capture3(env, RUBY, "-e", setup_runner, (REPO / "scripts/setup-zsh.rb").to_s)
        log = case_home / "calls.jsonl"

        assert_predicate log, :exist?, stderr
        calls = log.readlines.map { |line| JSON.parse(line) }
        if failure == "none"
          assert_successful_setup(status, stderr, calls, case_home)
        else
          assert_equal 23, status.exitstatus, "#{failure}: #{stderr}"
          refute calls.any? { |call| call.first == "chezmoi" } if failure == "packages"

          assert_empty calls.select { |call| call.first == "chsh" }
          assert_equal "/bin/bash", current_shell.read
          refute_predicate (case_home / ".local/state/dotfiles"), :exist?
        end
      end
    end
  end

  private

  def assert_successful_setup(status, stderr, calls, home)
    assert_equal 0, status.exitstatus, stderr
    apply_at = calls.index { |call| call.first == "chezmoi" && call[3] == "apply" }
    plugins_at = calls.index { |call| call.first == "update-zsh-plugins.rb" }
    startup_at = calls.index { |call| call.take(2) == ["zsh", "-lic"] }
    chsh_at = calls.index { |call| call.first == "chsh" }

    assert_operator apply_at, :<, plugins_at
    assert_operator plugins_at, :<, startup_at
    assert_operator startup_at, :<, chsh_at
    audit = (home / ".local/state/dotfiles").children.fetch(0)

    assert_equal "/bin/bash\n", audit.read
    assert_equal 0o600, audit.stat.mode & 0o777
  end

  def setup_runner
    <<~'CODE'
      load ARGV.shift
      # OSと導入済みツールの確認だけを省き，CIでも実際のrunを通す．
      class TestSetup < ZshSetup
        def check_environment; end

        def check_dependencies
          "/usr/bin/zsh"
        end
      end
      TestSetup.new.run
    CODE
  end

  def setup_stub
    <<~'STUB'
      require "json"
      home = ENV.fetch("HOME")
      name = File.basename($PROGRAM_NAME)
      File.open(File.join(home, "calls.jsonl"), "a") { |log| log.puts(JSON.generate([name, *ARGV])) }
      failure = ENV.fetch("FAIL_STAGE")
      case name
      when "id"
        puts "test-user"
      when "getent"
        puts "test-user:x:1000:1000::/home/test:#{File.read(File.join(home, 'current-shell'))}"
      when "omarchy"
        exit 23 if failure == "packages"
      when "chezmoi"
        if ARGV == ["execute-template", "{{ .chezmoi.workingTree }}"]
          puts ENV.fetch("TEST_REPO")
          exit
        end
        action = ARGV.fetch(2)
        exit 23 if action == failure
        if action == "execute-template"
          puts "omarchy"
        elsif action == "cat"
          puts "export EDITOR=nvim"
        end
      when "zsh"
        STDIN.read if ARGV.first == "-n"
        exit 23 if (ARGV.first == "-n" && failure == "syntax") || (ARGV.first == "-lic" && failure == "startup")
      when "update-zsh-plugins.rb"
        exit 23 if failure == "plugins"
      when "chsh"
        File.write(File.join(home, "current-shell"), ARGV.last)
      end
    STUB
  end
end
