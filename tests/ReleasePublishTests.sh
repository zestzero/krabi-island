#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FAILURES=0

fail() {
  FAILURES=$((FAILURES + 1))
  print -u2 "FAIL: $1"
}

expect_eq() {
  local actual="$1"
  local expected="$2"
  local message="$3"
  if [[ "$actual" != "$expected" ]]; then
    fail "$message (expected '$expected', got '$actual')"
  fi
}

write_stub() {
  local stub_path="$1"
  local body="$2"
  print -r -- "$body" > "$stub_path"
  chmod +x "$stub_path"
}

make_repo() {
  local dir origin
  dir="$(mktemp -d)"
  origin="$(mktemp -d)"
  git -C "$dir" init -q -b main
  git -C "$dir" config user.email "release-tests@example.com"
  git -C "$dir" config user.name "Release Tests"
  mkdir -p "$dir/assets" "$dir/scripts" "$dir/bin"
  print "build/" > "$dir/.gitignore"
  cp "$ROOT/assets/Info.plist" "$dir/assets/Info.plist"
  PHIPHI_ROOT="$dir" "$ROOT/scripts/set-version.sh" "0.1.0" "1"
  cp "$ROOT/scripts/next-version.sh" "$dir/scripts/next-version.sh"
  cp "$ROOT/scripts/set-version.sh" "$dir/scripts/set-version.sh"
  cp "$ROOT/scripts/release-notes.sh" "$dir/scripts/release-notes.sh"
  if [[ -f "$ROOT/scripts/release.sh" ]]; then
    cp "$ROOT/scripts/release.sh" "$dir/scripts/release.sh"
  fi
  write_stub "$dir/scripts/test.sh" $'#!/bin/zsh\nexit 0\n'
  write_stub "$dir/scripts/build.sh" $'#!/bin/zsh\nmkdir -p "build/Phi Phi Island.app/Contents"\ncp assets/Info.plist "build/Phi Phi Island.app/Contents/Info.plist"\n'
  write_stub "$dir/scripts/package.sh" $'#!/bin/zsh\nmkdir -p build/dist\nprint zip > build/dist/Phi-Phi-Island-0.1.0-macos-arm64.zip\nprint dmg > build/dist/Phi-Phi-Island-0.1.0-macos-arm64.dmg\nprint sums > build/dist/SHA256SUMS\n'
  write_stub "$dir/bin/gh" $'#!/bin/zsh\nif [[ "$1" == "auth" && "$2" == "status" ]]; then\n  exit 0\nfi\nif [[ "$1" == "release" && "$2" == "create" ]]; then\n  print -r -- "$@" >> "${PHIPHI_GH_LOG:-/dev/null}"\n  exit 0\nfi\nexit 0\n'
  write_stub "$dir/bin/cmake" $'#!/bin/zsh\nexit 0\n'
  print "seed" > "$dir/README.md"
  git -C "$dir" add -A
  git -C "$dir" commit -q -m "feat: seed app"
  git -C "$origin" init -q --bare
  git -C "$dir" remote add origin "$origin"
  git -C "$dir" push -q -u origin main
  print "$dir"
}

run_release() {
  local dir="$1"
  PHIPHI_ROOT="$dir" PATH="$dir/bin:$PATH" "$dir/scripts/release.sh"
}

plist_version() {
  /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$1/assets/Info.plist"
}

plist_build() {
  /usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$1/assets/Info.plist"
}

test_release_script_exists() {
  [[ -x "$ROOT/scripts/release.sh" ]] || fail "scripts/release.sh is executable"
}

test_dirty_tree_is_refused() {
  local dir exit_code
  dir="$(make_repo)"
  print "dirty" > "$dir/DIRTY"
  exit_code=0
  run_release "$dir" >/dev/null 2>&1 || exit_code=$?
  if (( exit_code == 0 )); then
    fail "dirty tree should refuse release"
  fi
  expect_eq "$(git -C "$dir" log -1 --format='%s')" "feat: seed app" "dirty tree does not commit"
  expect_eq "$(git -C "$dir" tag -l 'v*')" "" "dirty tree does not tag"
  rm -rf "$dir"
}

test_existing_tag_is_refused() {
  local dir exit_code
  dir="$(make_repo)"
  write_stub "$dir/scripts/next-version.sh" $'#!/bin/zsh\nprint "version=0.1.0"\nprint "build=1"\nprint "bump=none"\nprint "first_release=1"\n'
  git -C "$dir" add scripts/next-version.sh
  git -C "$dir" commit -q -m "test: stub next version"
  git -C "$dir" push -q origin main
  git -C "$dir" tag -a v0.1.0 -m "Phi Phi Island 0.1.0"
  git -C "$dir" push -q origin v0.1.0
  exit_code=0
  run_release "$dir" >/dev/null 2>&1 || exit_code=$?
  if (( exit_code == 0 )); then
    fail "existing tag should refuse release"
  fi
  expect_eq "$(git -C "$dir" log -1 --format='%s')" "test: stub next version" "existing tag does not commit"
  rm -rf "$dir"
}

test_failed_package_restores_plist() {
  local dir exit_code
  dir="$(make_repo)"
  git -C "$dir" tag -a v0.1.0 -m "Phi Phi Island 0.1.0"
  git -C "$dir" push -q origin v0.1.0
  print "docs" > "$dir/NOTES"
  git -C "$dir" add NOTES
  git -C "$dir" commit -q -m "docs: clarify download steps"
  git -C "$dir" push -q origin main
  write_stub "$dir/scripts/package.sh" $'#!/bin/zsh\nprint -u2 "package failed"\nexit 1\n'
  git -C "$dir" add scripts/package.sh
  git -C "$dir" commit -q -m "test: fail packaging"
  git -C "$dir" push -q origin main
  exit_code=0
  run_release "$dir" >/dev/null 2>&1 || exit_code=$?
  if (( exit_code == 0 )); then
    fail "failed package should abort release"
  fi
  expect_eq "$(plist_version "$dir")" "0.1.0" "failed package restores marketing version"
  expect_eq "$(plist_build "$dir")" "1" "failed package restores build number"
  expect_eq "$(git -C "$dir" status --porcelain)" "" "failed package leaves a clean tree"
  expect_eq "$(git -C "$dir" log -1 --format='%s')" "test: fail packaging" "failed package does not commit a release"
  expect_eq "$(git -C "$dir" tag -l 'v0.1.1')" "" "failed package does not tag the bumped version"
  rm -rf "$dir"
}

test_release_script_exists
if (( FAILURES > 0 )); then
  print -u2 "$FAILURES test(s) failed"
  exit 1
fi

test_dirty_tree_is_refused
test_existing_tag_is_refused
test_failed_package_restores_plist

if (( FAILURES > 0 )); then
  print -u2 "$FAILURES test(s) failed"
  exit 1
fi

print "All release publish tests passed"
