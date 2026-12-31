# frozen_string_literal: true

require_relative "chezmoi_helper"

# アプリに共通設定を反映しても，端末固有の設定や認証情報が残ることを確かめる．
class AppPreferencesTest < ChezmoiTestCase
  def test_existing_copilot_and_grok_servers_keep_their_local_settings
    initialize_encrypted_profile("omarchy")
    copilot = @home / ".copilot/mcp-config.json"
    grok = @home / ".grok/config.toml"
    write(copilot, JSON.generate("mcpServers" => {
      "atuin" => { "command" => "/old/atuin", "args" => ["mcp"], "tools" => ["atuin_history"] },
      "other" => { "command" => "other-server" }
    }))
    write(grok, <<~TOML)
      [mcp_servers.atuin]
      command = "/old/atuin"
      args = ["mcp"]
      enabled = false
    TOML

    chezmoi("apply")

    servers = JSON.parse(copilot.read).fetch("mcpServers")
    server = Tomlrb.load_file(grok).dig("mcp_servers", "atuin")

    assert_atuin_mcp(servers.fetch("atuin"))
    assert_equal ["atuin_history"], servers.dig("atuin", "tools")
    assert_equal "other-server", servers.dig("other", "command")
    assert_atuin_mcp(server)
    refute server.fetch("enabled")
    assert_empty chezmoi("diff")
  end

  def test_apply_does_not_connect_copilot_or_grok_without_existing_atuin_servers
    initialize_encrypted_profile("fedora")
    config = write(@home / ".copilot/mcp-config.json", '{"mcpServers":{"other":{}}}', mode: 0o600)

    chezmoi("apply")

    assert_equal '{"mcpServers":{"other":{}}}', config.read
    refute_path_exists @home / ".grok"
  end

  def test_existing_custom_atuin_launcher_is_preserved
    initialize_profile("fedora")
    original = '{"mcpServers":{"atuin":{"command":"wrapper","args":["mcp"]}}}'
    config = write(@home / ".copilot/mcp-config.json", original, mode: 0o600)

    chezmoi("apply", config.to_s)

    assert_equal original, config.read
  end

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
    assert_equal 0o600, claude.stat.mode & 0o777
    assert_equal "trusted", config.dig("projects", "/private/work", "trust_level")
    assert_equal "local-secret", config.dig("mcp_servers", "generated", "env", "TOKEN")
    assert_equal "local-hash", config.dig("hooks", "state", "local", "trusted_hash")
    assert_equal({ "enabled" => true }, config.dig("plugins", "local"))
    assert_equal "local-secret", JSON.parse((@home / ".config/amp/settings.json").read).fetch("apiKey")
    assert_equal({ "x" => 123 }, JSON.parse((@home / ".config/discord/settings.json").read).fetch("WINDOW_BOUNDS"))
    first_content = codex.binread
    chezmoi("apply")

    assert_equal first_content, codex.binread
    assert_equal 0o600, codex.stat.mode & 0o777
    assert_empty chezmoi("diff")
  end

  def test_atuin_mcp_uses_mise_without_installing_missing_tools
    initialize_profile("fedora")
    codex = @home / ".codex/config.toml"
    claude = @home / ".claude.json"
    pi = @home / ".pi/agent/mcp.json"
    amp = @home / ".config/amp/settings.json"
    write(codex, <<~TOML)
      [mcp_servers.atuin]
      command = "/old/atuin"
      args = ["mcp"]
      [mcp_servers.atuin.env]
      LOCAL = "keep"
    TOML
    pi.dirname.mkpath
    amp.dirname.mkpath

    chezmoi("apply", codex.to_s, claude.to_s, pi.to_s, amp.to_s)

    server = Tomlrb.load_file(codex).dig("mcp_servers", "atuin")

    assert_equal "keep", server.dig("env", "LOCAL")
    assert_atuin_mcp(server)
    assert_atuin_mcp(JSON.parse(claude.read).dig("mcpServers", "atuin"))
    assert_atuin_mcp(JSON.parse(pi.read).dig("mcpServers", "atuin"))
    assert_atuin_mcp(JSON.parse(amp.read).dig("amp.mcpServers", "atuin"))
    assert_empty chezmoi("diff", codex.to_s, claude.to_s, pi.to_s, amp.to_s)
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
      assert_equal "false", servers.dig("atuin", "environment", "MISE_EXEC_AUTO_INSTALL")
      assert_equal "remote", servers.fetch("context7").fetch("type")
      assert_includes (directory / "AGENTS.md").read, "XDG Base Directory Specification"
      refute_predicate @home / ".config/dotfiles/opencode", :exist?
      refute_predicate @home / ".config/mise/conf.d/opencode.toml", :exist?
      assert_empty chezmoi("diff")
      reset_home
    end
  end

  def test_leaving_managed_removes_installed_atuin_servers
    initialize_profile("fedora")
    data = @source / ".chezmoidata.toml"
    content = data.read
    content = content.sub('codex    = { hooks = true,  mcp = "managed" }',
      'codex    = { hooks = true,  mcp = "off" }')
    content = content.sub('pi       = { hooks = true,  mcp = "managed" }',
      'pi       = { hooks = true,  mcp = "off" }')
    content = content.sub('claude   = { hooks = false, mcp = "managed" }',
      'claude   = { hooks = false, mcp = "existing" }')
    content = content.sub('amp      = { hooks = false, mcp = "managed" }',
      'amp      = { hooks = false, mcp = "existing" }')
    data.write(content)
    codex = @home / ".codex/config.toml"
    claude = @home / ".claude.json"
    pi = @home / ".pi/agent/mcp.json"
    amp = @home / ".config/amp/settings.json"
    write(codex, <<~TOML)
      [mcp_servers.atuin]
      command = "mise"
      args = ["exec", "--", "atuin", "mcp"]
      [mcp_servers.other]
      command = "other-server"
    TOML
    write(claude, JSON.generate("mcpServers" => {
      "atuin" => { "command" => "mise" },
      "other" => { "command" => "other-server" }
    }))
    write(pi, JSON.generate("mcpServers" => {
      "atuin" => { "command" => "mise" },
      "other" => { "command" => "other-server" }
    }))
    write(amp, JSON.generate("apiKey" => "local-secret", "amp.mcpServers" => {
      "atuin" => { "command" => "mise" },
      "other" => { "command" => "other-server" }
    }))

    chezmoi("apply", codex.to_s, claude.to_s, pi.to_s, amp.to_s)

    assert_nil Tomlrb.load_file(codex).dig("mcp_servers", "atuin")
    assert_equal "other-server", Tomlrb.load_file(codex).dig("mcp_servers", "other", "command")
    assert_nil JSON.parse(claude.read).dig("mcpServers", "atuin")
    assert_equal "other-server", JSON.parse(claude.read).dig("mcpServers", "other", "command")
    assert_nil JSON.parse(pi.read).dig("mcpServers", "atuin")
    assert_equal "other-server", JSON.parse(pi.read).dig("mcpServers", "other", "command")
    assert_nil JSON.parse(amp.read).dig("amp.mcpServers", "atuin")
    assert_equal "other-server", JSON.parse(amp.read).dig("amp.mcpServers", "other", "command")
    assert_equal "local-secret", JSON.parse(amp.read).fetch("apiKey")
    assert_empty chezmoi("diff", codex.to_s, claude.to_s, pi.to_s, amp.to_s)
  end

  private

  def assert_atuin_mcp(server)
    assert_equal "mise", server.fetch("command")
    assert_equal %w[exec -- atuin mcp], server.fetch("args")
    assert_equal "false", server.dig("env", "MISE_EXEC_AUTO_INSTALL")
  end
end
