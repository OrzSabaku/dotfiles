# frozen_string_literal: true

require_relative "chezmoi_helper"

# アプリに共通設定を反映しても，端末固有の設定や認証情報が残ることを確かめる．
class AppPreferencesTest < ChezmoiTestCase
  def test_partial_preferences_preserve_credentials_trust_and_generated_integrations
    initialize_encrypted_profile("omarchy")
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
    write(@home / ".config/discord/settings.json", JSON.generate("WINDOW_BOUNDS" => { "x" => 123 }))
    chezmoi("apply")
    config = Tomlrb.load_file(codex)
    preferences = JSON.parse(claude.read)

    assert_equal "local-id", preferences.fetch("machineID")
    assert_equal "local-secret", preferences.dig("mcpServers", "atuin", "env", "TOKEN")
    assert_equal "other-server", preferences.dig("mcpServers", "other", "command")
    assert_equal "mise", preferences.dig("mcpServers", "atuin", "command")
    assert_equal %w[exec -- atuin mcp], preferences.dig("mcpServers", "atuin", "args")
    assert_equal 0o600, claude.stat.mode & 0o777
    assert_equal "trusted", config.dig("projects", "/private/work", "trust_level")
    assert_equal "local-secret", config.dig("mcp_servers", "generated", "env", "TOKEN")
    assert_equal "local-hash", config.dig("hooks", "state", "local", "trusted_hash")
    assert_equal({ "enabled" => true }, config.dig("plugins", "local"))
    assert_equal "mise", config.dig("mcp_servers", "atuin", "command")
    assert_equal %w[exec -- atuin mcp], config.dig("mcp_servers", "atuin", "args")
    assert_equal "local-secret", JSON.parse((@home / ".config/amp/settings.json").read).fetch("apiKey")
    amp = JSON.parse((@home / ".config/amp/settings.json").read)

    assert_equal "mise", amp.dig("amp.mcpServers", "atuin", "command")
    assert_equal %w[exec -- atuin mcp], amp.dig("amp.mcpServers", "atuin", "args")
    pi = JSON.parse((@home / ".pi/agent/mcp.json").read)

    assert_equal "mise", pi.dig("mcpServers", "atuin", "command")
    assert_equal %w[exec -- atuin mcp], pi.dig("mcpServers", "atuin", "args")
    assert_equal({ "x" => 123 }, JSON.parse((@home / ".config/discord/settings.json").read).fetch("WINDOW_BOUNDS"))
    first_content = codex.binread
    chezmoi("apply")

    assert_equal first_content, codex.binread
    assert_equal 0o600, codex.stat.mode & 0o777
    assert_empty chezmoi("diff")
  end

  def test_opencode_uses_global_v2_config_and_preserves_local_files
    %w[omarchy fedora].each do |profile|
      initialize_encrypted_profile(profile)
      originals = {
        "plugins/local.js" => "// local plugin\n",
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
      end
      directory = @home / ".config/opencode"
      config = JSON.parse((directory / "opencode.json").read)
      servers = config.fetch("mcp").fetch("servers")

      assert_equal %w[mise exec -- atuin mcp], servers.fetch("atuin").fetch("command")
      assert_equal({ "MISE_EXEC_AUTO_INSTALL" => "false" }, servers.fetch("atuin").fetch("environment"))
      assert_equal "remote", servers.fetch("context7").fetch("type")
      assert_includes (directory / "AGENTS.md").read, "XDG Base Directory Specification"
      refute_predicate @home / ".config/dotfiles/opencode", :exist?
      refute_predicate @home / ".config/mise/conf.d/opencode.toml", :exist?
      assert_empty chezmoi("diff")
      reset_home
    end
  end
end
