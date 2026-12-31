#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blood build -o bloodline
version=$(./bloodline --version | cut -d' ' -f2)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
app="$work/Bloodline.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp bloodline "$app/Contents/MacOS/bloodline"
cp app/icon.icns LICENSE app/THIRD-PARTY.txt "$app/Contents/Resources/"
sed "s/VERSION/$version/" app/Info.plist > "$app/Contents/Info.plist"
codesign --force --sign - "$app"
[ ! -e Bloodline.app ] || mv Bloodline.app "$work/old"
mv "$app" Bloodline.app || { [ ! -e "$work/old" ] || mv "$work/old" Bloodline.app; exit 1; }
echo "Bloodline.app $version"
