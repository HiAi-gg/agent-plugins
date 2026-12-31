#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <checked-in-plugin> <generated-plugin>" >&2
  exit 2
fi

CHECKED="$1"
GENERATED="$2"

for root in "$CHECKED" "$GENERATED"; do
  if [ ! -f "$root/plugin.json" ]; then
    echo "Missing plugin.json: $root" >&2
    exit 1
  fi
done

diff -u "$CHECKED/plugin.json" "$GENERATED/plugin.json"

for component in mcp.json hooks.json; do
  if [ -f "$CHECKED/$component" ] || [ -f "$GENERATED/$component" ]; then
    diff -u "$CHECKED/$component" "$GENERATED/$component"
  fi
done

list_skills() {
  local root="$1"
  if [ -d "$root/skills" ]; then
    (cd "$root" && find skills -type f -name SKILL.md | LC_ALL=C sort)
  fi
}

diff -u <(list_skills "$CHECKED") <(list_skills "$GENERATED")
while IFS= read -r skill; do
  [ -n "$skill" ] || continue
  diff -u "$CHECKED/$skill" "$GENERATED/$skill"
done < <(list_skills "$CHECKED")
