#!/bin/sh
# Link each global agent skill into the tools that don't read ~/.agents/skills.
#
# ~/.agents/skills is a symlink to this repo's skills/ folder
# (dot_agents/symlink_skills.tmpl), so agents edit the git copy directly.
# Codex reads ~/.agents/skills itself. Claude Code and Antigravity only read
# their own folders, so each skill gets a symlink there. Links go one per
# skill because those folders also hold the tools' own skills (like
# ~/.claude/skills/synced), which this leaves alone.
#
# run_after_: runs on every `chezmoi apply`. Safe to repeat, and safe to run
# by hand after adding, renaming, or deleting a skill.

set -eu

SRC="$HOME/.agents/skills"
[ -d "$SRC" ] || exit 0

link_into() {
  dest="$1"
  mkdir -p "$dest"

  # Remove links to skills that no longer exist.
  for link in "$dest"/*; do
    [ -L "$link" ] || continue
    case "$(readlink "$link")" in
      "$SRC"/*) [ -e "$link" ] || rm "$link" ;;
    esac
  done

  for skill in "$SRC"/*/; do
    [ -f "$skill/SKILL.md" ] || continue
    name="$(basename "$skill")"
    target="$dest/$name"
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$SRC/$name" ]; then
      continue
    fi
    if [ -e "$target" ] || [ -L "$target" ]; then
      echo "skills: skipping $target, something else is already there" >&2
      continue
    fi
    ln -s "$SRC/$name" "$target"
  done
}

if [ -d "$HOME/.claude" ]; then
  link_into "$HOME/.claude/skills"
fi
if [ -d "$HOME/.gemini" ]; then
  link_into "$HOME/.gemini/config/skills"
fi
