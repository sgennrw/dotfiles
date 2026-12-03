#!/usr/bin/env bash

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/scripts/lib.sh"

log_section "DOTFILES: GITCONFIG"
copy_managed_file "$DOTFILES_DIR/.gitconfig" "$HOME/.gitconfig" install
printf "Copied .gitconfig -> ~/.gitconfig\n"

log_section "DOTFILES: CONFIG"
mkdir -p "$HOME/.config"
sync_config_entries "$DOTFILES_DIR/.config" "$HOME/.config" install
printf "  [install] ~/.config (except Git-ignored files)\n"

log_section "DEFAULT SHELL: FISH"
if fish_bin="$(command -v fish 2>/dev/null)"; then
  printf "Fish installed at %s\n" "$fish_bin"
  printf "To set fish as your default shell, run:\n"
  printf "  grep -qxF '%s' /etc/shells || echo '%s' | sudo tee -a /etc/shells\n" "$fish_bin" "$fish_bin"
  printf "  chsh -s '%s'\n" "$fish_bin"
else
  printf "Fish not found on PATH; restart your terminal or check Homebrew installation.\n"
fi
