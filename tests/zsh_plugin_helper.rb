# frozen_string_literal: true

require_relative "test_helper"

class ZshPluginTestCase < RepositoryTest
  def setup
    super
    skip "Zsh and Sheldon are required" unless resolve_command("zsh") && SHELDON
  end
end
