# agents

Skills, agents and settings for Claude Code and OpenCode.

|                      | Do this                                                    |
| -------------------- | ---------------------------------------------------------- |
| **New agent**        | create `.agents/agents/<name>.md`, run `link-agents`       |
| **New skill**        | create `.agents/skills/<name>/SKILL.md`, run `link-agents` |
| **Edit**             | just save, no command needed                               |
| **Rename or delete** | run `link-agents`                                          |
| **New machine**      | run `./agents/.local/bin/link-agents` from the repo root   |

Restart open sessions after any change.

- Agents that need `model` or `tools` go in `.claude/agents/` or `.config/opencode/agents/`.
- This repo is public: add work-related files to the root `.gitignore`.

## What `link-agents` does

Each file exists once, here. `link-agents` puts symlinks (not copies) to it where each harness
looks, and removes links to files that are gone:

| Here                 | Linked into                                              |
| -------------------- | -------------------------------------------------------- |
| `.agents/agents/*`   | `~/.claude/agents/` and `~/.config/opencode/agents/`     |
| `.agents/skills/*`   | `~/.claude/skills/` (OpenCode reads `~/.agents/skills/`) |
| `.claude/*`          | `~/.claude/` (Claude Code only)                          |
| `.config/opencode/*` | `~/.config/opencode/` (OpenCode only)                    |
