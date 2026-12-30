#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blood build -o term
version=$(./term --version | cut -d' ' -f2)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
app="$work/Term.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp term "$app/Contents/MacOS/term"
cp app/icon.icns "$app/Contents/Resources/icon.icns"
sed "s/VERSION/$version/" app/Info.plist > "$app/Contents/Info.plist"
codesign --force --sign - "$app"
[ ! -e Term.app ] || mv Term.app "$work/old"
mv "$app" Term.app || { [ ! -e "$work/old" ] || mv "$work/old" Term.app; exit 1; }
echo "Term.app $version"
