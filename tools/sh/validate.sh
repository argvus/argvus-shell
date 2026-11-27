#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

die() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

require_command bash
require_command makepkg
require_command shellcheck

cd "$ROOT_DIR"

shellcheck -e SC1090 -e SC2034 tools/sh/*.sh packaging/arch/common/*.sh \
  src/usr/bin/argvus-taskbar-actions src/usr/share/argvus/panels/sh/shared/*.sh \
  src/usr/share/argvus/panels/sh/taskbar/*.sh \
  src/usr/share/argvus/panels/sh/control-panel/*.sh
bash -n tools/sh/*.sh packaging/arch/common/*.sh src/usr/bin/argvus-taskbar-actions \
  src/usr/share/argvus/panels/sh/shared/*.sh src/usr/share/argvus/panels/sh/taskbar/*.sh \
  src/usr/share/argvus/panels/sh/control-panel/*.sh
bash tools/test-cards-config.sh

metadata() {
  bash -c '
    source "$1"
    printf "%s\n" "$pkgname" "$pkgver" "$pkgrel" "$pkgdesc"
    printf "%s\n" "${arch[*]}" "${license[*]}" "${depends[*]}"
    printf "%s\n" "${makedepends[*]}" "${options[*]}" "${provides[*]}"
    printf "%s\n" "${conflicts[*]}" "${replaces[*]}"
  ' bash "$1"
}

remote_metadata="$(metadata packaging/arch/remote/PKGBUILD)"
local_metadata="$(metadata packaging/arch/local/PKGBUILD)"
[[ "$remote_metadata" == "$local_metadata" ]] || die \
  "remote and local PKGBUILD metadata is out of sync"

for pkgbuild_dir in packaging/arch/remote packaging/arch/local; do
  (cd "$pkgbuild_dir" && makepkg -p PKGBUILD --printsrcinfo >/dev/null)
done

git diff --check
printf 'Validation OK\n'
