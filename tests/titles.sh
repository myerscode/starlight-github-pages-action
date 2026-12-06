#!/usr/bin/env bash
# Self-check for ensure-title.sh and dedupe-home-title.sh. Run: tests/titles.sh
set -euo pipefail
S="$(cd "$(dirname "$0")/../scripts" && pwd)"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
check() { grep -qxF -- "$2" "$1" || { echo "FAIL: $1 lacks: $2"; cat "$1"; exit 1; }; }

printf 'Rupert\n' > "$T/index.md";  "$S/ensure-title.sh" "$T/index.md" "Gerald Docs"; check "$T/index.md" 'title: "Gerald Docs"'
printf 'Rupert\n' > "$T/other.md";  "$S/ensure-title.sh" "$T/other.md";               check "$T/other.md" 'title: "Other"'
printf '#  Arthur\nhi\n' > "$T/h.md"; "$S/ensure-title.sh" "$T/h.md" "Ignored";       check "$T/h.md" 'title: "Arthur"'
printf '%s\n' '---' 'title: "Arthur"' '---' > "$T/d.md"; "$S/dedupe-home-title.sh" "$T/d.md" "Arthur"; check "$T/d.md" '    content: "Arthur"'
printf '%s\n' '---' 'title: "Rupert"' '---' > "$T/n.md"; "$S/dedupe-home-title.sh" "$T/n.md" "Arthur"; ! grep -q head "$T/n.md" || { echo "FAIL: head added"; exit 1; }
echo "ok"
