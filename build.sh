#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Chrome (accessibility)"
BUNDLE_ID="ChromeAccessibility"
APP_DIR="build/${APP_NAME}.app"
CONTENTS="${APP_DIR}/Contents"
MACOS="${CONTENTS}/MacOS"
RESOURCES="${CONTENTS}/Resources"
CHROME_ICON="/Applications/Google Chrome.app/Contents/Resources/app.icns"

echo "==> Cleaning build/"
rm -rf build/
mkdir -p "${MACOS}" "${RESOURCES}"

echo "==> Compiling Swift source (universal binary)..."
SDK="$(xcrun --show-sdk-path)"
swiftc Sources/main.swift \
    -o "${MACOS}/${BUNDLE_ID}_arm64" \
    -sdk "$SDK" -target arm64-apple-macosx12.0 \
    -framework Cocoa -O
swiftc Sources/main.swift \
    -o "${MACOS}/${BUNDLE_ID}_x86_64" \
    -sdk "$SDK" -target x86_64-apple-macosx12.0 \
    -framework Cocoa -O
lipo -create -output "${MACOS}/${BUNDLE_ID}" \
    "${MACOS}/${BUNDLE_ID}_arm64" \
    "${MACOS}/${BUNDLE_ID}_x86_64"
rm "${MACOS}/${BUNDLE_ID}_arm64" "${MACOS}/${BUNDLE_ID}_x86_64"

echo "==> Copying Info.plist..."
cp Info.plist "${CONTENTS}/Info.plist"

echo "==> Copying Chrome icon..."
if [ -f "${CHROME_ICON}" ]; then
    cp "${CHROME_ICON}" "${RESOURCES}/AppIcon.icns"
    echo "    Icon copied from Chrome installation."
else
    # Try Spotlight as fallback
    CHROME_PATH=$(mdfind "kMDItemCFBundleIdentifier == 'com.google.Chrome'" 2>/dev/null | head -1)
    if [ -n "${CHROME_PATH}" ] && [ -f "${CHROME_PATH}/Contents/Resources/app.icns" ]; then
        cp "${CHROME_PATH}/Contents/Resources/app.icns" "${RESOURCES}/AppIcon.icns"
        echo "    Icon copied via Spotlight from: ${CHROME_PATH}"
    else
        echo "    WARNING: Chrome not found, app will use default icon."
    fi
fi

echo "==> Setting executable permissions..."
chmod +x "${MACOS}/${BUNDLE_ID}"

echo "==> Ad-hoc signing app bundle..."
codesign --sign - --force --deep "${APP_DIR}"

echo ""
echo "Build complete: ${APP_DIR}"
echo "Test: open \"${APP_DIR}\""
