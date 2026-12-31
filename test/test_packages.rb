# frozen_string_literal: true

require_relative "chezmoi_helper"

# OSごとの管理範囲とFedoraの導入前処理を，パッケージを導入せずに検証する．
class PackagesTest < ChezmoiTestCase
  def test_omarchy_routes_standard_tools_and_providers_to_pacman_but_keeps_runtimes
    initialize_profile("omarchy")
    tool("cat", 'puts "standard\nvirtual-editor # default editor\nruntime\n"')
    tool("expac", 'puts "editor virtual-editor=5.6"')

    config = render_mise_fixture

    assert_equal({ "optional" => { "version" => "3.4", "rename_exe" => "custom" },
      "runtime" => "7.8" }, config.fetch("tools"))
    assert_equal({ "pacman:standard" => "latest", "pacman:virtual-editor" => "latest" },
      config.dig("bootstrap", "packages"))
    refute config.fetch("bootstrap").key?("dnf")
  end

  def test_omarchy_keeps_tools_in_mise_when_only_a_runtime_is_standard
    # 標準一覧から外れたCLIは，ハードコードした除外一覧に残らない．
    initialize_profile("omarchy")
    tool("cat", 'puts "runtime"')
    tool("expac", 'puts "editor virtual-editor=5.6"')

    config = render_mise_fixture

    assert_equal "1.2", config.dig("tools", "standard")
    assert_equal "5.6", config.dig("tools", "editor")
    refute config.key?("bootstrap")
  end

  def test_fedora_keeps_all_mise_tools_and_dnf_repositories
    initialize_profile("fedora")

    config = render_mise_fixture

    assert_equal({ "standard" => "1.2", "optional" => { "version" => "3.4", "rename_exe" => "custom" },
      "editor" => "5.6", "runtime" => "7.8" }, config.fetch("tools"))
    assert_equal({ "dnf:terminal" => "latest" }, config.dig("bootstrap", "packages"))
    assert_equal "owner/terminal", config.dig("bootstrap", "dnf", "repos", "terminal", "copr")
  end

  def test_omarchy_does_not_prepare_fedora_repositories
    bootstrap = mise_bootstrap("omarchy")

    refute bootstrap.key?("files")
    refute bootstrap.key?("hooks")
  end

  def test_fedora_prepares_signed_repositories_before_installing_packages
    files = mise_bootstrap("fedora").fetch("files")
    teams = files.fetch("/etc/yum.repos.d/teams-for-linux.repo")

    assert_equal "pre-packages", teams.fetch("phase")
    assert_includes teams.fetch("content").lines(chomp: true), "gpgcheck=1"
    assert_includes teams.fetch("content").lines(chomp: true), "gpgkey=https://repo.teamsforlinux.de/teams-for-linux.asc"
  end

  def test_fedora_skips_privileged_setup_when_repositories_are_ready
    tool("rpm", 'puts "44" if ARGV.include?("-E")')
    tool("dnf", 'puts %w[google-chrome rpmfusion-free rpmfusion-nonfree]')
    tool("sudo", 'abort "unexpected sudo: " + ARGV.inspect')

    checked_command("sh", "-c", fedora_pre_packages)
  end

  def test_fedora_installs_missing_release_and_enables_chrome_even_when_canary_is_enabled
    tool("rpm", <<~RUBY)
      puts "44" if ARGV.include?("-E")
      exit 1 if ARGV.include?("rpmfusion-nonfree-release")
    RUBY
    tool("dnf", 'puts %w[google-chrome-canary rpmfusion-free rpmfusion-nonfree]')
    tool("sudo", 'puts ARGV.join(" ")')

    commands = checked_command("sh", "-c", fedora_pre_packages)

    assert_equal <<~COMMANDS, commands
      dnf install https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-44.noarch.rpm
      dnf config-manager enable google-chrome
    COMMANDS
  end

  def test_fedora_stops_before_sudo_when_release_is_unknown
    tool("rpm", 'puts "%fedora"')
    tool("sudo", 'File.write(File.join(ENV.fetch("HOME"), "sudo-called"), ARGV.inspect)')
    hook = fedora_pre_packages

    _, _, status = Open3.capture3(@env, "sh", "-c", hook)

    refute_predicate status, :success?
    refute_predicate (@home / "sudo-called"), :exist?
  end

  private

  def render_mise_fixture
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
    template = (REPO / "home/dot_config/mise/config.toml.tmpl").read
    Tomlrb.parse(chezmoi("execute-template", template, source: source))
  end

  def fedora_pre_packages
    mise_bootstrap("fedora").fetch("hooks").fetch("pre-packages")
  end

  def mise_bootstrap(profile)
    initialize_profile(profile)
    Tomlrb.parse(chezmoi("cat", (@home / ".config/mise/config.toml").to_s)).fetch("bootstrap")
  end
end
