#!/bin/bash
############################
# setup/desktop/obsidian.sh
# Download the latest Obsidian AppImage and create a desktop entry.
#
# Installs to:   ~/apps/obsidian/
# Desktop entry: ~/.local/share/applications/obsidian.desktop
############################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/apps/obsidian"
DESKTOP_TEMPLATE="$SCRIPT_DIR/obsidian.desktop"
DESKTOP_TARGET="$HOME/.local/share/applications/obsidian.desktop"

echo "=== Obsidian Setup ==="
echo ""

# ——— Step 1: Find latest Linux AppImage release ———
# The GitHub "latest" release is sometimes a mobile-only build with no
# AppImage asset, so scan recent releases for the first x86_64 AppImage.
echo "[1/3] Fetching latest Obsidian release..."

DOWNLOAD_URL=$(curl -fsSL "https://api.github.com/repos/obsidianmd/obsidian-releases/releases?per_page=10" \
    | python3 -c "
import sys, json
for rel in json.load(sys.stdin):
    for a in rel['assets']:
        if a['name'].endswith('.AppImage') and 'arm64' not in a['name']:
            print(a['browser_download_url'])
            sys.exit(0)
")

echo "  → URL: $DOWNLOAD_URL"

# ——— Step 2: Download AppImage + extract its icon ———
echo ""
echo "[2/3] Downloading Obsidian..."

mkdir -p "$INSTALL_DIR"

if [[ -f "$INSTALL_DIR/obsidian.AppImage" ]]; then
    echo "  → Removing previous installation"
    rm -f "$INSTALL_DIR/obsidian.AppImage" "$INSTALL_DIR/obsidian.png"
fi

curl -L --progress-bar -o "$INSTALL_DIR/obsidian.AppImage" "$DOWNLOAD_URL"
chmod +x "$INSTALL_DIR/obsidian.AppImage"

TMP_EXTRACT=$(mktemp -d /tmp/obsidian-extract-XXXXXX)
trap "rm -rf '$TMP_EXTRACT'" EXIT

(
    cd "$TMP_EXTRACT"
    "$INSTALL_DIR/obsidian.AppImage" --appimage-extract usr/share/icons/hicolor/512x512/apps/obsidian.png >/dev/null
)
cp "$TMP_EXTRACT/squashfs-root/usr/share/icons/hicolor/512x512/apps/obsidian.png" "$INSTALL_DIR/obsidian.png"

echo "  → Installed to: $INSTALL_DIR"

# ——— Step 3: Desktop entry ———
echo ""
echo "[3/3] Creating desktop entry..."

mkdir -p "$(dirname "$DESKTOP_TARGET")"

sed "s/%USER%/$USER/g" "$DESKTOP_TEMPLATE" > "$DESKTOP_TARGET"

echo "  → Desktop entry: $DESKTOP_TARGET"

echo ""
echo "=== Obsidian installed ==="
echo "Run with: $INSTALL_DIR/obsidian.AppImage"
