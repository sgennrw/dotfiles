#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DOTFILES_DIR/scripts/lib.sh"

printf "\033[1m=== SYNCING DOTFILES ===\033[0m\n\n"

if [ ! -t 0 ] || [ ! -t 1 ]; then
  printf "[ERROR] sync.sh must be run manually from an interactive terminal.\n" >&2
  exit 1
fi

groups=()
selected() { [[ " ${groups[*]} " == *" $1 "* ]]; }

select_sync_groups() {
  local selection
  local choice
  local -a choices

  while true; do
    printf '%s\n' "Select what to sync (space-separated):" \
      "  1) ~/.gitconfig" \
      "  2) ~/.config (except Git-ignored files)" \
      "  a) all" \
      "  q) abort"
    read -r -p "Selection: " selection

    case "$selection" in
      q)
        printf '%s\n' "[ABORTED] No files were copied."
        exit 1
        ;;
      a) selection="1 2" ;;
    esac

    choices=()
    read -r -a choices <<< "$selection"
    if [ "${#choices[@]}" -eq 0 ]; then
      printf '%s\n\n' "[ERROR] Select at least one sync group."
      continue
    fi

    groups=()
    for choice in "${choices[@]}"; do
      case "$choice" in
        [1-2]) ;;
        *)
          printf '[ERROR] Unknown selection: %s\n\n' "$choice"
          continue 2
          ;;
      esac
      if selected "$choice"; then
        printf '[ERROR] Duplicate selection: %s\n\n' "$choice"
        continue 2
      fi
      groups+=("$choice")
    done
    return
  done
}

select_sync_groups

printf '%s' "Selected:"
selected 1 && printf ' ~/.gitconfig'
selected 2 && printf ' ~/.config'
printf '\n'

read -r -p "Type sync to copy the selected files into this repository: " confirmation
if [ "$confirmation" != "sync" ]; then
  printf "[ABORTED] No files were copied.\n"
  exit 1
fi

if selected 1 && [ ! -f "$HOME/.gitconfig" ]; then
  printf "[ERROR] required source file is missing: %s\n" "$HOME/.gitconfig" >&2
  exit 1
fi

if selected 2 && [ -f "$HOME/.config/fish/config.fish" ]; then
  if grep -Eq '^[[:space:]]*((export|set[[:space:]]+-[[:alpha:]]*x[[:alpha:]]*)[[:space:]]+)?[[:upper:]_][[:upper:][:digit:]_]*(TOKEN|API_KEY|SECRET|PASSWORD)[[:upper:][:digit:]_]*([[:space:]]+|=)' "$HOME/.config/fish/config.fish"; then
    printf "[ERROR] ~/.config/fish/config.fish contains a credential assignment; move it to local secret management before syncing.\n" >&2
    exit 1
  fi
fi

# --- .gitconfig ---
if selected 1; then
  copy_managed_file "$HOME/.gitconfig" "$DOTFILES_DIR/.gitconfig"
  printf "  [sync] ~/.gitconfig\n"
fi

# --- .config ---
if selected 2; then
  sync_config_entries "$HOME/.config" "$DOTFILES_DIR/.config"
  printf "  [sync] ~/.config (except Git-ignored files)\n"
fi

# --- show what changed ---
log_section "CHANGES"
git -C "$DOTFILES_DIR" --no-pager diff --stat
git -C "$DOTFILES_DIR" --no-pager status --short

printf "\nReview with: git diff\n"
printf "Then commit: git add -A && git commit -m \"chore: sync dotfiles\"\n"
