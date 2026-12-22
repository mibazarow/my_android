#!/usr/bin/env bash
# Сборка DMG-образа для раздачи: Android-S.app + ярлык «Программы» (Applications).
#
# Пользователь открывает образ, перетаскивает приложение в «Программы» и готово.
# Запуск: ./Tools/make-dmg.sh
set -euo pipefail

cd "$(dirname "$0")/.."

APP="build/Android-S.app"
if [ ! -d "$APP" ]; then
    echo "ОШИБКА: нет $APP — сначала собери: ./build.sh"
    exit 1
fi

VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP/Contents/Info.plist")
NAME="Android-S-$VERSION"
OUT="build/$NAME.dmg"

STAGE=$(mktemp -d "${TMPDIR:-/tmp}/android-s-dmg.XXXXXX")
trap 'rm -rf "$STAGE"' EXIT

ditto "$APP" "$STAGE/Android-S.app"
ln -s /Applications "$STAGE/Applications"

# Фоновая картинка не нужна: окно с двумя иконками самодостаточно и
# открывается одинаково на любой версии macOS без правок Finder.
rm -f "$OUT"
hdiutil create \
    -volname "Android-S" \
    -srcfolder "$STAGE" \
    -ov \
    -format UDZO \
    "$OUT" >/dev/null

echo "=== Готово ==="
echo "образ: $OUT ($(du -h "$OUT" | cut -f1))"
echo "sha256: $(shasum -a 256 "$OUT" | awk '{print $1}')"
