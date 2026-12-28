#!/bin/zsh
# Write the marketing version and build number into assets/Info.plist.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  print -u2 "usage: $0 <version> <build>"
  exit 1
fi

version="$1"
build="$2"

if [[ ! "$version" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]]; then
  print -u2 "version must look like X.Y.Z"
  exit 1
fi
if [[ ! "$build" =~ '^[0-9]+$' ]]; then
  print -u2 "build must be an integer"
  exit 1
fi

if [[ -n "${PHIPHI_ROOT:-}" ]]; then
  ROOT="$PHIPHI_ROOT"
else
  ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fi

plist="$ROOT/assets/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $version" "$plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $build" "$plist"
