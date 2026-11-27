#!/usr/bin/env bash
# shellcheck shell=bash
# shellcheck disable=SC2154
# srcdir, pkgdir, pkgname, and pkgver are supplied by makepkg.

arch_normalize_source_tree() {
  local expected="${srcdir}/${pkgname}-${pkgver}"
  local -a roots=()

  while IFS= read -r -d '' root; do
    roots+=("$root")
  done < <(find "$srcdir" -mindepth 1 -maxdepth 1 -type d -print0)

  if (( ${#roots[@]} != 1 )); then
    printf 'error: expected exactly one extracted source directory in %s\n' "$srcdir" >&2
    return 1
  fi

  if [[ "${roots[0]}" != "$expected" ]]; then
    [[ ! -e "$expected" ]] || {
      printf 'error: source destination already exists: %s\n' "$expected" >&2
      return 1
    }
    mv -- "${roots[0]}" "$expected"
  fi
}

arch_check_panels_payload() {
  local source_root="${srcdir}/${pkgname}-${pkgver}"

  test -x "$source_root/src/usr/bin/argvus-taskbar-actions"
  test -f "$source_root/src/usr/share/argvus/taskbar/quickshell/shell.qml"
  test -f "$source_root/src/usr/share/argvus/control-panel/config/quickshell/argvus-control-panel/shell.qml"
  test -x "$source_root/src/usr/share/argvus/taskbar/sh/bars-presentation.sh"
  test -f "$source_root/src/usr/share/argvus/theme/consumers.d/taskbar.toml"
  test -f "$source_root/src/usr/share/argvus/theme/consumers.d/control-panel.toml"

  while IFS= read -r -d '' script; do
    test -x "$script"
    bash -n "$script"
  done < <(find "$source_root/src" -type f -name '*.sh' -print0)
}

arch_package_panels_payload() {
  local source_root="${srcdir}/${pkgname}-${pkgver}"

  install -Dm755 "$source_root/src/usr/bin/argvus-taskbar-actions" \
    "$pkgdir/usr/lib/argvus/commands/taskbar-actions"
  install -dm755 "$pkgdir/usr/share/argvus/taskbar" "$pkgdir/usr/share/argvus/control-panel"
  cp -R --no-preserve=ownership "$source_root/src/usr/share/argvus/taskbar/." \
    "$pkgdir/usr/share/argvus/taskbar/"
  cp -R --no-preserve=ownership "$source_root/src/usr/share/argvus/control-panel/." \
    "$pkgdir/usr/share/argvus/control-panel/"
  install -dm755 "$pkgdir/usr/share/argvus/theme"
  cp -R --no-preserve=ownership "$source_root/src/usr/share/argvus/theme/." \
    "$pkgdir/usr/share/argvus/theme/"

  while IFS= read -r -d '' script; do
    install -Dm755 "$script" "$pkgdir${script#"$source_root/src"}"
  done < <(find "$source_root/src/usr/share/argvus/taskbar/sh" \
    "$source_root/src/usr/share/argvus/control-panel/sh" -type f -name '*.sh' -print0)

  install -Dm644 "$source_root/LICENSE" \
    "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
