#!/usr/bin/env bash
# Build SRB2.app for iOS and package an UNSIGNED .ipa (Payload/SRB2.app).
#
#   ios/build-app.sh <deps-prefix> <output-dir> [asset-dir]
#
#   deps-prefix : prefix produced by ios/build-deps.sh
#   output-dir  : where SRB2.ipa is written
#   asset-dir   : optional folder with srb2.pk3, zones.pk3, characters.pk3,
#                 music.pk3 (see ios/fetch-assets.sh). If omitted the .ipa has
#                 no game data and the app looks for it in Documents instead.
#
# Environment: SRB2_IOS_BUNDLE_ID (default org.srb2.ios.unofficial),
#              SRB2_IOS_BUILD_NUMBER (default 1), BUILD_DIR (default build-ios).
set -euo pipefail

DEPS="$(cd "${1:?usage: build-app.sh <deps-prefix> <output-dir> [asset-dir]}" && pwd)"
OUT="${2:?missing output-dir}"
ASSETS="${3:-}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${BUILD_DIR:-$ROOT/build-ios}"
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"

USE_CURL=OFF
if [[ -f "$DEPS/lib/libcurl.a" ]]; then
	USE_CURL=ON
fi

ARGS=(
	-G Ninja
	-DCMAKE_SYSTEM_NAME=iOS
	-DCMAKE_OSX_SYSROOT=iphoneos
	-DCMAKE_OSX_ARCHITECTURES=arm64
	-DCMAKE_OSX_DEPLOYMENT_TARGET=14.0
	-DCMAKE_BUILD_TYPE=Release
	-DCMAKE_PREFIX_PATH="$DEPS"
	-DCMAKE_FIND_ROOT_PATH="$DEPS"
	-DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=BOTH
	-DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=BOTH
	-DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=BOTH
	-DSDL2_DIR="$DEPS/lib/cmake/SDL2"
	-DSDL2_mixer_DIR="$DEPS/lib/cmake/SDL2_mixer"
	-DPNG_LIBRARY="$DEPS/lib/libpng16.a"
	-DPNG_PNG_INCLUDE_DIR="$DEPS/include"
	-DZLIB_LIBRARY="$SDK/usr/lib/libz.tbd"
	-DZLIB_INCLUDE_DIR="$SDK/usr/include"
	-DSRB2_IOS_DEPS_DIR="$DEPS"
	-DSRB2_SDL2_EXE_NAME=SRB2
	-DSRB2_CONFIG_USE_CURL="$USE_CURL"
	-DSRB2_CONFIG_HWRENDER=ON
	-DSRB2_CONFIG_HAVE_GLES2=ON
	-DSRB2_CONFIG_TOUCHINPUTS=ON
	-DSRB2_IOS_BUNDLE_ID="${SRB2_IOS_BUNDLE_ID:-org.srb2.ios.unofficial}"
	-DSRB2_IOS_BUILD_NUMBER="${SRB2_IOS_BUILD_NUMBER:-1}"
)
if [[ "$USE_CURL" == ON ]]; then
	ARGS+=(-DCURL_DIR="$DEPS/lib/cmake/CURL" -DCURL_LIBRARY="$DEPS/lib/libcurl.a" -DCURL_INCLUDE_DIR="$DEPS/include")
fi
if [[ -n "$ASSETS" ]]; then
	ARGS+=(-DSRB2_CONFIG_ASSET_DIRECTORY="$(cd "$ASSETS" && pwd)")
fi

echo "==> configuring (curl: $USE_CURL)"
cmake -S "$ROOT" -B "$BUILD_DIR" "${ARGS[@]}"
echo "==> building"
cmake --build "$BUILD_DIR" --config Release

APP="$(find "$BUILD_DIR" -maxdepth 3 -type d -name 'SRB2.app' | head -n1)"
if [[ -z "$APP" ]]; then
	echo "SRB2.app not found under $BUILD_DIR" >&2
	exit 1
fi
echo "==> app bundle: $APP"

# Home screen icons from srb2.png (loose PNGs, no asset catalog needed)
if command -v sips >/dev/null 2>&1; then
	sips -z 120 120 "$ROOT/srb2.png" --out "$APP/AppIcon60x60@2x.png" >/dev/null || true
	sips -z 180 180 "$ROOT/srb2.png" --out "$APP/AppIcon60x60@3x.png" >/dev/null || true
	sips -z 76 76   "$ROOT/srb2.png" --out "$APP/AppIcon76x76~ipad.png" >/dev/null || true
	sips -z 152 152 "$ROOT/srb2.png" --out "$APP/AppIcon76x76@2x~ipad.png" >/dev/null || true
fi

# Licenses travel with the binary (GPL-2.0)
cp "$ROOT/LICENSE" "$APP/LICENSE.txt"
cp "$ROOT/assets/LICENSE-3RD-PARTY.txt" "$APP/LICENSE-3RD-PARTY.txt" 2>/dev/null || true

# Strip debug info to keep the .ipa small
xcrun strip -S -x "$APP/SRB2" || true

# Ad-hoc signature only (no certificate). AltStore / Sideloadly re-sign with
# your Apple ID; TrollStore accepts the ad-hoc / fake-signed binary.
codesign --force --sign - --timestamp=none "$APP" || echo "warning: ad-hoc codesign failed, continuing unsigned"

plutil -lint "$APP/Info.plist"

echo "==> packaging"
STAGE="$(mktemp -d)"
mkdir -p "$STAGE/Payload"
cp -R "$APP" "$STAGE/Payload/"
( cd "$STAGE" && rm -f "$OUT/SRB2.ipa" && zip -qry "$OUT/SRB2.ipa" Payload )
rm -rf "$STAGE"
ls -lh "$OUT/SRB2.ipa"
