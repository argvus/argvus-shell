# ARGVUS Control Panel compatibility

ARGVUS Control Panel remains a distinct interface module in ARGVUS Panels. Its
cards and sidebar are in `src/usr/share/argvus/panels/qml/control-panel/`; the
Morphing Host embeds the same `PanelContent.qml` used by the independent
sidebar. Do not copy a second QML tree into a user Quickshell directory.

The normal session uses the shared `argvus-panels.service` host. The
`argvus-control-panel.service` surface unit activates the sidebar independently
and preserves its existing enabled/disabled setting. The Taskbar action and
`/usr/share/argvus/control-panel/sh/toggle-sidebar.sh` compatibility path send
IPC to this shared host.

For development or recovery, the compatibility config path
`/usr/share/argvus/control-panel/config/quickshell/argvus-control-panel/`
resolves to the in-tree module. `qs -c argvus-control-panel` can still launch
the standalone fallback explicitly, but normal session integration should use
the shared host so opening the Control Panel does not start another permanent
Quickshell process.

The layer namespace remains `argvus-control-panel` for existing Hyprland rules.
The module continues to provide Calendar, System, Network, Bluetooth, Volume,
Brightness, Display, Power, Session, Appearance, Notifications, User, Weather,
and About cards, with existing keyboard navigation and card preferences.
