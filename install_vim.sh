#!/bin/bash
set -euo pipefail

# Install MacVim (macOS) and the Vim plugins listed in ~/.vimrc.
# Run after install_macos.sh / install_ubuntu.sh, which link ~/.vim and ~/.vimrc.
# Safe to re-run: it updates Vundle and all plugins.

bundle_dir="${HOME}/.vim/bundle"

if [[ "$OSTYPE" == darwin* ]]; then
  if ! command -v brew >/dev/null; then
    echo "Homebrew not found, run ./install_brew.sh first" >&2
    exit 1
  fi
  # Intel Macs get the prebuilt macvim-app cask from Brewfile.intel instead
  brew list --formula macvim >/dev/null 2>&1 \
    || brew list --cask macvim-app >/dev/null 2>&1 \
    || brew install macvim
  vim_bin="$(brew --prefix)/bin/vim"
else
  vim_bin="vim"
fi

# Vundle

mkdir -p "${bundle_dir}"

if [ -d "${bundle_dir}/Vundle.vim/.git" ]; then
  git -C "${bundle_dir}/Vundle.vim" pull --ff-only --quiet
else
  git clone --quiet https://github.com/VundleVim/Vundle.vim.git "${bundle_dir}/Vundle.vim"
fi

# Plugins
# Silent Ex mode, so errors from plugins that are not installed yet (colorscheme,
# airline) don't stop at "Press ENTER"; the check below catches real failures.

"${vim_bin}" -E -s -u "${HOME}/.vimrc" +PluginInstall! +qall >/dev/null || true

missing=0
while read -r repo; do
  if [ ! -d "${bundle_dir}/${repo##*/}" ]; then
    echo "Plugin not installed: ${repo}" >&2
    missing=1
  fi
done < <(sed -nE "s/^Plugin '([^']+)'.*/\1/p" "${HOME}/.vimrc")
[ "${missing}" -eq 0 ]

# markdown-preview.nvim ships its preview server as a separate download.
# mkdp#util#install() runs it in a Vim terminal that +qall would kill, so call
# the installer directly with the version the plugin expects.

mkdp_dir="${bundle_dir}/markdown-preview.nvim"
if [ -d "${mkdp_dir}" ]; then
  mkdp_version="$(sed -nE 's/.*"version": *"([^"]+)".*/\1/p' "${mkdp_dir}/package.json")"
  "${mkdp_dir}/app/install.sh" "v${mkdp_version}" >/dev/null
fi

# YouCompleteMe is only enabled in the Ubuntu vimrc

if [[ "$OSTYPE" == linux-gnu* ]] && [ -d "${bundle_dir}/YouCompleteMe" ]; then
  sudo apt install -y build-essential cmake python3-dev
  cd "${bundle_dir}/YouCompleteMe"
  python3 install.py --clangd-completer
fi

echo "Vim plugins installed in ${bundle_dir}"
