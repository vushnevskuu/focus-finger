#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

APP_NAME="FingerFocus"
BUILD_DIR=".build/release"
APP_BUNDLE="$APP_NAME.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

echo "Building $APP_NAME..."
swift build -c release 2>&1

echo "Creating app bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS" "$RESOURCES"

cp "$BUILD_DIR/$APP_NAME" "$MACOS/$APP_NAME"
cp Info.plist "$CONTENTS/Info.plist"
echo "APPL????" > "$CONTENTS/PkgInfo"

if [ -d "Sources/FingerFocus/Resources" ]; then
  cp -R "Sources/FingerFocus/Resources/." "$RESOURCES/"
fi

echo "Code signing..."
codesign --force --sign - --entitlements "$APP_NAME.entitlements" "$APP_BUNDLE"

echo ""
echo "Done! Run with:"
echo "  open $APP_BUNDLE"
echo "  or: ./$MACOS/$APP_NAME"
