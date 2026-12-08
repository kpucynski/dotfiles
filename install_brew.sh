#!/bin/sh
set -e

cd "$(dirname "$0")"

if [ "$(uname -m)" = "x86_64" ]; then
  echo "Intel Mac: the full Brewfile builds from source for hours, use ./install_brew_intel.sh" >&2
  exit 1
fi

brew update
brew bundle --file=Brewfile
brew upgrade
brew cleanup
