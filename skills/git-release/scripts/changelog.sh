#!/usr/bin/env sh
# Summarise the commits since the last reachable tag.
#
# Usage:
#   scripts/changelog.sh [--all] [<range>]
#
# Output: a bullet list of non-merge commits and a count grouped by
# conventional commit type. Read-only: it never mutates the repository.

set -eu

usage() {
  cat <<'EOF'
Summarise the commits since the last reachable tag.

Usage:
  scripts/changelog.sh [--all] [<range>]

  --all      Use the full history instead of the last tag.
  <range>    Any git revision range, for example v1.0.0..HEAD.

Output: non-merge commits and a count grouped by conventional commit type.
This script is read-only.
EOF
}

case "${1:-}" in
  -h | --help)
    usage
    exit 0
    ;;
  --all)
    range="HEAD"
    ;;
  "")
    last_tag="$(git describe --tags --abbrev=0 2>/dev/null || true)"
    if [ -n "$last_tag" ]; then
      range="$last_tag..HEAD"
    else
      range="HEAD"
    fi
    ;;
  *)
    range="$1"
    ;;
esac

total="$(git rev-list --count --no-merges "$range")"
if [ "$total" -eq 0 ]; then
  printf 'No commits in range %s.\n' "$range"
  exit 0
fi

printf 'Range: %s\n\n' "$range"
git log --no-merges --pretty=format:'- %s (%h)' "$range"

grouped="$(
  git log --no-merges --pretty=format:'%s' "$range" \
    | grep -oE '^(feat|fix|perf|refactor|docs|test|build|ci|chore)(\([^)]*\))?!?:' \
    | cut -d: -f1 \
    | sed 's/(.*//; s/!$//' \
    | sort \
    | uniq -c \
    | sort -rn \
    | sed 's/^ *\([0-9][0-9]*\) /\1 /'
)"

if [ -n "$grouped" ]; then
  printf '\n\nBy conventional commit type:\n%s\n' "$grouped"
else
  printf '\n\nNo conventional commit types found.\n'
fi

printf '\nTotal: %s commit(s)\n' "$total"
