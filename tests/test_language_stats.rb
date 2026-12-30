# frozen_string_literal: true

require_relative "test_helper"

class LanguageStatsTest < RepositoryTest
  def test_combined_statistics_follow_nested_images_and_submodules_once
    repositories = {
      "me/dotfiles" => repository("me/dotfiles", 10,
        runner: 'args+=("BASE=ghcr.io/me/cli@$DIGEST")', submodules: ["Me/shared"]),
      "me/cli" => repository("Me/cli", 20, dockerfile: "FROM ghcr.io/me/base:latest"),
      "me/base" => repository("Me/base", 30, submodules: ["me/shared"]),
      "me/shared" => repository("Me/shared", 40, dockerfile: "FROM ghcr.io/me/dotfiles"),
    }

    main, combined = collect(repositories)

    assert_equal({ "Shell" => 10 }, main)
    assert_equal({ "Shell" => 100 }, combined)
  end

  def test_ignores_external_images_and_commented_references
    dockerfile = <<~DOCKER
      FROM ghcr.io/archlinux/archlinux:base
      # FROM ghcr.io/me/obsolete
    DOCKER
    _, combined = collect("me/dotfiles" => repository("me/dotfiles", 10, dockerfile: dockerfile))

    assert_equal({ "Shell" => 10 }, combined)
  end

  private

  def collect(repositories)
    tool("gh", <<~RUBY)
      require "json"
      fields = ARGV.grep(/\\A(?:owner|name)=/).to_h { |arg| arg.split("=", 2) }
      name = fields.values_at("owner", "name").join("/").downcase
      puts JSON.generate(data: { repository: #{repositories.inspect}.fetch(name) })
    RUBY
    output = checked_command(RUBY, "-r./.github/scripts/github-language-stats", "-e",
      'puts JSON.generate(GitHubLanguageStats.collect("me/dotfiles"))')
    JSON.parse(output)
  end

  def repository(name, size, dockerfile: "", runner: "", submodules: [])
    nodes = submodules.map { |repo| { "gitUrl" => "https://github.com/#{repo}.git" } }
    {
      "nameWithOwner" => name,
      "languages" => { "edges" => [{ "node" => { "name" => "Shell" }, "size" => size }] },
      "defaultBranchRef" => { "target" => { "submodules" => { "nodes" => nodes } } },
      "dockerfile" => { "text" => dockerfile },
      "runner" => { "text" => runner },
    }
  end
end
