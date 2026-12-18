# frozen_string_literal: true

require_relative "zsh_plugin_helper"

# 実際のZshで補完生成と構文検査を行い，更新が途中で失敗しても使用中のプラグインや補完が残ることを確かめる．
class ZshPluginUpdateTest < ZshPluginTestCase
  def test_failed_completion_generation_keeps_previous_plugins_and_completions
    previous = write(@root / "data/dotfiles/sheldon/active/completions/_herdr", "# working completion\n")
    tool("herdr", "exit 21\n")

    assert_failed_update_preserves_cache("abort 'must not fetch after generation failure'\n", 21)
    assert_equal "# working completion\n", previous.read
    assert_equal [previous.dirname.dirname], previous.dirname.dirname.parent.children
  end

  def assert_failed_update_preserves_cache(fetch, expected_status)
    # 実際の補完生成と構文検証を通しつつ，ホストのCLIやネットワークには依存しない．
    File.symlink(resolve_command("zsh"), @tools / "zsh")
    @env["PATH"] = @tools.to_s
    tool("chezmoi", <<~STUB)
      case ARGV.first
      when "execute-template" then puts #{REPO.to_s.inspect}
      when "completion" then puts "#compdef chezmoi"
      else abort "unexpected chezmoi command"
      end
    STUB
    tool("sheldon", <<~STUB)
      if ARGV.first == "completions"
        puts "#compdef sheldon"
        exit
      end
      abort "expected sheldon source" unless ARGV.include?("source")
      #{fetch}
    STUB
    cache = write(@root / "cache/dotfiles/sheldon.zsh", "# working configuration\n")
    _, stderr, status = run_script("update-zsh-plugins")

    assert_equal expected_status, status.exitstatus, stderr
    assert_equal "# working configuration\n", cache.read
    stderr
  end

  def test_failed_download_preserves_active_generation_and_cache
    # 取得処理が取得先を掃除しても，稼働中のプラグインを壊さないこと．
    state = write(@root / "data/dotfiles/sheldon/active/plugin-state", "working plugins")

    assert_failed_update_preserves_cache(<<~'STUB', 23)
      location = ARGV.fetch(ARGV.index("--data-dir") + 1)
      Dir.glob(File.join(location, "**/plugin-state")).each { |path| File.write(path, "damaged") }
      exit 23
    STUB
    assert_equal "working plugins", state.read
  end

  def test_invalid_generated_code_keeps_last_working_plugins
    stderr = assert_failed_update_preserves_cache("puts ')'\n", 1)

    assert_match(/sheldon\.zsh:\d+:.*\)/, stderr)
  end
end
