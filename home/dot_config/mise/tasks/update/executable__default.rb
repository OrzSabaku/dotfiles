#!/usr/bin/env ruby
# frozen_string_literal: true

# MISE description="CLIツールを更新してからZshプラグインと補完を更新する"
# MISE dir="{{ env.HOME }}"

# 更新後のCLIから補完を生成する．一方が失敗しても，もう一方は実行する．
failed = %w[update:tools update:zsh].reject do |task|
  system("mise", "run", "--global", "--skip-tools", task)
end

failed.each do |task|
  warn "更新失敗．dotfilesで再実行: mise run --skip-tools #{task}"
end
exit(1) unless failed.empty?
