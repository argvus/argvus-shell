---
title: Widgets
description: Configure optional system telemetry widgets.
---

`argvus widget-telemetry` provides an optional auxiliary Quickshell surface for system information. Its current blocks are **System**, **CPU/GPU**, **Memory**, **Storage**, **Processes**, **Network** and **Shortcuts**. The Shortcuts block is stored with the key `keys` in the state file.

Use **Control Center → Appearance → Widget Telemetry** to enable the surface and turn individual blocks on or off. Disabling a block hides that telemetry module from the Quickshell profile; it does not uninstall a package or stop the rest of the session. The master toggle controls the telemetry surface as a whole.

Taskbar and Widget Telemetry are independent surfaces in the Quickshell process managed by `argvus-shell.service`. Use `argvus-taskbar.service` and `argvus-widget-telemetry.service` to control each surface.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

The controller supports:

```sh
argvus widget-telemetry-toggle status
argvus widget-telemetry-toggle on
argvus widget-telemetry-toggle off
argvus widget-telemetry-toggle blocks status
argvus widget-telemetry-toggle blocks set memory disabled
argvus widget-telemetry-toggle blocks apply
```

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

The service is `argvus-widget-telemetry.service` and is managed by `argvus-session`. There is no separate per-block reset button in the current page: enable the block again, or use the provider's supported state management, instead of editing generated Quickshell output.

## Transparency and blur

Use **Control Center → Appearance → Widget Telemetry** to configure the master switch, telemetry sessions, Transparency and Blur. Both effects have independent enable switches and `0–100%` values. Use `+` and `-` in 5% steps and select **[ Apply ]**; values are applied only after confirmation and are stored for the active theme.
Use `↑/↓` to move between the enable and value rows. Press `Tab` for **Actions**, then activate **[ Apply ]**.

The GPU temperature module is shown when DRM/sysfs exposes a supported NVIDIA, AMD, or Intel GPU and `btop` is installed. Its value is the highest valid temperature that can be attributed to one of the detected GPUs; when no sensor is exposed, it shows `N/A`. Clicking it opens the GPU-only btop panels in Kitty through `argvus tui-terminal` using the `taskbar-monitor` profile. Press `q` or `Esc` to close; the localized bottom tab says `Press q to close`. btop 1.4.7 supports up to six GPU boxes. NVIDIA metrics require btop GPU support and NVML; AMD requires btop GPU support and ROCm SMI; Intel requires readable sysfs interfaces. NVIDIA nouveau, AMD, and Intel temperatures appear only when a linked hwmon sensor is exposed. ARGVUS does not alter permissions or add privileged helpers. The taskbar package depends on btop; manufacturer providers remain optional.


The optional AI agents icon in group/right-2 opens argvus-ai menu. It is checked every five seconds and hidden when the helper is absent or no agents are available. Claude is offered as installable when mise is present. Selecting it opens the ARGVUS terminal, installs it in the current user profile if missing, then launches it with its binary directory in the process PATH. No package installation hook is used. Reload the bar to load the updated system configuration; user copies are not overwritten.


The AI launcher uses nf-md-robot (U+F06A9) with Symbols Nerd Font Mono. The appearance projector preserves it in group/right-2 alongside the microphone and audio controls.

## Window mode selector

The window icon in `group/right-2`, after the utility expander, opens a GTK popup with **Tile Windows (Default)** and **Floating Windows**. The current preference is marked. Select an option to apply it immediately; Escape or clicking outside dismisses the popup. The icon reflects the effective mode, with a pending/error style when application has not completed. The popup follows the taskbar position and current theme.

The setting is shared with **Control Center → Desktop & Input → Hyprland → Windows → Mode**. Floating affects all application windows across monitors and workspaces. Returning to Tile preserves windows that were originally floating. The selection persists between logins.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## Window buttons and application bar

Floating mode adds an ARGVUS title bar with **Minimize**, **Maximize / Restore**, and **Close** to normal application windows. Double-clicking the title bar toggles maximization. The additional decoration is hidden in Tile and fullscreen. Applications that draw their own controls may display both bars; uniform ARGVUS controls are intentional.

The ARGVUS Dock groups applications and displays pinned items in the shared Shell. It is always presented in Floating Windows. In Tile Windows it is presented only when **Show in Tile Windows** is enabled. Set its edge, visibility and Tile Windows option in Control Center → Desktop Style → Dock. Drag an icon to reorder it: the other icons make room while you drag. The order of pinned items is saved. Open applications that are not pinned can also be reordered, among themselves, but that order lasts only for the session. **Lock** in the Dock menu prevents reordering.

The window mode icon is hidden by default. Enable it under Control Center → Appearance → Taskbar → Icons → Optional modules.

Minimization uses the reserved `special:argvus-minimized` workspace. Do not use that workspace manually. The `argvus windows service` process records identity, original workspace/monitor, geometry, fullscreen/maximization and pin state in a compositor-instance-specific runtime registry under `$XDG_RUNTIME_DIR/argvus`. Records survive a service restart or config reload, but do not cross compositor sessions. Closing a window removes its record. If a monitor disappears, restoration uses an available output. A missing or failed recovery bar prevents new minimizations; failed restoration retains the record and recovery bar.

The session owns `argvus-windows.service` and `argvus-window-bar.service`. The latter hosts the Dock, which in Tile is presented only when **Show in Tile Windows** is enabled. The hyprbars plugin is bundled by `argvus-hyprland`, built for the Hyprland 0.57.0 ABI on x86_64; it is not compiled in the user's home directory. Rebuild the plugin with a compositor ABI update.

Commands: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all`, and `minimize|restore|activate|maximize|close ADDRESS`. The window addresses come from the list. `position top --persist` stores/projects the preference without restarting the main bar. Configuration and runtime error details are written to the journal; visible action failures also show a translated notification.

In **Spaced + Floating**, windows respect outer gaps and the areas reserved by both bars. The bounds include the border and title, which sits inside the same window border. Maximizing through ARGVUS controls fills this area with margins; restoring recovers the previous geometry, including after a service restart. Fullscreen still uses the whole output. Floating windows may overlap; tiling inner gaps do not separate them.

Processes refreshes every second and shows the five processes with the highest sum of recent CPU and resident memory percentages.

`Super + Backspace` hides and shows the taskbar with a fade and, when the ARGVUS Dock is available in the current mode, the Dock. The Dock is always available in Floating Windows. In Tile Windows it is available only when **Show in Tile Windows** is enabled.

When the ARGVUS Dock is available, **Super+Alt+D** reveals it and transfers keyboard focus. Entering Floating Windows reveals a Dock that was hidden with **Super+Backspace** in Tile. The visibility policies apply in both modes; Always Visible reserves screen space in both modes. Minimize and restore remain Floating Windows features. The legacy service name remains the activation contract.

Hover over an application icon to see its name. Clicking an icon to open or show an application makes the icon bounce.

### ARGVUS Dock Settings

Right-click the Dock background to open Dock Settings. Choose an edge, alignment and theme. Always Visible reserves the normal icon depth with padding and outer margin. Magnification expands into a separate surface area. Auto Hide and overlap policies reserve zero. Resetting preferences keeps the pins in their original order.

The first option of the Behavior tab's visibility group is **Show in Tile Windows** (`/dock/tile_mode`, off by default). The same preference is set with `argvus config set /dock/tile_mode true`, applies at runtime, and is turned off by Reset Defaults and `argvus config dock-reset`.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

A fresh installation pins these applications to the Dock by default:

- ARGVUS Launcher
- ARGVUS Files
- Kitty
- Firefox
- ARGVUS Calculator
- ARGVUS Wallpapers
- ARGVUS Focus
- ARGVUS Weather
- ARGVUS Theme Selector
- ARGVUS Layout Mode
- ARGVUS Disk Usage Analyzer
- ARGVUS System Monitor
- ARGVUS Control Center
- ARGVUS Backup

A pinned application that is not installed stays hidden, keeps its place, and appears when it is installed. These defaults apply to new installations and new profiles; an existing Dock configuration is not changed.

The Devices, Clipboard and Trash docklets are enabled by default, in that order after the applications. The default Dock theme is **ARGVUS Dark**, with magnification and launch animation on.

`harbor.json`

```json
{
  "version": 1,
  "id": "user-harbor",
  "name": "Harbor",
  "top": "#486579",
  "bottom": "#172933",
  "border": "#829ca8",
  "indicator": "#e3d094",
  "opacity": 0.92,
  "borderWidth": 1
}
```

#### Launch animation

- Bounce animation · `true`
- Bounce height · `12` px (4–32)
- Bounce duration · `450` ms (150–800)

The magnification radius counts the distance between neighboring icon centers. The jump moves toward the center of the screen and leaves the reserved space unchanged.

Choose **ARGVUS Dark** or **ARGVUS Light** under Dock Settings → Appearance. Both use a continuous shelf behind the icons. The shelf grows with the icon row during magnification so side icons stay on it. Icons remain fully visible in the foreground, and indicators sit on top of the shelf. Sticky uses square corners; Spaced uses rounded corners.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

A docklet and the window it opens share one icon. When **Clipboard**, **Devices** or **Projects** is enabled as a docklet, its window does not add a second icon to the Dock. The docklet shows the open-window indicator: clicking it activates the window, or minimizes it when it is already the focused window. When the window is not open, clicking the docklet opens it.

The **Trash** docklet is on by default; turn it off in Dock Settings → Docklets. Its icon shows whether the trash is empty or full, counting the trash of other disks too. It is always the last item of the Dock, at the right end or at the bottom of a vertical Dock, whatever the docklet position or order, so it has no move-up button. Clicking it opens the trash in ARGVUS Files, or in the default file manager when `argvus-files` is not installed. Right-click for **Open**, **Empty the trash** (disabled when the trash is empty) and **Dock Settings**. Emptying always asks for confirmation, with **Cancel** focused, and deletes the items permanently. Optional packages: `gvfs` (trash state) and `argvus-files` (open the trash).

In Control Panel, right-click a notification summary to copy the summary and body to the clipboard on separate lines. If there is no body, only the summary is copied. Left-click continues to expand or collapse the notification.
