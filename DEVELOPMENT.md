# Development

ARGVUS Panels combines the former Taskbar and Control Panel projects in one
Quickshell host and one Arch package. The integration keeps the original
surface names and their runtime contracts.

## Architecture

```text
src/usr/share/argvus/panels/
  qml/shell.qml          shared Quickshell entry point
  qml/taskbar/           Taskbar surface and its private components
  qml/telemetry/         Telemetry presentation
  qml/control-panel/     Control Panel cards and presentations
  qml/floating/          existing Floating Window Bar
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
Panels; it does not resolve a second checkout or an installed Control Panel
package. Clock, Focus, Calendar, and other application backends remain owned
by their existing applications.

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

- `validate` checks shell syntax, ShellCheck, QML imports, PKGBUILD metadata,
  installed paths in the staged payload, and whitespace.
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
operator renames the repository to `argvus/argvus-panels`.

The package replaces `argvus-taskbar` and `argvus-control-panel`, and provides
their package names only to satisfy existing unversioned downstream
dependencies. The release transition must be tested in an isolated pacman
root/database before publishing. User configuration remains in its existing
XDG locations.

## Releases

CI validates and builds local source without fetching the project repository.
Release Actions package a version tag, run namcap, sign the package, and update
the existing `argvus/packages` repository using its configured secrets. Release
workflows must not print secret values and are not run as part of local
migration validation.

Do not publish tags or packages during the repository migration. After local
validation, the operator renames the GitHub repository and updates the local
remote URL as described in `docs/migration/remote-repository.md`.
