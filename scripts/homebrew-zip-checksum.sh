#!/usr/bin/env bash
# Print the SHA256 for Phi-Phi-Island-<version>-macos-arm64.zip from a SHA256SUMS file.
set -euo pipefail

die() {
  echo "$1" >&2
  exit 1
}

[[ $# -eq 2 ]] || die "usage: homebrew-zip-checksum.sh <SHA256SUMS> <version>"

sums="$1"
version="$2"
zip="Phi-Phi-Island-${version}-macos-arm64.zip"

[[ -f "$sums" ]] || die "checksums file not found: $sums"

checksum="$(awk -v zip="$zip" '$2 == zip { print $1; exit }' "$sums")"
[[ -n "$checksum" ]] || die "no checksum for $zip in $sums"
printf '%s\n' "$checksum"