#!/bin/zsh
# Emit compile_commands.json for SourceKit-LSP (same module/flags as scripts/build.sh).
set -e
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
ARCH="$(uname -m)"
TARGET="${ARCH}-apple-macosx14.0"
MODULE="PhiPhiIsland"
SDK="$(xcrun --show-sdk-path --sdk macosx)"
OUT="$ROOT/compile_commands.json"

SWIFT_FILES=()
while IFS= read -r file; do
  SWIFT_FILES+=("$file")
done < <(find "$ROOT/src" -name '*.swift' | sort)

if [ "${#SWIFT_FILES[@]}" -eq 0 ]; then
  echo "no Swift sources found under src/" >&2
  exit 1
fi

python3 - "$OUT" "$ROOT" "$TARGET" "$MODULE" "$SDK" "${SWIFT_FILES[@]}" <<'PY'
import json
import sys

out_path, root, target, module, sdk = sys.argv[1:6]
files = sys.argv[6:]
entries = []
for path in files:
    entries.append(
        {
            "directory": root,
            "arguments": [
                "swiftc",
                "-swift-version",
                "5",
                "-module-name",
                module,
                "-target",
                target,
                "-sdk",
                sdk,
                "-c",
                path,
            ],
            "file": path,
        }
    )
with open(out_path, "w", encoding="utf-8") as handle:
    json.dump(entries, handle, indent=2)
    handle.write("\n")
print(f"Wrote {len(entries)} entries to {out_path}")
PY