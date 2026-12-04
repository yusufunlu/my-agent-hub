# my-agent-hub

How I organize my projects so **AI coding agents**, from any vendor, can work on them effectively, and so I can steer all of them from one place.

## The idea

```
                 ┌─────────────────────────────┐
                 │  Hub agent (coordinator)    │  started in this folder
                 │  reads AGENTS.md +          │  knows every project,
                 │  PROJECTS.md                │  not their internals
                 └──────────────┬──────────────┘
          ┌─────────────────────┼─────────────────────┐
          ▼                     ▼                     ▼
  crypto-exchange/          blog/              go-stablecoin-ledger/  ...
  own git repo              own git repo       own git repo
  own AGENTS.md             own AGENTS.md      own AGENTS.md
  (project agent)           (project agent)    (project agent)
```

- **Hub = coordinator.** An agent started here sees the project index, shared rules, and cross-project relations (e.g. "when the ledger ships, update the resume and the blog chatbot context").
- **Project = specialist.** An agent started inside a project loads the hub rules *plus* that project's own instructions (architecture, commands, conventions). Instruction files merge from the repo root down to the working folder.
- **Each project keeps its own git history.** The hub repo only tracks its own files; project folders are git-ignored.

## Getting started
```bash
git clone <this repo> my-agent-hub && cd my-agent-hub
scripts/sync-projects.sh     # clones every project listed in projects.json
```
Any agent started here is told (in AGENTS.md) to run the same script first.

## Agent-agnostic by design

| Concern | Where it lives | Why |
|---|---|---|
| Instructions | `AGENTS.md` (hub and per project) | Emerging cross-tool standard (Codex, Cursor, ...). |
| Claude Code | `CLAUDE.md` = `@AGENTS.md` | Thin import, no duplicated content. |
| Roles / subagents | `agents/*.md` (neutral prose) | `.claude/agents/*` are thin wrappers; other tools can wrap the same docs. |
| Status & hand-off | `PROJECTS.md` | Any agent updates it when done, so the next agent (or tool) picks up. |
| Durable knowledge | in-repo markdown | Tool memory is vendor-specific; repo files are not. |

## Rules every agent follows
Ask before pushing or publishing · never commit secrets · knowledge in the repo · update the status board · one writer per repo · explain code (I'm learning Go & LLM engineering) · never overstate in-progress work. Full text in [AGENTS.md](AGENTS.md).

## Projects
See [PROJECTS.md](PROJECTS.md).
