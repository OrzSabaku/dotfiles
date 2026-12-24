# frozen_string_literal: true

require_relative "chezmoi_helper"

class MozcTest < ChezmoiTestCase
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
