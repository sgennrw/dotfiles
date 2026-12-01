#!/usr/bin/env bash

log_section() {
  printf "\n\033[1m=== %s ===\033[0m\n" "$1"
}

sync_directory() {
  local source_dir="$1"
  local destination_dir="$2"

  if ! command -v rsync >/dev/null 2>&1; then
    printf "[ERROR] rsync is required to synchronize %s\n" "$source_dir" >&2
    return 1
  fi

  mkdir -p "$destination_dir"
  rsync -a --delete "$source_dir/" "$destination_dir/"
}

sync_config_entries() {
  local source_root="$1"
  local destination_root="$2"

  mkdir -p "$destination_root"
  (
    shopt -s nullglob dotglob
    local source_path entry_name
    for source_path in "$source_root"/*; do
      entry_name="$(basename "$source_path")"
      if [ -d "$source_path" ]; then
        sync_directory "$source_path" "$destination_root/$entry_name"
      else
        cp -f "$source_path" "$destination_root/$entry_name"
      fi
    done
  )
}
