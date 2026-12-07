#!/usr/bin/env bash
# Sync career/knowledge.md -> blog/workers/chat/knowledge.md and rebake context.js.
# Owned by the portfolio-sync role (see agents/portfolio-sync.md).
#
# Does NOT deploy — `wrangler deploy` and `npm run deploy` stay outward-facing
# actions that need Yusuf's explicit OK.

set -euo pipefail

HUB_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$HUB_ROOT/career/knowledge.md"
DST="$HUB_ROOT/blog/workers/chat/knowledge.md"
BUILD_CONTEXT="$HUB_ROOT/blog/workers/chat/scripts/build-context.js"

if [[ ! -f "$SRC" ]]; then
    echo "ERROR: source missing: $SRC" >&2
    exit 1
fi

if [[ ! -f "$BUILD_CONTEXT" ]]; then
    echo "ERROR: build-context.js missing: $BUILD_CONTEXT" >&2
    exit 1
fi

if diff -q "$SRC" "$DST" >/dev/null 2>&1; then
    echo "knowledge.md already in sync."
else
    cp "$SRC" "$DST"
    echo "copied career/knowledge.md -> blog/workers/chat/knowledge.md"
fi

echo "rebuilding blog chat context..."
cd "$HUB_ROOT/blog"
node "$BUILD_CONTEXT"

echo
echo "Done. To ship:"
echo "  cd blog/workers/chat && npx wrangler deploy     # ⚠️ public — needs Yusuf's OK"
echo "  cd blog && npm run deploy                       # ⚠️ public — rebuilds gh-pages"
