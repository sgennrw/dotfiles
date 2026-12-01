#!/usr/bin/env bash

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/scripts/lib.sh"

log_section "HOMEBREW"

if ! command -v brew &>/dev/null; then
  printf "Installing Homebrew...\n"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install.sh)"
else
  printf "Homebrew already installed, skipping.\n"
fi

log_section "BREW PACKAGES"

CASKS=(
  raycast
  obsidian
  zed
  karabiner-elements
  dbeaver-community
  colemak-dh
  libracoder/kiri/kiri
  ghostty
)

FORMULAE=(
  neovim
  node
  bat
  git-delta
  fzf
  lazygit
  pyenv
  pnpm
  bun
  n
  rust
  docker
  docker-compose
)

brew_install() {
  local kind="$1"
  local pkg="$2"
  local check_name="${3:-$pkg}"

  if [ "$kind" = "cask" ]; then
    if brew list --cask "$check_name" &>/dev/null; then
      printf "  [skip] %s already installed\n" "$check_name"
    else
      printf "  [install] %s\n" "$pkg"
      brew install --cask "$pkg"
    fi
  else
    if brew list "$check_name" &>/dev/null; then
      printf "  [skip] %s already installed\n" "$check_name"
    else
      printf "  [install] %s\n" "$pkg"
      brew install "$pkg"
    fi
  fi
}

printf "Installing cask apps...\n"
for cask in "${CASKS[@]}"; do
  brew_install cask "$cask"
done

printf "Installing formulae...\n"
for formula in "${FORMULAE[@]}"; do
  brew_install formula "$formula"
done

printf "Installing lazydocker tap...\n"
brew_install formula "jesseduffield/lazydocker/lazydocker" "lazydocker"
