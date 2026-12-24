# frozen_string_literal: true

require_relative "chezmoi_helper"

class MozcTest < ChezmoiTestCase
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

    assert_equal other + "\xf8\x02\x02\xf0\x06\x05".b, target.binread
    assert_equal 0o600, target.stat.mode & 0o777
    chezmoi("verify", target.to_s)
  end
end
