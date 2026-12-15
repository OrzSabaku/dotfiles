# frozen_string_literal: true

require 'cgi'
require 'linguist'
require 'rugged'

DEVICON = 'https://raw.githubusercontent.com/devicons/devicon/ff435a0fff0391aefbf70d63a3fe7cfe64f82df0/icons'
ICONS = {
  'Git Attributes' => 'git',
  'Go Template' => 'go',
  'JSON' => 'json',
  'Lua' => 'lua',
  'Markdown' => 'markdown',
  'Ruby' => 'ruby',
  'Shell' => 'bash',
  'TOML' => 'toml',
  'Vim Script' => 'vim',
  'XML' => 'xml',
  'YAML' => 'yaml',
}.freeze
FILE_ICONS = { 'Dotenv' => '⚙️', 'Gemfile.lock' => '🔒', 'Ignore List' => '🚫', 'INI' => '⚙️', 'desktop' => '🖥️' }.freeze

def language_rows(sizes)
  total = sizes.values.sum
  abort 'Linguist returned no language data' unless total.positive?

  sizes.sort_by { |name, size| [-size, name] }.map do |name, size|
    [name, size, format('%.2f%%', 100.0 * size / total)]
  end
end

def language_icon(name)
  slug = ICONS[name]
  return FILE_ICONS.fetch(name, '📄') unless slug

  %(<img src="#{DEVICON}/#{slug}/#{slug}-original.svg" width="18" height="18" alt="">)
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

def markdown(rows)
  <<~MARKDOWN
    # 使用言語

    GitHub Linguist #{Linguist::VERSION} が `main` のファイルをバイト数で集計した結果です．
    スクリプト，設定ファイル，テンプレートに加え，Markdown の文書，`Gemfile.lock`，`examples/` と `experiments/` も同じランキングに含めています．
    棒の長さは，最もバイト数の多い言語を基準にしています．

    #{ranking('本体のみ', 'languages.svg', rows)}
    言語アイコン：[Devicon](https://devicon.dev/)．
  MARKDOWN
end

def svg(rows)
  height = 32 * rows.length + 24
  largest = rows.first[1]
  bars = rows.each_with_index.map do |(name, size, percentage), index|
    y = 12 + 32 * index
    width = format('%.2f', 420.0 * size / largest)
    color = Linguist::Language[name]&.color || '#ededed'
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

directory = ARGV.fetch(0)
repository = Rugged::Repository.new('.')
rows = language_rows(Linguist::Repository.new(repository, repository.head.target_id).languages)
File.write(File.join(directory, 'LANGUAGES.md'), markdown(rows))
File.write(File.join(directory, 'languages.svg'), svg(rows))
