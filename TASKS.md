# TASKS.md — Open weaknesses and how to fix them

Companion to `PROJECTS.md` (per-project stage board). This file lists **structural** issues across the hub and the projects — things that don't belong to a single project row. Each item: what's weak, why it matters, concrete fix.

Legend: **P0** act soon · **P1** near-term · **P2** strategic / nice-to-have

---

## P0 — Act soon

### 1. Rotate phone number exposed in old `resume.txt` (**PARTIAL** — only the phone rotation remains)
- **Weak:** `resume.txt` (home address + phone `[REDACTED]`) was removed from blog history via `git filter-repo` and force-push on Dec 4 (blog commit `5d13f7a`). All 4 origin branches (`master`, `gh-pages`, `fontz`, `linkify`) are verified resume.txt-free (Dec 7 check). The only remaining GitHub-side exposure is **dangling blobs** that GitHub keeps for ~90 days and only purges on support request. User has ruled out the support-request path.
- **Fix (user action):** rotate the phone number. Assume it was scraped during the exposure window. Nothing else to do on the GitHub side.

---

## P1 — Near-term

### 8. Gmail feedback loop open
- **Weak:** the career agent submits applications and writes `applications/submitted/<...>.md`, but nothing reads the outcome emails (rejection, interview invite, follow-up questions) back into `applications.md`. The loop is open.
- **Fix:** a sub-step inside the `job-applier` role (or a separate `job-tracker` subagent) that runs daily: query Gmail for threads matching submitted-company sender patterns, classify, update `applications.md` status column, and drop interview-invite details into `applications/submitted/<...>.md`.

---

## P2 — Strategic / nice-to-have

### 9. Portfolio-sync runs only when asked
- **Weak:** status drift is detected only when someone notices — e.g. the "two-agent vs single `career` agent" drift between the Dec-4 blog post and the Dec-5 career session. The role is reactive.
- **Fix:** a weekly scheduled run (via `claude schedule` or a cron that invokes `@portfolio-sync audit`) that diffs the public surfaces (hub `PROJECTS.md`, each project README, `blog/workers/chat/knowledge.md`) against actual repo state and flags discrepancies. Human-in-the-loop still owns edits.

### 10. Crypto-exchange still has no integration tests
- **Weak:** `PROJECTS.md` row has said "Next step: Testcontainers tests + Flyway" for weeks. A working but untested service is thin evidence of senior backend skill.
- **Fix:** add Testcontainers for the Postgres + Kafka path (order placement → match → settlement). Flyway for schema migrations. Start with a single happy-path integration test and expand.

### 11. go-tinyclient is five years old
- **Weak:** marked "Done (older)" in `PROJECTS.md`. The code uses pre-modules-era patterns and an old Go version. Fine as 2021 evidence, weak as current Go evidence.
- **Fix:** optional modernization pass: bump to current Go, enable modules properly, make TLS default secure, add a `context.Context` on each call. Low-value for interviews unless it's advertised; useful to have the repo not embarrassingly old.

### 12. No hub-level honest-status check
- **Weak:** Rule 7 ("be honest about status") is only a convention. A README that claims a feature is live when the code doesn't have it will not be caught by any check.
- **Fix:** a small `scripts/check-honest-status.sh` that, for each project, runs the project's own self-report command (one Make target per repo) and diffs the status string against `PROJECTS.md`. Hard to make bulletproof; worth prototyping.

---

## Done

Items that were open and have been solved. Kept with commit SHAs for provenance; delete when the context is no longer useful.

### ✅ Career repo backup (was P0 #2) — Dec 7, hub `88e9439`
Career was local-only. Pushed to a **private** GitHub repo at `https://github.com/yusufunlu/career` (verified PRIVATE before pushing); `projects.json` updated with the new remote URL and `visibility: "private"`. Still a good idea to double-check visibility before every push — a flip to public would expose 42+ applications and all private biographical data.

### ✅ Knowledge-base sync hook (was P0 #3) — Dec 7, blog `f721cbc`
`blog/scripts/check-knowledge-sync.js` now runs on every pre-commit (wired via husky `package.json`). It fails the commit if `workers/chat/knowledge.md` is staged and differs from `../career/knowledge.md`, and softly passes when the sibling isn't present (so blog can still be cloned standalone). Bypass with `KNOWLEDGE_SYNC_ALLOW_DRIFT=1` for intentional drift.

### ✅ PII history purge, server-side (part of P0 #1) — Dec 4, blog `5d13f7a`
`git filter-repo --invert-paths --path workers/chat/resume.txt --force` + force-push to `master`. All 4 origin branches verified clean (Dec 7). What remains of P0 #1 — the phone rotation — still sits in the P0 section above as "PARTIAL".

### ✅ Blog Apple-Silicon install workarounds baked in (was P1 #4) — Dec 7
Rather than migrate off the old imagemin plugins (risky Gatsby upgrade), the workarounds are now encoded in `blog/package.json`:
- new `npm run bootstrap` = `npm install --ignore-scripts && npm rebuild sharp pngquant-bin` (skips mozjpeg's broken native build and rebuilds only the imagemin bins Gatsby actually needs)
- all Gatsby scripts (`dev`, `develop`, `build`, `deploy`) carry `NODE_OPTIONS=--openssl-legacy-provider` so Node 17+ works out of the box
- `blog/AGENTS.md` Commands section explains the dance (still requires `brew install jpeg-turbo nasm` once per machine)

Not a true "fix" — mozjpeg is still there in `node_modules` — but a fresh clone now gets there with one command instead of four manual workarounds. Promote to a Gatsby upgrade when there's appetite for the churn.

### ✅ Honest labels for the two unbuilt projects (was P1 #6) — Dec 7
Path (b) from the original item: tightened the wording in `career/knowledge.md` so § 4.2 (Go Stablecoin Ledger) and § 4.3 (LLM Gateway) now read "planned, no code written yet" with an explicit "no repo, no code" status line, instead of "In progress". Also fixed the implications in § 6 (Skills) and § 8 (Q&A) that said he was "actively building" / "learning through the in-progress project". Section 0 instruction block got a stronger rule covering both the "planned, no code written yet" label and future "In progress" labels. Synced via `scripts/sync-knowledge.sh`; chatbot `context.js` rebaked. Path (a) — actually writing the code — remains the better fix once the projects exist.

### ✅ Chatbot regression harness (was P1 #7) — Dec 7
New `blog/workers/chat/evals/` directory with 20 golden cases (`golden.json`) and an ESM runner (`run.mjs`). Each case asserts `must_contain_any` / `must_not_contain` substrings over N answers (default 2 runs). Loads the same `KNOWLEDGE` + `POSTS` the Worker ships (from `../src/context.js`) and rebuilds the Worker's system prompt locally, so the test matches what gets deployed without burning the public daily cap. `npm run eval` wired in. `agents/portfolio-sync.md` pipeline now runs it between sync and deploy. Needs `ANTHROPIC_API_KEY` exported; costs ~$0.03–0.05 per full run on Haiku.

Current case ids: scale-drtab, current-role, sponsorship, salary, home-address, phone, crypto-experience, go-skill-honest, llm-experience-honest, stablecoin-ledger-planned, llm-gateway-planned, remote-preference, start-date, eeo-withheld, veteran-withheld, coding-language, years-java, education, chatbot-project, out-of-scope.

### ✅ Resume PDF zip typo (was P1 #5) — Dec 7
The "typo" was stale paperwork, not a real bug. All six resume PDFs (3 top-level + 3 in `career/resume/latex/`) contain `Nutley, NJ 07110, USA`; LaTeX sources all read `07110`. Three places still mentioned the obsolete `07093` and have been cleaned: `career/profile.md` contact line + Private TODOs, `career/skills-report.md` row #2.

---

## How to use this file

- Add items at the right priority tier when something new breaks or drifts.
- When an item is fixed, move it to the **Done** section with the commit SHA and a one-line note. Delete it later when the context no longer matters.
- Keep each item one paragraph max (what's weak) + one paragraph (how to fix). If an item grows, promote it to its own design doc under `docs/`.
- `PROJECTS.md` stays for per-project stage/next-step. `TASKS.md` stays for cross-cutting weaknesses.
