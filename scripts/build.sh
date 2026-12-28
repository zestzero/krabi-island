#!/bin/zsh
# Build Phi Phi Island as a swiftc macOS accessory app.
set -e
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
BUILD="$ROOT/build"
APP="$BUILD/Phi Phi Island.app"
ADAPTER="$ROOT/third_party/mediaremote-adapter"

echo "==> Cleaning"
rm -rf "$BUILD"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "==> Building MediaRemote adapter helper"
if [ ! -f "$ADAPTER/CMakeLists.txt" ]; then
  echo "mediaremote-adapter is missing from third_party/" >&2
  exit 1
fi
CMAKE_BIN="${CMAKE_BIN:-}"
if [ -z "$CMAKE_BIN" ]; then
  if command -v cmake >/dev/null 2>&1; then
    CMAKE_BIN="$(command -v cmake)"
  elif [ -x "$ROOT/.tools/cmake/cmake-3.31.6-macos-universal/CMake.app/Contents/bin/cmake" ]; then
    CMAKE_BIN="$ROOT/.tools/cmake/cmake-3.31.6-macos-universal/CMake.app/Contents/bin/cmake"
  else
    echo "cmake is required to build mediaremote-adapter" >&2
    exit 1
  fi
fi
if [ ! -d "$ADAPTER/build/MediaRemoteAdapter.framework" ]; then
  ( cd "$ADAPTER" && mkdir -p build && cd build \
    && "$CMAKE_BIN" .. -DCMAKE_BUILD_TYPE=Release \
    && "$CMAKE_BIN" --build . )
fi
cp "$ADAPTER/bin/mediaremote-adapter.pl" "$APP/Contents/Resources/"
cp -R "$ADAPTER/build/MediaRemoteAdapter.framework" "$APP/Contents/Resources/"
if [ -f "$ADAPTER/build/MediaRemoteAdapterTestClient" ]; then
  cp "$ADAPTER/build/MediaRemoteAdapterTestClient" "$APP/Contents/Resources/"
fi
cp "$ADAPTER/LICENSE" "$APP/Contents/Resources/MediaRemoteAdapter-LICENSE"

echo "==> Compiling Swift"
ARCH="$(uname -m)"
SWIFT_FILES=()
while IFS= read -r file; do
  SWIFT_FILES+=("$file")
done < <(find "$ROOT/src" -name '*.swift' | sort)
if [ "${#SWIFT_FILES[@]}" -eq 0 ]; then
  echo "no Swift sources found under src/" >&2
  exit 1
fi
swiftc -O -swift-version 5 -module-name PhiPhiIsland \
  -target "${ARCH}-apple-macosx14.0" \
  -o "$APP/Contents/MacOS/PhiPhiIsland" "${SWIFT_FILES[@]}"
strip -STx "$APP/Contents/MacOS/PhiPhiIsland" || true

echo "==> Writing Info.plist"
cp "$ROOT/assets/Info.plist" "$APP/Contents/Info.plist"
plutil -lint "$APP/Contents/Info.plist"
if [ ! -f "$ROOT/assets/AppIcon.icns" ]; then
  echo "assets/AppIcon.icns is missing" >&2
  exit 1
fi
cp "$ROOT/assets/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

echo "==> Ad-hoc signing"
codesign --force --sign - --timestamp=none "$APP/Contents/Resources/MediaRemoteAdapter.framework"
if [ -f "$APP/Contents/Resources/MediaRemoteAdapterTestClient" ]; then
  codesign --force --sign - --timestamp=none "$APP/Contents/Resources/MediaRemoteAdapterTestClient"
fi
codesign --force --sign - --timestamp=none "$APP"
codesign -v --deep "$APP"

echo "==> Updating compile_commands.json for SourceKit"
"$ROOT/scripts/generate-compile-commands.sh"

echo "==> Done"
echo "$APP"
