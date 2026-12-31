---
name: art
description: Makes a visual piece the product ships - an icon set, an illustration, a backdrop or shader scene, game sprites, tiles, or pixel art - with the owner - brief, references, rough ideas on a canvas, rounds drawn by the artist and checked at every size, theme, and cost, then the exports and the art register. Use when the owner asks for art, icons, illustrations, a background, a scene, or game assets.
argument-hint: "<kind: icons | illustration | backdrop | game> <what it is>"
---

# Make a piece of art

Piece: `$ARGUMENTS`. You are the Manager; the `artist` agent draws. The house rules are `.atlas/standards/art.md`; each kind of piece has a recipe in `${CLAUDE_SKILL_DIR}/recipes/` (`icons.md`, `illustration.md`, `backdrops.md`, `game.md`) that the artist reads with it. The tools are the UI pack's `python3 .claude/scripts/picture.py` (audit, ladder, compare, export, palette) and `python3 ${CLAUDE_SKILL_DIR}/scripts/art.py` (frame-time, atlas, pixel). Every picture and measure goes through Playwright's own Chromium, never the installed Edge or Chrome.

The rounds live in `.atlas/mockups/art-<name>/`, a mockup like any other (`.atlas/standards/mockups.md`): reviewed versions kept as `v<N>/`, a `rounds.md` with the owner's words.

## 0. Preflight (you)

- `python3 -c "import playwright"`; if it fails, ask the owner to install it (`python -m pip install playwright`, then `python -m playwright install chromium`).
- Read `.atlas/standards/art.md`, `.atlas/overview/art.md` (what already exists, so a new piece joins the family instead of starting a second one), and `brand.md` and `design.md` when present.
- A logo or app mark is not this skill's: it goes to the Brand pack's `logo` skill.

## 1. Brief (you, with the owner)

A few questions at a time, each with your guess, settling what the kind's recipe lists first, and always:

- **What it is for:** the screen or scene it lives in, what it must say or do there, and what it must not get in the way of (the text-safe zones, the controls, the data).
- **Where it must work:** sizes, themes, devices, the engine or framework that loads it, and its budget (`art.md` section 3).
- **What it joins:** the pieces in the register it must look like it belongs with, or the reason it breaks from them.
- **What is fixed and what is open.** Open parts are creative choices, so `~/.claude/skills/antialgorithm/SKILL.md` applies: the default named, a move away from it with a reason taken from the product.

Write it to `.atlas/docs/art-<name>-brief.md` as you go.

## 2. References (you)

Into `.atlas/mockups/art-<name>/refs/`: captures of the screen or scene the piece sits in (the UI pack's render script, or the marketing capture scripts on the running product), the register's pieces it must match, and any outside reference the owner gives, each with its source and license noted in the brief (`art.md` section 4). References are studied, never traced.

## 3. Canvas (you; when the direction is open)

When the brief leaves the idea open ("what stands for sync?", "what is this world made of?"), run the `canvas` skill first: twenty to forty rough ideas in clusters, the default among them, the owner's stars and notes back. The starred items become the first round's brief. When the brief already settles the idea, skip it and say why.

## 4. Rounds (artist, sonnet; you check)

Dispatch the `artist` with, in the packet form of `dispatching.md` section 4:

- **Task:** the piece, its kind, and the files to write in `.atlas/mockups/art-<name>/`.
- **Read first:** `.atlas/standards/art.md`, `${CLAUDE_SKILL_DIR}/recipes/<kind>.md`, the brief, the references, the canvas picks with the owner's notes, and the last round's `rounds.md` entry.
- **Do:** what the recipe says, then its checks before reporting: `picture.py audit` and `ladder` for vector pieces, `palette` against the tokens, `art.py frame-time --reference <the reference>` for a moving one, `art.py pixel` for pixel art, renders in every theme and state the brief names.
- **Report:** what the artist's definition asks, plus every check's result and the renders' paths.

Then look at every render yourself before the owner sees anything, and hold a round that fails a check or its budget. Give the owner the renders and the page to open themselves (`.atlas/mockups/art-<name>/`), and their feedback goes into `rounds.md`. The owner accepts, or asks for another round.

## 5. Ship (artist or implementer, sonnet; you check)

- The accepted source moves to the product's asset folder (`art.md` section 1), and its exports are generated from it: `picture.py export` for sizes, `art.py atlas` for sprite sheets, a still PNG for a moving scene's fallback.
- Wiring it into a screen or the engine is an implementer's phase with its own gates; the brief names the files and the text alternative.
- Add or update its line in `.atlas/overview/art.md`, set the mockup's line in `.atlas/mockups/README.md` to "accepted", and record the main move with `python3 ~/.claude/skills/antialgorithm/scripts/moves.py add "art: <the move in a few plain words>"`.

## 6. Close (you)

Tell the owner, short: the piece and its move, the files and where they are, the checks' numbers (sizes, cost against the reference), and what `git status` shows for them to review and commit.
