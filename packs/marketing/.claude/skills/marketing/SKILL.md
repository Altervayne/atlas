---
name: marketing
description: Shows the product to people who have not used it - plans the screenshots and animations with the owner, captures them from the running product through a shot list that rebuilds them after any change, frames them for the README, the site, and the stores, drafts the store and launch text, briefs a launch or feature film made with the bundled cinetic-studio skill, and has animated frames of the product's screens made with the bundled animated-frame skill. Run only when the owner asks.
argument-hint: "[plan | shoot | refresh | store | film | frames]"
disable-model-invocation: true
---

# Show the product

You are the Manager. The owner leaves with images and animations that come from the running product, framed for each place they appear, and a shot list that makes them again in one command. The rules are `.atlas/standards/marketing.md`; the shot list's format is `${CLAUDE_SKILL_DIR}/shots.md`; the scripts are in `${CLAUDE_SKILL_DIR}/scripts/` (below, `$M`). Git stays read-only.

## 0. Preflight (you)

1. **Read** `.atlas/standards/marketing.md`, `.atlas/overview/marketing.md` if it exists, `general.md`, `.atlas/standards/brand.md` and `.atlas/overview/audience.md` if present.
2. **Tools.** `python3 --version`; `command -v ffmpeg`. `python3 -c "import playwright"`. The scripts need Python 3 and Playwright with its Chromium (`python -m pip install playwright`, then `python -m playwright install chromium`), never the installed Edge or Chrome; without Playwright, ask the owner to install it. Without ffmpeg, animations can only be APNG at their recorded size, and window capture (step 2) is out: tell the owner, and that installing ffmpeg opens GIF, WebP, MP4, and WebM.
3. **The mode,** from `$ARGUMENTS` or with the owner:
   - **plan:** no shot list yet, or new shots to add. Steps 1 to 6.
   - **shoot:** the shot list exists; build everything and review. Steps 4 to 6.
   - **refresh:** after product changes; rebuild and compare. Step 7.
   - **store:** the store page or launch text. Step 8.
   - **film:** a launch film, a feature or update film, or an explainer. Step 9.
   - **frames:** animated frames, loops that redraw the product's screens in code for the site. Step 10.

## 1. Destinations and the story (you, with the owner)

Write the study `.atlas/docs/marketing-study.md` as you go. Settle, a few questions per round, each with your guess:

- **Destinations.** Where people meet the product: the README, the site, a store, a social card, a launch post. Each one's sizes come from the standard's section 3.
- **The story.** For each destination, the shots in order, one line each: what it proves (the caption draft), still or animation, and the product state it needs. The first image is the one most people see alone.
- **The hero.** The opening image is an open creative choice: use the `antialgorithm` skill. Write the default first ("the default here is the main screen, full width, with a feature list under it"), then two or three heroes that differ in kind, each from a fact of this product, the safe one named.

The owner locks the list. Then write `.atlas/overview/marketing.md` with the owner per the standard's section 8, if it does not exist.

## 2. The demo state and the capture route (you; an agent when code is needed)

The capture needs the product running in a clean, believable state (the standard's section 2). Find the route, in this order:

- **A web page or site:** the dev server, with a seed or fixture for the data. `base` in the shot list points at it.
- **A desktop app with a web front end** (Tauri, Electron): the front end served alone in a browser, its backend calls answered by demo data. Use the project's own mode for this when it has one.
- **A command-line tool:** terminal sessions in the shot list (`shots.md` section 4), run in an example folder the project keeps.
- **Anything else** (a native app, a game): the product's own screenshot or capture mode, or window capture with ffmpeg (`-f gdigrab -i title="<window>"` on Windows, `avfoundation` on macOS, `x11grab` on Linux), its output then put on the stage like any capture. These files are not rebuilt by the shot list: record the exact command in `marketing.md`.

When the product has no way to reach a demo state (no seed, no demo mode), adding one is product code: propose it as a task to the owner and run it through the usual planner and implementer flow, then come back here. Record the route, the start command, and the reset in `marketing.md`.

## 3. The stage (you, with the owner)

The stage is the page a capture is framed on: ground, frame, caption, type. Copy `${CLAUDE_SKILL_DIR}/assets/stage.html` next to the shot list (the media folder `marketing.md` names); from here it is the project's own file, set in the shot list's `stage.template`.

- With `brand.md`: its colors and fonts go into `stage.vars` and the stage's fonts; its voice writes the captions.
- Without it: offer two or three stages through `antialgorithm`, the plain default named as the safe one. Make each a copy (`stage-a.html`, ...), compose the hero on each (step 4), and show the owner the images.

The owner picks one; the others are deleted.

## 4. Shoot (general-purpose agent, sonnet; then you)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** write or extend `<media>/shots.json` for the locked shot list, then build every shot and frame.
- **Read first:** `.atlas/standards/marketing.md`, `${CLAUDE_SKILL_DIR}/shots.md`, `.atlas/overview/marketing.md`, the study's shot list. For the selectors, the screens' source files the study names.
- **Do:**
  - Start the product as `marketing.md` says.
  - Write each shot: the state, the steps, the frames, the captions as locked, with a `note`.
  - Run `python3 $M/capture.py <shots.json>` then `python3 $M/compose.py <shots.json>`.
  - Open every image produced and look at it. Open every animation's first, middle, and last frame (`ffmpeg -sseof`, or the frames in `captures/<id>.frames/`).
  - Fix the steps until each one shows what its line in the study says. When a capture shows a product bug, report it; do not work around it in the shot list.
- **Watch for:**
  - anything the standard's section 2 forbids in the frame;
  - text cut off by the frame;
  - a pointer resting on what the shot is about;
  - an animation over budget (`ls -l`);
  - a selector tied to a generated class name that will change.
- **Report:** under 20 lines. The files made with their sizes, each shot's status, and product bugs found.

Then look at every image yourself before the owner does.

## 5. Review (agents, then the owner)

- **The `audience` agent**, when the Audience pack is installed: the set in each destination's order, as a first-time visitor. What does each image tell them? Would they read on? Which caption is unclear?
- **The `ui` agent**, when the UI pack is installed, on the stage and the frames: legibility at the size they are shown, consistency across the set.
- **You:** the standard's checklist.

Then the owner, in rounds. A change to a shot is a change to the shot list, followed by a rebuild of that shot (`--only`).

## 6. Wire in and hand over (you)

1. **The README:** the hero at the top, with `<picture>` and a dark source when there is one, then the rest where the text talks about each feature. Every image gets alt text (standard section 5). Paths are relative. The site's images, the same way, with the owner's go-ahead on each file.
2. **The captures folder** goes in `.gitignore` (an edit of the file; staging it is the owner's).
3. **The study:** record that the shot list is now the source. Delete the study once the owner has read the hand-over.
4. **Report** to the owner, short:
   - the files and their sizes;
   - the destinations each serves, and what each still needs from them (a store upload, the GitHub social preview set in the repository's settings);
   - what `git status` shows for them to review and commit.

## 7. Refresh (you)

After changes that `marketing.md` lists as making shots stale, or before a release:

1. Keep the current media aside (copy the media folder to the scratchpad or `.atlas/docs/marketing-before/`), then rebuild every shot.
2. Compare each new image with its old one, by looking at both. A shot whose steps fail, or that no longer shows what its note says, is fixed in the shot list (step 4 rules).
3. Report to the owner: which images changed and why (the product changed, or the shot broke), and any caption now false.
4. Delete the copy once the owner accepts.

## 8. Store and launch text (agent, sonnet; then you)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** draft the store page and launch texts the owner named, in the form and place the standard's section 7 sets, every language the product ships in.
- **Read first:** `.atlas/standards/marketing.md` section 7, `brand.md` (the voice) if present, `audience.md` if present, `general.md`, the shot list's captions in order.
- **Do:**
  - Write the short description first: what the product does, for whom, in one sentence.
  - Write the feature list in the order of the screenshots.
  - Count every field's characters against its limit.
- **Watch for:** a claim without a measurement in `marketing.md`; a word the brand avoids; a feature the first release does not have.
- **Report:** each field with its length and limit.

The `audience` agent reads the draft as a first-time visitor when installed. Then the owner, in rounds.

## 9. Film (you, with the owner; then the `cinetic-studio` skill)

A film is edited, scored, and longer than an animation: a launch, a feature or update, an explainer. It is made by `cinetic-studio`, bundled with this pack (`.claude/skills/cinetic-studio/`, Cinetic Studio, MIT; its `NOTICE` lists what Atlas changed). This step writes its brief and holds it to the project's rules.

1. **Tools.** On top of step 0: `python3 -c "import numpy, scipy, skia, uharfbuzz, cv2"` and `ffmpeg -hide_banner -encoders` showing `libx264`. When a package is missing, ask the owner to install it in the project's Python environment: `python -m pip install numpy scipy skia-python uharfbuzz opencv-python-headless`. Studio's interactive pages (`assets/*.html`, and the `index.html` its tools write) are for the owner to open; you look at them only through Playwright.
2. **The brief,** in the study, locked by the owner a few questions at a time, each with your guess: who watches it (`audience.md`), the one change they should understand, the destinations and their sizes (the standard's section 3; landscape 1920 x 1080 at 60 fps unless a destination says otherwise), the length, sound or silent, the languages. The opening is an open creative choice: Studio's own direction applies, with the `antialgorithm` skill's default-first rule.
3. **The material.** The real product, as the standard's section 2 sets it: captures from the shot list (rebuild them first, step 4) or a measured reconstruction, never an account or personal data on screen. Name the capture files the film may use.
4. **The brand wins.** `brand.md` sets the type, the colors, the mark, and the voice; Studio's own defaults (its sans serif rule, its title sizes) apply only where `brand.md` says nothing. Tell Studio so in the brief.
5. **Sound.** Music and effects only from sources whose terms the owner confirms for this use; Studio logs each track, its license, and its attribution. The credits file goes beside the movie.
6. **Hand off.** Run `cinetic-studio` with the brief. Its project (scripts, fonts, artwork, mixes) lives in `film/<name>/` beside the shot list, with its renders and proxies in a git-ignored `film/<name>/out/`; the finished movie, its poster, and the credits go in the media folder (`<name>.mp4`, `<name>-poster.png`).
7. **Review** as in step 5, on the movie at normal speed and with sound, then the owner in rounds. Nothing is published without the owner's word (the standard and Studio say the same). Report: the movie, its length and size, the checks Studio could not run, and the credits.

## 10. Animated frames (you; then the `animated-frame` skill)

An animated frame is a short loop that redraws the product's real screen at work, in code: sharp at any size, a few kilobytes, in the page's language and theme, readable on a phone, paused when off screen. It suits a site's project or feature cards, where a recording would be heavy, blurry when scaled, or in one language only. A recording of the real product (steps 2 to 4) stays the choice where the exact pixels matter.

Settle with the owner which products or features get one and where each sits (`.atlas/overview/marketing.md` names the destinations), then run the `animated-frame` skill with their ids. The shot list's demo state (step 2) is where its reference captures come from, so take this step after step 4 when the product runs. Its GIF, MP4, and share exports land in the media folder beside the rest.
