#!/usr/bin/env bash
# Clone missing projects and safely update existing ones, based on projects.json.
# Safe by design:
#   - never discards local work: repos with uncommitted changes are only fetched
#   - updates are fast-forward only (no merges, no rebases, no force)
#   - repos with local commits not on the remote are fetched and reported, not changed
#   - entries without a repo URL (e.g. private local projects) are skipped
# Usage: scripts/sync-projects.sh            (run from anywhere)
set -uo pipefail

HUB="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$HUB/projects.json"
[ -f "$MANIFEST" ] || { echo "projects.json not found in $HUB"; exit 1; }

# Emit: folder<TAB>repo<TAB>branch  (python3 ships with macOS; no jq needed)
python3 -c '
import json,sys
for p in json.load(open(sys.argv[1]))["projects"]:
    print("\t".join([p["folder"], p.get("repo") or "", p.get("branch") or ""]))
' "$MANIFEST" | while IFS=$'\t' read -r folder repo branch; do
  dir="$HUB/$folder"
  if [ -z "$repo" ]; then
    [ -d "$dir" ] && echo "SKIP     $folder (local-only project)" || echo "MISSING  $folder (local-only; nothing to clone)"
    continue
  fi
  if [ ! -d "$dir/.git" ]; then
    if [ -e "$dir" ]; then echo "CONFLICT $folder exists but is not a git repo; leaving it alone"; continue; fi
    git clone -q ${branch:+--branch "$branch"} "$repo" "$dir" && echo "CLONED   $folder" || echo "FAILED   $folder (clone)"
    continue
  fi
  git -C "$dir" fetch -q origin 2>/dev/null || { echo "FAILED   $folder (fetch)"; continue; }
  if [ -n "$(git -C "$dir" status --porcelain)" ]; then
    echo "DIRTY    $folder (uncommitted changes; fetched only, not pulled)"; continue
  fi
  ahead=$(git -C "$dir" rev-list --count @{u}..HEAD 2>/dev/null || echo 0)
  behind=$(git -C "$dir" rev-list --count HEAD..@{u} 2>/dev/null || echo 0)
  if [ "$behind" -gt 0 ] && [ "$ahead" -eq 0 ]; then
    git -C "$dir" merge -q --ff-only @{u} && echo "UPDATED  $folder (+$behind from remote)" || echo "FAILED   $folder (ff)"
  elif [ "$behind" -gt 0 ]; then
    echo "DIVERGED $folder (ahead $ahead, behind $behind; resolve manually)"
  elif [ "$ahead" -gt 0 ]; then
    echo "AHEAD    $folder ($ahead local commit(s) not pushed)"
  else
    echo "OK       $folder (up to date)"
  fi
done
