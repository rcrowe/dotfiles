# dotfiles

macOS only. Homebrew installs everything; mise is there for projects that pin tool versions.

## Install

```sh
git clone https://github.com/rcrowe/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
COMPUTER_NAME=rcrowe-laptop ./install.sh   # COMPUTER_NAME is optional
```

Safe to re-run. Existing files that would be replaced by a symlink are moved to `<file>.backup-<timestamp>`. `./install.sh --skip-defaults` skips the system settings in `defaults.sh` (Dock, Finder, screenshots, …) and their sudo prompt. Run `./defaults.sh` on its own to apply just those.

| Repo | Linked to |
|---|---|
| `zsh/zshrc` | `~/.zshrc` |
| `config/git/` | `~/.config/git/` |
| `config/ssh/config` | `~/.ssh/config` |
| `.editorconfig` | `~/.editorconfig` |

Machine-only settings go in `~/.zshrc.local` and `~/.gitconfig.local`.

## SSH and commit signing

The SSH key lives in 1Password; git uses it for GitHub (all `https://github.com/` URLs are rewritten to SSH) and to sign commits and tags. Before the first install:

1. 1Password › Settings › Developer › **Use the SSH Agent**
2. Add the public key from `config/git/config` to [GitHub](https://github.com/settings/keys) as both an Authentication and a Signing key

Clone this repo over HTTPS the first time; the rewrite applies once `install.sh` has linked the git config.

## Shell history

[Atuin](https://atuin.sh) syncs shell history across machines (Ctrl+R to search). Log in once per machine:

```sh
atuin login -u nobby.crowe@gmail.com
atuin sync
```

## Update

`update` upgrades Homebrew packages and apps, then Oh My Zsh.
