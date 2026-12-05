---
name: global-skills
description: How the user's global agent skills are stored and synced between machines. Use before you create, edit, rename, or delete a global skill (anything in ~/.agents/skills, ~/.claude/skills, or ~/.gemini/config/skills), or when the user asks to add a skill for all their projects.
---

# Global skills

The user's global skills live in their dotfiles repo, which chezmoi syncs to all their machines. One copy of each skill works in Codex, Claude Code, and Antigravity.

## Where things are

- `~/.agents/skills/` is a symlink to the `skills/` folder in the chezmoi source (`chezmoi source-path` prints where that is, usually `~/.local/share/chezmoi`). Editing a skill there edits the git copy directly.
- Codex reads `~/.agents/skills/` itself.
- Claude Code reads `~/.claude/skills/<name>` and Antigravity reads `~/.gemini/config/skills/<name>`. Each of those is a symlink to `~/.agents/skills/<name>`, made by the `run_after_link_agent_skills.sh` script in the chezmoi source.
- Leave the other entries in `~/.claude/skills/` and `~/.codex/skills/` alone, like `synced/` and `.system/`. The tools manage those.

## Adding or changing a skill

1. Check `git -C "$(chezmoi source-path)" status` first. Other agents or machines may have changed things. Don't undo changes you didn't make.
2. Write `~/.agents/skills/<name>/SKILL.md` with `name` and `description` in the frontmatter. The folder name must match `name`.
3. After adding, renaming, or deleting a skill, update the links:
   `sh "$(chezmoi source-path)/run_after_link_agent_skills.sh"`
   Run this rather than `chezmoi apply`, which also overwrites hand edits in the user's other dotfiles. Editing an existing skill needs no extra step.
4. New sessions see the change. Sessions that are already running may not.

Skill installers often put skills somewhere else, like `~/.codex/skills/`. To make one global, move its folder into `~/.agents/skills/` and run the link script.

## Rules

- The dotfiles repo is public. Never put secrets, tokens, private hostnames, IPs, or personal details in a skill.
- A skill that only makes sense for one project belongs in that project instead: `.agents/skills/<name>/` for Codex and Antigravity, plus `.claude/skills/<name>/` for Claude Code.
- If a skill comes from somewhere else, keep a line at the bottom with its source and license.
- Don't commit or push unless the user asks. When they do:
  ```sh
  cd "$(chezmoi source-path)"
  git add skills && git commit -m "skills: <what changed>" && git push
  ```
  Commit straight to `main`. Other machines get the change with `chezmoi update` (or the `update` shell command), which also links any new skills.
