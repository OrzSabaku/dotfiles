# frozen_string_literal: true

require 'cgi'
require 'json'

def language_rows(input)
  sizes = input.transform_values { |entry| entry.fetch('size') }
  total = sizes.values.sum
  abort 'Linguist returned no language data' unless total.positive?

  sizes.sort_by { |name, size| [-size, name] }.map do |name, size|
    [name, size, format('%.2f%%', 100.0 * size / total)]
  end
end

def markdown(rows)
  table = rows.map do |name, size, percentage|
    label = CGI.escapeHTML(name).gsub('|', '&#124;')
    "| #{label} | #{size} | #{percentage} |"
  end

  <<~MARKDOWN
    # 使用言語

    GitHub Linguist が `main` のファイルをバイト数で集計した結果です．
    グラフでは，最も多い言語の棒を基準に長さをそろえています．

    ![言語ごとのバイト数の割合を示す横棒グラフ](languages.svg)

    | 言語 | バイト数 | 割合 |
    | :--- | ---: | ---: |
    #{table.join("\n")}
  MARKDOWN
end

def svg(rows)
  height = 32 * rows.length + 24
  largest = rows.first[1]
  bars = rows.each_with_index.map do |(name, size, percentage), index|
    y = 12 + 32 * index
    width = format('%.2f', 460.0 * size / largest)
    <<~SVG
      <text x="16" y="#{y + 17}">#{CGI.escapeHTML(name)}</text>
      <rect x="180" y="#{y + 3}" width="#{width}" height="18" rx="3" fill="#0969da"/>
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
rows = language_rows(JSON.parse($stdin.read))
File.write(File.join(directory, 'LANGUAGES.md'), markdown(rows))
File.write(File.join(directory, 'languages.svg'), svg(rows))
