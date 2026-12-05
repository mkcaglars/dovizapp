#!/usr/bin/env bash
# DovizApp'i derleyip dist/Döviz.app paketini oluşturur.
# Kullanım: ./scripts/build-app.sh            → dist/Döviz.app
#           ./scripts/build-app.sh --install  → ayrıca /Applications'a kopyalar
set -euo pipefail
cd "$(dirname "$0")/.."

APP_NAME="Döviz"
BUNDLE_ID="com.mkcaglars.dovizapp"
VERSION="1.0.0"
APP="dist/${APP_NAME}.app"

echo "▸ Derleniyor (release)…"
swift build -c release
BIN_DIR="$(swift build -c release --show-bin-path)"

echo "▸ ${APP} oluşturuluyor…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/DovizApp" "$APP/Contents/MacOS/DovizApp"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>             <string>${APP_NAME}</string>
    <key>CFBundleDisplayName</key>      <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>       <string>${BUNDLE_ID}</string>
    <key>CFBundleExecutable</key>       <string>DovizApp</string>
    <key>CFBundlePackageType</key>      <string>APPL</string>
    <key>CFBundleShortVersionString</key><string>${VERSION}</string>
    <key>CFBundleVersion</key>          <string>1</string>
    <key>CFBundleDevelopmentRegion</key><string>tr</string>
    <key>LSMinimumSystemVersion</key>   <string>13.0</string>
    <key>LSUIElement</key>              <true/>
    <key>LSApplicationCategoryType</key><string>public.app-category.finance</string>
    <key>NSHumanReadableCopyright</key> <string>© $(date +%Y)</string>
</dict>
</plist>
PLIST

echo "▸ Ad-hoc imzalanıyor…"
codesign --force --deep --sign - "$APP"

if [[ "${1:-}" == "--install" ]]; then
  echo "▸ /Applications klasörüne kopyalanıyor…"
  rm -rf "/Applications/${APP_NAME}.app"
  cp -R "$APP" /Applications/
  open "/Applications/${APP_NAME}.app"
else
  echo "✓ Hazır: $APP  (açmak için: open \"$APP\")"
fi
