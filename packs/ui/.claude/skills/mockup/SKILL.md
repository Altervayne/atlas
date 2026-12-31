---
name: mockup
description: Builds or revises a local HTML mockup in .atlas/mockups/ from a question list, on the bundled shell (scene, state, theme and frame-size switches, live controls, numbered notes, open decisions, and a feedback panel that exports to Markdown). Use when a UI decision needs the owner to see it before it is built.
argument-hint: "<topic-slug>"
---

# Build a mockup

<!-- working: private -->
Topic: `$ARGUMENTS`. The rules are `.atlas/standards/mockups.md`; this skill is the procedure. Mockups stay local: never publish one, never commit one.
<!-- working: shared -->
Topic: `$ARGUMENTS`. The rules are `.atlas/standards/mockups.md`; this skill is the procedure. Mockups stay off the web: never publish one. In this project the HTML is committed and the renders are not (`.atlas/standards/mockups.md` section 2).
<!-- working: end -->

## 1. Brief (you)

From the study or plan, write:

- the questions the mockup must settle;
- one scene per question or flow, with its states;
- the constraints it must respect (what the platform or data cannot do);
- the stylesheet to copy tokens from, and the screen the new UI lives in;
- the frame sizes to try it at, when more than the app's usual window matters (a narrow pane, a phone);
- what the owner should be able to adjust live (a density, a spacing, a label, a variant switch), when that helps them decide: each becomes a control;
- the decisions the owner must make, each with its options: each becomes a question in the Decide tab;
- for any question whose shape or look is still open, the lines `antialgorithm-ui` section 2 adds: the question the screen answers, "the default here is X", and two or three variants that differ in kind, each a scene or a state, with any safe one labelled "safe".

**A revision of a reviewed mockup:** the builder first renames the reviewed `index.html` to `v<N>.html`, per `mockups.md` section 3.

## 2. Build (general-purpose agent, sonnet)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** build `.atlas/mockups/$ARGUMENTS/index.html` from `${CLAUDE_SKILL_DIR}/assets/template.html`, and copy `shell.js` and `shell.css` from the same folder beside it. A folder that already has them keeps its own.
- **Read first:** `.atlas/standards/essentials.md`, `.atlas/standards/mockups.md`, `.atlas/standards/comments.md`, the domain overview, the token stylesheet, and the components the screen uses today. When the brief has variants, also `.claude/skills/antialgorithm-ui/SKILL.md` and what it points to.
- **Do:**
  - Replace every `TOPIC`, `PATH`, and `FLOW NAME` placeholder.
  - Copy the real tokens into the two theme blocks.
  - Draw the real app shell inside `.app`, and mark new UI with `is-new`.
  - Fill `window.MOCKUP` from the brief: `frames`, `scenes` (ids equal to the `data-scene` and `data-state` attributes, one question each, notes in order), `controls`, and `decisions`. Put `data-note="<n>"` on the element each note is about, so its number shows on the frame. A control is wired as the template's comment says: through `data-<id>` on `.app`, a CSS variable, or `data-bind` text. Leave out controls and decisions the brief does not ask for.
  - Never edit `shell.js` or `shell.css`: everything the mockup needs is in `index.html`.
  - For variants, follow `antialgorithm-ui` sections 3 and 4, and put each variant's one-sentence reason in its rail notes.
  - Add or update the mockup's line in `.atlas/mockups/README.md`.
- **Watch for:** no network requests (no CDN, no web fonts), realistic content in the app's languages, ASCII in code and comments, annotations only in the notes, never painted into `.app`.
- **Report:** under 15 lines: scenes built, anything the brief asked for that the platform cannot show.

## 3. Review (agent, sonnet; then you)

Dispatch the `ui` agent with the brief and the mockup path: does every scene answer its question, and is it faithful to the real app? When the mockup has variants, the reviewer also asks antialgorithm's three check questions of each one. Then open the file locally yourself and check it against the brief.

## 4. Owner review (you)

Give the owner the path to open, and tell them how to answer: the Decide tab for the open decisions, the Feedback tab for comments (pinned to a spot with "Pin to a spot"), then "Copy as Markdown" and paste it here. The export names the scene, state, theme, frame, and control values of each comment, so open that view (the URL takes them: `?scene=&state=&theme=&frame=&c.<id>=`) before acting on it. Their decisions go into the study or plan, and the README status follows `mockups.md` section 7. Once they accept it, it is binding for every UI dispatch of the feature (`mockups.md` section 8). If they picked one of several variants, record its main move with `antialgorithm-ui` section 5. If the accepted mockup sets the project's design language or adds to it, tell the owner that `/design-standard <topic>` turns it into `.atlas/standards/design.md`.

## Rendering for review

The shell reads `?scene=<id>&state=<id>&theme=light|dark&frame=<id>&c.<control>=<value>` from its URL, so any view can be opened directly. Keys: `[` `]` scenes, `,` `.` states, `t` theme, `m` note markers, `p` present mode, `f` feedback, `?` help. To look at every state in both themes without clicking, run:

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/render.sh" .atlas/mockups/<topic>/index.html
```

It writes one PNG per scene, state and theme to `.atlas/mockups/<topic>/renders/`, using the headless Chromium of Playwright (never the installed Edge or Chrome); if it stops on a missing Playwright, ask the owner to install it, as it says; `--size 1440x900` and `--out <folder>` change the defaults. It finds the scenes and states from the `data-scene` and `data-state` attributes, so keep their ids equal to the ones in `MOCKUP.scenes`. Renders show the notes tab and the note markers, so a reviewer sees what each number points at. Look at each image before calling a state done.
