---
name: checklist
description: View, add, complete, and reorganize the user's personal tasks in their plain-text Markdown task tracker. Use when the user mentions their tasks, todos, checklist, or asks what they need to do — from any repo or session.
---

# Checklist — personal task tracker

The user keeps a plain-text task-management repo whose path is stored in the
`$CHECKLIST_DIR` environment variable. This skill operates on that repo from any
session/repo.

## Default behavior

When invoked with no specific instruction (e.g. bare `/checklist`, or "check my tasks"),
**show the relevant open tasks**: locate the repo, run the relevant-checklist matching
(see "Finding the relevant checklist" — folder/remote/fuzzy + git-branch narrowing), and
list the open (`- [ ]`) items from the matched checklist, grouped by file. State which
checklist was matched. If a specific action (add/complete/reorganize) is requested instead,
do that rather than the default.

## Locating the repo (do this first)

Resolve the repo path before any operation, using this cascade and stopping at the first
that yields a path:

1. **Read the env var:**
   ```bash
   echo "$CHECKLIST_DIR"
   ```
2. **Check the terminal config** (the env var may be exported there but not loaded into the
   current shell). Grep the shell rc files for the export and read its value:
   ```bash
   grep -h '^export CHECKLIST_DIR=' ~/.zshrc ~/.bashrc ~/.bash_profile ~/.profile 2>/dev/null \
     | tail -n1 | sed -E 's/^export CHECKLIST_DIR=//; s/^"//; s/"$//'
   ```
   If found, use that path for this session.
3. **Check installed skill metadata** (created by `setup.sh` for agents that don't inherit
   shell rc exports):
   ```bash
   for p in ~/.ai/skills/checklist/CHECKLIST_DIR ~/.codex/skills/checklist/CHECKLIST_DIR ~/.claude/skills/checklist/CHECKLIST_DIR; do
     [ -f "$p" ] && { cat "$p"; break; }
   done
   ```
   If found, use that path for this session.
4. **Run setup.sh** — if neither yields a path, the repo isn't set up. If an agent-specific
   skill symlink points directly at the tracked repo source, derive the repo and run setup:
   ```bash
   link=""
   for p in ~/.codex/skills/checklist ~/.claude/skills/checklist; do
     [ -L "$p" ] && { link="$p"; break; }
   done
   repo="$(cd "$(dirname "$(readlink "$link")")/.." && pwd)"
   [ -f "$repo/setup.sh" ] || repo="$(cd "$repo/.." && pwd)"
   bash "$repo/setup.sh"
   ```
   Then use `$repo`. If even this fails, ask the user for the repo path and tell them to run
   `setup.sh` there.

## Structure (strictly two levels — never nest deeper)

```
$CHECKLIST_DIR/
  <context>-<topic>/      # top-level directory groups related .md files
    file.md               # a .md file groups related tasks
      - [ ] open task      # checklist items
      - [x] done task
```

- Directory names: short, lowercase, hyphen-joined, `<context>-<topic>` form
  (e.g. `acme-webapp` = company `acme` + project `webapp`).
- `.md` files may also live at the repo root (not only inside directories).
- Do NOT create nested subdirectories. The hierarchy is exactly: dir → file → items.

## Files to ignore (these are not task files)

When scanning for tasks, exclude `CLAUDE.md`, `setup.sh`, the repo-root `index.md` (the
checklist index, see below), and everything under `skills/`. Note: nested files like
`acme-webapp/index.md` ARE task files — only the repo-root `index.md` is excluded.

## Finding the "relevant" checklist (current session's context)

When invoked from inside another repo/project, default to the checklist directory or `.md`
file relevant to that context instead of listing everything. Resolve it with this cascade,
stopping at the first confident match:

0. **By index (check this first)** — read `$CHECKLIST_DIR/index.md`, which loosely maps
   checklist files/directories to their code repos. If an entry's match hints (repo paths,
   globs, or keywords) match the current context — cwd path (`$PWD`), git remote
   (`git remote get-url origin`), or folder name — use that entry's checklist. This takes
   priority over the steps below; only fall through if no index entry matches.
1. **By folder name** — compare the current repo's directory basename (`basename "$PWD"`,
   or the git repo root's name) against checklist directory/file names. Exact or
   case-insensitive match wins (e.g. cwd `acme-webapp` → `$CHECKLIST_DIR/acme-webapp/`).
2. **By git remote / path** — if step 1 is inconclusive, derive keywords from the git remote
   URL (`git remote get-url origin`) and the full working path, then match those keywords
   against checklist directory/file names.
3. **Fuzzy match (no confirmation)** — if still inconclusive, pick the checklist dir/file with
   the highest name similarity to the context and use it directly.

Only after every step fails to yield a confident match, ask the user which checklist they
mean (or fall back to showing all). When a relevant checklist is chosen, briefly state which
one (e.g. "Showing tasks from `acme-webapp/` (matched current repo)") so the basis is visible.

### Narrowing to items by git branch

Within the matched checklist file, a section heading may tag itself with a branch name in an
inline-code block — e.g. `` ## Login flow `feature/login` ``. To surface only the items for
the current branch, get it with `git branch --show-current` and match that name against the
inline-code (backtick) spans in section headings; show the items under the matching heading.
If no heading matches the branch, fall back to the whole file.

## Capabilities

### View / list tasks
1. Find task files: search `$CHECKLIST_DIR` for `*.md`, excluding the ignored files above.
2. Read them and summarize. By default show **open** items (`- [ ]`); show done (`- [x]`)
   only if asked. Group output by directory/file so the source is clear.
3. Support filtering by directory or file when the user names one.

### Add tasks
1. Determine the target file from the user's request. If they name a group/topic, map it to
   an existing `.md` file or directory; otherwise ask which file, or use an obvious default.
2. If a new directory is needed, name it with the `<context>-<topic>` convention and confirm.
   Create the dir/file as needed — but never a nested subdirectory.
3. Append the new item as `- [ ] <task>` under the appropriate file/section.

### Complete tasks
1. Locate the matching item (confirm if ambiguous).
2. Flip `- [ ]` to `- [x]` in place. Do NOT delete completed items unless explicitly asked.

### Reorganize
1. Move tasks between files, or split/merge files, by editing the Markdown directly.
2. May create new top-level directory or file groupings (following the naming convention).
3. Preserve each item's done/open state when moving. Keep the structure flat.

### Commit (automatic — after every change)
Commit automatically after **every** change to the task repo (add/complete/reorganize, or
any other edit) — do not wait for the user to ask:
1. Always scope git to the task repo so the current working directory's repo is never
   touched: `git -C "$CHECKLIST_DIR" add -A && git -C "$CHECKLIST_DIR" commit -m "<msg>"`.
2. `.md` checklist changes are committed **directly to `main`** — never branch or open a PR
   for task content. (Branch + PR is only for skill/script/meta work, which this skill does
   not do.) If `$CHECKLIST_DIR` is not on `main`, point that out before committing.
3. Use a short, descriptive message (e.g. `add task to acme-webapp`, `complete: ship login flow`).
   No co-author footer — this is a personal log.
4. **Push immediately** after committing on `main`: `git -C "$CHECKLIST_DIR" push origin main`,
   so the remote never lags behind.

## Notes
- **Agent compatibility:** the tracked skill source lives at `$CHECKLIST_DIR/skills/checklist`.
  `setup.sh` copies it into `~/.ai/skills/checklist` and symlinks that shared installed copy
  into `~/.claude/skills/checklist` and `~/.codex/skills/checklist`, so Claude Code and Codex
  use the same instructions. It also writes `~/.ai/skills/checklist/CHECKLIST_DIR` so agents
  can locate the checklist repo without relying on shell startup files.
- **Stay in sync:** before reading tasks (default view, listing, or any read off `main`),
  `git -C "$CHECKLIST_DIR" pull origin main` first so you act on the latest state. After any
  commit on `main`, push it right away (see Commit step 4).
- Git policy: task-content (`.md`) commits go straight to `main`. Skill/script/meta work goes
  on a dedicated branch cut from the latest `main` tip, done inside a git worktree (not the
  main checkout), and merged only via a GitHub PR using "Squash and merge" with a commit
  message starting `PR: (<PR NO.>) ...` (real PR number + hashtag). After opening such a PR:
  if it conflicts, resolve with the user; if it is cleanly mergeable, merge it, checkout
  `main`, pull, then delete the branch (local + remote) and remove its worktree. See
  `$CHECKLIST_DIR/CLAUDE.md` for details.
