#!/bin/sh
# RPMが所有する.repoは直接書き換えない．Canaryもgoogle-chromeから取得できる．
set -eu
release=$(rpm -E %fedora)
case "$release" in
  ''|*[!0-9]*) echo "Cannot determine Fedora release" >&2; exit 1 ;;
esac

if ! rpm -q --quiet fedora-workstation-repositories dnf5-plugins; then
  sudo dnf install fedora-workstation-repositories dnf5-plugins
fi
for kind in free nonfree; do
  if ! rpm -q --quiet "rpmfusion-$kind-release"; then
    sudo dnf install "https://mirrors.rpmfusion.org/$kind/fedora/rpmfusion-$kind-release-$release.noarch.rpm"
  fi
done
enabled=$(dnf repo list --enabled)
for repo in google-chrome rpmfusion-free rpmfusion-nonfree; do
  if ! printf '%s\n' "$enabled" | grep -Eq "^$repo([[:space:]]|$)"; then
    sudo dnf config-manager enable "$repo"
  fi
done
