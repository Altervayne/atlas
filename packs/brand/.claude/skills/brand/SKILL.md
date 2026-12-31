---
name: brand
description: Works out the product's brand identity with the owner - the idea, the palette, the type, the logo, and the voice - in rounds of brand boards through antialgorithm, then writes it to .atlas/standards/brand.md and exports the logo files. Run only when the owner asks.
argument-hint: "[new | refresh | rebrand]"
disable-model-invocation: true
---

# Work out the brand

You are the Manager. The owner leaves with a brand they chose round by round, written in `.atlas/standards/brand.md`, and the logo files in the repository. A brand is an open creative choice from start to end, so every direction goes through `antialgorithm`. The pack is meant to be temporary: everything it makes is the project's own and stays when the pack is removed (step 7). Git stays read-only.

## 0. Preflight (you, with the owner)

1. **Antialgorithm.** `test -f "$HOME/.claude/skills/antialgorithm/visuals.md" && echo ok`. If it prints nothing, stop: `atlas.sh update` in this project installs it. From here, `$AA` is `~/.claude/skills/antialgorithm`; read `$AA/SKILL.md` and `$AA/visuals.md` before step 2.
2. **The name.** A brand needs the product's name, settled. If it is not, settle it first (kickoff step 4 does it for a new project).
3. **What exists.** Read `.atlas/standards/brand.md` and `.atlas/standards/design.md` if present, `.atlas/overview/audience.md` if present, `general.md`, and look for logo or icon files the product already ships. Then pick the mode with the owner, unless `$ARGUMENTS` names it:
   - **new:** no brand yet. Everything is open.
   - **refresh:** keep the idea and the logo, rework what the owner names (the palette, the voice).
   - **rebrand:** a new identity. Ask what must survive (the name, a color customers know, the icon shape).
   With a `design.md` already in place, its tokens are locked for the screens: the brand may change them only in a rebrand, and step 6 lists what the screens would then have to follow.
4. **The logo.** Step 4 runs the `logo` skill (`.claude/skills/logo/SKILL.md`), which needs the logo library: `test -f "$HOME/.claude/logo-library/catalog.json" && echo ok`. If it prints nothing, `atlas.sh update` installs it. With the Art pack installed, the artist draws the marks; tell the owner which route it is.

## 1. Brief (you, with the owner)

Write the study `.atlas/docs/brand-study.md` as you go, so a cleared context loses nothing. Settle, a few questions per round, each with your guess:

- **Character.** Three words, each with the opposite it must not slide into ("exact, not cold"; "warm, not cute"). These are the test for every later choice.
- **Who meets it.** The personas from `audience.md`, or one line per kind of person when there is none: where they first see the brand and what they compare it with.
- **Where it appears.** The surfaces, which become the asset list in step 5: app icon, favicon, store listing, website header, social card, documents, print, a splash screen, the installer.
- **The field's usual look.** Three to five products the owner's users would compare with. When the owner wants it, one `general-purpose` agent (sonnet, web search where available) describes their look in a table: palette, logo kind, type, voice. Its last line names the look of the field in one sentence: that is the default the directions move away from.
- **Constraints.** What must stay (step 0.3), the languages the voice speaks, fonts the product can actually ship (an open license when it bundles them), and colors with a meaning the field already fixes (red for danger).

## 2. Directions (round 1: brand boards)

Three or four directions that differ in kind, through antialgorithm: the default named in one line ("the default here is X"), each direction's idea taken from a fact of this product, the safe one labelled "safe" and never the only real choice. Run `python3 $AA/scripts/moves.py` first and avoid the recent moves. A thin brief gets a seed (`python3 $AA/scripts/seed.py visual`), tied to the product with a reason.

Each direction is one scene of a mockup, `.atlas/mockups/brand-directions/`, built through `.claude/skills/mockup/SKILL.md`. Each board shows:

- the idea in one sentence, and why it fits this product;
- the palette with each color's role, light and dark grounds;
- the type pair, set in a real headline and a real paragraph;
- a logo sketch: the concept, drawn roughly, at large size and at 32 pixels;
- the voice in four real lines: a welcome, an error, a button, and the one sentence that says what the product does;
- one applied example from the surface list: the app icon on a home screen, the site header, or a social card.

Review: the `ui` agent with antialgorithm's three check questions; the `audience` agent too when the Audience pack is installed, as a first-time visitor meeting each board. Then the owner picks one direction, or parts of two. **Round 2** refines the chosen one in the same mockup (a revision, `mockups.md` section 3) until the owner accepts it. Record its main move with `python3 $AA/scripts/moves.py add "brand: <the move in a few plain words>"`.

## 3. The voice (you, with the owner)

From the accepted board's four lines, draft the voice in the study:

- **Principles.** Three, each tied to a character word, each with a line that follows it and one that breaks it.
- **Words.** The ones the brand uses, and the ones it avoids, with what to say instead.
- **Shape.** Sentence length, person ("you", "we", neither), humor or none, punctuation habits, numbers and dates.
- **Moments.** How it says hello, success, error, empty, waiting, and goodbye, one line each in every language the product speaks.

When the product already has copy, take ten real strings and rewrite them in the voice, side by side; the owner's corrections sharpen the principles. Antialgorithm's Text section applies: the voice is specific to this product, not a set of words any brand could use.

## 4. The logo (the `logo` skill)

Run the `logo` skill in the mode the study names (new, redesign, or kit for a mark that stays). Its brief is the study and the accepted board, so it asks nothing they already answer. It researches the field in the logo library, explores concepts on a canvas when the direction is open, builds three marks (by the `artist` when the Art pack is installed, by its own agents otherwise), tests each at every size and against the library for lookalikes, and stops at a checkpoint for the owner's pick. Then it refines the chosen mark and exports the kit. The set this step needs from it: a mark, a wordmark, and the two locked together (horizontal, and stacked if a surface needs it), with one-color and reversed versions.

Record the accepted logo's main move with `python3 $AA/scripts/moves.py add "logo: <the move in a few plain words>"`.

## 5. Lock (agent, sonnet; then you)

Dispatch one `general-purpose` agent (sonnet) to write `.atlas/standards/brand.md` from the study, the accepted board, and the accepted logo. Brief, in the packet form of `dispatching.md` section 4. It reads `.atlas/standards/essentials.md`, `.atlas/standards/documenting.md` sections 1 and 8, and `.atlas/standards/comments.md`. It writes, in this order:

1. `# Brand Standards`, then a first paragraph: read by the `ui` role, the mockup builder, the artist, the audience agent, and anyone writing text a user reads (screens, errors, store pages, release notes, the README's opening). The accepted board is named as `.atlas/mockups/README.md` lists it, never by path.
2. **The idea** in two sentences, and the character words with their opposites.
3. **The logo.** Where each file lives, which version goes where, clear space, minimum sizes, and what never happens to it (stretched, recolored, outlined, set on a busy ground without its plate).
4. **Color.** Each brand color with its role and its value. When `design.md` exists, which of its tokens each brand color feeds.
5. **Type.** The families, their licenses, where each is used.
6. **Imagery.** What pictures and illustrations look like, if the board settled it.
7. **The voice.** Step 3, whole.
8. A short checklist for reviewing a screen, a text, or an asset against the brand.

Copy the values exactly, keep the file under the `.atlas/standards/` budget, and add no path into a working folder. Then run `bash .claude/scripts/verify-atlas.sh`, read the file against the board, and settle its questions with the owner.

## 6. Export and hand over (agent, haiku; then you)

1. **Assets.** Ask the owner where the brand files live in the repository (`assets/brand/` unless the project has a place). The agent copies in:
   - the kit the `logo` skill exported (step 7 of that skill): the SVG variants, the PNGs, the favicon and web icon set, `site.webmanifest`, and `head.html`, if it did not already write them there;
   - a PNG at any further size the surface list needs, through `python3 .claude/scripts/picture.py export` (Playwright's headless Chromium, never the installed Edge or Chrome);
   - the platform icon sets through the stack's own tool when it has one (`tauri icon`, an Android or iOS asset catalog), fed from the kit's 1024 or 512 master.
   These files are the product's own, so they are committed with the code.
2. **The design language.** No `design.md` yet: the next UI step starts from `brand.md` as locked input (`antialgorithm-ui` section 1), and `/design-standard` later reads it. A `design.md` exists: list each token the brand changes, and add a roadmap item to apply it, plus one for copy that breaks the voice when the product already has text.
3. **The study.** Record that the brand is now `.atlas/standards/brand.md`.

## 7. Close (you)

Report to the owner, short:

- the direction and its main move;
- the files: `brand.md`, the assets and their folder;
- the roadmap items added;
- what `git status` shows for them to review and commit.

Then offer to remove the pack. `/atlas update` removes it with `--remove brand`: its skill goes, and everything it made stays. `brand.md` keeps binding the roles it names. Add the pack again for a refresh or a rebrand. With the Marketing pack installed, the stage's colors and fonts and the captions now follow `brand.md`: suggest `/marketing refresh`.
