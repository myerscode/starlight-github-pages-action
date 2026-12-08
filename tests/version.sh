#!/usr/bin/env bash
# Self-check for resolve-version.sh. Run: tests/version.sh
set -euo pipefail
S="$(cd "$(dirname "$0")/../scripts" && pwd)/resolve-version.sh"
expect() { [ "$1" = "$2" ] || { echo "FAIL: expected '$2', got '$1'"; exit 1; }; }

expect "$("$S" auto /ws/CHANGELOG.md)" "true"    # auto + changelog page: read the latest release
expect "$("$S" auto "")" ""                       # auto, no changelog page: no badge
expect "$("$S" "" /ws/CHANGELOG.md)" "true"       # empty input behaves like auto
expect "$("$S" false /ws/CHANGELOG.md)" ""        # disabled
expect "$("$S" 2.0.0 "")" "2.0.0"                 # fixed value, no changelog needed
expect "$("$S" "Rupert beta" "")" "Rupert beta"   # free text kept whole
echo "ok"
