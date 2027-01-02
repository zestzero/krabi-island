#!/bin/zsh
set -e
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
BUILD="$ROOT/build"
mkdir -p "$BUILD"
ARCH="$(uname -m)"
swiftc -swift-version 5 -module-name PriorityTests \
  -target "${ARCH}-apple-macosx14.0" \
  -o "$BUILD/PriorityTests" \
  "$ROOT/src/SourcePriority.swift" \
  "$ROOT/src/OrcaDetails.swift" \
  "$ROOT/src/plugins/ActivityProbe.swift" \
  "$ROOT/src/plugins/PluginTypes.swift" \
  "$ROOT/tests/PriorityTests.swift"
"$BUILD/PriorityTests"
swiftc -swift-version 5 -module-name IslandPresentationTests \
  -target "${ARCH}-apple-macosx14.0" \
  -o "$BUILD/IslandPresentationTests" \
  "$ROOT/src/SourcePriority.swift" \
  "$ROOT/src/OrcaDetails.swift" \
  "$ROOT/src/plugins/ActivityProbe.swift" \
  "$ROOT/src/plugins/PluginTypes.swift" \
  "$ROOT/src/IslandPresentation.swift" \
  "$ROOT/src/Design.swift" \
  "$ROOT/src/components/IslandChrome.swift" \
  "$ROOT/tests/IslandPresentationTests.swift"
"$BUILD/IslandPresentationTests"
swiftc -swift-version 5 -module-name AppActivationTests \
  -target "${ARCH}-apple-macosx14.0" \
  -o "$BUILD/AppActivationTests" \
  "$ROOT/src/AppActivation.swift" \
  "$ROOT/tests/AppActivationTests.swift"
"$BUILD/AppActivationTests"
swiftc -parse-as-library -swift-version 5 -module-name IconPackagingTests \
  -target "${ARCH}-apple-macosx14.0" \
  -o "$BUILD/IconPackagingTests" \
  "$ROOT/tests/IconPackagingTests.swift"
"$BUILD/IconPackagingTests" "$ROOT"
zsh "$ROOT/tests/ReleaseVersionTests.sh"
zsh "$ROOT/tests/ReleasePublishTests.sh"
zsh "$ROOT/tests/UpdateHomebrewCaskTests.sh"
