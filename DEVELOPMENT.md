# Development

ARGVUS Shell combines the former Taskbar and Control Panel projects in one
Quickshell host and one Arch package. The integration keeps the original
surface names and their runtime contracts.

## Architecture

```text
src/usr/share/argvus/shell/
  qml/shell.qml          shared Quickshell entry point
  qml/taskbar/           Taskbar surface and its private components
  qml/telemetry/         Telemetry presentation
  qml/control-panel/     Control Panel cards and presentations
  qml/dock/              Dock surface, application model and interactions
  qml/morphing/          embedded surface host and transitions
  qml/shared/            proven cross-surface components and services
  themes/                panel theme templates and resources
  assets/                panel-owned visual assets
```

The host composes surfaces and owns their process lifecycle. Modules import
shared resources explicitly and do not depend on another module's internals.
Keep state providers in their owning module unless multiple consumers have
equivalent event coverage, failure recovery, and lifecycle requirements.
Use the existing event-driven providers; do not add polling or subprocesses
without measured need.

The Control Panel can appear as an independent sidebar or inside Morphing
Tooltips. Both use the same QML components. The embedded route is internal to
the shell; it does not resolve a second checkout or an installed Control Panel
package. Clock, Focus, Calendar, and other application backends remain owned
by their existing applications.

## Time panel components

The Focus, Clock and Calendar panels (`qml/morphing/*MorphingPanel.qml`) are
built from shared components in `qml/morphing/`:

- `PanelStyle.qml` is the only holder of colours, radii and fonts. Each panel
  creates `PanelStyle { id: look }` and passes `ui: look` to the shared
  components.
- The shared components include `PanelButton`, `PanelIconButton`, `PanelCard`,
  `PanelHeader`, `PanelSpinBox`, `PanelSwitch`, `PanelTextField`,
  `PanelComboBox`, `PanelConfirm`, `ProgressRing` and `WeekChart`. Panels use
  them instead of the plain Qt controls.
- Every button keeps a 1 px border (`PanelButton.qml`).
- New backend fields must be optional, for example
  `visible: !!root.snapshot.extend`. ARGVUS Shell and the time application
  packages can be updated at different times.
- `tests/test_time_panels.py` checks these rules.

## Development environment

Use the versions recorded by `.ai/skills/argvus-requirements` in the workflow
root. Quickshell 0.3.2 is the current reference version.

For local development, tests use the repository source tree. Runtime tests that
need graphics should use a nested Hyprland compositor and a private D-Bus
session. Do not restart the active desktop session for development checks.

## Build and validation

```sh
make validate
make lint
make test
make build
```

- `validate` checks shell syntax, ShellCheck, PKGBUILD metadata parity, package
  source metadata, and whitespace.
- `lint` runs available static checks without rewriting source.
- `test` runs the retained Taskbar and Control Panel tests plus migration
  regression coverage.
- `build` creates a deterministic local source archive, computes its real
  SHA-256 checksum, and packages the working tree without network access.

Builds run as an ordinary user. `make install` is an explicit local package
installation target and requires the operator to authorize the package
transaction separately.

## Packaging

The local and remote Arch PKGBUILDs share metadata and payload functions under
`packaging/arch/common/`. The local PKGBUILD uses the generated source archive.
The remote PKGBUILD uses the versioned GitHub source archive after the human
operator renames the repository to `argvus/argvus-shell`.

The package replaces `argvus-panels`, `argvus-taskbar`, and
`argvus-control-panel`, and provides their package names only to satisfy
existing unversioned downstream dependencies. A compatibility link keeps
`/usr/share/argvus/panels` resolving to the canonical shell tree. User
configuration remains in its existing XDG locations.

## Releases

CI validates and builds local source without fetching the project repository.
Release Actions package a version tag, run namcap, upload the package and
`SHA256SUMS` as a one-day workflow artifact, and send a publish request to `orbitbits/packaging` using the
`ORBITBITS_PACKAGING_TOKEN` secret. Release workflows must not print secret
values and are not run as part of local migration validation.

Do not publish tags or packages during the repository migration. After local
validation, the operator renames the GitHub repository and updates the local
remote URL as described in `docs/migration/README.md`.


### Dock development

The shared host starts the Dock through the legacy `window-bar.active` activation
file. The window service remains responsible for minimize and restore. The Dock
reads the canonical `dock.json` section and writes pins with `argvus config set
/dock/pins`.

Availability is decided in QML by `available`: it is true when the window
snapshot reports Floating Windows, or when it reports Tile Windows and
`/dock/tile_mode` is true. An empty snapshot never presents the Dock. When
`available` is false, `dockScreens` is empty, so the panel `Variants` creates no
Dock panel, and
`toggleVisibility()` and the `dock focus` IPC do nothing. Entering Floating
Windows sets `displayed` to true, so a Dock hidden with Super+Backspace in Tile
is revealed. Super+Backspace reaches the Dock through the `taskbar toggle` IPC
handler, and only when the Dock is available. Minimize and restore stay Floating
Windows features. Desktop Entries supply app names, icons and launch actions. The Dock
updates the ListModel by key so title and focus changes preserve delegates.

Intelligent Hide compares the resting Dock footprint against geometry in the
shared window snapshot. It uses the service's existing refresh path and does
not query the compositor from QML. Overlap changes during moves may only be
observed on the next service snapshot.

Run `make test` for the Shell tests and
`QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_dock_model.qml`
for the delegate and pin order tests. The Dock name popup is covered by
`tests/test_dock_name_popup.py`, which checks that the label is an anchored
Quickshell `PopupWindow` instead of a clipped in-surface rectangle, and by
`tests/tst_dock_name_popup.qml`, which checks its placement for every Dock edge.

## GitLab CI

`.gitlab-ci.yml` includes `ci/gitlab/arch-package.yml` from the GitLab project `orbitbits/packaging` (branch `main`). It sets only the inputs that differ from the defaults, such as `pkgbuild_dir` and `validate_command`.

- Merge request: `validate` runs `validate_command` as an unprivileged user, and `spellcheck` runs cspell on the changed files.
- Push to the default branch: the same two jobs are manual, to save GitLab compute minutes.
- Tag `v*`: `package` runs `make validate`, builds the Arch package, writes `SHA256SUMS` and keeps the artifact for one day. `release` creates the GitLab release. `publish` asks `orbitbits/packaging` to publish the package.

If the PKGBUILD names ARGVUS sources as GitHub archives, `package` creates them from the GitLab clones with `git archive`, so the PKGBUILD does not change. No secret is needed: `publish` uses `CI_JOB_TOKEN`.

GitLab and GitHub are independent. Push a tag to each platform to release there. Each platform builds its own copy, so the files of one version can differ. Configure only one of the two repositories as a package source.
