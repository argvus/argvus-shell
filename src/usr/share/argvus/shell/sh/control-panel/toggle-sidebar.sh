#!/usr/bin/env sh
# shellcheck shell=sh
#
# toggle-sidebar.sh — toggles the Control Panel docked in the taskbar.
#
# The panel belongs to the shared ARGVUS Shell. On a fresh session the shell may
# not be up yet, so this helper starts the taskbar before it sends the IPC call.

set -eu

ARGVUS_BOOTSTRAP="${ARGVUS_BOOTSTRAP:-${ARGVUS_SYSTEM_CONFIG:-/usr/share/argvus}/session/sh/bootstrap.sh}"
# shellcheck disable=SC1091
. "$ARGVUS_BOOTSTRAP"

BARS_SHELL="$(paths_config shell/qml/shell.qml)"

if qs -p "$BARS_SHELL" ipc call sidebar toggle >/dev/null 2>&1; then
  exit 0
fi

if command -v systemctl >/dev/null 2>&1; then
  if systemctl --user start argvus-taskbar.service >/dev/null 2>&1; then
    sleep 0.3
    qs -p "$BARS_SHELL" ipc call sidebar toggle >/dev/null 2>&1 || true
  fi
fi

exit 0
