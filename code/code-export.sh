#!/usr/bin/env bash
set -euo pipefail

out_dir="${1:-./exports}"
mkdir -p "$out_dir"

code --list-extensions > "$out_dir/extensions.txt"
cp ~/.config/Code/User/settings.json "$out_dir/settings.json"

if [ -f ~/.config/Code/User/keybindings.json ]; then
  cp ~/.config/Code/User/keybindings.json "$out_dir/keybindings.json"
elif [ -f ~/.config/Code/User/sync/keybindings/lastSynckeybindings.json ]; then
  jq -r '.syncData.content | fromjson | (.all // .linux // .mac // .windows // "[]")' \
    ~/.config/Code/User/sync/keybindings/lastSynckeybindings.json \
    | sed '/^\/\//d' > "$out_dir/keybindings.json"
else
  echo '[]' > "$out_dir/keybindings.json"
fi

