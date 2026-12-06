#!/usr/bin/env bash
# Prints the licence file for the theme's /license/ page, or nothing.
# Usage: find-license.sh <workspace> <input: auto|false|path> <content-docs-dir>
# A license page authored in the content directory takes precedence (prints nothing).
set -euo pipefail
workspace="$1"; input="$2"; docs="$3"

[ "$input" = "false" ] && exit 0
if find "$docs" -maxdepth 1 -iname "licen[cs]e*" | grep -q .; then
  echo "   ✓ License found in content directory (using existing page)" >&2
  exit 0
fi

if [ "$input" = "auto" ]; then
  for name in LICENSE LICENSE.md LICENSE.txt LICENCE LICENCE.md LICENCE.txt license license.md COPYING; do
    if [ -f "$workspace/$name" ]; then echo "$workspace/$name"; exit 0; fi
  done
elif [ -f "$workspace/$input" ]; then
  echo "$workspace/$input"
else
  echo "⚠  Warning: license file '$input' not found - building without a license page" >&2
fi
