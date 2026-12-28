#!/usr/bin/env bash
# Bump version and sha256 in the Phi Phi Island Homebrew cask.
set -euo pipefail

die() {
  echo "$1" >&2
  exit 1
}

usage() {
  die "usage: update-homebrew-cask.sh <cask.rb> <version> <sha256>"
}

[[ $# -eq 3 ]] || usage

cask="$1"
version="$2"
sha256="$3"

[[ -f "$cask" ]] || die "cask file not found: $cask"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+([-.+][[:alnum:].]+)?$ ]] || die "invalid version: $version"
[[ "$sha256" =~ ^[0-9a-f]{64}$ ]] || die "invalid sha256: $sha256"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

ruby - "$cask" "$version" "$sha256" "$tmp" <<'RUBY'
cask_path, version, sha256, out_path = ARGV
text = File.read(cask_path)
version_re = /^  version "[^"]+"/
sha256_re = /^  sha256 "[^"]+"/
unless text.match?(version_re) && text.match?(sha256_re)
  abort "cask is missing version or sha256 lines: #{cask_path}"
end
text = text.sub(version_re, %(  version "#{version}"))
text = text.sub(sha256_re, %(  sha256 "#{sha256}"))
File.write(out_path, text)
RUBY

mv "$tmp" "$cask"