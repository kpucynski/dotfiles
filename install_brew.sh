#!/bin/sh
set -e

cd "$(dirname "$0")"

brew update
brew bundle --file=Brewfile
brew upgrade
brew cleanup
