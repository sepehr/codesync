#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 user@server"
  exit 1
fi

TARGET="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXPORT_DIR="$SCRIPT_DIR/exports"

SETTINGS="$EXPORT_DIR/settings.json"
KEYBINDINGS="$EXPORT_DIR/keybindings.json"
EXTENSIONS="$EXPORT_DIR/extensions.txt"

if [ ! -d "$EXPORT_DIR" ]; then
  echo "exports/ directory not found"
  exit 1
fi

echo "Syncing VS Code configuration to $TARGET"

echo "Uploading exported files..."
scp "$SETTINGS" "$TARGET:~/settings.json"
scp "$KEYBINDINGS" "$TARGET:~/keybindings.json"
scp "$EXTENSIONS" "$TARGET:~/extensions.txt"

echo "Applying configuration remotely..."

ssh "$TARGET" <<'EOF'
set -euo pipefail

TARGET_DIR="$HOME/.local/share/code-server/User"

mkdir -p "$TARGET_DIR"

mv ~/settings.json "$TARGET_DIR/settings.json"
mv ~/keybindings.json "$TARGET_DIR/keybindings.json"

if [ -f ~/extensions.txt ]; then
  while IFS= read -r ext; do
    [ -n "$ext" ] && code-server --install-extension "$ext" || true
  done < ~/extensions.txt
  rm ~/extensions.txt
fi

sudo systemctl restart code-server@$USER

echo "code-server configuration updated"
EOF

echo "Sync completed successfully."

