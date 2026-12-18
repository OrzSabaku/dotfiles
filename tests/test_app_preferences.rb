# frozen_string_literal: true

require_relative "chezmoi_helper"

class AppPreferencesTest < ChezmoiTestCase
  def test_partial_preferences_preserve_credentials_trust_and_generated_integrations
    initialize_profile("omarchy")
    codex = @home / ".codex/config.toml"
    write(codex, <<~TOML)
      model = "local-model"
      [projects."/private/work"]
      trust_level = "trusted"
      [mcp_servers.generated.env]
      TOKEN = "local-secret"
      [hooks.state.local]
      trusted_hash = "local-hash"
      [plugins.local]
      enabled = true
    TOML
    claude = @home / ".claude.json"
    write(claude, JSON.generate("machineID" => "local-id", "mcpServers" => {
      "atuin" => { "command" => "/old/atuin", "env" => { "TOKEN" => "local-secret" } },
      "other" => { "command" => "other-server" }
    }))
    write(@home / ".config/amp/settings.json", JSON.generate("apiKey" => "local-secret"))
    write(@home / ".config/opencode/cli.json", JSON.generate("plugins" => ["./generated-plugin"]))
    write(@home / ".config/discord/settings.json", JSON.generate("WINDOW_BOUNDS" => { "x" => 123 }))
    chezmoi("apply")
    config = JSON.parse(checked_command(CHEZMOI, "execute-template", "--with-stdin",
      "{{ .chezmoi.stdin | fromToml | toJson }}", input: codex.read))

    preferences = JSON.parse(claude.read)

    assert_equal "local-id", preferences.fetch("machineID")
    assert_equal "local-secret", preferences.dig("mcpServers", "atuin", "env", "TOKEN")
    assert_equal "other-server", preferences.dig("mcpServers", "other", "command")
    assert_equal (@home / ".atuin/bin/atuin").to_s, preferences.dig("mcpServers", "atuin", "command")
    assert_equal 0o600, claude.stat.mode & 0o777
    assert_equal "trusted", config.dig("projects", "/private/work", "trust_level")
    assert_equal "local-secret", config.dig("mcp_servers", "generated", "env", "TOKEN")
    assert_equal "local-hash", config.dig("hooks", "state", "local", "trusted_hash")
    assert_equal({ "enabled" => true }, config.dig("plugins", "local"))
    assert_equal (@home / ".atuin/bin/atuin").to_s, config.dig("mcp_servers", "atuin", "command")
    assert_equal "local-secret", JSON.parse((@home / ".config/amp/settings.json").read).fetch("apiKey")
    assert_equal ["./generated-plugin"], JSON.parse((@home / ".config/opencode/cli.json").read).fetch("plugins")
    assert_equal({ "x" => 123 }, JSON.parse((@home / ".config/discord/settings.json").read).fetch("WINDOW_BOUNDS"))
    first_content = codex.binread
    chezmoi("apply")

    assert_equal first_content, codex.binread
    assert_equal 0o600, codex.stat.mode & 0o777
    assert_empty chezmoi("diff")
  end

  def test_opencode_overlays_preserve_local_files_and_resolve_from_mise
    %w[omarchy fedora].each do |profile|
      initialize_profile(profile)
      originals = {
        "AGENTS.md" => "# Local instructions\n",
        "opencode.json" => "{\n// local model\n\"model\": \"local/model\",\n}\n",
        "tui.json" => '{"theme":"local-theme","keybinds":{"leader":"ctrl+x"}}',
        "cli.json" => '{"plugins":["./generated-plugin"]}',
        "auth.json" => '{"token":"private-token"}',
        "opencode.jsonc" => '{invalid local JSONC'
      }
      originals.each { |name, content| write(@home / ".config/opencode" / name, content, mode: 0o600) }
      chezmoi("apply")
      chezmoi("apply")

      originals.each do |name, content|
        file = @home / ".config/opencode" / name

        assert_equal content, file.read
        assert_equal 0o600, file.stat.mode & 0o777
        assert_equal 0o600, file.stat.mode & 0o777
      end
      env = parse_toml((@home / ".config/mise/conf.d/opencode.toml").read).fetch("env")
      %w[OPENCODE_CONFIG OPENCODE_TUI_CONFIG].each do |key|
        file = Pathname.new(env.fetch(key))

        assert file.to_s.start_with?((@home / ".config/dotfiles/opencode/").to_s)
        assert_kind_of Hash, JSON.parse(file.read)
      end
      instructions = JSON.parse(File.read(env.fetch("OPENCODE_CONFIG"))).fetch("instructions")
      shared_rules = @home / ".config/dotfiles/opencode/AGENTS.md"

      assert_includes instructions, shared_rules.to_s
      assert_includes shared_rules.read, "XDG Base Directory Specification"
      assert_empty chezmoi("diff")
      reset_home
    end
  end
end
