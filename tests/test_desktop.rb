# frozen_string_literal: true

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
        assert_equal 0o755, (@home / ".config/omarchy/hooks/post-update.d/setup-agent.hook").stat.mode & 0o777
      end

      assert_equal profile == "omarchy", (@home / ".config/systemd/user/voxtype.service").exist?
      assert_equal profile == "omarchy", (@home / ".config/hyprland-mimeapps.list").exist?
      assert_equal 0o700, (@home / ".config/gh").stat.mode & 0o777
      reset_home
    end
  end

  def test_private_and_unmanaged_app_data_survive
    initialize_encrypted_profile("omarchy")
    names = %w[.config/mozc/user_dictionary.db
      .config/fcitx5/conf/cached_layouts .config/fcitx5/config.bak
      .local/share/fcitx5/clipboard/data .config/omarchy/plugins/custom/data]
    names.each { |name| write(@home / name, "local data\n") }
    chezmoi("apply")

    names.each { |name| assert_equal "local data\n", (@home / name).binread }
    %w[.config/fcitx5/config .config/fcitx5/profile .config/fcitx5/conf/xcb.conf].each do |name|
      assert_equal 0o600, (@home / name).stat.mode & 0o777
    end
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
