#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
blood build -o bloodline
name="bloodline-$(./bloodline --version | cut -d' ' -f2)-linux-$(uname -m)"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/$name"
cp bloodline app/bloodline.desktop app/install.sh LICENSE app/THIRD-PARTY.txt "$work/$name/"
cp app/icon.png "$work/$name/bloodline.png"
tar czf "$name.tar.gz" -C "$work" "$name"
echo "$name.tar.gz"
