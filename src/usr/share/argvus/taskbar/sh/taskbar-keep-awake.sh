#!/usr/bin/env bash
set -eu

# shellcheck disable=SC1091
. /usr/share/argvus/lib/i18n.sh

helper=/usr/share/argvus/power/sh/keep-awake.sh
if snapshot="$("$helper" status-json 2>/dev/null)"; then
  status="$(jq -r .requested <<< "$snapshot")"
  applied="$(jq -r .state <<< "$snapshot")"
elif status="$("$helper" status 2>/dev/null)"; then
  applied=legacy
else
  status=disabled
  applied=unavailable
fi
if [ "$status" = enabled ]; then
  icon='󰅶'
  tooltip="$(argvus_tr taskbar keep_awake.enabled)"
  class='enabled'
else
  icon='󰾪'
  tooltip="$(argvus_tr taskbar keep_awake.disabled)"
  class='disabled'
fi

if [ "$applied" != applied ] && [ "$applied" != legacy ]; then
  tooltip="$(argvus_tr power keep_awake.title): $(argvus_tr session error.title)"
fi

jq -cn --arg text "$icon" --arg tooltip "$tooltip" --arg class "$class" \
  '{text:$text, tooltip:$tooltip, class:$class}'
