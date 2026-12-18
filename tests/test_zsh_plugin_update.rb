# frozen_string_literal: true

require_relative "zsh_plugin_helper"

class ZshPluginUpdateTest < ZshPluginTestCase
  def test_failed_completion_generation_keeps_previous_plugins_and_completions
    previous = write(@root / "data/dotfiles/sheldon/active/completions/_herdr", "# working completion\n")
    tool("zsh", "exit 23\n")

    assert_failed_update_preserves_cache("abort 'must not fetch after generation failure'\n")
    assert_equal "# working completion\n", previous.read
    assert_equal [previous.dirname.dirname], previous.dirname.dirname.parent.children
  end

  def assert_failed_update_preserves_cache(body)
    tool("sheldon", body)
    cache = write(@root / "cache/dotfiles/sheldon.zsh", "# working configuration\n")
    _, stderr, status = run_script("update-zsh-plugins")

    refute_predicate status, :success?, stderr
    assert_equal "# working configuration\n", cache.read
  end

  def test_update_uses_isolated_generation
    # 取得処理が取得先を掃除しても，稼働中のプラグインを壊さないこと．
    state = write(@root / "data/dotfiles/sheldon/active/plugin-state", "working plugins")

    assert_failed_update_preserves_cache(<<~'STUB')
      location = ARGV.fetch(ARGV.index("--data-dir") + 1)
      Dir.glob(File.join(location, "**/plugin-state")).each { |path| File.write(path, "damaged") }
      exit 23
    STUB
    assert_equal "working plugins", state.read
  end

  def test_failed_download_keeps_last_working_plugins
    assert_failed_update_preserves_cache("exit 23\n")
  end

  def test_invalid_generated_code_keeps_last_working_plugins
    assert_failed_update_preserves_cache("puts ')'\n")
  end
end
