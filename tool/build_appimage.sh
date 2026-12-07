#!/usr/bin/env bash
# Build the Linux bundle and package it as an AppImage.
# Run on CachyOS/Arch:  sudo pacman -S --needed base-devel ninja cmake gtk3 gphoto2 libgphoto2 curl unzip
set -euo pipefail

cd "$(dirname "$0")/.."
APP_NAME="sony-enhanced-app"
APP_VERSION="$(grep '^version:' pubspec.yaml | sed 's/version: \([0-9.]*\).*/\1/')"
APPDIR="packaging/appimage/${APP_NAME}.AppDir"

echo "==> flutter pub get"
flutter pub get

echo "==> flutter build linux --release"
flutter build linux --release

echo "==> assembling AppDir"
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/applications" "$APPDIR/usr/share/icons/hicolor/256x256/apps"
cp -r build/linux/x64/release/bundle/* "$APPDIR/usr/bin/"
# bundle layout: keep data/lib next to the binary
mv "$APPDIR/usr/bin/data" "$APPDIR/usr/bin/data" 2>/dev/null || true

cat > "$APPDIR/${APP_NAME}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Sony Enhanced App
Comment=Multi-brand camera remote control
Exec=${APP_NAME}
Icon=${APP_NAME}
Categories=Photography;Utility;
EOF
cp "$APPDIR/${APP_NAME}.desktop" "$APPDIR/usr/share/applications/"

# placeholder icon (replace assets/app_icon.png with a real one)
if [ -f assets/app_icon.png ]; then
  cp assets/app_icon.png "$APPDIR/usr/share/icons/hicolor/256x256/apps/${APP_NAME}.png"
  cp assets/app_icon.png "$APPDIR/${APP_NAME}.png"
fi

cat > "$APPDIR/AppRun" <<'EOF'
#!/usr/bin/env bash
HERE="$(dirname "$(readlink -f "${0}")")"
exec "${HERE}/usr/bin/sony_enhanced_app" "$@"
EOF
chmod +x "$APPDIR/AppRun"

echo "==> downloading appimagetool"
TOOL=/tmp/appimagetool-x86_64.AppImage
if [ ! -f "$TOOL" ]; then
  curl -sL -o "$TOOL" https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage
  chmod +x "$TOOL"
fi

echo "==> creating AppImage"
ARCH=x86_64 "$TOOL" "$APPDIR" "dist/${APP_NAME}-${APP_VERSION}-x86_64.AppImage"
echo "==> done: dist/${APP_NAME}-${APP_VERSION}-x86_64.AppImage"
