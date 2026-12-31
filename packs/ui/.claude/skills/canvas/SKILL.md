---
name: canvas
description: Opens an exploration board in .atlas/mockups/canvas/ - twenty to forty cheap, unpolished ideas side by side (SVG sketches, swatches, type samples, notes, live tiles) that the owner stars, annotates, and regroups - then turns the picks into briefs for the first round. Use before a logo, art piece, brand board, or screen direction is drawn properly, when the open question is "what could it be?".
argument-hint: "<topic> [question]"
---

# Explore on a canvas

Topic: `$ARGUMENTS`. A canvas is the divergent step before any round: many ideas, cheap and rough, so the owner can react to a field of options instead of one polished guess. It is a mockup like any other (`.atlas/standards/mockups.md`): local, never published, kept once reviewed. The script is `${CLAUDE_SKILL_DIR}/scripts/canvas.py` (below, `$C`); the pictures go through Playwright's own Chromium, never the installed Edge or Chrome.

## 1. Open it (you)

- **One question per canvas,** written as the owner would ask it: "What could the mark be made of?", "What does the empty state feel like?". A second question is a second canvas.
- `python3 "$C" init .atlas/mockups/canvas/<topic> --title "<title>" --question "<question>"`, and add its line to `.atlas/mockups/README.md` with status "exploring".
- Name 3 to 6 clusters for the directions you will explore (`python3 "$C" cluster <dir> "<name>" --note "<what unites it>"`): kinds of answer, not variations of one.

## 2. Fill it (you, or one agent per cluster on sonnet)

- **20 to 40 items in all, at most 60.** Each is one idea, made in minutes: an SVG sketch, a palette, a type sample, a note, or a live HTML tile (a shader, a canvas sketch, a motion study) for what only moves.
- **Rough on purpose.** No polish, no states, no exports. A sketch that shows the idea in four shapes is better than a finished one that shows it in forty.
- **The default is on the board.** Following `~/.claude/skills/antialgorithm/SKILL.md`, the first idea anyone would have goes in as one item, marked `--default`, so the owner sees what the others move away from.
- **Files live in the board's `files/` folder,** and nothing loads from the network. Then `python3 "$C" add <dir> --type <type> --src files/<file> --cluster "<cluster>" --label "<the idea in a few words>"`.
- An agent filling a cluster gets the question, its cluster's note, the default, the project's standards for the piece (`brand.md`, `design.md`, `art.md` if present), and a cap of ten items. It reports the labels only.

## 3. Look (you)

`python3 "$C" render <dir> .atlas/mockups/canvas/<topic>/renders/board.png --clusters` writes the whole board and each cluster up close. Look at every picture: you cannot see a layout you have not rendered. Remove what repeats another item (`remove <dir> <id>`), fill a thin cluster, and check the labels say each idea plainly.

## 4. The owner reacts

Give the owner the page to open themselves: `.atlas/mockups/canvas/<topic>/canvas.html`. They pan, zoom, drag items between clusters, star what they like (S), and note anything (N); "Copy as Markdown" or "Download .md" brings the feedback back. Ask for it, and read it whole: the stars, the notes, and the moves (a move between clusters says how the owner groups the ideas).

## 5. Pick

- **Starred items become briefs** for the first proper round of the skill that asked for the canvas (`logo`, `/art`, `/brand`, `mockup`): each brief names the item, its idea, and the owner's note.
- **Three is the usual number** to take forward; more than five means the question was too wide.
- Set the canvas's line in `.atlas/mockups/README.md` to "picked: c4, c11, c17", and leave the board as it is. It stays as the record of what was considered, and a later round may come back to it.
