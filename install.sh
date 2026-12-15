#!/usr/bin/env bash
# FutureToneGRUB installer (run it from Linux, not Windows)
#
# Usage:
#   sudo ./install.sh                  install the theme
#   sudo ./install.sh --timeout 15     install and wait 15 seconds in the menu
#                                      (-1 = wait until you press a key)
#   sudo ./install.sh --remove         uninstall it
#
#
# Download FutureToneGRUB-complete.tar.gz from the Releases page (NOT "Source
# code"), extract it, and run this script from the extracted folder.

set -euo pipefail

THEME_NAME="FutureToneGRUB"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GRUB_DEFAULT="/etc/default/grub"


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
  elif grep -q "^#$key=" "$GRUB_DEFAULT"; then
    sed -i "s|^#$key=.*|$key=\"$value\"|" "$GRUB_DEFAULT"
  else
    echo "$key=\"$value\"" >> "$GRUB_DEFAULT"
  fi
}


# --- Read options ---
MODE="install"; TIMEOUT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --remove) MODE="remove" ;;
    --timeout)
      [[ ${2:-} =~ ^-?[0-9]+$ ]] || { echo "--timeout needs a number, e.g. --timeout 15"; exit 1; }
      TIMEOUT="$2"; shift ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $1 (try --help)"; exit 1 ;;
  esac
  shift
done

HOOK="/etc/grub.d/06_futuretone_background"

# --- Uninstall ---
if [[ "$MODE" == "remove" ]]; then
  echo "Removing $THEME_NAME..."
  cp "$GRUB_DEFAULT" "$GRUB_DEFAULT.bak"
  rm -rf "$THEME_DIR"
  rm -f "$HOOK"
  # Only remove settings that point to THIS theme, so other themes are left alone
  sed -i "\|^GRUB_THEME=.*themes/$THEME_NAME/|d" "$GRUB_DEFAULT"
  sed -i "\|^GRUB_BACKGROUND=.*themes/$THEME_NAME/|d" "$GRUB_DEFAULT"
  update_grub_cfg
  echo "Done. $THEME_NAME was removed."
  exit 0
fi

# --- Check every file the theme needs is next to this script ---
missing=0
for f in theme.txt previews/menu-bars.png previews/loading-1.png \
         RenogareRegular20.pf2 divasel_c.png terminal_box_c.png; do
  if [[ ! -f "$SRC_DIR/$f" ]]; then
    echo "Missing: $f"
    missing=1
  fi
done
if (( missing )); then
  echo "Please make sure you cloned the full repository before running ./install.sh."
  exit 1
fi

# --- Copy the theme (only the files GRUB uses) ---
echo "Installing $THEME_NAME to $THEME_DIR..."
mkdir -p "$THEME_DIR"
cp "$SRC_DIR"/theme.txt "$SRC_DIR"/*.pf2 "$THEME_DIR/"
cp "$SRC_DIR"/previews/menu-bars.png "$THEME_DIR/menu-bars.png"
cp "$SRC_DIR"/previews/loading-1.png "$THEME_DIR/loading-screen.png"
if [[ -f "$SRC_DIR/previews/loading-2.png" ]]; then
  cp "$SRC_DIR"/previews/loading-2.png "$THEME_DIR/loading-screen-2.png"
fi
cp "$SRC_DIR"/windows-background.sh "$THEME_DIR/" 2>/dev/null || true
cp "$SRC_DIR"/divasel_*.png "$SRC_DIR"/terminal_box_*.png "$THEME_DIR/"

# --- Back up /etc/default/grub, then point GRUB at the theme ---
cp "$GRUB_DEFAULT" "$GRUB_DEFAULT.bak"
echo "Backup saved to $GRUB_DEFAULT.bak"

set_grub_option GRUB_THEME      "$THEME_DIR/theme.txt"
set_grub_option GRUB_BACKGROUND "$THEME_DIR/loading-screen.png"
set_grub_option GRUB_GFXMODE    "1920x1080"

# Menu waiting time (only changed if you pass --timeout)
if [[ -n "$TIMEOUT" ]]; then
  if grep -q '^GRUB_TIMEOUT=' "$GRUB_DEFAULT"; then
    sed -i "s|^GRUB_TIMEOUT=.*|GRUB_TIMEOUT=$TIMEOUT|" "$GRUB_DEFAULT"
  else
    echo "GRUB_TIMEOUT=$TIMEOUT" >> "$GRUB_DEFAULT"
  fi
  # a hidden menu would skip the wait completely
  sed -i 's/^GRUB_TIMEOUT_STYLE=hidden/GRUB_TIMEOUT_STYLE=menu/' "$GRUB_DEFAULT"
fi

# --- Important ---
# Plain GRUB (Fedora, Arch...) ignores GRUB_BACKGROUND when a theme is set, so the
# NOW LOADING screen would never appear. Debian-based systems already handle it
# (05_debian_theme); everywhere else we add a tiny script that does it.
if [[ ! -f /etc/grub.d/05_debian_theme ]]; then
  echo "Adding $HOOK (shows the NOW LOADING screen)"
  cat > "$HOOK" <<'HOOKEOF'
#!/bin/sh
# Installed by FutureToneGRUB. Remove with: sudo ./install.sh --remove
set -e
IMG="__IMG__"
[ -f "$IMG" ] || exit 0
REL="$IMG"
for t in grub2-mkrelpath grub-mkrelpath; do
  if command -v "$t" >/dev/null 2>&1; then REL="$("$t" "$IMG")"; break; fi
done
cat << EOF
insmod png
insmod gfxterm_background
background_image -m stretch "(\$root)${REL}"
EOF
HOOKEOF
  sed -i "s|__IMG__|$THEME_DIR/loading-screen.png|" "$HOOK"
  chmod +x "$HOOK"
fi

# --- Fedora UEFI fix ---
# Fedora's EFI GRUB does not copy x86_64-efi modules into /boot/grub2/
# so gfxterm_background.mod is missing when drawing the NOW LOADING screen.
if [[ "$GRUB_DIR" == "/boot/grub2" && -d /sys/firmware/efi ]]; then
  if [[ ! -f "$GRUB_DIR/x86_64-efi/gfxterm_background.mod" ]]; then
    if [[ -d /usr/lib/grub/x86_64-efi ]]; then
      echo "Copying GRUB EFI modules to $GRUB_DIR/x86_64-efi (needed for loading screen)..."
      cp -r /usr/lib/grub/x86_64-efi "$GRUB_DIR/"
    else
      echo "Note: Install 'grub2-efi-x64-modules' (sudo dnf install grub2-efi-x64-modules)"
      echo "      and re-run this script if the NOW LOADING screen does not appear."
    fi
  fi

  # Warning: If Secure Boot is on, signed GRUB blocks loading external .mod files
  if command -v mokutil >/dev/null 2>&1 && mokutil --sb-state 2>/dev/null | grep -qi "enabled"; then
    echo "Warning: Secure Boot is enabled. Fedora's signed GRUB blocks external modules,"
    echo "         so the menu will work, but the NOW LOADING background may not appear."
  fi
fi


# --- Ensure graphical output is active ---
# Uncomments #GRUB_TERMINAL_OUTPUT="gfxterm" on Fedora and disables text-only console output
sed -i 's/^\(GRUB_TERMINAL_OUTPUT=.*console.*\)/#\1/' "$GRUB_DEFAULT"
sed -i 's/^\(GRUB_TERMINAL=.*console.*\)/#\1/' "$GRUB_DEFAULT"
set_grub_option GRUB_TERMINAL_OUTPUT "gfxterm"


# Prevent Fedora from auto-hiding the boot menu on clean boots
if command -v grub2-editenv >/dev/null 2>&1; then
  grub2-editenv - unset menu_auto_hide 2>/dev/null || true
fi

update_grub_cfg

# Optional: different loading screen for Windows
if [[ -f "$THEME_DIR/loading-screen-2.png" && -f "$THEME_DIR/windows-background.sh" ]]; then
  bash "$THEME_DIR/windows-background.sh" || echo "Could not set the Windows loading screen (the menu still works)."
fi


echo "Done! Reboot to see $THEME_NAME."
