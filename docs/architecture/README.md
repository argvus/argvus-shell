# ARGVUS Shell architecture

ARGVUS Shell owns the Quickshell surfaces shipped under
`/usr/share/argvus/shell/`. The process entry point is `qml/shell.qml`; the
`argvus-shell.service` user unit starts it once for the graphical session.
Taskbar, Telemetry, Floating Window Bar, and the independently activated
Control Panel share that process. Surface units change activation state through
the session controller and do not start additional permanent Quickshell hosts.

## Module boundaries

- `qml/taskbar/` owns the primary Taskbar, its indicators, menu interactions,
  and integration points for embedded surfaces.
- `qml/telemetry/` owns metric presentation. Collectors and event sources stay
  with their existing providers and are not duplicated here.
- `qml/control-panel/` owns the cards and both embedded and standalone
  presentations. Its `qmldir` keeps its Theme and Strings singletons scoped to
  this module.
- `qml/floating/` owns the existing Floating Window Bar. It consumes window
  state from the shared shell and can later be replaced as a surface module.
- `qml/morphing/` owns Morphing Tooltip hosting, focus, transitions, adapters,
  and Clock, Focus, Calendar, and Control Panel embedding.
- `qml/shared/` is reserved for components or services that have multiple real
  consumers. A single-surface implementation remains in its owning module.
- `sh/shared/` contains the common presentation projection. Surface-specific
  shell helpers live under `sh/<surface>/`.

Modules import shared resources or their public module entry points; they must
not reach into another surface's private implementation. The root shell owns
surface activation and process lifetime. Morphing adapters load the in-tree
Control Panel QML, so the normal path has no checkout or package lookup.

## State and integration

The host reads activation markers and the projected presentation under
`$XDG_RUNTIME_DIR/argvus/bars`. The ARGVUS Core and session controller remain
the sources of configuration and service state. QML reacts to watched files,
Quickshell providers, and existing IPC contracts. Keep event-driven providers
and their recovery logic intact; compare event coverage and lifecycle before
sharing a provider. Do not make an on-demand resource global solely to avoid a
small amount of setup.

Morphing IPC keeps the existing `morphing`, `sidebar`, `taskbar`, `telemetry`,
and `theme` targets. Clock, Focus, and Calendar remain separate applications;
their existing IPC and fallback presentation behavior stay in those clients.

## Adding a surface

Implement the surface in its module, consume existing state providers, expose
activation through the root host, and add a session surface unit only when the
surface needs independent lifecycle control. Preserve public layer namespaces,
IPC targets, and XDG data paths unless a separately documented migration moves
them. Add tests for activation, focus, teardown, fallback behavior, and package
payload paths. Do not add an ARGVUS Dock module until its implementation is
approved as a separate feature.

### Dock shelf presets

The Shell ships `argvus-dark` and `argvus-light` in `qml/dock/themes.json`. The selected preset is stored in the canonical `/dock/theme` preference. The catalog specifies gradient colors, opacity, radius, border, shadow, icon size and spacing, axis and cross-axis padding, overlap ratio, and indicator styling. Explicit Dock preferences retain precedence for icon size, spacing, opacity, border width, and indicator style.

`DockBackground` uses the outer-edge padding plus `shelfOverlap × iconSize` to set the shelf depth. Along the dock axis, it follows the animated content bounds and clamps its expansion to the output. This keeps magnified side icons over the shelf without changing the compositor reservation. The shelf renders behind fully visible icon delegates, and running indicators render above it. The preview shares this composition.

### Dock availability

`qml/dock/Dock.qml` derives `available` from the window snapshot and the canonical `/dock/tile_mode` preference (`dock.json`). Floating Windows always makes the Dock available. Tile Windows makes it available only when `tile_mode` is true. An empty snapshot never makes it available. Unavailable Docks create no panels and reserve no screen space. The Dock's `displayed` flag is independent of availability: Super+Backspace toggles it through the taskbar IPC handler, Super+Alt+D reveals it through the Dock IPC handler, and entering Floating Windows reveals it again. Visibility policies and the reservation rules apply to the Dock whenever it is available.

### Dock workspace scope

The window service publishes `global_windows` independently of Dock preferences. Each entry identifies the window's output and workspace of origin, including for minimized windows. The `windows` and `all_windows` fields remain available to legacy consumers.

Workspace Scope controls presentation. All Workspaces is the default. Current Workspace Only filters each Dock to the workspace on its own output and retains pins. The monitor filter applies in addition to the workspace filter. Cross-workspace Activation chooses whether to switch, move the selected window to the Dock's workspace, or request the application's declared New Window action. If no such action is declared, the picker offers existing windows.
