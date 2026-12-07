#!/usr/bin/env bash
# FutureToneGRUB installer (run it from Linux, not Windows)
#
# Usage:
#   sudo ./install.sh            install the theme
#   sudo ./install.sh --remove   uninstall it
#
# The artwork (diva-grub-bars.png, loading-screen.png) is not in the git repo.
# Download it from the Releases page and put it next to this script first.

set -euo pipefail

THEME_NAME="FutureToneGRUB"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GRUB_DEFAULT="/etc/default/grub"
RELEASES="https://github.com/Orwyui/FutureToneGRUB/releases"

# --- Must run as root ---
if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo ./install.sh"
  exit 1
fi

# --- Find the GRUB directory (Debian/Parrot/Ubuntu use grub, Fedora/openSUSE use grub2) ---
if [[ -d /boot/grub ]]; then
  GRUB_DIR="/boot/grub"
elif [[ -d /boot/grub2 ]]; then
  GRUB_DIR="/boot/grub2"
else
  echo "Could not find /boot/grub or /boot/grub2. Is GRUB installed?"
  exit 1
fi

THEME_DIR="$GRUB_DIR/themes/$THEME_NAME"

# --- Regenerate grub.cfg with whatever tool this distro has ---
update_grub_cfg() {
  echo "Updating GRUB configuration..."
  if command -v update-grub >/dev/null 2>&1; then
    update-grub
  elif command -v grub-mkconfig >/dev/null 2>&1; then
    grub-mkconfig -o "$GRUB_DIR/grub.cfg"
  elif command -v grub2-mkconfig >/dev/null 2>&1; then
    grub2-mkconfig -o "$GRUB_DIR/grub.cfg"
  else
    echo "Could not find update-grub or grub-mkconfig. Update GRUB manually."
    exit 1
  fi
}

# --- Set or replace one KEY="value" line in /etc/default/grub ---
set_grub_option() {
  local key="$1" value="$2"
  if grep -q "^$key=" "$GRUB_DEFAULT"; then
    sed -i "s|^$key=.*|$key=\"$value\"|" "$GRUB_DEFAULT"
  else
    echo "$key=\"$value\"" >> "$GRUB_DEFAULT"
  fi
}

# --- Uninstall ---
if [[ "${1:-}" == "--remove" ]]; then
  echo "Removing $THEME_NAME..."
  cp "$GRUB_DEFAULT" "$GRUB_DEFAULT.bak"
  rm -rf "$THEME_DIR"
  # Only remove settings that point to THIS theme, so other themes are left alone
  sed -i "\|^GRUB_THEME=.*themes/$THEME_NAME/|d" "$GRUB_DEFAULT"
  sed -i "\|^GRUB_BACKGROUND=.*themes/$THEME_NAME/|d" "$GRUB_DEFAULT"
  update_grub_cfg
  echo "Done. $THEME_NAME was removed."
  exit 0
fi

# --- Check every file the theme needs is next to this script ---
missing=0
for f in theme.txt diva-grub-bars.png loading-screen.png RenogareRegular20.pf2 \
         divasel_c.png terminal_box_c.png; do
  if [[ ! -f "$SRC_DIR/$f" ]]; then
    echo "Missing: $f"
    missing=1
  fi
done
if (( missing )); then
  echo
  echo "The artwork is not in the git repo. Download the release archive from:"
  echo "  $RELEASES"
  echo "and put the missing files in $SRC_DIR, then run this script again."
  exit 1
fi

# --- Copy the theme (only the files GRUB uses) ---
echo "Installing $THEME_NAME to $THEME_DIR..."
mkdir -p "$THEME_DIR"
cp "$SRC_DIR"/theme.txt "$SRC_DIR"/*.pf2 "$THEME_DIR/"
cp "$SRC_DIR"/diva-grub-bars.png "$SRC_DIR"/loading-screen*.png "$THEME_DIR/"
cp "$SRC_DIR"/divasel_*.png "$SRC_DIR"/terminal_box_*.png "$THEME_DIR/"

# --- Back up /etc/default/grub, then point GRUB at the theme ---
cp "$GRUB_DEFAULT" "$GRUB_DEFAULT.bak"
echo "Backup saved to $GRUB_DEFAULT.bak"

set_grub_option GRUB_THEME      "$THEME_DIR/theme.txt"
set_grub_option GRUB_BACKGROUND "$THEME_DIR/loading-screen.png"
set_grub_option GRUB_GFXMODE    "1920x1080"

# A text-only console output stops themes from showing, so disable it
sed -i 's/^\(GRUB_TERMINAL_OUTPUT=.*console.*\)/#\1/' "$GRUB_DEFAULT"
sed -i 's/^\(GRUB_TERMINAL=.*console.*\)/#\1/' "$GRUB_DEFAULT"

update_grub_cfg

echo "Done! Reboot to see $THEME_NAME."
