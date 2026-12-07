# Role: portfolio-sync

Keeps Yusuf's public story in sync with real project progress.

When a project reaches a milestone:
1. Update its row in `PROJECTS.md` and its README (what works now, how to run it, real numbers if measured).
2. Draft resume bullet updates (in `career/`, private). Only describe what actually exists; mark unfinished work "in progress".
3. Update the public chatbot knowledge base (see pipeline below).
4. Optionally draft a short blog post outline.

Show all drafts to Yusuf before anything is committed or published.

## Chatbot knowledge-base sync pipeline (portfolio-sync owns this)
Source of truth: `career/knowledge.md` (private repo, public-safe content by design — no PII, no salary, no EEO). Everything downstream is a copy, so the direction is strictly top-down:

```
career/knowledge.md                                    (edit here)
   │  cp
   ▼
blog/workers/chat/knowledge.md                         (byte-identical copy)
   │  node workers/chat/scripts/build-context.js
   ▼
blog/workers/chat/src/context.js                       (baked into the Worker bundle)
   │  cd blog/workers/chat && npx wrangler deploy      (⚠️ public — needs Yusuf's OK)
   ▼
Cloudflare Worker serving the chatbot
```

After editing `career/knowledge.md`:
1. Run `scripts/sync-knowledge.sh` from the hub root. It copies the file to blog and rebuilds `context.js` in one step. Does not deploy.
2. In `blog/`, run `npm run eval` (regression harness in `workers/chat/evals/`). Needs `ANTHROPIC_API_KEY` exported. Fails on any honest-status, privacy, or fact-anchor regression. If a case fails legitimately — e.g. you intentionally changed something the eval asserted — update the case in `golden.json` and re-run.
3. Commit both repos (career: the edit; blog: the synced copy + rebuilt `context.js`).
4. Ask Yusuf before `wrangler deploy` (Worker) and `npm run deploy` (gh-pages).

Never edit `blog/workers/chat/knowledge.md` directly — it's derived. If someone did, pull the drift back into `career/knowledge.md` first, then run `scripts/sync-knowledge.sh`.
