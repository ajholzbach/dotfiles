# Recommended tools

The tools install adds the programs below. It installs [mise](https://mise.jdx.dev/) if mise is missing, then runs [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html) for the packages and tools in [`10-dotfiles-tools.toml`](../home/dot_config/mise/conf.d/10-dotfiles-tools.toml.tmpl).

| System | Installer |
| --- | --- |
| macOS | Homebrew, installed first if Homebrew is missing. mise installs Antidote, bat, chezmoi, eza, Fish, fzf, gopls, Starship, and zoxide as Homebrew formulae, and MesloLGS Nerd Font as a cask. The setup then removes the chezmoi copy that the one-line install put in `~/.local/bin` |
| Ubuntu | apt for Fish, Git, and zsh, with Fish from the [Fish 4 PPA](https://launchpad.net/~fish-shell/+archive/ubuntu/release-4) on Ubuntu 24.04 and older. mise for bat, eza, fzf, Go, gopls, and zoxide |
| Debian | apt for Fish, Git, and zsh. mise for bat, eza, fzf, Go, gopls, and zoxide |
| Arch, CachyOS, and other Arch-based systems | pacman for Fish, Git, and zsh. mise for bat, eza, fzf, Go, gopls, and zoxide |

mise skips the entries for package managers that the system does not have, and counts formulae that Homebrew already installed. On other Linux systems, mise installs its own tools and no packages. On Intel Macs, mise skips the Homebrew formulae. The dotfiles install Starship and Antidote on these Macs instead.

After the packages, it installs Fisher and the plugins in [`fish_plugins`](../home/dot_config/fish/fish_plugins). Fisher installs the plugins in that file and removes all others. To add a plugin, add it to the file in the chezmoi source and apply.

On Linux, the setup uses `sudo` for two tasks: to add the Fish PPA and to install missing packages. Ubuntu 24.04 and older include Fish 3, which marks zoxide queries after `cd` as bad paths. On these releases, mise adds the Fish 4 PPA. The setup runs again when the mise config changes. Run `mise upgrade` on Linux or `brew upgrade` on macOS to update the command-line tools.

## Tools

| Tool | What it enables | Installation |
| --- | --- | --- |
| Fish | The primary interactive shell setup with autoloaded functions | [Official packages](https://fishshell.com/) |
| zsh | The zsh setup with Antidote plugins | Your system package manager |
| eza | `ls`, `ll`, `la`, and `lt` aliases with icons and directory grouping | [Official instructions](https://eza.rocks/) |
| bat | The configured `cat` alias and Catppuccin theme | [Official instructions](https://github.com/sharkdp/bat#installation) |
| gopls | The Go language server for Zed. On Linux, mise also installs Go to build gopls | [Official instructions](https://go.dev/gopls/) |
| zoxide | Directory navigation based on command history | [Official instructions](https://github.com/ajeetdsouza/zoxide#installation) |
| Fisher | The tracked Fish plugins | [Official instructions](https://github.com/jorgebucaran/fisher#installation) |
| fzf | Fuzzy completion and shell key bindings | [Official instructions](https://github.com/junegunn/fzf#installation) |
| mise | Development tool versions and shell activation | [Official instructions](https://mise.jdx.dev/installing-mise.html) |

On other systems, install the tools manually. After installing Fisher, sync the tracked plugin list with:

```fish
fisher update
```

## After installation

To use Fish as the login shell, first confirm that `/etc/shells` lists its path, then run:

```sh
chsh -s "$(command -v fish)"
```

Xonsh is optional. To install it in a managed Python environment with uv, run:

```sh
uv tool install --managed-python 'xonsh[full]' \
  --with-requirements ~/.config/xonsh/tool-requirements.txt
```

Add `--reinstall` to rebuild it after editing `tool-requirements.txt`. With Fish installed, Xonsh gets its completions from Fish.
