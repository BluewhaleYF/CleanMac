#!/bin/bash

# Builds a universal, ad-hoc signed CleanMac.app and a minimal CleanMac.dmg
# (CleanMac.app + Applications shortcut) next to the project folder.
# Usage:
#   ./Scripts/build-app.sh [output-directory]
# Set SKIP_TESTS=1 to skip the unit-test pass while iterating on the UI.

set -euo pipefail

if ! command -v swift >/dev/null 2>&1; then
    echo "error: Swift is not installed. Install Xcode or the Swift toolchain." >&2
    exit 1
fi

if ! command -v hdiutil >/dev/null 2>&1; then
    echo "error: hdiutil is not available. This build script must run on macOS." >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUTPUT_DIR="${1:-$(cd "${PROJECT_DIR}/.." && pwd)}"
mkdir -p "${OUTPUT_DIR}"
OUTPUT_DIR="$(cd "${OUTPUT_DIR}" && pwd)"
APP_PATH="${OUTPUT_DIR}/CleanMac.app"
DMG_PATH="${OUTPUT_DIR}/CleanMac.dmg"
BUILD_DIR="${PROJECT_DIR}/.build"

mkdir -p "${BUILD_DIR}/caches/clang" "${BUILD_DIR}/caches/modules" \
    "${BUILD_DIR}/caches/swiftpm" "${BUILD_DIR}/caches/config" \
    "${BUILD_DIR}/caches/security"

# Keep compiler caches inside the project so the script also works when the
# user's Library caches are unavailable (for example in a sandboxed runner).
export CLANG_MODULE_CACHE_PATH="${BUILD_DIR}/caches/clang"
export SWIFTPM_MODULECACHE_OVERRIDE="${BUILD_DIR}/caches/modules"

SWIFTPM_OPTIONS=(
    --disable-sandbox
    --scratch-path "${BUILD_DIR}"
    --cache-path "${BUILD_DIR}/caches/swiftpm"
    --config-path "${BUILD_DIR}/caches/config"
    --security-path "${BUILD_DIR}/caches/security"
)

# A SwiftPM build with an older deployment target can leave LC_BUILD_VERSION's
# SDK field at that old version. AppKit uses the SDK version for its
# linked-on-or-after appearance checks, so on macOS 27 such a binary keeps the
# old flat window controls instead of the current shadowed traffic lights.
# Pass the real SDK version explicitly (the minimum version must match
# Package.swift).
MACOSX_SDK_VERSION="$(xcrun --sdk macosx --show-sdk-version)"
MACOSX_MIN_VERSION="13.0"
SDK_LINK_FLAGS=(
    -Xlinker -platform_version
    -Xlinker macos
    -Xlinker "${MACOSX_MIN_VERSION}"
    -Xlinker "${MACOSX_SDK_VERSION}"
)

cd "${PROJECT_DIR}"

if [[ "${SKIP_TESTS:-0}" != "1" ]]; then
    echo "==> Running unit tests"
    swift test "${SWIFTPM_OPTIONS[@]}"
fi

echo "==> Building release binary (arm64 + x86_64)"
swift build -c release --arch arm64 --arch x86_64 "${SWIFTPM_OPTIONS[@]}" \
    "${SDK_LINK_FLAGS[@]}"
BIN_DIR="$(swift build -c release --arch arm64 --arch x86_64 "${SWIFTPM_OPTIONS[@]}" --show-bin-path 2>/dev/null | tail -n 1)"
BIN_PATH="${BIN_DIR}/CleanMac"

if [[ ! -x "${BIN_PATH}" ]]; then
    echo "error: Built executable was not found at ${BIN_PATH}" >&2
    exit 1
fi

echo "==> Assembling CleanMac.app"
STAGE_DIR="$(mktemp -d "${OUTPUT_DIR}/.CleanMac-build.XXXXXX")"
trap 'rm -rf "${STAGE_DIR}"' EXIT
APP_STAGE="${STAGE_DIR}/CleanMac.app"
mkdir -p "${APP_STAGE}/Contents/MacOS" "${APP_STAGE}/Contents/Resources"
install -m 755 "${BIN_PATH}" "${APP_STAGE}/Contents/MacOS/CleanMac"
install -m 644 "${PROJECT_DIR}/Resources/Info.plist" "${APP_STAGE}/Contents/Info.plist"
install -m 644 "${PROJECT_DIR}/Resources/AppIcon.icns" "${APP_STAGE}/Contents/Resources/AppIcon.icns"
install -m 644 "${PROJECT_DIR}/LICENSE" "${APP_STAGE}/Contents/Resources/LICENSE"
printf 'APPL????' > "${APP_STAGE}/Contents/PkgInfo"

plutil -lint "${APP_STAGE}/Contents/Info.plist" >/dev/null
SDK_FIELD_COUNT="$(
    xcrun vtool -show-build "${APP_STAGE}/Contents/MacOS/CleanMac" \
        | grep -c "sdk ${MACOSX_SDK_VERSION}$" || true
)"
if [[ "${SDK_FIELD_COUNT}" -lt 2 ]]; then
    echo "error: both architectures must record SDK ${MACOSX_SDK_VERSION}" >&2
    exit 1
fi

echo "==> Signing ad-hoc with a stable designated requirement"
# An ad-hoc signature otherwise derives its designated requirement from the
# build's CDHash. That changes on every build, so macOS treats each update as
# a different app and TCC forgets Input Monitoring / Accessibility grants.
# Pinning the requirement to the bundle identifier keeps the app's identity
# stable across builds so the grants survive updates.
SIGNING_REQUIREMENT='designated => identifier "com.scophire.CleanMac"'
codesign --force --sign - --identifier "com.scophire.CleanMac" \
    --requirements "=${SIGNING_REQUIREMENT}" "${APP_STAGE}"
codesign --verify --deep --strict --verbose=2 "${APP_STAGE}"

EMBEDDED_REQUIREMENT="$(codesign -d -r- "${APP_STAGE}" 2>/dev/null)"
if [[ "${EMBEDDED_REQUIREMENT}" != "${SIGNING_REQUIREMENT}" ]]; then
    echo "error: unexpected designated requirement: ${EMBEDDED_REQUIREMENT}" >&2
    exit 1
fi

if [[ -e "${APP_PATH}" ]]; then
    rm -rf "${APP_PATH}"
fi
mv "${APP_STAGE}" "${APP_PATH}"

echo "==> Building minimal DMG"
DMG_STAGE="${STAGE_DIR}/dmg"
mkdir -p "${DMG_STAGE}"
ditto "${APP_PATH}" "${DMG_STAGE}/CleanMac.app"
ln -s /Applications "${DMG_STAGE}/Applications"
DMG_TEMP="${STAGE_DIR}/CleanMac.dmg"
hdiutil create -quiet -volname "CleanMac" -srcfolder "${DMG_STAGE}" \
    -ov -format UDZO "${DMG_TEMP}"
hdiutil verify "${DMG_TEMP}"

if [[ -e "${DMG_PATH}" ]]; then
    rm -f "${DMG_PATH}"
fi
mv "${DMG_TEMP}" "${DMG_PATH}"
rm -rf "${STAGE_DIR}"
trap - EXIT

echo "==> Done"
echo "App: ${APP_PATH}"
echo "DMG: ${DMG_PATH}"
file "${APP_PATH}/Contents/MacOS/CleanMac"
lipo -info "${APP_PATH}/Contents/MacOS/CleanMac"
