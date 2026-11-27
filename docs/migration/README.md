# ARGVUS Panels migration

## Before and after

`argvus-taskbar` was the Git base and hosted Taskbar, Telemetry, Floating Window
Bar, and Morphing Tooltip QML. `argvus-control-panel` supplied the Control
Panel module and its separate build, package, tests, and documentation. The new
`argvus-panels` repository combines both histories into one Git DAG, provides
one `argvus-panels` Arch package, and installs the shared shell at
`/usr/share/argvus/panels/qml/shell.qml`.

The interface names, taskbar configuration, card preferences, runtime marker
directory, IPC targets, and layer-shell namespaces remain interface contracts.
The former package names are provided for unversioned dependencies and are
replaced/conflicted by `argvus-panels`. Compatibility symlinks keep older QML
and helper paths resolvable while callers move to the canonical tree. No user
configuration is moved or removed by package installation.

## Source mapping

| Former source | ARGVUS Panels source |
| --- | --- |
| `argvus-taskbar/.../taskbar/quickshell/shell.qml` | `src/usr/share/argvus/panels/qml/shell.qml` |
| Taskbar QML and JS | `src/usr/share/argvus/panels/qml/taskbar/` |
| Telemetry QML | `src/usr/share/argvus/panels/qml/telemetry/` |
| Floating Window Bar QML | `src/usr/share/argvus/panels/qml/floating/` |
| Morphing host and adapters | `src/usr/share/argvus/panels/qml/morphing/` |
| Control Panel QML and `qmldir` | `src/usr/share/argvus/panels/qml/control-panel/` |
| Common presentation projection | `src/usr/share/argvus/panels/sh/shared/` |
| Taskbar helpers | `src/usr/share/argvus/panels/sh/taskbar/` |
| Control Panel helpers | `src/usr/share/argvus/panels/sh/control-panel/` |
| Taskbar and Control Panel theme templates | `src/usr/share/argvus/panels/themes/{taskbar,control-panel}/` |

The taskbar default templates remain at their established system paths because
the ARGVUS Core, appearance tools, and user-copy resolver consume them. User
data remains under the existing `argvus/data/taskbar` and
`argvus/data/control-panel` locations. This preserves the configuration source
of truth rather than introducing duplicate settings trees.

## GitHub transition

The local merge preserves the original Taskbar base history and merges the
Control Panel history using an unrelated-histories merge. Original commit IDs,
authors, dates, and parent relationships remain reachable from the merge. The
old local repositories and remote URLs remain unchanged until the operator
finishes validation and manually renames the GitHub repository.

After renaming `argvus/argvus-taskbar` to `argvus/argvus-panels` in GitHub,
update the new checkout's `origin` URL, for example:

```sh
git -C de/argvus-panels remote set-url origin git@github.com:argvus/argvus-panels.git
git -C de/argvus-panels remote -v
```

Do not delete or archive either old checkout until the new remote and its
branches, tags, releases, and CI settings have been checked manually. No remote
push, tag publication, or repository settings change is part of this migration.

## Package publication order

1. Publish the `argvus-panels` package with `provides`, `conflicts`, and
   `replaces` for the two old package names.
2. Publish updated dependent packages that declare `argvus-panels` directly.
   Existing unversioned dependencies remain satisfiable through `provides`.
3. Verify the package database contains the new package and transaction test
   results before announcing the upgrade.
4. Keep the old packages available until repository metadata has propagated
   and an upgrade from a system with both packages has been exercised.

Release workflows are not run during local migration. Remote publishing must
follow the existing `argvus/packages` signing and database update policy.

## Rollback

Before release, roll back by checking out the preserved original repositories;
the source checkouts are not deleted by this task. After a package release,
publish the previous Taskbar and Control Panel packages and update dependent
package metadata to the matching versions. For a local test root, restore its
saved package database and root snapshot. Never roll back by deleting user
configuration or forcing file overwrites.

## Validation limits

Package transaction tests run only in a temporary isolated pacman root and
database. A real graphical-session test and before/after performance comparison
must use equivalent compositor, monitor, renderer, and workload settings. The
interactive-session baseline is a host snapshot and is not a comparable
post-migration benchmark by itself.
