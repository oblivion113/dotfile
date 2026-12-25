# Codebase Documentation

Because most people now code with AI Agents, the user expects codebase documentation to serve both AI Agents and human developers.

## README

When the user asks to document a repository, the documentation typically consists of a README along with a glossary (`GLOSSARY.md`) and an agent guide (`FORAGENT.md`).

The README is written primarily for human developers. It should explain what the program does, how to run it, and — most importantly — what distinguishes it from similar projects.

**Example:** The user vibe-coded a Sublime Text plugin for previewing Markdown by forking an older repository and adding, removing, and modifying features.

**Bad:** Writing personal development details — such as developing on macOS and running on Windows — into the README. A README introduces the project to other readers rather than serving as a development log.

**Good:** State clearly which repository it was forked from, describe directly what changed from the upstream repository, and explain which features make it simpler, easier to use, or more capable.

At the end of the README, add a **For Agents** section so incoming Agents know which files to read first, linking to `FORAGENT.md` and `GLOSSARY.md` (ideally kept in the repository root). Neither file is mandatory; if neither exists, omit the **For Agents** section from the README as well.

## FORAGENT.md

`FORAGENT.md` is written for Agents. It can describe the repository's architecture, which source files implement which features, and problems Agents encountered during development along with how they were solved, so other Agents can draw on those solutions. In short, Agents should include whatever information would make exploring the repository easier for an Agent starting with no context.

For a simple program with nothing unusual, this file is unnecessary. More importantly, if the user asks Agents to start documenting early in development — before any difficult features are built or while the architecture is still simple — Agents can leave it empty and wait until a meaningful change lands or fill it in near the end of development. Never fill it with useless text just to satisfy a formal requirement.

## GLOSSARY.md

When a new project introduces custom terms, list each term and its definition in `GLOSSARY.md`. This keeps developers, the user, and Agents on a shared vocabulary so prompting and reporting stay consistent and unambiguous.

## Code comments

Keep code comments concise and clear. The user dislikes decorative banner-style comments such as:

```python
# =====================
#    1. Some text
# =====================
```
