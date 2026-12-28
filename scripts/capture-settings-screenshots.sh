#!/bin/zsh
# Capture live Settings window screenshots for README (requires built app).
set -e
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
APP="$ROOT/build/Phi Phi Island.app"
OUT="$ROOT/docs/screenshots"

if [ ! -d "$APP" ]; then
  echo "Run mise run build first" >&2
  exit 1
fi
mkdir -p "$OUT"

killall PhiPhiIsland 2>/dev/null || true
open "$APP"
sleep 2

general_png="$OUT/settings-general.png"
agents_png="$OUT/settings-agents.png"

open "phiphi://settings?section=general&snapshot=$general_png"
sleep 1
open "phiphi://settings?section=agents&snapshot=$agents_png"
sleep 1

for file in "$general_png" "$agents_png"; do
  if [ ! -s "$file" ]; then
    echo "missing screenshot: $file" >&2
    exit 1
  fi
done

echo "Wrote $general_png and $agents_png"