#!/bin/bash
set -euo pipefail

# Intel Mac variant of install_brew.sh, using the limited Brewfile.intel.
# Then run ./install_macos.sh and ./install_vim.sh as usual.

cd "$(dirname "$0")"
here="$(pwd)"

if [ "$(uname -m)" != "x86_64" ]; then
  echo "This script is for Intel Macs, use ./install_brew.sh" >&2
  exit 1
fi

# Intel Homebrew needs the Command Line Tools, even for casks and bottles
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "Re-run this script once the Command Line Tools are installed" >&2
  exit 1
fi

if [ ! -x /usr/local/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/usr/local/bin/brew shellenv)"

brew update
brew bundle --file=Brewfile.intel
brew cleanup

# git-delta (Rust) is not in Brewfile.intel, so git falls back to less
ln -sfnv "${here#"$HOME"/}/dotfiles/macos-intel/gitconfig-local" "${HOME}/.gitconfig-local"
