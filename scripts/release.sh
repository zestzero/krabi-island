#!/bin/zsh
# Publish a Phi Phi Island GitHub Release from this Mac.
set -euo pipefail

if [[ -n "${PHIPHI_ROOT:-}" ]]; then
  ROOT="$PHIPHI_ROOT"
else
  ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fi

die() {
  print -u2 "$1"
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "$1 is required to publish"
}

cd "$ROOT"

[[ "$(uname -s)" == "Darwin" ]] || die "publishing requires macOS"
[[ "$(uname -m)" == "arm64" ]] || die "publishing requires an Apple Silicon Mac"

need_cmd git
need_cmd cmake
need_cmd swiftc
need_cmd codesign
need_cmd hdiutil
need_cmd gh
need_cmd ditto
need_cmd shasum
[[ -x /usr/libexec/PlistBuddy ]] || die "PlistBuddy is required to publish"

branch="$(git rev-parse --abbrev-ref HEAD)"
[[ "$branch" == "main" ]] || die "publish from main, not ${branch}"

if [[ -n "$(git status --porcelain)" ]]; then
  die "working tree must be clean before publishing"
fi

gh auth status >/dev/null 2>&1 || die "gh must be authenticated before publishing"

git remote get-url origin >/dev/null 2>&1 || die "origin remote is required to publish"

version_output="$("$ROOT/scripts/next-version.sh")"
version="$(print -r -- "$version_output" | awk -F= '$1 == "version" { print $2 }')"
build="$(print -r -- "$version_output" | awk -F= '$1 == "build" { print $2 }')"
first_release="$(print -r -- "$version_output" | awk -F= '$1 == "first_release" { print $2 }')"

[[ -n "$version" && -n "$build" && -n "$first_release" ]] || die "could not decide the next version"

if git rev-parse -q --verify "refs/tags/v${version}" >/dev/null; then
  die "tag v${version} already exists"
fi
if git ls-remote --tags origin "v${version}" | grep -q "refs/tags/v${version}"; then
  die "tag v${version} already exists on origin"
fi

plist="$ROOT/assets/Info.plist"
backup="$(mktemp)"
cp "$plist" "$backup"
restore_needed=0

restore_plist() {
  if (( restore_needed )); then
    cp "$backup" "$plist"
  fi
  rm -f "$backup"
}
trap restore_plist EXIT

"$ROOT/scripts/test.sh"

if [[ "$first_release" != "1" ]]; then
  "$ROOT/scripts/set-version.sh" "$version" "$build"
  restore_needed=1
fi

"$ROOT/scripts/build.sh"
"$ROOT/scripts/package.sh"

plist_version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ROOT/build/Phi Phi Island.app/Contents/Info.plist")"
[[ "$plist_version" == "$version" ]] || die "built app version ${plist_version} does not match ${version}"

if [[ "$first_release" != "1" ]]; then
  git add assets/Info.plist
  git commit -m "chore: release ${version}"
  git push origin HEAD:main
  restore_needed=0
fi

git tag -a "v${version}" -m "Phi Phi Island ${version}"
git push origin "v${version}"

notes="$(mktemp)"
"$ROOT/scripts/release-notes.sh" "$version" "$ROOT/build/dist/SHA256SUMS" > "$notes"
gh release create "v${version}" \
  --title "Phi Phi Island ${version}" \
  --notes-file "$notes" \
  "$ROOT/build/dist/Phi-Phi-Island-${version}-macos-arm64.zip" \
  "$ROOT/build/dist/Phi-Phi-Island-${version}-macos-arm64.dmg" \
  "$ROOT/build/dist/SHA256SUMS"
rm -f "$notes"

print "Published Phi Phi Island ${version}"
