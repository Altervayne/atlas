---
name: atlas
description: Atlas's own commands - install Atlas in a project, update it (refresh, packs, mode, git choice, the move from the 2.x names), migrate a project from the old layout, or kick off a new project from a pitch. Run only when the owner asks.
argument-hint: "install | update | migrate | kickoff [path or pitch file]"
disable-model-invocation: true
---

# Atlas

Command: `$ARGUMENTS`. Its first word picks the page; read that page whole and follow it, with the rest of the line as the argument after the command.

| Word | Page | What it does |
| --- | --- | --- |
| `install` | [install.md](install.md) | Installs Atlas in an existing project, folding its docs, instruction files, plans, and memory into `.atlas/`; joins a team project whose `.atlas/` came with the clone. |
| `update` | [update.md](update.md) | Refreshes the project core and packs, adds or removes packs, switches the mode or the git choice, moves a 2.x project (`.ai/`) to `.atlas/`, and adopts the pre-split or hand-made layouts. |
| `migrate` | [migrate.md](migrate.md) | Moves a project from the old layout (`.claude/META-PROMPT.md`) to `.atlas/`, then hands back to `update`. |
| `kickoff` | [kickoff.md](kickoff.md) | Starts a new project from the owner's pitch: an interview to a brief, then the stack, the design language, the name, and the packs, then the install. |

No word, or one not in the table: ask the owner which of the four they mean, with what you can see of the project as a hint (no `.atlas/`: install, or kickoff for an empty folder; `.ai/` or `.atlas/`: update; `.claude/META-PROMPT.md`: migrate).

The path to Atlas, when a page needs it and the owner gave none, is the `source:` line of `~/.claude/atlas.txt` (or of `~/.claude/toolkit.txt` before the first 3.0 user run).
