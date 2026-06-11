#!/usr/bin/env bash
#
# setup.sh - install the checklist task tracker for use from any shell/repo.
#
#   1. Exports CHECKLIST_DIR (this repo's path) into your shell rc file.
#   2. Installs the checklist skill into ~/.ai/skills/checklist.
#   3. Symlinks it into supported agent skill directories (~/.claude, ~/.codex).
#
# Idempotent: safe to re-run after moving the repo or editing the skill.

set -euo pipefail

# Absolute path to this repo (the directory containing this script).
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- 1. Export CHECKLIST_DIR into the default shell's rc file ----------------
case "${SHELL:-}" in
  */zsh)  RC_FILE="$HOME/.zshrc" ;;
  */bash) RC_FILE="$HOME/.bashrc" ;;
  *)      RC_FILE="$HOME/.profile" ;;
esac

MARKER="# >>> checklist (CHECKLIST_DIR) >>>"
END_MARKER="# <<< checklist (CHECKLIST_DIR) <<<"

touch "$RC_FILE"
# Remove any previous block we added, then append a fresh one.
if grep -qF "$MARKER" "$RC_FILE"; then
  tmp="$(mktemp)"
  sed "/$(printf '%s' "$MARKER" | sed 's/[][\.*^$/]/\\&/g')/,/$(printf '%s' "$END_MARKER" | sed 's/[][\.*^$/]/\\&/g')/d" "$RC_FILE" > "$tmp"
  mv "$tmp" "$RC_FILE"
fi
{
  echo "$MARKER"
  echo "export CHECKLIST_DIR=\"$REPO_DIR\""
  echo "$END_MARKER"
} >> "$RC_FILE"
echo "✓ CHECKLIST_DIR exported in $RC_FILE -> $REPO_DIR"

# --- 2. Install the skill into the shared user-scoped skill directory --------
AI_HOME="${AI_HOME:-$HOME/.ai}"
DEST="$AI_HOME/skills/checklist"
mkdir -p "$DEST"
cp "$REPO_DIR/skills/checklist/SKILL.md" "$DEST/SKILL.md"
printf '%s\n' "$REPO_DIR" > "$DEST/CHECKLIST_DIR"
echo "✓ Installed checklist skill into $DEST"

# --- 3. Symlink the shared skill into agent-specific skill directories -------
link_skill() {
  parent="$1"
  name="$2"
  link="$parent/$name"
  mkdir -p "$parent"
  if [ -L "$link" ]; then
    ln -sfn "$DEST" "$link"
    echo "✓ Linked $link -> $DEST"
  elif [ -e "$link" ]; then
    echo "Not replacing existing non-symlink $link" >&2
    echo "To switch it manually: mv '$link' '${link}.backup' && ln -s '$DEST' '$link'" >&2
  else
    ln -s "$DEST" "$link"
    echo "✓ Linked $link -> $DEST"
  fi
}

link_skill "$HOME/.claude/skills" checklist
link_skill "$HOME/.codex/skills" checklist

echo
echo "Done. Open a new shell (or 'source $RC_FILE') so CHECKLIST_DIR takes effect."
