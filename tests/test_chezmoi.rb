# frozen_string_literal: true

require_relative "chezmoi_helper"

# 両OSで設定を繰り返し適用しても差分が残らず，ツールの導入やログインシェルの変更が起きないことを確かめる．
class ChezmoiTest < ChezmoiTestCase
  def test_both_profiles_apply_idempotently_without_installing_tools
    # apply中に呼ばれてはいけないコマンドを，呼ばれたら記録して失敗するダミーへ差し替える．
    # 終了コードは0以外ならよく，99は本物のエラーと区別しやすい人為的な値．
    # 検出の本体はmarkerファイルで，終了コードは呼び出し側が失敗を握りつぶしても成功にしないための保険．
    marker = @root / "unexpected-command"
    %w[mise sudo chsh omarchy].each do |name|
      tool(name, "File.write(#{marker.to_s.inspect}, [$PROGRAM_NAME, *ARGV].inspect); exit 99")
    end
    %w[omarchy fedora].each do |profile|
      # テスト専用の鍵を作り，原本の暗号文をその鍵で暗号化し直す．実環境の鍵は使わない．
      initialize_encrypted_profile(profile)
      # dry-run前後のパス一覧を比べる．中身や権限は見ない．
      # chezmoiの仕様確認ではなく，このリポジトリのスクリプトやテンプレートがdry-runで書き込まないための見張り．
      before = @home.glob("**/*", File::FNM_DOTMATCH)
      chezmoi("apply", "--dry-run")

      assert_equal before, @home.glob("**/*", File::FNM_DOTMATCH)
      chezmoi("apply")

      # chezmoiの仕様確認ではなく，このリポジトリの設定が個人設定を0600で復号するという約束の確認．
      assert_equal 0o600, (@home / ".config/git/config.private").stat.mode & 0o777
      assert_equal 0o600, (@home / ".config/npm/npmrc").stat.mode & 0o777
      # 1回目で収束したことをdiffで確認し，2回目のapplyも成功してverifyが通ることを見る．
      assert_empty chezmoi("diff")
      chezmoi("apply")
      chezmoi("verify")

      # 3つ目の引数は失敗時だけ表示する診断メッセージ．markerがあれば呼ばれたコマンドと引数が見える．
      refute_predicate marker, :exist?, marker.exist? ? marker.read : ""
      # 実験用設定はexperiments/にあり，通常のapplyではホームに作られない（ランチャー移管前からの回帰の見張り）．
      refute_predicate (@home / ".config/nvim-experiment"), :exist?
      reset_home
    end
  end

  def test_unsupported_os_is_rejected_even_with_a_saved_profile
    initialize_profile("other")
    @config.open("a") { |file| file.puts "[data]", 'profile = "omarchy"' }
    before = @home.glob("**/*", File::FNM_DOTMATCH)
    # 失敗を期待するのでcheck: falseで戻り値を直接受け取る．
    _, stderr, status = chezmoi("apply", check: false)

    # 未対応のOSでは.chezmoiignoreの検証で止まり，ホームを書き換えない．
    refute_predicate status, :success?, stderr
    assert_includes stderr, "only Omarchy and Fedora are supported"
    assert_equal before, @home.glob("**/*", File::FNM_DOTMATCH)
  end
end
