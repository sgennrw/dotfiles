#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DOTFILES_DIR/scripts/lib.sh"

source "$DOTFILES_DIR/scripts/brew.sh"
source "$DOTFILES_DIR/scripts/shell.sh"
source "$DOTFILES_DIR/scripts/ssh.sh"
source "$DOTFILES_DIR/scripts/agents.sh"

log_section "SETUP COMPLETE"
printf "Restart your terminal for all changes to take effect.\n"
