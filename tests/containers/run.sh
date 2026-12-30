#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
case ${1:-} in
  fedora|omarchy) profile=$1 ;;
  *) echo 'usage: bash tests/containers/run.sh fedora|omarchy' >&2; exit 2 ;;
esac

image="dotfiles-test:$profile"
args=(--build-arg "PROFILE=$profile")
if [[ $profile == omarchy && -n ${OMARCHY_IMAGE_DIGEST:-} ]]; then
  if [[ ! $OMARCHY_IMAGE_DIGEST =~ ^sha256:[0-9a-f]{64}$ ]]; then
    echo 'OMARCHY_IMAGE_DIGEST: sha256:<64桁の小文字の16進数> を指定してください．' >&2
    exit 2
  fi
  args+=(--build-arg "OMARCHY=ghcr.io/orzsabaku/omarchy-container@$OMARCHY_IMAGE_DIGEST")
fi
docker build "${args[@]}" -t "$image" tests/containers

# 未追跡ファイルや実際の暗号文を渡さず，作業中の原本を使う．
git ls-files -z home ':!*.age' |
  tar --null -T - -cf - tests/containers/deploy.sh |
  docker run --rm -i --network none "$image" bash -ec '
    tar -xf - -C /tmp
    if [[ $1 == fedora ]]; then
      exec dbus-run-session -- bash /tmp/tests/containers/deploy.sh "$1"
    fi
    exec bash /tmp/tests/containers/deploy.sh "$1"
  ' bash "$profile"
