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

make_repo() {
  local dir
  dir="$(mktemp -d)"
  git -C "$dir" init -q
  git -C "$dir" config user.email "release-tests@example.com"
  git -C "$dir" config user.name "Release Tests"
  mkdir -p "$dir/assets" "$dir/scripts"
  cp "$ROOT/assets/Info.plist" "$dir/assets/Info.plist"
  cp "$ROOT/scripts/next-version.sh" "$dir/scripts/next-version.sh" 2>/dev/null || true
  cp "$ROOT/scripts/set-version.sh" "$dir/scripts/set-version.sh" 2>/dev/null || true
  PHIPHI_ROOT="$dir" "$ROOT/scripts/set-version.sh" "0.1.0" "1"
  print "$dir"
}

commit_all() {
  local dir="$1"
  local message="$2"
  git -C "$dir" add -A
  git -C "$dir" commit -q -m "$message"
}

read_field() {
  local output="$1"
  local key="$2"
  print -r -- "$output" | awk -F= -v key="$key" '$1 == key { print $2 }'
}

test_scripts_exist() {
  [[ -x "$ROOT/scripts/next-version.sh" ]] || fail "scripts/next-version.sh is executable"
  [[ -x "$ROOT/scripts/set-version.sh" ]] || fail "scripts/set-version.sh is executable"
}

test_first_release_keeps_plist_version() {
  local dir output
  dir="$(make_repo)"
  print "seed" > "$dir/README.md"
  commit_all "$dir" "feat: seed app"
  output="$(PHIPHI_ROOT="$dir" "$ROOT/scripts/next-version.sh")"
  expect_eq "$(read_field "$output" version)" "0.1.0" "first release keeps plist version"
  expect_eq "$(read_field "$output" build)" "1" "first release keeps plist build"
  expect_eq "$(read_field "$output" bump)" "none" "first release does not bump"
  expect_eq "$(read_field "$output" first_release)" "1" "first release is flagged"
  rm -rf "$dir"
}

tag_first_release() {
  local dir="$1"
  git -C "$dir" tag -a v0.1.0 -m "Phi Phi Island 0.1.0"
}

test_docs_commit_bumps_patch() {
  local dir output
  dir="$(make_repo)"
  print "seed" > "$dir/README.md"
  commit_all "$dir" "feat: seed app"
  tag_first_release "$dir"
  print "docs" > "$dir/README.md"
  commit_all "$dir" "docs: clarify download steps"
  output="$(PHIPHI_ROOT="$dir" "$ROOT/scripts/next-version.sh")"
  expect_eq "$(read_field "$output" version)" "0.1.1" "docs commit bumps patch"
  expect_eq "$(read_field "$output" build)" "2" "patch release increments build"
  expect_eq "$(read_field "$output" bump)" "patch" "docs commit is a patch bump"
  expect_eq "$(read_field "$output" first_release)" "0" "later release is not first"
  rm -rf "$dir"
}

test_feat_commit_bumps_minor() {
  local dir output
  dir="$(make_repo)"
  print "seed" > "$dir/README.md"
  commit_all "$dir" "feat: seed app"
  tag_first_release "$dir"
  print "feature" > "$dir/feature.txt"
  commit_all "$dir" "feat: add island glow"
  output="$(PHIPHI_ROOT="$dir" "$ROOT/scripts/next-version.sh")"
  expect_eq "$(read_field "$output" version)" "0.2.0" "feat commit bumps minor"
  expect_eq "$(read_field "$output" bump)" "minor" "feat commit is a minor bump"
  rm -rf "$dir"
}

test_breaking_commit_bumps_major() {
  local dir output
  dir="$(make_repo)"
  print "seed" > "$dir/README.md"
  commit_all "$dir" "feat: seed app"
  tag_first_release "$dir"
  print "break" > "$dir/break.txt"
  commit_all "$dir" $'feat!: rename bundle id\n\nBREAKING CHANGE: old identity is gone'
  output="$(PHIPHI_ROOT="$dir" "$ROOT/scripts/next-version.sh")"
  expect_eq "$(read_field "$output" version)" "1.0.0" "breaking commit bumps major"
  expect_eq "$(read_field "$output" bump)" "major" "breaking commit is a major bump"
  rm -rf "$dir"
}

test_merge_and_release_commits_are_ignored() {
  local dir output
  dir="$(make_repo)"
  print "seed" > "$dir/README.md"
  commit_all "$dir" "feat: seed app"
  tag_first_release "$dir"
  git -C "$dir" checkout -q -b topic
  print "fix" > "$dir/fix.txt"
  commit_all "$dir" "fix: keep island pinned"
  git -C "$dir" checkout -q main 2>/dev/null || git -C "$dir" checkout -q master
  git -C "$dir" merge -q --no-ff topic -m "Merge pull request #1 from example/topic"
  print "release" > "$dir/RELEASE"
  commit_all "$dir" "chore: release 0.1.1"
  output="$(PHIPHI_ROOT="$dir" "$ROOT/scripts/next-version.sh")"
  expect_eq "$(read_field "$output" version)" "0.1.1" "merge and release commits do not hide the fix bump"
  expect_eq "$(read_field "$output" bump)" "patch" "ignored commits still leave a patch bump from fix"
  rm -rf "$dir"
}

test_set_version_writes_plist() {
  local dir version build
  dir="$(make_repo)"
  PHIPHI_ROOT="$dir" "$ROOT/scripts/set-version.sh" "0.2.0" "4"
  version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$dir/assets/Info.plist")"
  build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$dir/assets/Info.plist")"
  expect_eq "$version" "0.2.0" "set-version writes marketing version"
  expect_eq "$build" "4" "set-version writes build number"
  rm -rf "$dir"
}

test_scripts_exist
if (( FAILURES > 0 )); then
  print -u2 "$FAILURES test(s) failed"
  exit 1
fi

test_first_release_keeps_plist_version
test_docs_commit_bumps_patch
test_feat_commit_bumps_minor
test_breaking_commit_bumps_major
test_merge_and_release_commits_are_ignored
test_set_version_writes_plist

if (( FAILURES > 0 )); then
  print -u2 "$FAILURES test(s) failed"
  exit 1
fi

print "All release version tests passed"
