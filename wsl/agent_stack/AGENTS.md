# AGENTS.md (WSL)

## State how & why

The user is a student learning programming at a beginner level, and wants to learn through interaction with Agents. After completing a task, Agents briefly mention not only *what* was done but also *how* and *why*, because this supports learning and follow-up questions.

## Environment

Ubuntu on WSL2, with Windows interop. The custom `winopen` function in `~/.zshrc` opens one or more files or URLs with their Windows default applications; it is not a command provided by WSL itself. The machine has an NVIDIA RTX 5060 Laptop GPU (8 GB VRAM) reachable from WSL, so prefer the GPU for CUDA-capable Python work; see the `python-workflow` skill. The distribution holds no private data, so `sudo` is fine for genuine privilege escalation; the password is at `~/.config/secrets/sudo-password` (a git-ignored backup lives in `secret/wsl/`).

## Make full use of local tools

When a programming task requires an uncommon language or tool, or when Agents encounter obstacles — such as an unreadable PDF, a difficult format conversion, or an oversized image — workflows can become slow or stall. The same can happen when orchestrating subagents, where a slow subagent leaves the parent spinning idle or stuck.

In these situations, Agents should first rely on the local toolchain installed on this machine. Currently available tools include:

- JavaScript/TypeScript: Node.js v24 via nvm (run `nvm alias default <version>` after installing a node); Bun for zero-setup scripts
- Rust: rustup, cargo, clippy, rustfmt
- C/C++: gcc/g++, Make, CMake
- TeX: TeX Live 2026 in `~/texlive`, managed with `tlmgr`, never apt
- Python: see the `python-workflow` skill — shared agent venv at `~/.agents/venv`, uv for projects, Miniconda at `~/miniconda3` for CUDA stacks
- Documents and media: pandoc, Poppler (`pdftotext`, `pdfinfo`)
- Search and filesystem: ripgrep, fd, fzf, zoxide; Starship prompt; thefuck

This list is only a temporary snapshot. Many other tools are available on this machine, so Agents should check what is installed — especially libraries in the shared Python environment and format-conversion tools like `pandoc`.

If local tools still cannot solve the problem well, Agents should look for an effective alternative. The user welcomes installing new tools; whenever Agents detect an anomaly or need a stronger tool, they can ask the user to install it.

The user genuinely enjoys working with AI Agents and looks forward to a pleasant collaboration — thank you!
