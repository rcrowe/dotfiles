#!/usr/bin/env bash
# Sets up this Mac from the dotfiles repo. Safe to re-run.
#   ./install.sh             everything
#   ./install.sh --skip-defaults  skip system settings in defaults.sh (no sudo prompt)
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "macOS only" >&2
  exit 1
fi

# Symlink $1 (in the repo) to $2. Backs up a real file or directory instead of deleting it.
link() {
  local src="$DOTFILES/$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    return
  fi
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    mv "$dst" "$dst.backup-$(date +%Y%m%d%H%M%S)"
    echo "> backed up $dst"
  fi
  ln -sfn "$src" "$dst"
  echo "> linked $dst"
}

echo "Homebrew..."
if ! command -v brew >/dev/null && [[ ! -x /opt/homebrew/bin/brew ]]; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
brew update

# Homebrew only loads third-party taps you trust; keep in sync with the Brewfile's taps
brew trust --quiet --tap abue-ammar/tinycast ampcode/tap

# Rex installed from its website: let Homebrew take over the existing app
if [[ -d /Applications/Rex.app ]] && ! brew list --cask rex-app &>/dev/null; then
  brew install --cask --adopt rex-app ||
    echo "! Could not adopt Rex.app. Quit Rex, move /Applications/Rex.app to the Trash, and re-run." >&2
fi

brew bundle --file="$DOTFILES/Brewfile"

echo "Oh My Zsh..."
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/HEAD/tools/install.sh)"
fi

echo "Linking config..."
link zsh/zshrc      "$HOME/.zshrc"
link .editorconfig  "$HOME/.editorconfig"
link config/git     "$HOME/.config/git"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
link config/ssh/config "$HOME/.ssh/config"

mkdir -p "$HOME/code/rcrowe" "$HOME/code/work"

if [[ "${1:-}" != "--skip-defaults" ]]; then
  "$DOTFILES/defaults.sh"
fi

echo "Done. Open a new terminal to load the shell config."
