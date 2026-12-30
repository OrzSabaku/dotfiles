# frozen_string_literal: true

require_relative "chezmoi_helper"

# OSごとの管理範囲とFedoraの導入前処理を，パッケージを導入せずに検証する．
class PackagesTest < ChezmoiTestCase
  def test_mise_routes_only_standard_cli_tools_to_os_packages
    # 現在のツール一覧とは独立した入力で，変換規則だけを検証する．
    source = @root / "mise-source"
    mise = source / ".chezmoitemplates/common/config/mise"
    write(mise / "tools.toml", <<~TOML)
      [tools]
      standard = "1.2"
      optional = { version = "3.4", rename_exe = "custom" }
      editor = "5.6"
      [runtimes]
      runtime = "7.8"
    TOML
    write(mise / "bootstrap.toml", <<~TOML)
      [bootstrap.packages]
      "dnf:terminal" = "latest"
      [bootstrap.dnf.repos]
      terminal = { copr = "owner/terminal" }
    TOML
    write(mise / "pre-packages.sh", "true\n")
    tool("cat", 'puts "standard\nvirtual-editor # default editor\nruntime\n"')
    tool("expac", 'puts "editor virtual-editor=5.6"')
    template = (REPO / "home/dot_config/mise/config.toml.tmpl").read
    %w[omarchy fedora].each do |profile|
      initialize_profile(profile)
      config = Tomlrb.parse(chezmoi("execute-template", template, source: source))
      if profile == "omarchy"
        assert_equal({ "optional" => { "version" => "3.4", "rename_exe" => "custom" },
          "runtime" => "7.8" }, config.fetch("tools"))
        assert_equal({ "pacman:standard" => "latest", "pacman:virtual-editor" => "latest" },
          config.dig("bootstrap", "packages"))
        refute config.fetch("bootstrap").key?("dnf")
        # 標準一覧から外れたCLIは，ハードコードした除外一覧に残らない．
        tool("cat", 'puts "runtime"')
        changed = Tomlrb.parse(chezmoi("execute-template", template, source: source))

        assert_equal "1.2", changed.dig("tools", "standard")
        assert_equal "5.6", changed.dig("tools", "editor")
        refute changed.key?("bootstrap")
      else
        assert_equal({ "standard" => "1.2", "optional" => { "version" => "3.4", "rename_exe" => "custom" },
          "editor" => "5.6", "runtime" => "7.8" }, config.fetch("tools"))
        assert_equal({ "dnf:terminal" => "latest" }, config.dig("bootstrap", "packages"))
        assert_equal "owner/terminal", config.dig("bootstrap", "dnf", "repos", "terminal", "copr")
      end

      reset_home
    end
  end

  def test_omarchy_does_not_prepare_fedora_repositories
    initialize_profile("omarchy")
    bootstrap = Tomlrb.parse(chezmoi("cat", (@home / ".config/mise/config.toml").to_s)).fetch("bootstrap")

    refute bootstrap.key?("files")
    refute bootstrap.key?("hooks")
  end

  def test_fedora_prepares_signed_repositories_before_installing_packages
    files = fedora_bootstrap.fetch("files")
    teams = files.fetch("/etc/yum.repos.d/teams-for-linux.repo")

    assert_equal "pre-packages", teams.fetch("phase")
    assert_includes teams.fetch("content").lines(chomp: true), "gpgcheck=1"
    assert_includes teams.fetch("content").lines(chomp: true), "gpgkey=https://repo.teamsforlinux.de/teams-for-linux.asc"
  end

  def test_fedora_skips_privileged_setup_when_repositories_are_ready
    tool("rpm", 'puts "44" if ARGV.include?("-E")')
    tool("dnf", 'puts %w[google-chrome rpmfusion-free rpmfusion-nonfree]')
    tool("sudo", 'abort "unexpected sudo: " + ARGV.inspect')

    checked_command("sh", "-c", fedora_bootstrap.fetch("hooks").fetch("pre-packages"))
  end

  def test_fedora_installs_missing_release_and_enables_chrome_even_when_canary_is_enabled
    tool("rpm", <<~RUBY)
      puts "44" if ARGV.include?("-E")
      exit 1 if ARGV.include?("rpmfusion-nonfree-release")
    RUBY
    tool("dnf", 'puts %w[google-chrome-canary rpmfusion-free rpmfusion-nonfree]')
    tool("sudo", 'puts ARGV.join(" ")')

    commands = checked_command("sh", "-c", fedora_bootstrap.fetch("hooks").fetch("pre-packages"))

    assert_equal <<~COMMANDS, commands
      dnf install https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-44.noarch.rpm
      dnf config-manager enable google-chrome
    COMMANDS
  end

  def test_fedora_stops_before_sudo_when_release_is_unknown
    tool("rpm", 'puts "%fedora"')
    tool("sudo", 'File.write(File.join(ENV.fetch("HOME"), "sudo-called"), ARGV.inspect)')
    hook = fedora_bootstrap.fetch("hooks").fetch("pre-packages")

    _, _, status = Open3.capture3(@env, "sh", "-c", hook)

    refute_predicate status, :success?
    refute_predicate (@home / "sudo-called"), :exist?
  end

  private

  def fedora_bootstrap
    initialize_profile("fedora")
    Tomlrb.parse(chezmoi("cat", (@home / ".config/mise/config.toml").to_s)).fetch("bootstrap")
  end
end
