# frozen_string_literal: true

require_relative "chezmoi_helper"

class PrivateConfigsTest < ChezmoiTestCase
  def test_legacy_profile_requires_reinitialization_before_apply
    initialize_profile("fedora")
    @config.write(<<~TOML)
      [data]
      profile = "fedora"
      encryption = false
    TOML
    local = write(@home / ".config/git/config.private", "[user]\n\tname = Local\n", mode: 0o600)

    _, stderr, status = chezmoi("apply", check: false)

    refute_predicate status, :success?
    assert_includes stderr, "chezmoi init"
    assert_equal "[user]\n\tname = Local\n", local.read
    assert_equal 0o600, local.stat.mode & 0o777

    chezmoi("init", "--promptDefaults")

    assert_equal "fedora", chezmoi("execute-template", "{{ .profile }}")
    assert_equal "[user]\n\tname = Test\n", chezmoi("cat", local.to_s)
    assert_equal "[user]\n\tname = Local\n", local.read
  end

  def test_missing_key_preserves_private_configs
    initialize_profile("omarchy")
    (@home / ".config/chezmoi/key.txt").unlink
    git = write(@home / ".config/git/config.private", "[user]\n\tname = Local\n", mode: 0o600)
    npmrc = write(@home / ".config/npm/npmrc", "color=false\n", mode: 0o600)
    _, stderr, status = chezmoi("apply", check: false)

    refute_predicate status, :success?, stderr
    assert_equal "[user]\n\tname = Local\n", git.read
    assert_equal "color=false\n", npmrc.read
  end

  def test_private_configs_decrypt_and_git_edits_round_trip
    initialize_profile("omarchy")
    npmrc = @home / ".config/npm/npmrc"
    npm_env = @home / ".config/mise/conf.d/npm.toml"
    chezmoi("apply")

    assert_equal npmrc.to_s, parse_toml(npm_env.read).dig("env", "NPM_CONFIG_USERCONFIG")
    assert_equal "//registry.example.test/:_authToken=test\n", npmrc.read
    applied = @home / ".config/git/config.private"

    assert_equal "[user]\n\tname = Test\n", applied.read

    tool("editor", 'File.open(ARGV.fetch(0), "a") { |f| f.puts("[core]\n\teditor = test") }')
    env = @env.merge("EDITOR" => (@tools / "editor").to_s)
    checked_command(CHEZMOI, "--source", @source.to_s, "--destination", @home.to_s,
      "--config", @config.to_s, "--persistent-state", (@root / "state.boltdb").to_s,
      "--cache", (@root / "cache").to_s, "--no-tty",
      "edit", applied.to_s, env: env)
    chezmoi("apply")

    assert_includes applied.read, "editor = test"
    assert_equal 0o600, applied.stat.mode & 0o777
  end
end
