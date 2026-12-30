# frozen_string_literal: true

require_relative "chezmoi_helper"

class MozcTest < ChezmoiTestCase
  def test_empty_config_gains_preferences_on_first_apply
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    write(target, "".b)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, "\xf8\x02\x02".b
    assert_includes target.binread, "\xf0\x06\x05".b
    assert_includes target.binread, "ka\tか\n".b
    chezmoi("verify", target.to_s)
  end

  def test_absent_config_is_created_on_first_apply
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    # 親ディレクトリは通常のapplyで配置される．ここではファイル不在の生成だけを見る．
    target.dirname.mkpath
    chezmoi("apply", target.to_s)

    assert_includes target.binread, "\xf8\x02\x02".b
    assert_equal 0o600, target.stat.mode & 0o777
    chezmoi("verify", target.to_s)
  end

  def test_missing_width_rules_keep_katakana_full_width_and_ascii_half_width
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    write(target, "\xc0\x02\x01".b)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, "\xb2\x03\x09\x0a\x03ア\x10\x01\x18\x01".b
    assert_includes target.binread, "\xb2\x03\x07\x0a\x01A\x10\x00\x18\x00".b
    chezmoi("verify", target.to_s)
  end

  def test_missing_groups_are_added_without_overriding_custom_groups
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    custom = "\xb2\x03\x07\x0a\x01?\x10\x00\x18\x00".b
    write(target, custom)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, custom
    refute_includes target.binread, "\x0a\x02?!".b
    assert_includes target.binread, "\xb2\x03\x07\x0a\x010\x10\x00\x18\x00".b
    chezmoi("verify", target.to_s)
  end

  def test_omitted_input_method_defaults_to_romaji
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    write(target, "\xe8\x02\x01".b)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, "ka\tか\n".b
    assert_includes target.binread, "z@\t※\n".b
    chezmoi("verify", target.to_s)
  end

  def test_kana_does_not_gain_a_romaji_table
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    write(target, "\xc0\x02\x01".b)
    chezmoi("apply", target.to_s)

    refute_includes target.binread, "\xda\x02".b
  end

  def test_romaji_keeps_standard_kana_and_arrows_alongside_japanese_symbols
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    write(target, "\xc0\x02\x00".b)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, "ka\tか\n".b
    assert_includes target.binread, "zh\t←\n".b
    assert_includes target.binread, "z{\t【\n".b
    assert_includes target.binread, "z@\t※\n".b
    chezmoi("verify", target.to_s)
  end

  def test_existing_romaji_shortcut_takes_priority
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    write(target, "\xda\x02\x07z@\t◎\n".b)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, "z@\t◎\n".b
    refute_includes target.binread, "z@\t※".b
    chezmoi("verify", target.to_s)
  end

  def test_brackets_are_split_and_punctuation_uses_full_width
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    brackets = "\xb2\x03\x0c\x0a\x06(){}[]\x10\x01\x18\x02".b
    write(target, brackets + "\xb2\x03\x08\x0a\x02.,\x10\x01\x18\x02".b)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, "\xb2\x03\x08\x0a\x02()\x10\x01\x18\x01".b
    assert_includes target.binread, "\xb2\x03\x0a\x0a\x04{}[]\x10\x00\x18\x00".b
    assert_includes target.binread, "\xb2\x03\x08\x0a\x02.,\x10\x01\x18\x01".b
    refute_includes target.binread, brackets
    chezmoi("verify", target.to_s)
  end

  def test_letters_digits_and_tilde_use_half_width
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    symbols = "\xb2\x03\x07\x0a\x01~\x10\x01\x18\x02".b
    write(target, "\xb2\x03\x07\x0a\x01A\x10\x01\x18\x02\xb2\x03\x03\x0a\x010".b + symbols)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, "\xb2\x03\x07\x0a\x01A\x10\x00\x18\x00".b
    assert_includes target.binread, "\xb2\x03\x07\x0a\x010\x10\x00\x18\x00".b
    assert_includes target.binread, "\xb2\x03\x07\x0a\x01~\x10\x00\x18\x00".b
    chezmoi("verify", target.to_s)
  end

  def test_preferences_preserve_nested_data_and_punctuation
    initialize_profile("omarchy")
    target = @home / ".config/mozc/config1.db"
    other = "\x0a\x03\xf8\x02\x00\xe8\x02\x01".b
    write(target, other + "\xf8\x02\x00".b)
    chezmoi("apply", target.to_s)

    assert_includes target.binread, other
    assert_includes target.binread, "\xf8\x02\x02".b
    assert_includes target.binread, "\xf0\x06\x05".b
    assert_equal 0o600, target.stat.mode & 0o777
    chezmoi("verify", target.to_s)
  end
end
