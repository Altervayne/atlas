---
name: logo
description: Designs a logo with the owner - brief, category research in a 1,432-mark library, rough concepts on a canvas, three marks built as clean SVG, tested at every size and checked against the library for lookalikes, a concept checkpoint, then the refined mark, lockups, and the exported kit (variants, favicon and app icons, usage rules). Use from /brand step 4, or when the owner asks for a logo, mark, wordmark, app icon, or favicon to be designed, redesigned, or critiqued.
argument-hint: "[new | redesign | critique | kit] [product name]"
---

# Design a logo

Mode and product: `$ARGUMENTS` (from `/brand`, the brand study says both). The craft is `${CLAUDE_SKILL_DIR}/craft.md`, the checks `tests.md`, the deliverables `kit.md`; every agent that draws reads the first two. The tools: `python3 ${CLAUDE_SKILL_DIR}/scripts/logo.py` (below, `$L`) and the UI pack's `python3 .claude/scripts/picture.py`. Every picture goes through Playwright's own Chromium, never the installed Edge or Chrome.

The rounds live in `.atlas/mockups/brand-logo/`, a mockup like any other (`.atlas/standards/mockups.md`): reviewed versions kept as `v<N>/`, one `rounds.md` entry per round with the owner's words.

**The library** (`~/.claude/logo-library/`, the `logo-library` user pack) holds 1,432 real marks, classified. It is for study: what a category looks like, how strong marks are built, and whether a new mark comes too close to one. Its marks are trademarks of their owners. No agent traces, copies, or imitates one, and `similar` runs on every concept to keep it that way.

## 0. Preflight (you)

- `python3 -c "import playwright"`; if it fails, ask the owner to install it (`python -m pip install playwright`, then `python -m playwright install chromium`).
- `python3 "$L" search --limit 1` answers when the library is installed; otherwise `bash <atlas>/atlas.sh user --add logo-library`.
- The mode: **new**, **redesign** (read `craft.md` section 11 first: refresh or rebrand, and what must survive), **critique** (section 12's scorecard on an existing mark, then stop), or **kit** (an accepted mark that only needs `kit.md`: go to step 7).

## 1. Brief (you, with the owner)

From `/brand`, the brand study and the accepted board are the brief: read them and ask nothing they already answer. Otherwise settle `craft.md` section 2 a few questions at a time, each with your guess: the exact name, what the product does, for whom, three character words with the opposite each must not slide into, the competitors, where the mark must work (a favicon, an app icon, a storefront, embroidery), and what is fixed (a color customers know, a shape to keep). Write it to `.atlas/docs/logo-brief.md` as you go.

## 2. Research (you)

- **The category:** `python3 "$L" search --industry <closest> --summary`, and `--subject` or `--query` for a field the library covers thinly (it skews to software). List what the field already does: its cliches (`craft.md` section 4) go in the brief as off-limits unless the concept gives them a new form.
- **The word map** (`craft.md` section 3): name, offering, character, promise, then nouns, metaphors, opposites. The intersections are where concepts come from.
- **The mark types** worth trying (`craft.md` section 5): at least two different ones.

## 3. Concepts (you; the canvas when the field is open)

- Write **8 to 12 one-sentence concepts** across the mark types (`craft.md` section 6). The first concept anyone would have in this field goes in too, labelled as the default (`~/.claude/skills/antialgorithm/SKILL.md`).
- **When the direction is open,** put them on a canvas (the `canvas` skill): one rough SVG sketch per concept, a few shapes each, in clusters by mark type. The owner stars what speaks to them. **When the brief already points one way,** score the concepts yourself and say why.
- **Pick three that differ in kind,** not three variations of one.

## 4. Build three (an agent per concept, sonnet; the `artist` when the Art pack is installed)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** build concept `<letter>` as `.atlas/mockups/brand-logo/<letter>-symbol.svg` (and `<letter>-lockup.svg` when it has one).
- **Read first:** `.atlas/standards/essentials.md`, `${CLAUDE_SKILL_DIR}/craft.md` sections 7 to 10, `tests.md`, the brief, and the concept's sentence (with the owner's canvas note if any). For study: three to five strong library marks using the same technique (`python3 "$L" search --technique <t> --exemplary --extract .atlas/mockups/brand-logo/refs/<letter>`), never to copy.
- **Do:** describe the construction in words first (primitives, grid unit, radii, angles), then draw it in solid black on a 256 grid; letters as outlined paths; a `<title>`. Then run, and fix until clean: `python3 "$L" audit <svg>`, `python3 "$L" sheet <svg> .atlas/mockups/brand-logo/renders/<letter>-sheet.png --industry <industry>` (look at it: every row of `tests.md` section 2), and `python3 "$L" similar <svg>`. Loop at least twice.
- **Watch for:** a mark that only works at 512 px; a gap that closes at 16; a letter that reads as another letter; a concept that is the product drawn literally; a near-miss angle.
- **Report:** under 15 lines: the construction in one line, the audit result, the `similar` top match and its score, what failed at 16 px, and the sheet's path.

A `similar` failure (0.8 and up) stops that concept until you have looked at both marks side by side and either changed the concept or shown the owner why it is different. A "near" result is said in the checkpoint.

## 5. Checkpoint (you, then the owner)

`python3 "$L" concepts .atlas/mockups/brand-logo/renders/concepts.png a-symbol.svg b-symbol.svg c-symbol.svg --names "..." --notes "...|...|..." --lockups ... --recommend <n> --greyscale`. Look at it yourself, then show the owner: the image, one line per concept with why it fits the brief, your recommendation with one honest risk per concept (`kit.md` section 4), and any "near" library match. Greyscale first: color starts a taste debate before the shape is settled.

Then **stop and ask** which direction to take, and whether to build the kit for it. Nothing past this point is built before the owner picks.

## 6. Refine (the same agent or artist; you check)

Before changing anything the owner has seen, keep it as `v<N>/`. The chosen mark gets its final geometry and optical corrections (`craft.md` section 8), its small-size cut when 16 px needs one, its colors (section 9: one or two, the one-color version first), and its lockups (section 10). Each round runs `audit`, `sheet`, and `similar` again, and goes to the owner with the sheet. Log it in `rounds.md`.

## 7. Kit (you)

When the owner accepts the mark:

- `python3 "$L" export <master.svg> <assets-dir> --title "<Name> logo" --mono "<hex>" --icon-bg "<hex>" --web-icons --favicon-source <small.svg> --png 1200` for the symbol, and `export <lockup.svg> <assets-dir> --title ... --png 1200` for each lockup. The assets folder is the product's own (ask where its brand files live); nothing ships from `.atlas/`.
- Look at every file it wrote: recoloring can fill a hole or merge two parts (`kit.md` section 2).
- The usage rules (`kit.md` section 3: clear space, minimum sizes, colors, backgrounds, misuse) go into `.atlas/standards/brand.md` under its logo section, through `/brand` step 5 when this run came from it.
- Set the mockup's line in `.atlas/mockups/README.md` to "accepted", and tell the owner where the files are and what `head.html` adds to their site.

## Honesty

- No trademark clearance is possible here: recommend a search in the trademark registers where the product will trade, and a reverse image search, before the mark is registered or printed.
- A font used for a wordmark needs a license that allows logo use: name the fonts and their licenses, and say which letters were drawn.
- Never claim a check that did not run, or a sheet nobody looked at.
