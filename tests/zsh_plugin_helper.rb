# frozen_string_literal: true

require_relative "test_helper"

# Sheldonの設定から対象のプラグインを原本の順序で取り出し，取得先をローカルに差し替える．
class ZshPluginTestCase < RepositoryTest
  def setup
    super
    skip "Zsh and Sheldon are required" unless resolve_command("zsh") && SHELDON
  end

  def render_plugins(local_plugins)
    # 対象の定義だけを原本の順序で残し，外部リポジトリはローカルに置き換える．
    sections = (REPO / "home/dot_config/sheldon/plugins.toml").read.split(/(?=^\[plugins\.)/)
    configuration = sections.shift
    sections.each do |section|
      name = section[/\A\[plugins\.([^\]]+)\]/, 1]
      next unless local_plugins.key?(name)

      directory = local_plugins.fetch(name)
      if directory
        section = section.sub(/^github = .*$/, "local = #{directory.to_s.to_json}")

        assert_includes section, "local = #{directory.to_s.to_json}"
      else
        write(@home / ".config/sheldon/#{name}.zsh", (REPO / "home/dot_config/sheldon/#{name}.zsh").read)
      end
      configuration += section
    end
    config = write(@root / "config/plugins.toml", configuration)
    rendered = checked_command(SHELDON, "--config-dir", config.dirname.to_s,
      "--data-dir", (@root / "data").to_s, "source")
    write(@root / "plugins.zsh", rendered)
  end
end
