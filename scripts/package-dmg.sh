#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:-1.1.1}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="xtray.app"
STAGE_DIR="${ROOT_DIR}/build/dmg-stage-${VERSION}"
APP_DIR="${STAGE_DIR}/${APP_NAME}"
DMG_PATH="${ROOT_DIR}/build/xtray-v${VERSION}-macOS.dmg"
MODELS_BASE="${HOME}/Library/Application Support/xtray/models"

# Ensure local CLI wrappers exist before packaging
if [ ! -x "${MODELS_BASE}/tinyasr/tinyasr" ] || [ ! -x "${MODELS_BASE}/tinytranslate/tinytranslate" ]; then
    "${ROOT_DIR}/scripts/build-text-engines.sh"
fi

rm -rf "${STAGE_DIR}" "${DMG_PATH}"
mkdir -p "${APP_DIR}/Contents/MacOS" "${APP_DIR}/Contents/Resources"

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release
BIN_PATH="$(DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release --show-bin-path)/xtray"
cp "${BIN_PATH}" "${APP_DIR}/Contents/MacOS/xtray"
chmod +x "${APP_DIR}/Contents/MacOS/xtray"

# Bundle tinyasr and tinytranslate CLI wrappers directly inside xtray.app/Contents/Resources/
cp "${MODELS_BASE}/tinyasr/tinyasr" "${APP_DIR}/Contents/Resources/tinyasr"
cp "${MODELS_BASE}/tinytranslate/tinytranslate" "${APP_DIR}/Contents/Resources/tinytranslate"
chmod +x "${APP_DIR}/Contents/Resources/tinyasr" "${APP_DIR}/Contents/Resources/tinytranslate"

cat > "${APP_DIR}/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>xtray</string>
    <key>CFBundleIdentifier</key>
    <string>com.local.xtray</string>
    <key>CFBundleName</key>
    <string>xtray</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>${VERSION}</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSMicrophoneUsageDescription</key>
    <string>xtray uses the microphone for local speech-to-text dictation.</string>
    <key>NSCalendarsFullAccessUsageDescription</key>
    <string>xtray reads upcoming calendar events for the Focus tab.</string>
</dict>
</plist>
EOF

codesign --force --deep --sign - "${APP_DIR}"
ln -s /Applications "${STAGE_DIR}/Applications"
hdiutil create -volname "xtray" -srcfolder "${STAGE_DIR}" -ov -format UDZO "${DMG_PATH}"
echo "Packaged: ${DMG_PATH}"
