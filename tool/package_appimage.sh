#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$root"
mkdir -p dist .cache/appimage
bundle=build/linux/x64/release/bundle
if [ ! -x "$bundle/sigilbox" ]; then
  flutter build linux --release
fi

runtime=.cache/appimage/runtime-x86_64
tool=.cache/appimage/appimagetool
if [ ! -f "$runtime" ]; then
  curl -fsSL -o "$runtime" https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64
fi
if [ ! -f "$tool" ]; then
  curl -fsSL -o "$tool" https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
  chmod +x "$tool"
fi

appdir=dist/Sigilbox.AppDir
rm -rf "$appdir"
mkdir -p "$appdir/usr/bin" "$appdir/usr/share/icons/hicolor/256x256/apps" "$appdir/usr/share/metainfo"
cp -a "$bundle/." "$appdir/usr/bin/"
cp packaging/linux/dev.quad4.sigilbox.desktop "$appdir/"
cp packaging/linux/dev.quad4.sigilbox.metainfo.xml "$appdir/usr/share/metainfo/"
cp assets/brand/mark.png "$appdir/dev.quad4.sigilbox.png"
cp assets/brand/mark.png "$appdir/usr/share/icons/hicolor/256x256/apps/dev.quad4.sigilbox.png"
cat > "$appdir/AppRun" << 'EOF'
#!/bin/sh
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cd "$here/usr/bin"
exec ./sigilbox "$@"
EOF
chmod +x "$appdir/AppRun"

export APPIMAGE_EXTRACT_AND_RUN=1
ARCH=x86_64 "$tool" --runtime-file "$runtime" "$appdir" dist/Sigilbox-x86_64.AppImage
echo dist/Sigilbox-x86_64.AppImage
