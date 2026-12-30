# frozen_string_literal: true

require "tomlrb"
require_relative "test_helper"

# 原本のコピーと仮ホームを使ってchezmoiを実行する．復号が必要な場合はテスト専用の鍵と暗号文を用意する．
class ChezmoiTestCase < RepositoryTest
  def setup
    super
    skip "chezmoi is required" unless CHEZMOI
    # 古いchezmoiではrecipientsFilesが無視され，鍵種別の違うままテストが緑になるため，ここで止める．
    version = Open3.capture2(CHEZMOI, "--version").first[/\d+\.\d+\.\d+/]
    raise "chezmoi 2.75.0 or later is required (found #{version || 'unknown'})" if
      !version || Gem::Version.new(version) < Gem::Version.new("2.75.0")
    @config = @root / "chezmoi.toml"
    @source = @root / "source"
    FileUtils.cp_r(REPO / "home", @source)
    # テンプレートが読む外部一覧は固定応答のダミーにし，ホストOSには依存しない．
    # 呼ばれてはいけないコマンドは，各テストで呼び出しを記録する見張りへ差し替える．
    tool("cat", 'puts %w[bat eza fd fzf ripgrep starship zoxide ruby nvim]')
    tool("expac", 'puts "neovim nvim=0.12.6 vim-plugin-runtime"')
    tool("dconf", 'File.write(File.join(ENV.fetch("HOME"), "gnome-import"), STDIN.read)')
  end

  def chezmoi(*arguments, check: true, source: @source)
    command = [CHEZMOI, "--source", source.to_s, "--destination", @home.to_s,
      "--config", @config.to_s, "--persistent-state", (@root / "state.boltdb").to_s,
      "--cache", (@root / "cache").to_s, "--no-tty",
      "--override-data", JSON.generate(chezmoi: { osRelease: { id: @os_id } }), *arguments]
    check ? checked_command(*command) : Open3.capture3(@env, *command, chdir: REPO)
  end

  def initialize_profile(os_id)
    @os_id = os_id
    chezmoi("init")
  end

  def initialize_encrypted_profile(profile)
    initialize_profile(profile)
    identity = @home / ".config/chezmoi/key.txt"
    identity.parent.mkpath
    %w[omarchy fedora].each do |recipient_profile|
      key = recipient_profile == profile ? identity : @root / "other-identity.txt"
      checked_command(CHEZMOI, "age-keygen", "--output", key.to_s)
      recipient = key.read.match(/public key: (\S+)/)[1]
      name = "recipients-#{recipient_profile}.txt"
      write(identity.dirname / name, "#{recipient}\n")
      write(@source / "dot_config/chezmoi" / name, "#{recipient}\n")
    end

    # 仮の原本だけをテスト鍵で暗号化し，実環境の秘密鍵を使わない．
    encrypt_fixture("git/encrypted_private_config.private.age", "[user]\n\tname = Test\n")
    encrypt_fixture("npm/encrypted_private_npmrc.age", "//registry.example.test/:_authToken=test\n")
  end

  def encrypt_fixture(name, content)
    encrypted = @source / "dot_config" / name
    encrypted.unlink
    fixture = write(@root / "fixture", content, mode: 0o600)
    checked_command(CHEZMOI, "--config", @config.to_s,
      "encrypt", "--output", encrypted.to_s, fixture.to_s)
  end

  def reset_home
    # OS切り替えではなく，それぞれ新規のホームへの導入を検証する．
    FileUtils.remove_entry(@home)
    @home.mkdir
    @config.unlink
    (@root / "state.boltdb").unlink
  end
end
