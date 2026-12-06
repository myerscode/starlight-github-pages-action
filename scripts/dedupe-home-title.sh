#!/usr/bin/env bash
# Starlight titles a page "<title> | <site title>". When the home page title equals
# the site title the tab reads "X | X", so give the page a head <title> of just the site title.
set -euo pipefail
file="$1"; site_title="$2"
awk -v site="$site_title" '
function esc(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); return s }
function unq(s) { sub(/^[ \t]*title[ \t]*:[ \t]*/, "", s); sub(/[ \t]+$/, "", s); gsub(/^["\x27]|["\x27]$/, "", s); return s }
{ l[NR] = $0 }
END {
  if (l[1] != "---") { for (i = 1; i <= NR; i++) print l[i]; exit }
  for (i = 2; i <= NR; i++) if (l[i] == "---") { e = i; break }
  for (i = 2; i < e; i++) {
    if (l[i] ~ /^head[ \t]*:/) hashead = 1
    if (l[i] ~ /^title[ \t]*:/) t = unq(l[i])
  }
  if (e == 0 || hashead || t == "" || tolower(t) != tolower(site)) { for (i = 1; i <= NR; i++) print l[i]; exit }
  for (i = 1; i < e; i++) print l[i]
  print "head:"; print "  - tag: title"; print "    content: \"" esc(site) "\""
  for (i = e; i <= NR; i++) print l[i]
}' "$file" > "$file.tmp"
mv "$file.tmp" "$file"
