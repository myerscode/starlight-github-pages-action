#!/usr/bin/env bash
# Prints the theme's `version` setting for STARLIGHT_VERSION, or nothing for no badge.
# Usage: resolve-version.sh <input: auto|false|text> <changelog source file, or empty>
#   auto  -> "true" (the theme reads the latest release) when a changelog page is rendered
#   false -> nothing
#   text  -> the text as given, e.g. 1.4.0
set -euo pipefail
input="$1"; changelog="$2"

case "$input" in
  false) ;;
  auto|"") [ -n "$changelog" ] && echo "true" ;;
  *) echo "$input" ;;
esac
exit 0
