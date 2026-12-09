# Install

## Linux and macOS

To use the one-line install, you need [curl](https://curl.se/download.html). If zsh is present and Antidote is missing, you also need [Git](https://git-scm.com/downloads). The tools install adds Git on Linux.

The one-line install puts the chezmoi binary in `~/.local/bin`. Then chezmoi clones this repository and applies it. Choose one:

```sh
# Dotfiles and recommended tools
sh -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://get.chezmoi.io/lb)" -- init --apply ajholzbach

# Dotfiles only
sh -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://get.chezmoi.io/lb)" -- init --apply --promptBool tools=false ajholzbach
```

chezmoi saves the choice in `~/.config/chezmoi/chezmoi.toml`, and a later `chezmoi init` keeps it.

Both installs add MesloLGS Nerd Font. On macOS, the tools install uses the Homebrew cask `font-meslo-lg-nerd-font`. Otherwise the font goes to `~/Library/Fonts` on macOS and to `~/.local/share/fonts` on Linux.

To review the changes before applying them:

```sh
sh -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://get.chezmoi.io/lb)" -- init ajholzbach
~/.local/bin/chezmoi diff
~/.local/bin/chezmoi apply
```

You can also use Homebrew:

```sh
brew install chezmoi
chezmoi init --apply ajholzbach
```

## Clone over SSH

chezmoi clones this repository over HTTPS. A push over HTTPS needs a GitHub token. On a device that pushes to GitHub over SSH, add `--ssh` to the `init` command:

```sh
sh -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://get.chezmoi.io/lb)" -- init --apply --ssh ajholzbach
```

To make an existing install fetch and push over SSH, set the URL of the `origin` remote:

```sh
chezmoi git -- remote set-url origin git@github.com:ajholzbach/dotfiles.git
```

## Change the install type

```sh
chezmoi init --apply --promptBool tools=false
```

Use `=true` to add the tools. A change back to `tools=false` does not remove the installed tools.

`chezmoi init` rewrites `~/.config/chezmoi/chezmoi.toml`. It keeps the `tools` answer and the `kube` data, and it drops all other values.

## Windows

Install chezmoi for the current user, refresh the process path, and apply:

```powershell
winget install --id twpayne.chezmoi --exact --scope user --installer-type portable
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + [IO.Path]::PathSeparator + [Environment]::GetEnvironmentVariable('Path', 'User')
chezmoi init --apply ajholzbach
```

Windows does not get the tools install. The setup installs Starship through WinGet with Scoop as a fallback. It loads the shared PowerShell profile from PowerShell 7 and Windows PowerShell. Install [MesloLGS Nerd Font](https://www.nerdfonts.com/font-downloads) manually.
