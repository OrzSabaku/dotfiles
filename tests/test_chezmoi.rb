# frozen_string_literal: true

require_relative "chezmoi_helper"

# 両OSで設定を繰り返し適用しても差分が残らず，ツールの導入やログインシェルの変更が起きないことを確かめる．
class ChezmoiTest < ChezmoiTestCase
  def test_both_profiles_apply_idempotently_without_installing_tools
    marker = @root / "unexpected-command"
    %w[mise sudo chsh omarchy].each do |name|
      tool(name, "File.write(#{marker.to_s.inspect}, [$PROGRAM_NAME, *ARGV].inspect); exit 99")
    end
    %w[omarchy fedora].each do |profile|
      initialize_encrypted_profile(profile)
      before = @home.glob("**/*", File::FNM_DOTMATCH)
      chezmoi("apply", "--dry-run")

      assert_equal before, @home.glob("**/*", File::FNM_DOTMATCH)
      chezmoi("apply")

      assert_equal 0o600, (@home / ".config/git/config.private").stat.mode & 0o777
      assert_equal 0o600, (@home / ".config/npm/npmrc").stat.mode & 0o777
      assert_empty chezmoi("diff")
      chezmoi("apply")
      chezmoi("verify")

      refute_predicate marker, :exist?, marker.exist? ? marker.read : ""
      refute_predicate (@home / ".config/nvim-experiment"), :exist?
      reset_home
    end
  end

  def test_invalid_profile_is_rejected
    initialize_profile("omarchy")
    @config.write(@config.read.sub('profile = "omarchy"', 'profile = "other"'))
    before = @home.glob("**/*", File::FNM_DOTMATCH)
    _, stderr, status = chezmoi("apply", check: false)

    refute_predicate status, :success?, stderr
    assert_includes stderr, "profile must be omarchy or fedora"
    assert_equal before, @home.glob("**/*", File::FNM_DOTMATCH)
  end
end
