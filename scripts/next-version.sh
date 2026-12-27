#!/bin/zsh
# Decide the next Phi Phi Island release version from tags and Conventional Commits.
set -euo pipefail

if [[ -n "${PHIPHI_ROOT:-}" ]]; then
  ROOT="$PHIPHI_ROOT"
else
  ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fi

PLIST="$ROOT/assets/Info.plist"
cd "$ROOT"

plist_version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST")"
plist_build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$PLIST")"

latest_tag="$(git tag -l 'v*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1 || true)"

if [[ -z "$latest_tag" ]]; then
  print "version=$plist_version"
  print "build=$plist_build"
  print "bump=none"
  print "first_release=1"
  exit 0
fi

base_version="${latest_tag#v}"
IFS=. read -r major minor patch <<< "$base_version"

bump="patch"
while IFS= read -r hash; do
  [[ -z "$hash" ]] && continue
  subject="$(git log -1 --format='%s' "$hash")"
  body="$(git log -1 --format='%b' "$hash")"
  if [[ "$subject" == "Merge pull request"* ]]; then
    continue
  fi
  if [[ "$subject" == "chore: release "* ]]; then
    continue
  fi
  if [[ "$subject" =~ '^[a-z]+(\([a-z0-9.-]+\))?!:' ]] || [[ "$body" == *"BREAKING CHANGE"* ]]; then
    bump="major"
    break
  fi
  if [[ "$subject" =~ '^feat(\([a-z0-9.-]+\))?:' ]]; then
    bump="minor"
  fi
done < <(git rev-list "${latest_tag}..HEAD")

case "$bump" in
  major)
    version="$((major + 1)).0.0"
    ;;
  minor)
    version="${major}.$((minor + 1)).0"
    ;;
  *)
    version="${major}.${minor}.$((patch + 1))"
    bump="patch"
    ;;
esac

print "version=$version"
print "build=$((plist_build + 1))"
print "bump=$bump"
print "first_release=0"
