#!/usr/bin/env bash
# Starlight requires a frontmatter `title`. Add one to a Markdown file that lacks it:
# the file's leading "# Heading" if there is one (the heading is then dropped, as
# Starlight renders the title itself), otherwise the humanised filename.
set -euo pipefail
file="$1"
fallback="${2:-}" # used instead of the humanised filename for the home page

awk -v base="$(basename "$file")" -v fallback="$fallback" '
function esc(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); return s }
function humanise(n) {
  sub(/\.(md|mdx)$/, "", n); gsub(/[-_]+/, " ", n)
  return toupper(substr(n, 1, 1)) substr(n, 2)
}
{ lines[NR] = $0 }
END {
  start = 1; has_fm = 0; has_title = 0
  if (lines[1] == "---") {
    for (i = 2; i <= NR; i++) if (lines[i] == "---") { has_fm = 1; fm_end = i; break }
    if (has_fm) { start = fm_end + 1; for (i = 2; i < fm_end; i++) if (lines[i] ~ /^title[ \t]*:/) has_title = 1 }
  }
  if (has_title) { for (i = 1; i <= NR; i++) print lines[i]; exit }

  # Leading H1: the first non-blank line of the body, outside any frontmatter.
  h1 = 0; title = ""
  for (i = start; i <= NR; i++) {
    if (lines[i] ~ /^[ \t]*$/) continue
    if (lines[i] ~ /^# /) { h1 = i; title = substr(lines[i], 3); sub(/[ \t]+$/, "", title); sub(/^[ \t]+/, "", title) }
    break
  }
  if (title == "") title = (fallback != "" ? fallback : humanise(base))

  print "---"
  print "title: \"" esc(title) "\""
  if (has_fm) { first = 2 } else { print "---"; first = 1 }
  for (i = first; i <= NR; i++) { if (i == h1) continue; print lines[i] }
}' "$file" > "$file.tmp"
mv "$file.tmp" "$file"
