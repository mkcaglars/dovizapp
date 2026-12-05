#!/usr/bin/env bash
# DovizApp'i derleyip dist/Döviz.app paketini oluşturur.
# Kullanım: ./scripts/build-app.sh            → dist/Döviz.app
#           ./scripts/build-app.sh --install  → ayrıca /Applications'a kopyalar
# Ortam değişkenleri:
#   SIGN_IDENTITY="Developer ID Application: Ad Soyad (TAKIMID)"  → gerçek imza
#                 (verilmezse ad-hoc imzalanır; yalnızca kendi Mac'inizde sorunsuz açılır)
#   UNIVERSAL=0   → yalnızca bu Mac'in mimarisi için derle (varsayılan: Apple Silicon + Intel)
set -euo pipefail
cd "$(dirname "$0")/.."

APP_NAME="Döviz"
BUNDLE_ID="com.mkcaglars.dovizapp"
VERSION="1.0.0"
APP="dist/${APP_NAME}.app"

ARCH_FLAGS=()
if [[ "${UNIVERSAL:-1}" == "1" ]]; then
  echo "▸ Derleniyor (release, Apple Silicon + Intel)…"
  if swift build -c release --arch arm64 --arch x86_64; then
    ARCH_FLAGS=(--arch arm64 --arch x86_64)
  else
    echo "! Evrensel derleme başarısız; yalnızca bu Mac'in mimarisi için derleniyor."
    swift build -c release
  fi
else
  echo "▸ Derleniyor (release)…"
  swift build -c release
fi
BIN_DIR="$(swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"} --show-bin-path)"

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

if [[ -n "${SIGN_IDENTITY:-}" ]]; then
  echo "▸ İmzalanıyor: $SIGN_IDENTITY"
  codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
else
  echo "▸ Ad-hoc imzalanıyor…"
  codesign --force --sign - "$APP"
fi
codesign --verify --strict "$APP"
echo "  Mimari: $(lipo -archs "$APP/Contents/MacOS/DovizApp")"

if [[ "${1:-}" == "--install" ]]; then
  echo "▸ /Applications klasörüne kopyalanıyor…"
  rm -rf "/Applications/${APP_NAME}.app"
  cp -R "$APP" /Applications/
  open "/Applications/${APP_NAME}.app"
else
  echo "✓ Hazır: $APP  (açmak için: open \"$APP\")"
fi
