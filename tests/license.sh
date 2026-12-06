#!/usr/bin/env bash
# Self-check for find-license.sh. Run: tests/license.sh
set -euo pipefail
S="$(cd "$(dirname "$0")/../scripts" && pwd)/find-license.sh"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/ws" "$T/docs"
expect() { [ "$1" = "$2" ] || { echo "FAIL: expected '$2', got '$1'"; exit 1; }; }

expect "$("$S" "$T/ws" auto "$T/docs" 2>/dev/null)" ""                      # no licence: skipped
printf 'MIT License\n' > "$T/ws/LICENCE"
expect "$("$S" "$T/ws" auto "$T/docs")" "$T/ws/LICENCE"                     # British spelling found
printf 'MIT License\n' > "$T/ws/LICENSE"
expect "$("$S" "$T/ws" auto "$T/docs")" "$T/ws/LICENSE"                     # LICENSE wins
expect "$("$S" "$T/ws" false "$T/docs")" ""                                 # disabled
mkdir -p "$T/ws/legal" && printf '# Rupert\n' > "$T/ws/legal/terms.md"
expect "$("$S" "$T/ws" legal/terms.md "$T/docs")" "$T/ws/legal/terms.md"    # explicit path
expect "$("$S" "$T/ws" legal/gerald.md "$T/docs" 2>&1)" "⚠  Warning: license file 'legal/gerald.md' not found - building without a license page"
printf '# Arthur\n' > "$T/docs/license.md"
expect "$("$S" "$T/ws" auto "$T/docs" 2>/dev/null)" ""                      # content page takes precedence
echo "ok"
