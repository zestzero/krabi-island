#!/bin/zsh
# Print GitHub Release notes for a Phi Phi Island version.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  print -u2 "usage: $0 <version> <sha256sums-file>"
  exit 1
fi

version="$1"
sums_file="$2"

if [[ ! -f "$sums_file" ]]; then
  print -u2 "checksum file is missing: $sums_file"
  exit 1
fi

cat <<EOF
Phi Phi Island ${version} is a native notch overlay for macOS.

## Download

Download the zip or DMG, then move \`Phi Phi Island.app\` to Applications.

This build is for Apple Silicon Macs running macOS 14 or later.

The app is ad-hoc signed. On first launch, right-click the app, choose Open, then confirm. After that, it stays in the menu bar with no Dock icon.

## SHA-256

\`\`\`
$(cat "$sums_file")
\`\`\`
EOF
