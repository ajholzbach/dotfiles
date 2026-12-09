# Tests

Docker suites install the dotfiles on a fresh system, apply them again, and uninstall them. [GitHub Actions](../.github/workflows/test.yml) runs every suite on each push and pull request, and weekly. It also runs [`macos-test.sh`](macos-test.sh) on a real macOS runner. That test changes the real home directory. It does not run unless `CI=true`.

## Run

Requires Docker and network access. On ARM hosts, the Arch and PowerShell suites need amd64 emulation, which Docker Desktop and OrbStack provide.

```sh
./tests/test.sh              # every suite
./tests/test.sh minimal      # one suite
```

| Suite | Base | Covers |
| --- | --- | --- |
| `minimal` | Ubuntu 24.04 | Bash and Starship on a system without sudo or optional tools |
| `ubuntu` | Ubuntu 24.04 | Every optional shell and tool, Antidote, and the Fish theme |
| `arch` | Arch Linux | The `ubuntu` checks on Arch |
| `tools-ubuntu` | Ubuntu 24.04 | The tools install with `mise bootstrap` and apt |
| `tools-arch` | Arch Linux | The tools install with `mise bootstrap` and pacman |
| `powershell` | PowerShell on Ubuntu 24.04 | The Windows scripts against mocks of WinGet and Scoop |

Each Linux suite makes three checks. The restore point captures the original files. A second apply leaves all files unchanged. Uninstall restores the originals.

## Rules

- Every script in `home/.chezmoiscripts/` needs an entry in [`script-coverage.tsv`](script-coverage.tsv). The runner fails before it builds an image when one is missing.
- The runner mounts a copy of the tracked and new files at `/dotfiles`. The containers cannot write to this copy. It does not mount `.git`, ignored files, or `local-env` files, and it does not forward credentials into a container.
- The suites use the latest chezmoi, Starship, Antidote, mise, and Fisher releases. Rerun a suite once to rule out a network failure.

## Prose lint

[Vale](https://vale.sh/) lints Markdown and code comments with the rules in [`.vale.ini`](../.vale.ini), and the dotfiles install does not need it.

```sh
mise install
mise exec -- vale sync
mise run vale
```

Fix the prose that Vale reports. Add product names to [`accept.txt`](../styles/config/vocabularies/Dotfiles/accept.txt).
