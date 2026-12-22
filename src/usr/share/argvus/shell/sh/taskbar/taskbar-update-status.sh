#!/bin/sh
# Taskbar runs the checks asynchronously, without modifying the system database.
#
# Usage: taskbar-update-status.sh [--cached-first]
#   --cached-first  Print the last known result before checking, when there is one.
#
# Each output line is one Taskbar JSON object. Its class is "current", "stale"
# (a check failed and the last known result is shown) or "error".
set -u

cache_dir="${XDG_CACHE_HOME:-${HOME:-}/.cache}/argvus/taskbar/update-status"

translate() {
  argvus i18n get control-center "$1" 2>/dev/null || printf '%s' "$2"
}

count_updates() {
  awk 'NF { count++ } END { print count+0 }' "$1"
}

# Restores the last list of source $1. Packages upgraded or removed since then
# are dropped, so the result is right even before the network is available.
load_cache() {
  [ -r "$cache_dir/$1" ] || return 1
  pacman -Q >"$work_dir/installed" 2>/dev/null || return 1
  awk 'NR == FNR { version[$1] = $2; next } ($1 in version) && version[$1] == $2' \
    "$work_dir/installed" "$cache_dir/$1" >"$work_dir/$1"
}

# Saves the list of source $1. The cache is optional: a failure to write it must
# not discard a valid check.
store_cache() {
  mkdir -p "$cache_dir" 2>/dev/null || return 0
  cache_temp=$(mktemp "$cache_dir/.$1.XXXXXX" 2>/dev/null) || return 0
  if awk 'NF' "$work_dir/$1" 2>/dev/null >"$cache_temp" && mv -f "$cache_temp" "$cache_dir/$1" 2>/dev/null; then
    return 0
  fi
  rm -f "$cache_temp"
}

# Prints the tooltip line of source $1, labeled $2, after a failed check and
# marks the overall result. The last known list replaces the missing one.
recover_source() {
  if load_cache "$1"; then
    source_line="$2: $(count_updates "$work_dir/$1") ($error_label)"
    [ "$class" = error ] || class=stale
  else
    : >"$work_dir/$1"
    source_line="$2: $error_label"
    class=error
  fi
}

emit() {
  count=$(awk 'NF && !seen[$1]++ { count++ } END { print count+0 }' "$work_dir/official" "$work_dir/aur")
  if [ "$class" = error ]; then count="$count?"; fi
  jq -cn --arg text "$count" --arg tooltip "$tooltip" --arg class "$class" '{text:$text,tooltip:$tooltip,class:$class}'
}

emit_cached() {
  load_cache official || return 0
  tooltip="$official_label: $(count_updates "$work_dir/official")"
  if [ -n "$helper" ] && load_cache aur; then
    tooltip="$tooltip
AUR: $(count_updates "$work_dir/aur")"
  fi
  emit
}

check_official() {
  status=0
  timeout 120 checkupdates >"$work_dir/official" 2>"$work_dir/official-error" || status=$?
  # Status 2 without a message means that there are no updates.
  if [ "$status" -eq 0 ] || { [ "$status" -eq 2 ] && [ ! -s "$work_dir/official-error" ]; }; then
    store_cache official
    source_line="$official_label: $(count_updates "$work_dir/official")"
  else
    recover_source official "$official_label"
  fi
}

check_aur() {
  status=0
  timeout 120 "$helper" -Qua >"$work_dir/aur" 2>"$work_dir/aur-error" || status=$?
  # Status 1 without any output means that there are no updates.
  if [ "$status" -eq 0 ] || { [ "$status" -eq 1 ] && [ ! -s "$work_dir/aur" ] && [ ! -s "$work_dir/aur-error" ]; }; then
    store_cache aur
    source_line="AUR: $(count_updates "$work_dir/aur")"
  else
    recover_source aur AUR
  fi
}

cached_first=false
case "${1:-}" in
  '') ;;
  --cached-first) cached_first=true ;;
  *) printf 'Usage: %s [--cached-first]\n' "$0" >&2; exit 2 ;;
esac

mkdir -p /tmp/argvus || exit 1
work_dir=$(mktemp -d /tmp/argvus/update-status.XXXXXX) || exit 1
trap 'rm -rf "$work_dir"' EXIT HUP INT TERM
official_label=$(translate control_center.taskbar_update_official 'Official repositories')
error_label=$(translate control_center.taskbar_update_error 'Update check failed')
no_helper_label=$(translate control_center.taskbar_update_no_helper 'AUR helper paru or yay is not installed')

aur_enabled=$(argvus config get /taskbar/icons/update_aur_enabled --effective --raw 2>/dev/null || printf false)
helper=''
if [ "$aur_enabled" = true ]; then
  if command -v paru >/dev/null 2>&1; then helper=paru
  elif command -v yay >/dev/null 2>&1; then helper=yay
  fi
fi

class=current
: >"$work_dir/aur"
if [ "$cached_first" = true ]; then
  emit_cached
  : >"$work_dir/aur"
fi

check_official
tooltip=$source_line
if [ -n "$helper" ]; then
  check_aur
  tooltip="$tooltip
$source_line"
elif [ "$aur_enabled" = true ]; then
  class=error
  tooltip="$tooltip
AUR: $no_helper_label"
fi
emit
