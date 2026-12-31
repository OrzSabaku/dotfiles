# frozen_string_literal: true

require "yaml"
require_relative "chezmoi_helper"

# OSごとに必要なデスクトップ設定が適用され，入力辞書やローカルの入力規則が上書きされないことを確かめる．
class DesktopTest < ChezmoiTestCase
  def test_desktop_integration_matches_profile_and_sensitive_files_are_private
    %w[omarchy fedora].each do |profile|
      initialize_encrypted_profile(profile)
      chezmoi("apply")

      %w[.config/nvim/lua/omarchy .config/hypr .bash_profile .config/autostart/org.fcitx.Fcitx5.desktop
        .local/share/dbus-1/services/org.fcitx.Fcitx5.service].each do |name|
        assert_equal profile == "omarchy", (@home / name).exist?, name
      end
      assert_equal profile == "fedora", (@home / ".config/autostart/com.mitchellh.ghostty.desktop").exist?
      if profile == "omarchy"
        assert_equal 0o600, (@home / ".config/omarchy/shell.json").stat.mode & 0o777
        hooks = @home / ".config/omarchy/hooks/post-update.d"

        assert_equal 0o755, (hooks / "install-voxtype.hook").stat.mode & 0o777
        refute_predicate hooks / "setup-agent.hook", :exist?
        refute_predicate hooks / "setup-fingerprint.hook", :exist?
      end

      assert_equal profile == "omarchy", (@home / ".config/systemd/user/voxtype.service").exist?
      mimeapps = (@home / ".config/mimeapps.list").read

      refute_includes mimeapps, "omarchy-launch-editor.desktop"
      assert_includes mimeapps, "x-scheme-handler/https=firefox.desktop"
      assert_equal 0o700, (@home / ".config/gh").stat.mode & 0o777
      reset_home
    end
  end

  def test_idle_service_is_replaced_only_when_the_clone_is_installed
    initialize_profile("omarchy")
    shell = @home / ".config/omarchy/shell.json"
    plugin = shell.dirname / "plugins/dotfiles.idle"
    plugin.mkpath
    chezmoi("apply", shell.to_s)
    initial = JSON.parse(shell.read)

    refute_includes initial.fetch("disabledPlugins"), "omarchy.idle"
    refute_includes initial.fetch("disabledPlugins"), "omarchy.notifications"
    refute_includes initial.fetch("disabledPlugins"), "omarchy.dock"

    write(plugin / "manifest.json", JSON.generate(id: "dotfiles.idle",
      entryPoints: { service: "Service.qml" }, omarchy: { clonedFrom: "omarchy.idle" }))
    chezmoi("apply", shell.to_s)

    refute_includes JSON.parse(shell.read).fetch("disabledPlugins"), "omarchy.idle"

    write(plugin / "Service.qml", "QtObject {}\n")
    chezmoi("apply", shell.to_s)
    installed = JSON.parse(shell.read)

    assert_includes installed.fetch("plugins"), { "id" => "dotfiles.idle" }
    assert_includes installed.fetch("disabledPlugins"), "omarchy.idle"
    refute_includes installed.fetch("disabledPlugins"), "omarchy.notifications"
  end

  def test_private_and_unmanaged_app_data_survive
    initialize_encrypted_profile("omarchy")
    names = %w[.config/mozc/user_dictionary.db
      .config/fcitx5/conf/cached_layouts .config/fcitx5/config.bak
      .local/share/fcitx5/clipboard/data .config/omarchy/plugins/custom/data
      .config/hyprland-mimeapps.list .local/share/applications/omarchy-browser.desktop
      .config/autostart/limine-snapper-notify.desktop]
    names.each { |name| write(@home / name, "local data\n") }
    chezmoi("apply")

    names.each { |name| assert_equal "local data\n", (@home / name).binread }
    %w[.config/fcitx5/config .config/fcitx5/profile .config/fcitx5/conf/xcb.conf].each do |name|
      assert_equal 0o600, (@home / name).stat.mode & 0o777
    end
  end

  def test_lazygit_on_omarchy_disables_update_reminders
    initialize_encrypted_profile("omarchy")
    chezmoi("apply")
    config = YAML.safe_load((@home / ".config/lazygit/config.yml").read)

    assert_equal "never", config.dig("update", "method")
  end

  def test_xcompose_creates_the_local_rules_file_without_overwriting_it
    initialize_profile("omarchy")
    target = @home / ".XCompose"
    directory = @home / ".config/xcompose"
    local_rules = directory / "local.compose"
    directory.dirname.mkpath
    chezmoi("apply", target.to_s, directory.to_s)

    assert_includes target.read, 'include "%H/.config/xcompose/local.compose"'
    assert_empty local_rules.read
    assert_equal 0o600, local_rules.stat.mode & 0o777
    macro = "<Multi_key> <a> <b> : \"private-text\"\n"
    local_rules.write(macro)
    chezmoi("apply", target.to_s, directory.to_s)

    assert_equal macro, local_rules.read
  end

  def test_gnome_preferences_only_run_on_fedora_and_when_changed
    %w[omarchy fedora].each do |profile|
      initialize_encrypted_profile(profile)
      chezmoi("apply")
      imported = @home / "gnome-import"

      assert_equal profile == "fedora", imported.exist?
      if profile == "fedora"
        refute_includes imported.read, "preferred-monitor"
        refute_includes imported.read, "mru-sources"
        imported.unlink
        chezmoi("apply")

        refute_predicate imported, :exist?, "unchanged preferences should not be loaded again"
      end
      reset_home
    end
  end
end
