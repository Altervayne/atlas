# Illustrations: spot, hero, empty state

One illustration is a picture; several are a family, and the family is what the product is judged on. Write the shared rules with the first piece. The look itself follows `~/.claude/skills/antialgorithm/visuals.md`.

## Settle in the brief

| Kind | Job | Usual shape |
|---|---|---|
| Spot | marks a section or idea | small, one object, no scene |
| Hero | sets the tone of a page | wide, carries text over or beside it |
| Empty state | says why nothing is here and points to the next step | small, calm, next to a button |

- **Kind, size and crop** for each place it appears, narrow screens included.
- **The message** in one sentence, and the text that sits near or over it.
- **Brand sources:** `.atlas/standards/brand.md` and `design.md`, the logo, the product's own objects.
- **The family:** how many pieces now, how many later.
- **Themes** and the **weight budget** per file.

When the subject or the look is open, fill a `canvas` board first.

## Construction

**Shape language from the brand.** Read the logo, the type and the UI for their habits: corner radius, angle set, curve type, cut or layered, flat or lit. Build from those. Write them down as 4 to 6 lines, such as "corners radius 8 or square, shadows are hard shapes at 45 degrees".

**Palette from tokens.** Pick 3 to 6 token colors and give each a role: ground, mass, detail, accent, shadow. The accent appears once or twice per piece. A tint you need that has no token is a question for the owner, not a quiet new hex.

**Family rules**, kept in a `family.md` beside the pieces:

- Light direction, and how shadow is drawn (a second token, never a new gradient per piece).
- Line weight in units of the viewBox, with one viewBox scale across the family so weights match on screen.
- Viewpoint: flat front, isometric, or one fixed tilt.
- Level of detail: smallest shape size.
- Recurring objects and figures, drawn once and reused as `<g>` or `<symbol>`.

**Text-safe zones.** Mark where text sits before drawing. Keep edges and contrast out of those zones; keep the subject out of every crop's cut line. Draw the zones as a toggle layer in the preview page, not in the shipped file.

**Dark theme** is its own version, not an inversion. Keep the light direction, lower the large light masses, raise edges that vanish into the ground, and check the accent still reads. Two ways to ship it:

- One SVG, inline, colored by CSS variables: best when the app controls the markup.
- Two files (`-light`, `-dark`): for `<img>` use or rendered PNG.

## SVG or rendered PNG

| Choose SVG when | Choose PNG when |
|---|---|
| flat or layered shapes | grain, many blurs, thousands of marks |
| it must follow theme tokens or animate | the SVG is heavy or slow to paint |
| one file for all sizes | one or two fixed sizes |

Starting budgets, unless the brief gives others: spot under 15 KB, empty state under 30 KB, hero SVG under 150 KB, hero PNG under 300 KB at 2x. Cut anchors, repeated groups and hidden shapes before anything else.

PNG comes from the code: `python3 .claude/scripts/picture.py export hero.svg out/ --sizes 1200,2400 --name hero-light`. Sizes are widths; height follows the SVG viewBox. An HTML source is square unless `--aspect 16:9` (any width:height) says otherwise.

## Checks before showing a round

1. `python3 .claude/scripts/picture.py audit <piece>.svg` for weight, anchors and angles. It is tuned for logos: more than three colors and gradients are warnings to judge here, not errors to fix blindly. Live `<text>` and embedded images are FAIL: keep words in the app.
2. `python3 .claude/scripts/picture.py palette *.svg --tokens .atlas/standards/brand.md`.
3. In context: a preview page with the real text and button, rendered with `bash .claude/skills/mockup/scripts/render.sh preview.html`, at the wide and narrow crops (`--size 1440x900`, `--size 390x844`; give each its own `--out` folder).
4. The family together: `python3 .claude/scripts/picture.py compare renders/family.png *-light.svg`. Look for a piece with a different weight, light or density. Do the same for the dark files.
5. Silhouette at the smallest display size: `python3 .claude/scripts/picture.py ladder <piece>.svg renders/ladder.png --sizes 400,200,100`. Its dark row is all white shapes, so it tests silhouette, not your dark version.
6. The SVG check named in the artist rules, then look at every image.

## Report to the Manager

- The default moved away from and the move made.
- Files per piece and theme, their weights against budget.
- The family rules added or changed.
- Palette result, and any color that needs a token.
- Where text sits and how it reads over the piece.
- Crops that lose something.
