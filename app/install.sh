#!/bin/sh
set -eu
from=$(cd "$(dirname "$0")" && pwd)
to="${PREFIX:-$HOME/.local}"
mkdir -p "$to"
to=$(cd "$to" && pwd)
case "$to" in *[\"\`\$\\]*) echo "A menu entry cannot hold the path $to" >&2; exit 1 ;; esac
data="$to/share"
[ -n "${PREFIX:-}" ] || data="${XDG_DATA_HOME:-$data}"
install -Dm755 "$from/bloodline" "$to/bin/bloodline"
install -Dm644 "$from/bloodline.png" "$data/icons/hicolor/256x256/apps/bloodline.png"
mkdir -p "$data/applications"
{
    grep -v '^Exec=' "$from/bloodline.desktop"
    printf 'Exec="%s"\n' "$(printf '%s' "$to/bin/bloodline" | sed 's/%/%%/g')"
} > "$data/applications/bloodline.desktop"
if command -v update-desktop-database > /dev/null; then update-desktop-database -q "$data/applications" || true; fi
if [ -e "$data/icons/hicolor/icon-theme.cache" ] && command -v gtk-update-icon-cache > /dev/null; then gtk-update-icon-cache -qtf "$data/icons/hicolor" || true; fi
echo "bloodline is in $to/bin"
case ":$PATH:" in *":$to/bin:"*) ;; *) echo "Add $to/bin to PATH to start it by name" ;; esac
