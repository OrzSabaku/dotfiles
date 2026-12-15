#!/usr/bin/env bash
set -euo pipefail

output=$1
report="$RUNNER_TEMP/language-stats"
branch=language-stats
ref="refs/heads/$branch"

# 生成物を次回の集計に含めないよう，専用ブランチで公開する．
prepare_report_branch() {
  local remote
  remote=$(git ls-remote origin "$ref")
  if [[ -z "$remote" ]]; then
    git worktree add --detach "$report" HEAD
    git -C "$report" switch --orphan "$branch"
  else
    git fetch --no-tags --depth=1 origin "$ref"
    git worktree add --detach "$report" FETCH_HEAD
  fi
}

prepare_report_branch
cd "$output"
files=(LANGUAGES.md languages.svg languages-with-submodules.svg)
cp "${files[@]}" "$report/"
cd "$report"
git add -- "${files[@]}"
if git diff --cached --quiet; then
  exit 0
fi

git -c user.name='github-actions[bot]' \
  -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
  commit -m 'docs: update language statistics'
git push origin "HEAD:$ref"
