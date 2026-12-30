#!/usr/bin/env bash
set -euo pipefail

git ls-files -z -- '*.sh' 'scripts/hooks/*' 'home/dot_config/omarchy/hooks/*/*.hook' \
  'home/dot_config/omarchy/hooks/*/*.sample' | xargs -0 -r shellcheck

shellcheck -s bash home/.chezmoitemplates/common/.bashrc
# source先はchezmoiで配置したホームにあるため，原本からは追跡できない．
shellcheck -s bash -e SC1090 home/dot_bash_profile
shellcheck -s bash -e SC1091 home/dot_bashrc
