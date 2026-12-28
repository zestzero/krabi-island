#!/bin/zsh
# Package the built Phi Phi Island app as a zip, DMG, and checksums.
set -euo pipefail

if [[ -n "${PHIPHI_ROOT:-}" ]]; then
  ROOT="$PHIPHI_ROOT"
else
  ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fi

APP="$ROOT/build/Phi Phi Island.app"
DIST="$ROOT/build/dist"

if [[ ! -d "$APP" ]]; then
  print -u2 "build/Phi Phi Island.app is missing; run ./scripts/build.sh first"
  exit 1
fi

version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
zip_name="Phi-Phi-Island-${version}-macos-arm64.zip"
dmg_name="Phi-Phi-Island-${version}-macos-arm64.dmg"

rm -rf "$DIST"
mkdir -p "$DIST"

ditto -c -k --sequesterRsrc --keepParent "$APP" "$DIST/$zip_name"

stage="$(mktemp -d)"
cleanup() {
  rm -rf "$stage"
}
trap cleanup EXIT
cp -R "$APP" "$stage/"
hdiutil create -volname "Phi Phi Island ${version}" -srcfolder "$stage" -ov -format UDZO "$DIST/$dmg_name" >/dev/null

(
  cd "$DIST"
  shasum -a 256 "$zip_name" "$dmg_name" > SHA256SUMS
)

print "$DIST/$zip_name"
print "$DIST/$dmg_name"
print "$DIST/SHA256SUMS"
