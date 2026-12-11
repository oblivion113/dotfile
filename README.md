# dotfiles

Personal configuration for macOS and WSL, managed as two completely independent trees.

Each platform owns a self-contained directory with its own manifest (`macos/manifest.toml` and `wsl/manifest.toml`). Even when files match across machines, they are kept separately under `macos/` and `wsl/` rather than factored into shared folders, so either side can diverge without affecting the other.

```
macos/
  manifest.toml   repo-to-device mappings for macOS
  neovim/         standalone init.lua + nvim-pack-lock.json
  shell/          .zshrc, .zshenv, .zprofile, .condarc, fzf/search config
  skills/         agent skills linked into pi and Antigravity
  sysprompt/      global AGENTS.md
wsl/
  manifest.toml   repo-to-device mappings for WSL
  shell/          .zshrc, .zshenv, .zprofile, .condarc, fzf/search config
  skills/         agent skills linked into pi and Antigravity (plus wsl-remote-access)
  sysprompt/      global AGENTS.md
sync.py           sync utility (Python 3.11+ stdlib only)
secret/           local-only backups, git-ignored (macos/, wsl/)
```

Neovim configuration lives under `macos/` only; WSL does not track Neovim configs.

## Borrowing these configs

This repository is public. The most reusable pieces are the agent skills under `macos/skills/` and `wsl/skills/`, the global `AGENTS.md` files in `sysprompt/`, and `sync.py`, which needs only a platform `manifest.toml` to map repository paths to device paths.

Credentials, hostnames, and internal addresses are excluded from version control. Keep that boundary if you adapt these files.

## Shell and local secrets

Both machines run zsh with self-contained startup files (`.zshrc`, `.zshenv`, `.zprofile`), `.condarc`, fzf options (`~/.config/fzf/fzfrc`), and a shared search ignore file (`~/.config/search/ignore`). All shell files are `copy` entries: the live files under `~` are real files rather than symlinks, so after tuning a file locally, `push` it back to the repo, and `pull` on a fresh machine.

`secret/` is git-ignored and omitted from both manifests. Live secrets reside in `~/.config/secrets/` (directory mode `0700`, files mode `0600`), with manual backups under `secret/<platform>/`:

- **macOS:** `keys.sh` backs up `~/.config/secrets/keys.sh` (currently `CONTEXT7_API_KEY`).
- **WSL:** `windows.sh` (Windows host details such as `$WIN`), `sudo-password`, and `tailscale` (node IPs for `wsl-remote-access`), plus `keys.sh` if present.

Never put secret values in tracked files, command output, or docs. When updating a secret, update both the live file and its backup while keeping mode `0600`. Non-interactive shells do not source `.zshrc`, so source the live secret file explicitly in automation and never echo its contents.

## Syncing

`sync.py` detects the host platform (`macos` or `wsl`) and reads `<platform>/manifest.toml`. Each manifest defines two tables:

- `[link]` — device paths are symlinks pointing into `<platform>/`, so repo edits take effect immediately. A link entry may specify a list of targets (used to link each skill into both `~/.pi/agent/skills/` and `~/.gemini/config/skills/`).
- `[copy]` — independent files synced explicitly with `push` and `pull`.

```sh
./sync.py status              # show sync state (and newer side when drifted)
./sync.py diff                # unified diff of drifted copy entries
./sync.py push   [name...]    # device -> repo  (copy entries)
./sync.py pull   [name...]    # repo -> device  (copy entries + create symlinks)
./sync.py relink [name...]    # recreate symlinks for link entries
./sync.py refresh             # repair stale source paths after moving files
```

Pass entry names to act on a subset (for example `./sync.py push zshrc nvim-init`), and `-y` to skip confirmation prompts. Pass `-p macos` or `-p wsl` to inspect repo sources (`status`) or run `refresh` for the other platform; device-modifying commands refuse to run when `-p` does not match the host.

Typical workflows:

- **Tuned a local config:** edit `~/.zshrc`, run `./sync.py push zshrc`, and commit.
- **Fresh machine:** clone the repo and run `./sync.py pull`.
- **Moved files inside `<platform>/`:** run `./sync.py refresh` to update `manifest.toml` in place, then `./sync.py relink` to update symlinks on the device.
- **Added a new config:** add one line under `[link]` or `[copy]` in `<platform>/manifest.toml`, then run `./sync.py push <name>` (for a new copy entry already on the device) or `./sync.py pull <name>`.

## For Agents

`macos/` and `wsl/` are independent. Do not reintroduce shared or common folders between them, and check which platform a task targets before editing.

For linked entries (`AGENTS.md` and skills), edit files inside this repository rather than through `~/.pi/agent/` or `~/.gemini/config/` symlinks. If you move tracked files within `<platform>/`, run `./sync.py refresh` and `./sync.py relink`, and keep `<platform>/manifest.toml` in the same commit.

### Choosing sync direction

`./sync.py push` and `./sync.py pull` overwrite the destination side, so verify direction before running either:

1. Run `./sync.py status` first. For any drifted copy entry, `status` compares mtimes and reports which side is newer (`device newer` or `repo newer`), and `push`/`pull` warn before overwriting a newer file.
2. Run `./sync.py diff <name>` to confirm the change matches what you expect.
3. If timestamps tie, if a background tool touched one side, or if the diff looks inverted, stop and ask the user rather than guessing.
