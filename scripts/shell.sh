#!/usr/bin/env bash

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/scripts/lib.sh"

log_section "OH-MY-ZSH"

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  printf "Installing ohmyzsh...\n"
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
  printf "ohmyzsh already installed, skipping.\n"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

log_section "ZSH PLUGINS"

for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  if [ ! -d "$ZSH_CUSTOM/plugins/$plugin" ]; then
    printf "Cloning %s...\n" "$plugin"
    git clone "https://github.com/zsh-users/$plugin.git" \
      "$ZSH_CUSTOM/plugins/$plugin"
  else
    printf "  [skip] %s already present\n" "$plugin"
  fi
done

log_section "DOTFILES: ZSHRC"
cp -f "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
printf "Copied zsh/.zshrc -> ~/.zshrc\n"

log_section "DOTFILES: GITCONFIG"
cp -f "$DOTFILES_DIR/.gitconfig" "$HOME/.gitconfig"
printf "Copied .gitconfig -> ~/.gitconfig\n"

log_section "DOTFILES: CONFIG"
mkdir -p "$HOME/.config"
sync_config_entries "$DOTFILES_DIR/.config" "$HOME/.config"
printf "  [install] ~/.config (all repository entries)\n"
