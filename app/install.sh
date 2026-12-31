#!/bin/sh
set -eu
from=$(cd "$(dirname "$0")" && pwd)
to="${PREFIX:-$HOME/.local}"
install -Dm755 "$from/bloodline" "$to/bin/bloodline"
install -Dm644 "$from/bloodline.png" "$to/share/icons/hicolor/256x256/apps/bloodline.png"
mkdir -p "$to/share/applications"
sed "s|^Exec=.*|Exec=\"$to/bin/bloodline\"|" "$from/bloodline.desktop" > "$to/share/applications/bloodline.desktop"
echo "bloodline is in $to/bin"
