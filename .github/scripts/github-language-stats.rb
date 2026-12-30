# frozen_string_literal: true

require 'json'

module GitHubLanguageStats
  QUERY = File.read(File.join(__dir__, 'language-stats.graphql'))

  module_function

  def collect(root)
    main = nil
    combined = Hash.new(0)
    colors = {}
    each_repository(root) do |languages|
      languages.each do |edge|
        language = edge.fetch('node')
        name = language.fetch('name')
        colors[name] = language['color']
        combined[name] += edge.fetch('size')
      end
      main ||= combined.dup
    end
    [main, combined, colors]
  end

  def fetch_repository(full_name)
    owner, name = full_name.split('/')
    command = ['gh', 'api', 'graphql', '-f', "query=#{QUERY}", '-f', "owner=#{owner}", '-f', "name=#{name}"]
    response = IO.popen(command, &:read)
    abort "Failed to fetch #{full_name}" unless $?.success?

    JSON.parse(response).fetch('data').fetch('repository')
  end

  def github_repository(url)
    match = url.match(%r{\A(?:https://github\.com/|git@github\.com:)([^/]+/[^/]+?)(?:\.git)?/?\z}i)
    abort "Unsupported submodule URL: #{url}" unless match

    match[1]
  end

  # 自分のGHCRイメージは ghcr.io/<owner>/<リポジトリ名> で公開する．
  # FedoraやArchなど，外部のベースイメージは集計しない．
  def container_repositories(repository, owner)
    pattern = %r{(?<![\w./-])ghcr\.io/(#{Regexp.escape(owner)}/[\w.-]+)(?=[:@\s"']|\z)}i
    %w[dockerfile testDockerfile runner].flat_map do |key|
      file = repository[key]
      next [] unless file
      if file['isTruncated'] || !file['text']
        abort "Incomplete statistics: cannot read #{repository.fetch('nameWithOwner')} #{key}"
      end

      file['text'].each_line.flat_map { |line| line.sub(/(?:^|\s)#.*/, '').scan(pattern).flatten }
    end
  end

  # GitHub の言語統計は各リポジトリの既定ブランチが対象．
  # 将来，Actions 変数で固定コミットを選べるようにする場合は，その版を取得して Linguist で集計する．
  def each_repository(root)
    owner = root.split('/').first
    pending = [root]
    seen = {}
    until pending.empty?
      requested = pending.shift
      next if seen[requested.downcase]

      repository = fetch_repository(requested)
      name = repository.fetch('nameWithOwner')
      next if seen[name.downcase]

      seen[name.downcase] = true
      languages = repository.fetch('languages')
      submodules = repository.dig('defaultBranchRef', 'target', 'submodules')
      if [languages, submodules].any? { |items| items.dig('pageInfo', 'hasNextPage') }
        abort "Incomplete statistics: #{name} has more than 100 languages or submodules"
      end

      yield languages.fetch('edges')
      submodules.fetch('nodes').each { |item| pending << github_repository(item.fetch('gitUrl')) }
      pending.concat(container_repositories(repository, owner))
    end
  end
end
