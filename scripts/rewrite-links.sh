#!/usr/bin/env bash
# Starlight serves foo.md at /foo/, so relative "foo.md#x" links that work on GitHub
# 404 on the site. Rewrite relative .md links to their page URLs.
#   usage: rewrite-links.sh <file> <content-dir> <repo-url>
# A non-empty <content-dir> drops that prefix from links (for a README used as the home
# page). Links
# to a README.md above the page point back at the repository.
set -euo pipefail
file="$1" content_dir="$2" repo_url="$3"

if [ "$(basename "$file" .md)" = "index" ]; then base="./"; else base="../"; fi

BASE="$base" CONTENT_DIR="$content_dir" REPO_URL="$repo_url" perl -pi -e '
  s{\]\((?:\./)?\Q$ENV{CONTENT_DIR}\E/}{](}g if length $ENV{CONTENT_DIR};
  s{\]\((?!https?:|/|#|mailto:)((?:\.\./)*)(?:\./)?([^)\s#]*?)\.mdx?(#[^)\s]*)?\)}{
    my ($up, $name, $hash) = ($1, $2, $3 // "");
    ($name =~ /^README$/i && $up ne "")
      ? "]($ENV{REPO_URL}/blob/HEAD/README.md$hash)"
      : "](" . $ENV{BASE} . $up . $name . "/" . $hash . ")"
  }ge;
' "$file"
