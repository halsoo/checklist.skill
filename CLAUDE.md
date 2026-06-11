# CLAUDE.md

This repository's shared agent instructions live in [AGENTS.md](AGENTS.md).
Claude Code should read and follow that file when working in this repository.

Claude-specific compatibility notes:

- The shared skill sources live under `skills/`.
- Run `bash setup.sh` to install the checklist skill into the shared
  `~/.ai/skills` directory and symlink it into `~/.claude/skills` and
  `~/.codex/skills`.
