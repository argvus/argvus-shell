# ARGVUS Shell

ARGVUS Shell — A keyboard-first desktop shell built with Quickshell for the ARGVUS Desktop Environment.

ARGVUS Shell is the Quickshell project for the ARGVUS Desktop Environment's surfaces:
ARGVUS Taskbar, ARGVUS Telemetry, ARGVUS Control Panel, and ARGVUS Dock. Morphing Tooltips host the embedded surfaces in the shared shell.

The shell uses one Quickshell process. Each surface retains its own activation
and presentation behavior. The Dock groups running applications and preserves
pinned applications in user-defined order. It is always presented in Floating
Windows; in Tile Windows it is presented only when **Show in Tile Windows** is
enabled (`argvus config set /dock/tile_mode true`). Press **Super+Alt+D** to
reveal and focus it, or open **Control Center → Desktop Style → Dock** to
configure it.

## Build and validate

On Arch Linux or a compatible distribution:

```sh
make validate
make lint
make test
make build
```

Local builds package the checked-out source and do not require the GitHub
repository to exist. Build artifacts are written under `build/`.

See [DEVELOPMENT.md](DEVELOPMENT.md) for the module structure, tests,
packaging, and release workflow. Architecture and migration notes are in
[docs/architecture/](docs/architecture/) and [docs/migration/](docs/migration/).

## Contributing and policies

- [Contributing](https://github.com/argvus/.github/blob/main/CONTRIBUTING.md)
- [Security](https://github.com/argvus/.github/blob/main/SECURITY.md)
- [Code of Conduct](https://github.com/argvus/.github/blob/main/policies/CODE_OF_CONDUCT.md)
- [AI usage policy](https://github.com/argvus/.github/blob/main/policies/IA_USAGE.md)

## License and credits

SPDX: `GPL-3.0-only`. See [LICENSE](LICENSE) and [AUTHORS.md](AUTHORS.md).
