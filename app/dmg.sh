#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
sh app/build.sh
name="bloodline-$(./bloodline --version | cut -d' ' -f2)-macos-$(uname -m).dmg"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/disk"
cp -R Bloodline.app "$work/disk/"
cp app/dmg.DS_Store "$work/disk/.DS_Store"
ln -s /Applications "$work/disk/Applications"
hdiutil create -quiet -ov -volname Bloodline -fs HFS+ -format UDZO -srcfolder "$work/disk" "$name"
echo "$name"
