# AGENTS.md: Hub instructions (agent-agnostic)

This is the **hub** for Yusuf Unlu's projects. Any coding agent (Claude Code, OpenAI Codex, Cursor, Gemini CLI, ...) working here should read this file first. Tool-specific files such as `CLAUDE.md` only point back here.

## First step in every session: sync the projects
The hub repo contains only the coordination files. The projects themselves are separate git repos listed in **`projects.json`**. Before doing anything else, run:
```bash
scripts/sync-projects.sh
```
It clones any missing project into its folder and fast-forwards clean ones. It never touches repos with uncommitted changes or unpushed commits; it only reports them (`DIRTY`, `AHEAD`, `DIVERGED`). Read its output and mention anything that needs Yusuf's attention.

To add a project: add an entry to `projects.json` (folder, repo, branch, visibility, summary), add a row to `PROJECTS.md`, and run the script. Local-only projects use `"repo": null`.

## Role of an agent started at the hub
You are the **coordinator** (the higher agent). You know which projects exist, their status, and how they relate. You do **not** hold their details: each project has its own `AGENTS.md`.
- For cross-project work (planning, status, keeping docs in sync), work from here.
- For coding inside a project, prefer a separate session started in that project's folder. You can also delegate to the roles in `agents/`.

## Owner's goal
Build public evidence of senior backend skills in **Go, crypto/blockchain, and LLM/agent systems** on top of 14 years of Java/Kafka/distributed-systems experience. Keep the resume and the blog's recruiter chatbot in sync with project progress.

## Projects
- `projects.json`: machine-readable list (what to clone, and from where)
- `PROJECTS.md`: human-readable status board (stage, next step)
Each project folder is its **own git repository**; the hub repo ignores them via `.gitignore`.

## Shared rules (all agents, all projects)
1. **Ask before outward-facing actions:** `git push`, creating repos, changing repo visibility, publishing, deploying, sending messages.
2. **Never commit secrets:** API keys, private keys, `.env*`, wallet keys. Testnets only for blockchain work unless Yusuf says otherwise.
3. **Knowledge lives in the repo, not in tool memory.** Durable decisions go into the project's `AGENTS.md` or `docs/`, so any agent (from any vendor) can continue.
4. **Hand-off:** when you finish a unit of work, update that project's row in `PROJECTS.md` (stage, next step).
5. **One writer at a time per repo.** If another agent may be active, use a branch or worktree.
6. **Teaching mode for new languages:** Yusuf is learning Go and LLM engineering. Explain non-obvious code and design choices; he must be able to defend every line in an interview.
7. **Be honest about status:** never describe in-progress work as finished in READMEs, resumes, or chatbot context.

## Roles (`agents/`)
Neutral role descriptions any tool can use. Claude Code only discovers subagents in `.claude/agents/`, so each role has a small wrapper there (name + description + "follow agents/<name>.md").

To add a role: create `agents/<name>.md`, add a wrapper in `.claude/agents/<name>.md` (and for other tools if used), then list it below.
- `agents/project-dev.md`: implements features inside one project
- `agents/reviewer.md`: reviews diffs for correctness, security, clarity
- `agents/portfolio-sync.md`: propagates project milestones to the README, resume notes, and the chatbot context

## Layout
```
my-agent-hub/
  AGENTS.md      this file (source of truth)
  CLAUDE.md      imports AGENTS.md for Claude Code
  PROJECTS.md    status board / hand-off point (per-project stage)
  TASKS.md       cross-project weaknesses + concrete fixes
  projects.json  project list for scripts/sync-projects.sh
  scripts/       hub tooling (sync-projects.sh, sync-knowledge.sh)
  README.md      public explanation of the setup
  agents/        neutral role definitions
  .claude/       Claude Code wrappers (.claude/agents/ point to agents/)
  <project>/     each project = its own git repo (ignored by the hub)
```
