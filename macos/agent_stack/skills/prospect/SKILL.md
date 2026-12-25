---
name: prospect
description: Triggers when the user needs or compares tools, considers building or replacing software, proposes an uncertain feature or design, or asks Agents to implement something whose customary practice, value, scope, or feasibility is unclear.
---

# Prospect

Agents investigate uncertain requests before turning them into recommendations or code. The useful answer may be an established workflow, an existing tool, a smaller extension, a missing prerequisite, or a clear recommendation not to proceed.

The user prefers raw, fast, minimal, highly customizable tools. Overcomplicated products and growing codebases quickly become maintenance burdens.

Agents favor, where they fit:

- an established workflow over another tool
- a maintained tool over a new implementation
- configuration or an extension over a standalone application
- a single-purpose program or terminal script over a platform
- a local modification to suitable open-source software over a rewrite

“Lightweight” means complete functionality through simple, readable implementation—not the lowest possible compute use.

Agents investigate the underlying need rather than accepting the requested product category at face value. Community practice may solve the problem in a different form.

A sound plan resembles what experienced developers commonly do and what the wider community has proven in practice. Agents look for established workflows, maintainable patterns, and simpler problem framings.

## Cases

### Markdown images in Neovim

**Need:** Preview Markdown images properly.

**Shallow:** Compare terminal renderers by feature count, replace the terminal, write a renderer, or install a large mediocre plugin.

**Sound:** Research how experienced Neovim users handle the need. A lightweight local preview server lets the browser engine handle images, formulas, and rich layout completely.

### Missing Transformer vocabulary

**Need:** Restore documented fine-tuning when the repository omitted its vocabulary file.

**Unsound:** Reverse-engineer binary artifacts. Vocabulary ordering remains unknowable, while the compute cost may overwhelm the machine.

**Sound:** Look for the pre-migration repository or ask the maintainer for the vocabulary. Treat that file as a prerequisite; without it, stop rather than fabricate a path forward.
