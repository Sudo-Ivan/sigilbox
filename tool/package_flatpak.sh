#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$root"
bundle=build/linux/x64/release/bundle
if [ ! -x "$bundle/sigilbox" ]; then
  flutter build linux --release
fi

stage=dist/flatpak-stage
rm -rf "$stage"
mkdir -p "$stage/bundle"
cp -a "$bundle/." "$stage/bundle/"
cp packaging/linux/dev.quad4.sigilbox.desktop "$stage/"
cp packaging/linux/dev.quad4.sigilbox.metainfo.xml "$stage/"
cp assets/brand/mark.png "$stage/icon-256.png"

flatpak-builder --user --disable-rofiles-fuse --force-clean \
  --repo=dist/repo \
  dist/flatpak-build \
  packaging/flatpak/dev.quad4.sigilbox.yml
flatpak build-bundle dist/repo dist/Sigilbox.flatpak dev.quad4.sigilbox
echo dist/Sigilbox.flatpak
