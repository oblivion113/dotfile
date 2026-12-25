# Dotfiles

My personal configuration for [macOS](macos/) and [WSL](wsl/). Both directories contain shell settings in `shell/`. The macOS directory also contains my [Neovim configuration](macos/neovim/).

## Shared agent instructions and skills

[macos/agent_stack/](macos/agent_stack/) and [wsl/agent_stack/](wsl/agent_stack/) hold the global instructions and skills I share across Pi, Claude Code, and Codex. Each harness uses its own configuration paths. Symlink those paths to the files in the appropriate platform directory so that one edit applies to every linked harness on that machine.

For example, Pi on macOS uses these symlinks:

| Symlink in Pi | Target in this repository |
| --- | --- |
| `~/.pi/agent/AGENTS.md` | [macos/agent_stack/AGENTS.md](macos/agent_stack/AGENTS.md) |
| `~/.pi/agent/skills/<name>` | `macos/agent_stack/skills/<name>/` |

Link each skill directory rather than just `SKILL.md` so relative paths to references and scripts still work.
