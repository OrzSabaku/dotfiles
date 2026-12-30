# frozen_string_literal: true

require 'cgi'
require 'fileutils'
require_relative 'collect'

VSCODE_ICONS = 'https://raw.githubusercontent.com/vscode-icons/vscode-icons/b9eace0f120593566c2da52665155ab036ff4305/icons'
ICONS = {
  'Dockerfile' => 'docker',
  'Dotenv' => 'dotenv',
  'GLSL' => 'glsl',
  'Gemfile.lock' => 'ruby',
  'Git Attributes' => 'git',
  'Go Template' => 'go',
  'GraphQL' => 'graphql',
  'INI' => 'ini',
  'Ignore List' => 'git',
  'JSON' => 'json',
  'Lua' => 'lua',
  'Markdown' => 'markdown',
  'Ruby' => 'ruby',
  'Shell' => 'shell',
  'Slang' => 'shaderslang',
  'TOML' => 'toml',
  'Vim Script' => 'vim',
  'XCompose' => 'xorg',
  'XML' => 'xml',
  'YAML' => 'yaml',
  'desktop' => 'config',
}.freeze

def language_rows(sizes)
  total = sizes.values.sum
  abort 'GitHub returned no language data' unless total.positive?

  sizes.sort_by { |name, size| [-size, name] }.map do |name, size|
    [name, size, format('%.2f%%', 100.0 * size / total)]
  end
end

def language_icon(name)
  slug = ICONS[name]
  filename = slug ? "file_type_#{slug}" : 'default_file'

  %(<img src="#{VSCODE_ICONS}/#{filename}.svg" width="18" height="18" alt="">)
end

def ranking(title, chart, rows)
  table = rows.each_with_index.map do |(name, size, percentage), index|
    label = CGI.escapeHTML(name).gsub('|', '&#124;')
    "| #{index + 1} | #{language_icon(name)} #{label} | #{size} | #{percentage} |"
  end

  <<~MARKDOWN
    ## #{title}

    ![#{title}の使用言語の割合](#{chart})

    | 順位 | 言語 | バイト数 | 割合 |
    | ---: | :--- | ---: | ---: |
    #{table.join("\n")}
  MARKDOWN
end

def markdown(main_rows, combined_rows)
  <<~MARKDOWN
    # 使用言語

    GitHub API から各リポジトリの既定ブランチの言語統計を取得しました．
    合算ではサブモジュールと，同じ所有者がGHCRで配布するコンテナのソースを再帰的にたどり，同じリポジトリは一度だけ数えます．
    コンテナの参照元は `Dockerfile`，`tests/containers/Dockerfile`，`tests/containers/run.sh` です．
    割合は各集計の合計バイト数から求め，棒の長さは各グラフの1位を基準にしています．

    #{ranking('本体のみ', 'languages.svg', main_rows)}
    #{ranking('サブモジュール・コンテナ込み', 'languages-with-submodules.svg', combined_rows)}
    言語アイコン：[VSCode Icons](https://github.com/vscode-icons/vscode-icons)．
  MARKDOWN
end

def svg(rows, colors)
  height = 32 * rows.length + 24
  largest = rows.first[1]
  bars = rows.each_with_index.map do |(name, size, percentage), index|
    y = 12 + 32 * index
    width = format('%.2f', 420.0 * size / largest)
    color = colors[name] || '#ededed'
    <<~SVG
      <text x="36" y="#{y + 17}" text-anchor="end">#{index + 1}</text>
      <circle cx="55" cy="#{y + 12}" r="5" fill="#{color}" stroke="#1f2328" stroke-opacity="0.18"/>
      <text x="68" y="#{y + 17}">#{CGI.escapeHTML(name)}</text>
      <rect x="220" y="#{y + 3}" width="#{width}" height="18" rx="3" fill="#{color}"/>
      <text x="720" y="#{y + 17}" text-anchor="end">#{percentage}</text>
    SVG
  end

  <<~SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 736 #{height}" width="736" height="#{height}" role="img">
    <title>使用言語の割合</title>
    <rect width="100%" height="100%" rx="8" fill="#f6f8fa"/>
    <g font-family="system-ui, sans-serif" font-size="15" fill="#1f2328">
    #{bars.join}</g>
    </svg>
  SVG
end

directory = ARGV.fetch(0, 'tmp/language-stats')
repository = ENV.fetch('GITHUB_REPOSITORY') do
  name = IO.popen(['gh', 'repo', 'view', '--json', 'nameWithOwner', '--jq', '.nameWithOwner'], &:read)
  abort 'Failed to identify the GitHub repository' unless $?.success?
  name.strip
end
main_sizes, combined_sizes, colors = GitHubLanguageStats.collect(repository)

main_rows = language_rows(main_sizes)
combined_rows = language_rows(combined_sizes)
FileUtils.mkdir_p(directory)
File.write(File.join(directory, 'LANGUAGES.md'), markdown(main_rows, combined_rows))
File.write(File.join(directory, 'languages.svg'), svg(main_rows, colors))
File.write(File.join(directory, 'languages-with-submodules.svg'), svg(combined_rows, colors))
puts File.join(directory, 'LANGUAGES.md')
