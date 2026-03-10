#!/usr/bin/env bash
set -euo pipefail

src_dir="${1:-./exports}"
target_dir="$HOME/.local/share/code-server/User"

mkdir -p "$target_dir"

cp "$src_dir/settings.json" "$target_dir/settings.json"
cp "$src_dir/keybindings.json" "$target_dir/keybindings.json"

if [ -f "$src_dir/extensions.txt" ]; then
  while IFS= read -r ext; do
    [ -n "$ext" ] && code-server --install-extension "$ext" || true
  done < "$src_dir/extensions.txt"
fi

sudo systemctl restart code-server@$USER
