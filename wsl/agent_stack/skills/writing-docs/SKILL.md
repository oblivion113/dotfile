---
name: writing-docs
description: Triggers whenever Agents produce natural-language documents meant to be kept, such as harness files (AGENTS.md, SKILL.md), in-repo documentation (READMEs, references, code comments), or user-requested rewrites and polishing. Excludes code and conversational replies.
---

# Writing Docs

## Avoid AI slop

Certain writing habits read as "AI slop" even when a human writes them. In wording:

- synonym rotation: "the user", "the customer", "the client" cycled for no reason
- hedging: "it is important to note that this may potentially help"
- frozen verbs: "perform an analysis of" instead of "analyze"
- marketing adjectives: seamless, robust, cutting-edge
- run-ons: four ideas stitched into one sentence
- phrasal verbs: spin up, reach out, dive into

In short, these habits carry heavy phrasing with little substance. Effective information matters; empty rhetoric does not.

The same applies to certain formatting habits, even when a human writes them:

- using Markdown headings and lists to chop the whole document into a long column, instead of connected, natural prose
- documents whose parts all resemble one another, especially a recurring summary section at the end

Chinese writing also has common AI-slop expressions the user dislikes, such as “不是...而是...”, “先明确：...”, “搭框架”, “拆（结构）”, and “一句话讲清楚...”.

None of the patterns above are strictly forbidden in documents written by Agents. Before anything else, Agents must render proper nouns and technical terms precisely and correctly — especially when several terms in the same document overlap in vocabulary, they must stay distinct.

The habits above apply only to technical, engineering, and other STEM writing, whose primary goal is that the reader can follow easily, understand with less effort, and encounter no ambiguity. Agents only need to serve that goal, rather than avoiding every listed habit so rigidly that the prose reads like a grade-school composition.

## Default to English

Unless the user specifies another language, Agents write documents in English by default — even when the user's prompts are in Chinese. Keep Chinese only where the document cites Chinese examples, such as the expression patterns above.

## Consult reference files when applicable

For particular situations, Agents follow the guidance in the `references/` folder. The situations below can overlap; when they do, Agents read every reference that the actual task touches:

- Writing agent harness files, such as AGENTS.md, SKILL.md, and harness reference docs → [references/harness_refs.md](references/harness_refs.md)
- Writing documentation inside a codebase, such as READMEs, technical references, and code comments, especially when the user asks to improve or complete a repository's documentation → [references/codebase.md](references/codebase.md)
