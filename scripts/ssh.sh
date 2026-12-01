#!/usr/bin/env bash

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/scripts/lib.sh"

log_section "SSH KEYS"

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

ensure_key() {
  local key_path="$1"
  local comment="$2"

  if [ ! -f "$key_path" ]; then
    printf "Generating %s SSH key...\n" "$comment"
    ssh-keygen -t ed25519 -C "$comment" -f "$key_path" -N ""
  elif [ ! -f "$key_path.pub" ]; then
    printf "Recreating missing %s public key...\n" "$comment"
    ssh-keygen -y -f "$key_path" > "$key_path.pub"
    chmod 644 "$key_path.pub"
  else
    printf "  [skip] %s key already exists\n" "$comment"
  fi
}

ensure_ssh_host() {
  local host="$1"
  local identity_file="$2"
  local comment="$3"

  if ! grep -q "^Host ${host}$" "$SSH_CONFIG" 2>/dev/null; then
    cat >> "$SSH_CONFIG" <<EOF

# $comment
Host $host
  HostName github.com
  User git
  IdentityFile $identity_file
  IdentitiesOnly yes
EOF
    printf "  [added] %s block\n" "$host"
  else
    printf "  [skip] %s already in ~/.ssh/config\n" "$host"
  fi
}

ensure_key "$HOME/.ssh/id_ed25519_labs" "sgennrw (labs)"
ensure_key "$HOME/.ssh/id_ed25519_workspaces" "workspaces"

log_section "SSH CONFIG"
SSH_CONFIG="$HOME/.ssh/config"

ensure_ssh_host "github.com-labs" "~/.ssh/id_ed25519_labs" "labs (sgennrw)"
ensure_ssh_host "github.com-workspaces" "~/.ssh/id_ed25519_workspaces" "workspaces (company account)"

chmod 600 "$SSH_CONFIG"

log_section "ADD TO GITHUB"
printf "\n[labs] https://github.com/settings/keys\n"
cat "$HOME/.ssh/id_ed25519_labs.pub"
printf "\n[workspaces] add to company GitHub account\n"
cat "$HOME/.ssh/id_ed25519_workspaces.pub"
