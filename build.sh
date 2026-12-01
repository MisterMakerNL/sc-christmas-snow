#!/bin/sh
# Make dist/christmas-snow.zip: one folder named after the plugin id, as Install expects.
set -e
cd "$(dirname "$0")"
tmp=$(mktemp -d)
mkdir "$tmp/christmas-snow"
cp plugin.json snow.wgsl lights.wgsl christmas-night.json "$tmp/christmas-snow/"
mkdir -p dist
rm -f dist/christmas-snow.zip
(cd "$tmp" && zip -qr "$OLDPWD/dist/christmas-snow.zip" christmas-snow)
rm -rf "$tmp"
echo dist/christmas-snow.zip
