#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FAILURES=0

fail() {
  FAILURES=$((FAILURES + 1))
  print -u2 "FAIL: $1"
}

fixture_cask="$(mktemp)"
trap 'rm -f "$fixture_cask"' EXIT

cat > "$fixture_cask" <<'RUBY'
cask "phi-phi-island" do
  version "0.1.0"
  sha256 "6dcf1b7a390c0fa398cd34b8cf4e2221554bc44e231309868f7b8f4e2ae4aa52"

  url "https://github.com/zestzero/phi-phi-island/releases/download/v#{version}/Phi-Phi-Island-#{version}-macos-arm64.zip"
end
RUBY

checksums="$(mktemp)"
trap 'rm -f "$fixture_cask" "$checksums"' EXIT
print "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  Phi-Phi-Island-1.2.3-macos-arm64.zip" > "$checksums"
print "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb  Phi-Phi-Island-1.2.3-macos-arm64.dmg" >> "$checksums"

"$ROOT/scripts/update-homebrew-cask.sh" "$fixture_cask" "1.2.3" \
  "cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"

if ! grep -q 'version "1.2.3"' "$fixture_cask"; then
  fail "cask version was not updated"
fi
if ! grep -q 'sha256 "cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"' "$fixture_cask"; then
  fail "cask sha256 was not updated"
fi

found="$("$ROOT/scripts/homebrew-zip-checksum.sh" "$checksums" "1.2.3")"
if [[ "$found" != "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" ]]; then
  fail "homebrew-zip-checksum.sh returned unexpected value"
fi

if [[ $FAILURES -gt 0 ]]; then
  print -u2 "$FAILURES test(s) failed"
  exit 1
fi

print "All Homebrew cask update tests passed"