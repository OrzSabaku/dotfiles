# frozen_string_literal: true

require_relative "chezmoi_helper"

# パッケージを実際に導入せず，Omarchyとmiseの管理範囲や，Fedoraで署名鍵が不足したときの停止を検証する．
class PackagesTest < ChezmoiTestCase
  def test_mise_routes_only_standard_cli_tools_to_os_packages
    # 現在のツール一覧とは独立した入力で，変換規則だけを検証する．
    source = @root / "mise-source"
    write(source / ".chezmoitemplates/common/config/mise/config.toml", <<~TOML)
      [tools]
      standard = "1.2"
      optional = { version = "3.4", rename_exe = "custom" }
      editor = "5.6"
      [runtimes]
      runtime = "7.8"
      [settings]
      experimental = true
      [bootstrap.packages]
      "dnf:terminal" = "latest"
      [bootstrap.dnf.repos]
      terminal = { copr = "owner/terminal" }
    TOML
    tool("cat", 'puts "standard\nvirtual-editor # default editor\nruntime\n"')
    tool("expac", 'puts "editor virtual-editor=5.6"')
    template = (REPO / "home/dot_config/mise/config.toml.tmpl").read
    %w[omarchy fedora].each do |profile|
      initialize_profile(profile)
      config = parse_toml(chezmoi("execute-template", template, source: source))
      if profile == "omarchy"
        assert_equal({ "optional" => { "version" => "3.4", "rename_exe" => "custom" },
          "runtime" => "7.8" }, config.fetch("tools"))
        assert_equal({ "pacman:standard" => "latest", "pacman:virtual-editor" => "latest" },
          config.dig("bootstrap", "packages"))
        refute config.fetch("bootstrap").key?("dnf")
        # 標準一覧から外れたCLIは，ハードコードした除外一覧に残らない．
        tool("cat", 'puts "runtime"')
        changed = parse_toml(chezmoi("execute-template", template, source: source))

        assert_equal "1.2", changed.dig("tools", "standard")
        assert_equal "5.6", changed.dig("tools", "editor")
        refute changed.key?("bootstrap")
      else
        assert_equal({ "standard" => "1.2", "optional" => { "version" => "3.4", "rename_exe" => "custom" },
          "editor" => "5.6", "runtime" => "7.8" }, config.fetch("tools"))
        assert_equal({ "dnf:terminal" => "latest" }, config.dig("bootstrap", "packages"))
        assert_equal "owner/terminal", config.dig("bootstrap", "dnf", "repos", "terminal", "copr")
      end

      assert_equal({ "experimental" => true }, config.fetch("settings"))
      reset_home
    end
  end

  def test_fedora_repository_setup_checks_keys_before_changes
    initialize_profile("fedora")
    template = (REPO / "home/.chezmoitemplates/fedora/setup-repositories.rb.tmpl").read
    rendered = chezmoi("execute-template", template)
    # The test must not depend on signing keys installed on the CI host.
    rendered = rendered.gsub(%r{file://[^"\s]+}, "file:///missing-dotfiles-test-key")
    script = write(@root / "setup-repositories.rb", rendered)
    tool("rpm", 'puts "44"')
    tool("dnf", 'puts "repo id  repo name"')
    tool("sudo", 'File.write(File.join(ENV.fetch("HOME"), "sudo-called"), ARGV.inspect)')

    preview = checked_command(RUBY, script.to_s)

    assert_includes preview, "rpmfusion-free-release-44.noarch.rpm"
    refute_predicate (@home / "sudo-called"), :exist?

    _, stderr, status = Open3.capture3(@env, RUBY, script.to_s, "--apply")

    refute_predicate status, :success?
    assert_includes stderr, "signing keys are incomplete"
    refute_predicate (@home / "sudo-called"), :exist?
  end
end
