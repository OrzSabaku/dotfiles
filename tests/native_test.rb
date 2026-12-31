# frozen_string_literal: true

require_relative "test_scripts"
require_relative "test_bootstrap"

class NativeBootstrapTest < BootstrapTest
  private

  def bootstrap(input = "y\ny\n")
    Open3.capture3(@env, (REPO / "dist/bin/bootstrap").to_s, stdin_data: input)
  end
end

# CIでビルドしたバイナリで，Ruby版と同じ更新処理と，セットアップ失敗時の停止を検証する．
class NativeScriptsTest < ScriptsTest
  def run_script(name, *arguments, directory: REPO)
    Open3.capture3(@env, (REPO / "dist/bin" / name).to_s, *arguments, chdir: directory)
  end

  def test_setup_stops_before_configuration_when_packages_fail_or_os_is_unsupported
    marker = @root / "chsh-called"
    tool("omarchy", "exit 23\n")
    tool("chsh", "File.write(#{marker.to_s.inspect}, 'called')\n")
    _, stderr, status = run_script("setup-zsh")
    omarchy = File.readlines("/etc/os-release", chomp: true).include?("ID=omarchy")

    assert_equal omarchy && !Process.euid.zero? ? 23 : 1, status.exitstatus, stderr
    refute_predicate marker, :exist?
    assert_empty @home.children
  end
end
