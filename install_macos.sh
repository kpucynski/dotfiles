#!/bin/bash
set -e

here="$(pwd)"

# Install dotfiles

for file in "${here}"/dotfiles/common/* "${here}"/dotfiles/macos/*; do
  name="$(basename "$file" .md)"
  dotname=".${name}"

  if [ -e "${HOME}/${dotname}" ] && [ ! -L "${HOME}/${dotname}" ]; then
    echo "Backing up ${dotname}"
    mv "${HOME}/${dotname}" "${HOME}/${dotname}.orig"
  fi

  echo "Installing ${dotname}"
  ln -sfnv "${file#"$HOME"/}" "${HOME}/${dotname}"
done

# Install bin

mkdir -p "${HOME}/bin"

for file in "$here"/bin/*; do
  name="$(basename "$file" .md)"

  if [ -e "${HOME}/bin/${name}" ] && [ ! -L "${HOME}/bin/${name}" ]; then
    echo "Backing up ${name}"
    mv "${HOME}/bin/${name}" "${HOME}/bin/${name}.orig"
  fi

  echo "Installing ${name}"
  ln -sfnv ../"${file#"$HOME"/}" "${HOME}/bin/${name}"
done

# Homebrew bash as login shell (run ./install_brew.sh first)

if command -v brew >/dev/null; then
  brew_bash="$(brew --prefix)/bin/bash"

  if [ -x "${brew_bash}" ] && [ "${SHELL}" != "${brew_bash}" ]; then
    grep -qxF "${brew_bash}" /etc/shells || echo "${brew_bash}" | sudo tee -a /etc/shells
    chsh -s "${brew_bash}"
  fi
fi
