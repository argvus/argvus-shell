# Arch packaging layout

The local and remote PKGBUILDs create the same `argvus-panels` package:

| Path | Purpose | Source |
| --- | --- | --- |
| `local/PKGBUILD` | Local build and transaction tests | Deterministic working-tree archive |
| `remote/PKGBUILD` | Release workflow | Versioned GitHub tag archive |

Both use `common/functions.sh` for source normalization, payload checks, and
package installation. The local build calculates a real checksum. The remote
release workflow regenerates and verifies the archive checksum before
packaging.

Keep generated archives, checksums, `src/`, `pkg/`, and package files out of
Git. Run `make validate && make build` before release preparation.
