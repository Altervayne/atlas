---
name: antialgorithm-ui
description: Applies the antialgorithm skill to interface work in this project - app screens, dashboards, panels, HUDs, new components - inside the project's design system when it has one. Use when a mockup is briefed, built or reviewed, or when the shape or look of a screen is left open. Not for builds that follow an accepted mockup.
---

# antialgorithm-ui

The antialgorithm skill at user level holds the method: name the default, move away from it for a reason that comes from this project, check before showing, keep a record of the moves. This skill says how that method meets a real project, where a design system may already be locked and the mockup is the reference the build will follow. It points to antialgorithm's files instead of restating them.

## 0. Check the dependency

```bash
test -f "$HOME/.claude/skills/antialgorithm/visuals.md" && echo ok
```

If that prints nothing, stop and tell the owner: "antialgorithm-ui needs the antialgorithm skill at user level, which Atlas carries as a user pack. Running `atlas.sh update` in this project installs it, as does `atlas.sh user --add antialgorithm`." Do not imitate the method from memory.

From here on, `$AA` means `~/.claude/skills/antialgorithm`. Read `$AA/SKILL.md` and the Interfaces section of `$AA/visuals.md` before anything below.

## 1. Open or locked

Find out what is already decided before deciding anything:

- `.atlas/standards/design.md`, if the project has one;
- `.atlas/standards/brand.md`, if the project has one: its colors, type, and logo are locked, and its voice sets the words on the screen;
- the token stylesheet the brief or `.atlas/overview/tech-stack.md` names;
- the screen the new UI lives in, and the components it uses today;
- the owner's standing rules (CLAUDE.md, memory) on the look.

**Open:** no design system and no existing screen around the work (a new app, a new standalone tool). The three layers of the Interfaces section are all in play: layout, method, type and color.

**Locked:** any of the above exists. Tokens, the accent, the fonts, the component vocabulary and the app's shell stay as they are; `.atlas/standards/mockups.md` section 4 still applies in full. What stays open is the layout of the new part, its hierarchy, and the shape of the answer it gives: a screen can be the shape of its answer with the app's own colors and controls. When the result comes back plain because of a locked rule, say which rule did it, in the report and in the mockup's rail. Lift a locked rule only when the owner asks for the thing it forbids, and say so.

## 2. Brief

In the mockup brief (or the task, outside a mockup), add:

- **The question.** The one question the user opens this screen to answer.
- **The default.** One line: "the default here is X", where X is the shell most products would ship for this question (for example: a table with a filter bar, a card grid, a settings form with sections).
- **Variants.** For an open question of shape or look, two or three variants that differ in kind, not in color. Each becomes a scene or a state of the mockup. If one of them is the safe one, label it "safe" in its title, and never make it the only real choice.

When the brief only revises an accepted direction, skip the variants: the direction is set.

## 3. Build

- Start from the subject: what the data is, how it changes, what a user does next. The layout follows the answer to the question, not the default shell.
- Keep the working parts plain. Before styling, list the zones that must stay readable (titles, controls, data, error and empty states). Texture, silhouettes and scenery go behind or below them, never through.
- Every variant is drawn in both themes if the app has them, and every state is real (empty, loading, error, full), so a bold variant cannot hide behind one flattering state.
- In the rail, each variant gets one sentence: why it fits here, using a fact about this project.
- For an SVG piece, run `python3 "$AA/scripts/check.py" <file>.svg --min-text 0.6` in the background and report the result.

## 4. Check before showing

Ask the three questions of antialgorithm's "Check before showing" of each variant, the safe one included, so the owner sees why it is safe. Then compare the main move with recent ones:

```bash
python3 "$AA/scripts/moves.py"
```

If a variant repeats a recent move, change it or say why the repeat is right here. The reviewer asks the same three questions in the mockup's review step.

## 5. After the owner decides

Once the owner accepts a variant, record its main move in a few plain words, never the project's name or content:

```bash
python3 "$AA/scripts/moves.py" add "dashboard: the day as one scale, no cards, state shown by fill"
```

The accepted mockup is then the reference (`mockups.md` section 8). Building from it is not a creative choice: this skill does not apply to that build.
