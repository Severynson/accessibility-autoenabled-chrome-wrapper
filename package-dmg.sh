#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Chrome (accessibility)"
APP_PATH="build/${APP_NAME}.app"
DMG_NAME="ChromeAccessibility"
DMG_STAGING="build/dmg_staging"
DMG_OUTPUT="build/${DMG_NAME}.dmg"

if [ ! -d "${APP_PATH}" ]; then
    echo "ERROR: App not built. Run ./build.sh first."
    exit 1
fi

echo "==> Staging DMG..."
rm -rf "${DMG_STAGING}"
mkdir -p "${DMG_STAGING}"

cp -R "${APP_PATH}" "${DMG_STAGING}/"
# Add symlink to /Applications for drag-and-drop install
ln -s /Applications "${DMG_STAGING}/Applications"

echo "==> Creating DMG..."
rm -f "${DMG_OUTPUT}"
hdiutil create \
    -volname "${APP_NAME}" \
    -srcfolder "${DMG_STAGING}" \
    -ov \
    -format UDZO \
    "${DMG_OUTPUT}"

rm -rf "${DMG_STAGING}"

echo ""
echo "DMG ready: ${DMG_OUTPUT}"
