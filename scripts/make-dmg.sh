#!/usr/bin/env bash
# Uygulamayı derler ve paylaşılabilir bir DMG oluşturur: dist/Doviz-<sürüm>.dmg
#
# Kullanım:
#   ./scripts/make-dmg.sh
#
# İsteğe bağlı (Apple Developer hesabı gerekir) — başka Mac'lerde uyarısız açılması için:
#   SIGN_IDENTITY="Developer ID Application: Ad Soyad (TAKIMID)" \
#   NOTARY_PROFILE="doviz-notary" \
#   ./scripts/make-dmg.sh
#
# NOTARY_PROFILE bir kez şöyle oluşturulur:
#   xcrun notarytool store-credentials doviz-notary \
#     --apple-id you@example.com --team-id TAKIMID --password <uygulamaya-özel-parola>
set -euo pipefail
cd "$(dirname "$0")/.."

./scripts/build-app.sh

APP="dist/Döviz.app"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
DMG="dist/Doviz-${VERSION}.dmg"
STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT

echo "▸ DMG hazırlanıyor…"
cp -R "$APP" "$STAGING/"
ln -s /Applications "$STAGING/Applications"
rm -f "$DMG"
hdiutil create -volname "Döviz" -srcfolder "$STAGING" -ov -format UDZO -fs HFS+ "$DMG" >/dev/null

if [[ -n "${SIGN_IDENTITY:-}" ]]; then
  echo "▸ DMG imzalanıyor…"
  codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG"
fi

if [[ -n "${NOTARY_PROFILE:-}" ]]; then
  if [[ -z "${SIGN_IDENTITY:-}" ]]; then
    echo "✗ Notarization için SIGN_IDENTITY (Developer ID) gerekli." >&2
    exit 1
  fi
  echo "▸ Apple'a onaya gönderiliyor (birkaç dakika sürebilir)…"
  xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$DMG"
fi

echo "✓ Hazır: $DMG ($(du -h "$DMG" | cut -f1))"
if [[ -z "${SIGN_IDENTITY:-}" ]]; then
  cat <<'NOTE'

  Not: Bu DMG ad-hoc imzalı. Başka bir Mac'te ilk açılışta macOS uyarı verecek.
  Alıcı uygulamayı Uygulamalar'a sürükledikten sonra şunlardan birini yapmalı:
    • Sistem Ayarları → Gizlilik ve Güvenlik → "Yine de Aç"
    • veya Terminal'de:  xattr -dr com.apple.quarantine "/Applications/Döviz.app"
NOTE
fi
