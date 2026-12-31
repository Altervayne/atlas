---
name: design-standard
description: Turns an accepted mockup into the project's design standard, .atlas/standards/design.md - the idea, the rules that are not tokens, the tokens for both themes, type, shape, components and motion - or extends the existing one with what the mockup adds. Run only when the owner asks.
argument-hint: "<mockup-topic-slug>"
disable-model-invocation: true
---

# Write the design standard from a mockup

Mockup: `.atlas/mockups/$ARGUMENTS/`. An accepted mockup is binding for its own feature (`mockups.md` section 8); this skill lifts the parts of it that should bind every screen into `.atlas/standards/design.md`, the file the `ui` agent, the mockup builder, and the implementer read for UI work. After this, a mockup is a picture of one feature and the standard is the design system. The rules for writing a standard are the `standard` skill's; this skill is the procedure for this one. Git stays read-only.

## 1. Preflight (you, with the owner)

1. **The mockup.** It is listed in `.atlas/mockups/README.md` with the status "accepted - reference". If it is not accepted yet, stop: a standard drawn from a draft binds every screen to a choice the owner has not made. If `$ARGUMENTS` is empty, list the accepted mockups and ask which one.
2. **The accepted part.** A mockup with variants holds rejected directions too. Ask the owner which scenes, states and themes are the accepted look, and take only those. The study or plan doc that the README line points to usually says; confirm it with the owner anyway.
3. **New or extended.** Check for `.atlas/standards/design.md`:
   - **None:** a new standard (step 2 writes all of it).
   - **One exists, and the mockup works inside it** (a new screen in the same language): an extension. Only what the mockup adds goes in: new components, new rules, new tokens. Anything the mockup does that contradicts the standard is a question for the owner, not a silent change.
   - **One exists, and the mockup replaces the language** (a redesign): a rewrite. Ask which rules of the old standard survive. Screens already built in the old language go on the roadmap as a cleanup (`standard` skill section 4); this skill never edits code.
4. **The brand.** If `.atlas/standards/brand.md` exists, its colors and type are the source: the standard's primitives take the brand's values, and a mockup value that differs from the brand is a question for the owner.
5. **The token stylesheet.** If the code already has one (`.atlas/overview/tech-stack.md` or the root index names it), note it: step 2 compares it with the mockup.

## 2. Extract (general-purpose agent, sonnet)

Brief, in the packet form of `dispatching.md` section 4:

- **Task:** write (or extend) `.atlas/standards/design.md` from the accepted part of the mockup.
- **Read first:** `.atlas/standards/essentials.md`, `.atlas/standards/documenting.md` sections 1 and 8, `.atlas/standards/comments.md`, `.atlas/standards/mockups.md` section 4, the mockup's `index.html`, the study or plan doc of the mockup, the existing `design.md` if any, `brand.md` if any, and the token stylesheet if any. Name the accepted scenes, states and themes from step 1.
- **Look first.** Render the mockup with `bash .claude/skills/mockup/scripts/render.sh .atlas/mockups/$ARGUMENTS/index.html` and look at the accepted states in both themes before writing. The CSS says what the values are; the images say what they are for.
- **Do:** write the file in this order, leaving out a section the mockup gives nothing for:
  1. `# Design language`, then a first paragraph: read by the `ui` role, the mockup builder, and the implementer for UI work; the reference mockup by its name as `.atlas/mockups/README.md` lists it, never by path; and "where this file and the mockup disagree, this file wins and the mockup is revised".
  2. **The idea.** What the signature screen does and why, in two or three sentences, and the tone in three words.
  3. **Rules that are not tokens.** What each color means and what never gets color, what the accent is for, what never moves, what must stay readable. One line in bold per rule, then its reason, taken from the study.
  4. **Tokens.** Tiers if the mockup has them (primitives, semantic names), then a table per group (surfaces, ink, accents and signals, borders): token, role, light value, dark value. Components read semantic tokens only.
  5. **Type.** Families with their fallbacks, whether they are bundled, and the scale: each step's size, line height, weight, and what it is used for.
  6. **Space and shape.** The spacing scale, radii, borders, depth (shadows or their absence), and the shape signature if there is one.
  7. **Components.** Each component the mockup draws, in a line or two: its shape, its states (rest, hover, active, focus, disabled), and the tokens it uses. A component only one feature uses stays in that feature's mockup.
  8. **Motion.** What moves, how long, which easing; what never moves; the reduced-motion behavior. Then the motion budget: how many ambient loops may run at once, that they pause off-screen and in a hidden tab, what plays once and what only on hover, and what the lightest mode (reduced motion, low power) turns off.
  9. **Contrast.** The text and surface token pairs with their contrast ratios, computed with a short script (WCAG: 4.5:1 for text, 3:1 for large text and for the edges of controls).
  10. A short checklist for reviewing a screen against the file.
- **Watch for:**
  - Values are copied exactly from the mockup's CSS, never rounded, never invented. A value used once to fix one spot is not a token.
  - Near-duplicates (two grays a step apart, two radii of 5 and 6 pixels) are not merged silently: list them as questions.
  - Nothing from a rejected variant, and nothing that is only the mockup's frame (the scene switcher, the rail, the legend).
  - A rule with no reason in the study goes to the questions, not into the file with an invented reason.
  - The file stays under the `.atlas/standards/` budget in `.claude/scripts/budgets.txt`. If it will not fit, the components section is the part to cut down.
  - No path into `.atlas/docs/`, `.atlas/mockups/`, or `.atlas/breakroom/`: in a team project the standard is shared and committed.
- **Report:** under 25 lines: the sections written, the token count per group, the contrast pairs that fail, the questions (near-duplicates, rules without a reason, contradictions with the existing standard), and, when there is a token stylesheet, every token whose value differs between it and the mockup.

## 3. Review (you, then the owner)

Read the file against the rendered mockup: every rule you can see on the screen is in it, and nothing in it comes from a rejected variant. Then run:

```bash
bash .claude/scripts/verify-atlas.sh
```

**Pause for the owner.** Show them the questions and the failing contrast pairs, each with your recommendation, and settle them one by one. A contrast failure is fixed in the standard and then in the mockup (a revision, per `mockups.md` section 3), never left as a known exception unless the owner says so.

## 4. Close (you)

1. **Stylesheet differences.** If the code's token stylesheet differs from the standard, add a roadmap item to bring it in line, unless the owner says the code is right, in which case the standard follows the code.
2. **The study.** Record in the study or plan doc that the design language is now `.atlas/standards/design.md`.
3. Report to the owner, short: new, extended or rewritten; the sections; the questions settled and how; the roadmap items added; the diff to review. In a team project the standard is shared: name it so they commit it.
