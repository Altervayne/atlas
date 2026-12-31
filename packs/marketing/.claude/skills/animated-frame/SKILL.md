---
name: animated-frame
description: Makes animated frames - short loops that redraw a product's real screen at work, in code, sharp at any size, in the page's language and theme, readable on a phone - from a brief, the product's reference captures and source, through scripted checks and owner rounds, then ships them to the site and exports GIF, MP4 and share images from the same source. Use from /marketing frames, or when the owner asks for an animated frame of a product.
argument-hint: "<product-id> [<product-id>...]"
---

# Make animated frames

Products: `$ARGUMENTS`. The format and the rules of a film are `${CLAUDE_SKILL_DIR}/contract.md`; what a film may show is `.atlas/standards/marketing.md` sections 1 and 2. The tools are `${CLAUDE_SKILL_DIR}/scripts/frames.py` (below, `$F`) and the files in `${CLAUDE_SKILL_DIR}/assets/`. Everything runs on Playwright's own Chromium: never open a page with the installed Edge or Chrome, and give the owner paths to open themselves.

Frames are made in `.atlas/mockups/frames/`, a mockup like any other (`.atlas/standards/mockups.md`: never published, reviewed versions kept). Only the accepted films move into the product's site.

## 0. Preflight (you)

1. `python3 -c "import playwright"`; without it, ask the owner to install it (`python -m pip install playwright`, then `python -m playwright install chromium`). `command -v ffmpeg` for GIF, WebP, and MP4 exports.
2. `python3 "$F" init .atlas/mockups/frames` copies the player (`film.js`, `film.css`), the viewer, and `site.css`; it never overwrites. Fill `site.css` with the project's fonts and variables, copied from its stylesheet. Add the mockup's line to `.atlas/mockups/README.md`.

## 1. Brief (you, with the owner)

One brief per film, in `.atlas/mockups/frames/BRIEF.md`, a few questions at a time, each with your guess:

- **The story:** what the product is for, as one short story of 4 or 5 beats on its real screen (contract section 3). Not a feature tour. The opening is an open creative choice: the `antialgorithm` skill's default-first rule applies.
- **The words** on screen in each language the page ships in; the themes; the drawn size and where the frame sits (a card, a hero, a phone).
- **What is real:** the screens the film reconstructs.

The owner locks the briefs. A brief points to `contract.md` for the rules and never copies them: the contract is their one home.

## 2. References (you; an agent when code must be read)

For each film, gather into `.atlas/mockups/frames/refs/<id>/`:

- **Captures of the real screens** the story passes through. With a shot list, the `marketing` skill's capture script takes them from the running product (`.claude/skills/marketing/scripts/capture.py`, a still per screen); otherwise ask the owner for them.
- **The product's source** for what moves: the components drawn, their layout values, and their motion timings and curves (measured, never guessed). A scout (haiku) lists the files and the values; you note them in the brief.
- **The product's own copy** for every word on screen, and its icons and mark as SVG paths.

## 3. Build (one general-purpose agent per film, sonnet, in parallel)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** write `.atlas/mockups/frames/<id>.js` and `<id>.css`, and add the id to `frames.js`.
- **Read first:** `${CLAUDE_SKILL_DIR}/contract.md`, `.atlas/mockups/frames/film.js` (its header and helpers), `${CLAUDE_SKILL_DIR}/assets/example.js` and `example.css` (a complete film), the film's brief and references, and the source files the scout listed.
- **Do:** draw the real screen in the product's own vocabulary; tell the story on `t` alone; give the camera keys for phone width; write every language and theme the brief asks for; then run `python3 "$F" check .atlas/mockups/frames <id>` until it passes, and look at `python3 "$F" sheet .atlas/mockups/frames <id> <renders>/sheet.png`, `sheet ... --width 358 --camera`, and the first and last moments (`strip ... --from <seconds - 0.02> --to <seconds> --n 2`). Pictures go to `.atlas/mockups/frames/renders/<id>/` (git-ignored, like every mockup's renders).
- **Watch for:** anything on screen that the references, the source, or the copy do not show (contract section 5); text under 12 px that matters; a style written only inside an `if`.
- **Report:** under 15 lines: the beats with their times, the check's result, the sheets' paths, and every guess.

## 4. Review (agents, then you)

- **The `ui` agent**, when the UI pack is installed: each film against its references and the product source. Is every screen faithful, every motion one the product makes? Readable at card and phone width?
- **The `audience` agent**, when the Audience pack is installed: watching each sheet as a first-time visitor, what is the product for? Which beat is unclear?
- **You:** run the check yourself, look at every sheet, and open none of the pages in a browser: the pictures are the review.

## 5. Owner rounds (you)

Give the owner `.atlas/mockups/frames/viewer.html` to open: the list of films, and per film the scrubber with the beats, the speed, the widths (Full, Card, Phone), the languages, and the theme. Log each round in `.atlas/mockups/frames/rounds.md`: the date, what changed, and the owner's words. Before a revision, keep the reviewed films as `films-r<N>/` (mockups standard section 3). A correction about what the product does is a fidelity fix: find the source that shows it, and add it to the references.

## 6. Ship (implementer, sonnet; you check)

Once the owner accepts a film:

- **The player and the film go into the site** as they are (plain scripts), or ported to the site's language with the same API (a TypeScript module per film, the player as a library). Every rule of contract section 7 holds: load near the screen, play only while seen, keep the place when paused, the `still` under reduced motion, decorative and `aria-hidden`. `${CLAUDE_SKILL_DIR}/assets/host.js` is the plain-page host; a framework host keeps its behavior (in React: a component that mounts the film in an effect when near the screen, seeks it from its own time in a `requestAnimationFrame` loop while playing, and seeks `still` under reduced motion).
- **The fonts and variables** of `site.css` come from the site itself, so the film matches the page around it.
- **The check runs again** on the shipped files when they are still plain scripts; for a port, QA compares the site's frame with the viewer's at the same moments (`shoot` both at the beats).

## 7. Exports (you)

From the same source, as the destinations in `.atlas/overview/marketing.md` ask:

- `python3 "$F" export .atlas/mockups/frames <id> <media>/<id>.gif --fps 20 --width 640` for a README (marketing standard section 4: under 5 MB, aiming for 2).
- `... <media>/<id>.mp4 --fps 30 --width 1280` for a site that plays video, with `... <media>/<id>-poster.png` as its poster.
- `... <media>/<id>-share.png --width 1200` (the still) for a share image, in each language with `--lang`.

Every export is drawn frame by frame from the film's clock: none is a screen recording. Alt text follows the marketing standard's section 5.

## 8. Refresh (you)

When a product's screen changes (a new version, a redesign), or `marketing` step 7 runs: retake its references, compare them with the film's sheet, and revise the film as a new round (steps 3 to 5), then ship and export again. A film that no longer matches its product is fixed before the release, never left.
