#!/bin/bash
# Package the native POMO Blood desktop app into a signed macOS .app bundle, .dmg, and .zip.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="Pomo"
VERSION="0.1.0"
BUNDLE_ID="com.lordmodh.pomo"
export PATH="$HOME/.blood/bin:$PATH"

BUILD_DIR="$ROOT/build/release"
DIST_DIR="$ROOT/dist"
RELEASE_BIN="$BUILD_DIR/pomo-app"
APP="$DIST_DIR/$APP_NAME.app"
DMG="$DIST_DIR/$APP_NAME-macOS-arm64.dmg"
ZIP="$DIST_DIR/$APP_NAME-macOS-arm64.zip"
LOGO_SRC="$ROOT/assets/pomo-logo.png"
ICON_SRC="$ROOT/assets/AppIcon-1024.png"

command -v blood >/dev/null || { echo "error: blood not found (expected in $HOME/.blood/bin or PATH)" >&2; exit 1; }
command -v codesign >/dev/null || { echo "error: codesign not found" >&2; exit 1; }
command -v hdiutil >/dev/null || { echo "error: hdiutil not found" >&2; exit 1; }
command -v iconutil >/dev/null || { echo "error: iconutil not found" >&2; exit 1; }
[[ -f "$LOGO_SRC" ]] || { echo "error: missing $LOGO_SRC" >&2; exit 1; }
[[ -f "$ICON_SRC" ]] || { echo "error: missing $ICON_SRC" >&2; exit 1; }

echo "==> Building release binary (blood build --release pomo_app.main)"
mkdir -p "$BUILD_DIR"
blood build --release pomo_app.main -o "$RELEASE_BIN"
[[ -x "$RELEASE_BIN" ]] || { echo "error: release binary missing at $RELEASE_BIN" >&2; exit 1; }
echo "    release binary: $RELEASE_BIN"

echo "==> Assembling $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$RELEASE_BIN" "$APP/Contents/MacOS/pomo"
chmod +x "$APP/Contents/MacOS/pomo"
cp "$LOGO_SRC" "$APP/Contents/Resources/PomoLogo.png"

ICONSET_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pomo-icon.XXXXXX")"
STAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pomo-dmg.XXXXXX")"
trap 'rm -rf "$ICONSET_DIR" "$STAGE_DIR"' EXIT
ICONSET="$ICONSET_DIR/AppIcon.iconset"
mkdir -p "$ICONSET"
make_icon() {
    local px="$1" name="$2"
    sips -z "$px" "$px" "$ICON_SRC" --out "$ICONSET/$name" >/dev/null
}
make_icon 16   icon_16x16.png
make_icon 32   icon_16x16@2x.png
make_icon 32   icon_32x32.png
make_icon 64   icon_32x32@2x.png
make_icon 128  icon_128x128.png
make_icon 256  icon_128x128@2x.png
make_icon 256  icon_256x256.png
make_icon 512  icon_256x256@2x.png
make_icon 512  icon_512x512.png
make_icon 1024 icon_512x512@2x.png
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleVersion</key>
    <string>${VERSION}</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleExecutable</key>
    <string>pomo</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIconName</key>
    <string>AppIcon</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.productivity</string>
</dict>
</plist>
EOF
plutil -lint "$APP/Contents/Info.plist" >/dev/null

echo "==> Ad-hoc signing $APP"
codesign --force --deep --sign - "$APP"
codesign --verify --verbose "$APP"

echo "==> Creating $DMG"
# Stage the app beside the standard /Applications symlink so the mounted image shows the
# usual drag-to-Applications install layout.
rm -rf "$STAGE_DIR"/*
cp -R "$APP" "$STAGE_DIR/Pomo.app"
ln -s /Applications "$STAGE_DIR/Applications"
hdiutil create -volname "$APP_NAME" -srcfolder "$STAGE_DIR" -ov -format UDZO "$DMG" >/dev/null

echo "==> Creating $ZIP"
rm -f "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"

echo ""
echo "Packaged artifacts:"
du -sh "$APP" "$DMG" "$ZIP"
ls -lh "$DMG" "$ZIP"
