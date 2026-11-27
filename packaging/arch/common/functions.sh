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

arch_check_shell_payload() {
  local source_root="${srcdir}/${pkgname}-${pkgver}"

  test -x "$source_root/src/usr/bin/argvus-taskbar-actions"
  test -f "$source_root/src/usr/share/argvus/shell/qml/shell.qml"
  test -f "$source_root/src/usr/share/argvus/shell/qml/control-panel/shell.qml"
  test -f "$source_root/src/usr/share/argvus/shell/themes/taskbar/menu.svg"
  test -f "$source_root/src/usr/share/argvus/shell/themes/taskbar/theme.css"
  test -f "$source_root/src/usr/share/argvus/shell/themes/control-panel/Theme.qml"
  test -x "$source_root/src/usr/share/argvus/shell/sh/shared/bars-presentation.sh"
  test -f "$source_root/src/usr/share/argvus/theme/consumers.d/taskbar.toml"
  test -f "$source_root/src/usr/share/argvus/theme/consumers.d/control-panel.toml"

  while IFS= read -r -d '' script; do
    test -x "$script"
    bash -n "$script"
  done < <(find "$source_root/src" -type f -name '*.sh' -print0)
}

arch_package_shell_payload() {
  local source_root="${srcdir}/${pkgname}-${pkgver}"

  install -Dm755 "$source_root/src/usr/bin/argvus-taskbar-actions" \
    "$pkgdir/usr/lib/argvus/commands/taskbar-actions"
  install -dm755 "$pkgdir/usr/share/argvus"
  cp -R --no-preserve=ownership "$source_root/src/usr/share/argvus/shell" \
    "$pkgdir/usr/share/argvus/shell"
  test ! -e "$pkgdir/usr/share/argvus/panels"
  ln -s shell "$pkgdir/usr/share/argvus/panels"
  install -dm755 "$pkgdir/usr/share/argvus/taskbar" "$pkgdir/usr/share/argvus/control-panel"
  cp -R --no-preserve=ownership "$source_root/src/usr/share/argvus/taskbar/." \
    "$pkgdir/usr/share/argvus/taskbar/"
  ln -s ../shell/qml "$pkgdir/usr/share/argvus/taskbar/quickshell"
  ln -s ../shell/sh/taskbar "$pkgdir/usr/share/argvus/taskbar/sh"
  install -dm755 "$pkgdir/usr/share/argvus/control-panel/config/quickshell"
  ln -s ../../../shell/qml/control-panel \
    "$pkgdir/usr/share/argvus/control-panel/config/quickshell/argvus-control-panel"
  ln -s ../shell/sh/control-panel "$pkgdir/usr/share/argvus/control-panel/sh"
  install -Dm644 "$source_root/docs/architecture/control-panel-compatibility.md" \
    "$pkgdir/usr/share/argvus/control-panel/docs/README.md"
  install -dm755 "$pkgdir/usr/share/argvus/theme"
  cp -R --no-preserve=ownership "$source_root/src/usr/share/argvus/theme/." \
    "$pkgdir/usr/share/argvus/theme/"

  while IFS= read -r -d '' script; do
    install -Dm755 "$script" "$pkgdir${script#"$source_root/src"}"
  done < <(find "$source_root/src/usr/share/argvus/shell/sh" -type f -name '*.sh' -print0)

  install -Dm644 "$source_root/LICENSE" \
    "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
