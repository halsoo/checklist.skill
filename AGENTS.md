# AGENTS.md

This file provides shared guidance for AI coding agents working in this repository.

## What this repository is

A personal task-management space written entirely in plain-text Markdown. There is no
application, build system, or test suite; tasks live as Markdown checklist items in `.md`
files. Treat this as a structured notes repository, not a software project.

## Structure & conventions

- **Tasks** are Markdown checklist items: `- [ ]` (open) / `- [x]` (done).
- **A `.md` file** groups related tasks (e.g. a project's tasks, or a topic).
- **A top-level directory** groups related `.md` files (e.g. `acme-webapp/`).
- **Nesting is flat by design. Do not create nested directories.** The hierarchy is exactly
  two levels: `directory/ -> file.md -> checklist items`. Keep it that way for clarity.

## Directory naming convention

Directories use short, lowercase, hyphen-joined names of the form
`<context>-<topic>`; e.g. `acme-webapp` = company `acme` + project `webapp`. Follow this
simple pattern when creating new groupings; prefer concise names over descriptive ones.

## The checklist index (`index.md`)

The repo-root `index.md` is a loose map from checklist files/directories to the code repos
they relate to (not 1:1). The checklist skill consults it first to resolve the relevant
checklist for the current session. Keep it current as repos/groupings change; **edit it
directly on `main`** (it is treated like task content, not meta work). The root `index.md` is
NOT a task file; ignore it when listing tasks (nested files like `acme-webapp/index.md` are).

## Setup & tooling

- `setup.sh` (run once per machine) exports `CHECKLIST_DIR` (this repo's path) into the
  shell rc file, installs `skills/checklist/` into the shared `~/.ai/skills/checklist`
  directory, and symlinks it into supported agent-specific skill directories
  (`~/.claude/skills` and `~/.codex/skills`).
- `skills/checklist/SKILL.md` is the tracked source of the checklist skill. Edit it here;
  then re-run `setup.sh` so the user-scoped installed copy is updated.
- The skill references `$CHECKLIST_DIR`, never a hardcoded path.
- `AGENTS.md`, `CLAUDE.md`, `setup.sh`, and `skills/` are NOT task files; ignore them when
  listing tasks.

## Working in this repo

- When asked to add, complete, or reorganize tasks, edit the Markdown directly.
- Completing a task means flipping `- [ ]` to `- [x]`; do not delete it unless asked.

## Git workflow policy

**Stay in sync with the remote at all times:**

- **Before reading from `main`** (listing/checking tasks, or starting any work off `main`),
  always `git pull origin main` first so you act on the latest state.
- **After any commit on `main`**, `git push origin main` immediately so the remote never
  lags behind local.

The kind of change decides whether it goes on `main` directly or through a branch + PR:

- **`.md` checklist changes** (adding/completing/reorganizing tasks) are committed
  **directly to `main`**. Never branch or open a PR for task-content edits.
- **Branch only for LLM-related or meta work**; e.g. agent skill maintenance
  (`skills/`), or scripts for rule-based retrieval (`setup.sh` and similar tooling).
  Everyday task edits do not get a branch.
- **Create the dedicated branch from the most recent commit on `main`** (branch off the
  current `main` tip, not from another branch or an older commit).
- **Do all work on that branch inside a git worktree**, not in the main checkout. This keeps
  `main` free for task-content reads/writes and avoids branch-switch complications. E.g.
  `git worktree add ../checklist-<branch> <branch>`; work there; remove it when the PR merges.
- **Merge a branch only by opening a GitHub PR.** Do not fast-forward/merge such branches
  into `main` locally; the PR is the merge gate.
- **Merge the PR using "Squash and merge"** (not a merge commit or rebase merge).
- **The squash commit message must start with `PR: (<PR NO.>) ...`**, where `<PR NO.>` is
  replaced by the real PR number including the hashtag; e.g. `PR: (#7) Update checklist skill`.

**After opening a PR, follow up immediately:**

1. **If the PR is not cleanly mergeable** (conflicts), stop and resolve it with the user's
   guidance; do not force a merge.
2. **If the PR is cleanly mergeable**, complete it without waiting:
   1. Merge it per the rules above (Squash and merge, `PR: (<PR NO.>) ...` message).
   2. `git checkout main`.
   3. `git pull origin main`.
   4. Delete the PR's branch **both locally and on the remote**, and remove its worktree.
