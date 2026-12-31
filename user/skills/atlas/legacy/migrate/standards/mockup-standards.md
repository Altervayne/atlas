# Mockup Standards

How I expect UI mockups to be made, stored, and used on a project. A mockup exists to let the Overseer (the human
owner) decide something by seeing it. Until he accepts it, it is a working document; once accepted, it is the reference
the build follows. It sits alongside
`.claude/standards/code-standards.md`, `.claude/standards/comment-standards.md`,
`.claude/standards/documenting-standards.md`, and `.claude/standards/dispatching-standards.md`; anyone building a
mockup carries this file and the writing rules in the others.

This document is written to my writing rules (plain ASCII, no AI tells).

---

## 1. First principles

- **A mockup answers questions.** Every mockup, and every scene in it, exists to settle named open questions or
  to show a proposed flow before it is built. If you cannot say which question a scene answers, cut the scene.
- **It shows the real app, not a concept poster.** A proposed feature is drawn inside the application it will
  live in, with the app's actual shell, tokens, and component vocabulary (section 4).
- **It is honest.** It never shows something the platform, engine, or data model cannot do. Known constraints
  and measured limits appear in the mockup as they would in the product (a wait state, a disabled control, a
  warning), not airbrushed away.
- **Once accepted, it is the reference.** A mockup the Overseer accepts becomes the binding UI/UX reference for
  the build (section 8). Decisions are still recorded in the study or plan doc, never only in the mockup. When
  the feature ships, the running app takes over as the reference and the mockup is archived.

---

## 2. Mockups stay local (the hard rule)

- **Mockups live in `docs/mockups/`, on disk, in the project's untracked docs area.** They are opened locally
  in a browser (double-click, `file://`). That is the only way they are shared.
- **Never publish a mockup.** No hosted artifacts, no share links, no pastebins, no design-tool uploads, no
  deploys. Not as a draft, not "just to preview it", not for a reviewer. If a tool offers to publish, decline.
- **Never commit a mockup.** The docs area is gitignored (see `.claude/standards/documenting-standards.md`,
  section 2). Nothing the shipped code depends on may live in a mockup.
- **Works offline.** A mockup makes no network requests: no CDN scripts, no web fonts, no remote images. Use the
  app's own font stack or system fonts, and inline or locally stored assets.

---

## 3. Layout of `docs/mockups/`

```
docs/mockups/
  README.md                  index: one line per mockup (date, status, what it answers)
  <topic-slug>/              one folder per mockup
    index.html               entry point, opens by double-click
    shell.css / shell.js     optional shared pieces for this mockup
    assets/                  optional local images or fonts
  archive/                   superseded or retired mockups, kept for history
```

- **One folder per mockup, one entry point.** `index.html` must open and work with nothing else running: no
  build step, no dev server, no framework install. Plain HTML, CSS, and a little JavaScript.
- **Name folders by topic, kebab-case** (`invoice-editor`, `export-dialog`), not by date or version.
- **Never overwrite a mockup the Overseer has reviewed.** Revise it as a new version in the same folder
  (`index.html` becomes the latest; move the reviewed one to `v1.html` and so on) or move it to `archive/`. The
  Overseer's past feedback must stay traceable to what he saw.
- **Keep `README.md` current** in the same pass as any mockup change: topic, date (absolute), status (draft,
  in review, reviewed, superseded, shipped), the questions it answers, and a pointer to the study or plan doc.

---

## 4. In-app fidelity

- **Copy the real tokens from the source.** Colors, radii, shadows, spacing, and fonts come from the app's own
  stylesheets, with a comment naming the file they were copied from. Never invent a parallel palette.
- **Draw the real shell around the new thing.** Menu bar, tabs, panes, panels, dialogs as they exist today, at
  the app's typical window size. New UI is shown in the exact place it would live.
- **Use the real component vocabulary.** If the app has a segmented toggle, a context menu, a dialog style, or
  an icon set, the mockup uses those shapes and that icon set. A new component is justified in the annotation.
- **Mark what is new.** A legend or an annotation distinguishes existing UI from proposed UI, so nobody mistakes
  a redrawn existing panel for a change.
- **Both themes if the app has them.** Provide a theme switch outside the app frame and make both themes work.
- **Real content.** Realistic text, names, numbers, and documents from the product's actual use cases, in the
  app's real languages. No lorem ipsum. Localized strings follow the project's localization rules (for example
  accents kept in French).
- **Real constraints.** Controls the project's rules forbid (for example a dropdown where the house style uses a
  segmented toggle) do not appear in mockups either.

---

## 5. Scenes, states, and annotations

- **Scenes.** A mockup is a set of scenes, one per flow or question. A scene switcher sits outside the app frame.
  Each scene opens with one or two lines stating what it shows and which question it answers.
- **States.** When a flow has steps (before, during, after; empty, filled; ok, error), show them as named states
  inside the scene, switchable or played in sequence, rather than as separate near-identical scenes.
- **Annotations live outside the UI.** Numbered callouts or a side rail next to the app frame, never text painted
  into the interface that the product would not show. The app frame shows only what a user would see.
- **Simulated behavior is labelled.** Where the mockup fakes something the product would compute (a render, a
  latency, a data lookup), the annotation says so.
- **Interactive enough to judge the feel.** Clicks, selection, typing into a field, opening a panel or a dialog:
  yes, where they carry the question. No fake backend, no persistence, no framework.

---

## 6. Writing and code in mockups

- **Same writing rules as the product.** Plain ASCII in code and comments, no em dashes, no emoji, no AI tells
  (see `.claude/standards/comment-standards.md`). UI text follows the product's copy rules.
- **Readable code.** Fully spelled names, a short header comment naming the mockup, its date, and the source
  files the tokens were copied from. Mockup code is throwaway, but it is read by the next person revising it.
- **No persona, no voice.** Mockups are shown to the owner as product. Breakroom personalities stay in the
  breakroom.

---

## 7. Lifecycle

1. **Brief.** The Manager writes the question list and the scene list from the study, with the constraints the
   mockup must respect.
2. **Build.** A builder makes it, carrying this standard and the writing rules. Dispatched builds follow
   `.claude/standards/dispatching-standards.md`.
3. **Review.** A specialist (usually UX) checks it against the brief, and the Manager opens it locally and
   verifies it (section 8).
4. **Overseer review.** The Overseer opens it locally and reacts. His decisions go into the study or plan doc.
5. **Accept.** When the Overseer accepts it, its README status becomes "accepted - reference" and section 8
   applies.
6. **Revise or retire.** Revisions keep the reviewed version (section 3). A mockup whose feature shipped, or whose
   direction was dropped, moves to `archive/` and its README line says why.

---

## 8. The accepted mockup is the reference

An accepted mockup is the UI/UX bible for its feature. Good design that was argued for, reviewed, and accepted is
not left behind once the build starts.

- **Builds conform to it.** Layout, hierarchy, interaction, states, wording, and the look of every proposed
  component follow the mockup. "Close enough" is a deviation.
- **Every UI dispatch carries it.** The implementer's brief names the mockup folder and the scenes and states that
  cover the work, and says the mockup is binding. QA and the Manager check the build against it, side by side.
- **Deviations go to the Overseer.** If the real code, the platform, or a measurement forces a change, the builder
  stops and flags it; the Manager brings it to the Overseer with a recommendation. The mockup is never quietly
  overruled.
- **The mockup moves with the decisions.** When the Overseer changes the design, the mockup is revised (as a new
  version, per section 3) in the same pass, so the reference never lies.
- **Mockups are easier than the real thing.** Acceptance celebrates the design, not the feature. The feature is done
  when the running app matches the mockup and passes its gates.

---

## 9. Quick checklist

- [ ] Lives in `docs/mockups/<topic-slug>/`, opens by double-click, listed in `docs/mockups/README.md`.
- [ ] Not published anywhere, not committed, no network requests.
- [ ] Drawn inside the real app shell with tokens copied from the source (file named in a comment).
- [ ] New UI is marked as new; existing UI is faithful.
- [ ] Every scene names the question it answers; annotations sit outside the app frame.
- [ ] Nothing shown that the platform or engine cannot do; simulated behavior is labelled.
- [ ] Both themes work if the app has them; realistic content in the app's languages.
- [ ] Plain ASCII in code and comments, no em dashes, no emoji; house UI rules respected.
- [ ] A reviewed version was never overwritten; decisions recorded in the study or plan doc.
- [ ] Once accepted: README says "accepted - reference", and every UI dispatch for the feature names it as binding.
