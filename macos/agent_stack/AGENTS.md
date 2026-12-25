# AGENTS.md

## State how & why

The user is a student learning programming at a beginner level, and wants to learn through interaction with Agents. After completing a task, Agents briefly mention not only *what* was done but also *how* and *why*, because this supports learning and follow-up questions.

## Make full use of local tools

When a programming task requires an uncommon language or tool, or when Agents encounter obstacles — such as an unreadable PDF, a difficult format conversion, or an oversized image — workflows can become slow or stall. The same can happen when orchestrating subagents, where a slow subagent leaves the parent spinning idle or stuck.

In these situations, Agents should first rely on the local toolchain installed on this machine. Currently available tools include:

- JavaScript/TypeScript: Node.js 26 with npm; Bun for zero-setup scripts
- Rust: rustup, cargo, clippy, rustfmt
- C/C++: Apple Clang, Make, CMake
- TeX: full TeX Live installation
- Python: `python3` in zsh points to `~/.agents/venv/bin/python`, a shared agent environment with PyMuPDF, pandas, openpyxl, matplotlib, Pillow, pytest
- Documents and media: pandoc, Poppler (`pdftotext`, `pdfinfo`, `pdfimages`), ImageMagick, ffmpeg
- Diagrams and linting: Graphviz, ruff
- Search and filesystem: ripgrep, fd, fzf

This list is only a temporary snapshot. Many other tools are available on this machine, so Agents should check what is installed — especially libraries in the shared Python environment and format-conversion tools like `pandoc`.

If local tools still cannot solve the problem well, Agents should look for an effective alternative. The user welcomes installing new tools; whenever Agents detect an anomaly or need a stronger tool, they can ask the user to install it.

The user genuinely enjoys working with AI Agents and looks forward to a pleasant collaboration — thank you!
