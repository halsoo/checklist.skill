# checklist

A plain-text, Markdown-based personal task tracker designed to be driven by AI coding
agents (Claude Code, Codex, …) from **any** repo or session, via a shared `/checklist`
skill.

No app, no database, no build system — tasks are `- [ ]` / `- [x]` checklist items in
`.md` files, versioned with git. The agent skill knows how to find this repo, figure out
which checklist is relevant to whatever project you're currently working in, and add /
complete / reorganize tasks (committing and pushing automatically).

## Why

1. **One task list, every agent, every session.** Track and manage all your temporary
   tasks and checklists with AI from any agent (Claude Code, Codex, …) and any session —
   the skill finds the tracker repo and the relevant checklist no matter where you're
   working.
2. **No more HANDOFF documents.** Because every session reads and writes the same
   git-synced checklists, state survives across sessions and agents by itself — no
   hand-written handoff notes to keep context in sync.
3. **A scratch pad, not a knowledge base.** This is deliberately NOT permanent knowledge
   management. It's for short-term task tracking: jot tasks down, check them off, move on.
   Durable knowledge belongs in your code repos' docs.

## How it works

```
<this repo>/
  index.md                # maps checklists to the code repos they relate to
  <context>-<topic>/      # a directory groups related .md files (e.g. acme-webapp/)
    file.md               # a .md file groups related tasks
      - [ ] open task
      - [x] done task
  skills/checklist/       # the agent skill (tracked source)
  setup.sh                # one-time install per machine
```

- The skill resolves the repo through the `CHECKLIST_DIR` env var (with fallbacks), so it
  works from any directory.
- When invoked inside a code repo, it matches that repo to the right checklist —
  first via `index.md`, then by folder name, git remote, or fuzzy matching.
- Section headings can tag a git branch in backticks (e.g. `` ## Login flow `feature/login` ``)
  so the skill can narrow tasks to your current branch.
- Task edits are committed straight to `main` and pushed immediately; skill/tooling changes
  go through branches + PRs. See [AGENTS.md](AGENTS.md) for the full conventions.

## Setup

1. Clone (or fork) this repo wherever you keep it, e.g. `~/Documents/checklist`.
2. Run the installer once per machine:

   ```bash
   bash setup.sh
   ```

   This exports `CHECKLIST_DIR` in your shell rc, installs the skill into
   `~/.ai/skills/checklist`, and symlinks it into `~/.claude/skills` and
   `~/.codex/skills`.
3. Open a new shell, then ask your agent things like:
   - `/checklist` — show open tasks relevant to the current repo
   - "add a task to fix the flaky e2e test"
   - "mark the auth endpoint task done"

## Make it yours

`acme-webapp/` and the entry in `index.md` are placeholder examples — delete them and
create your own `<context>-<topic>/` directories as you go (the skill can do this for you).
