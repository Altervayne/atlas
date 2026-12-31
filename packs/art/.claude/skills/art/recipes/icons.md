# Icon set

A set reads as one hand when every icon follows the same numbers. Fix the numbers first, draw second. Visual choices beyond construction follow `~/.claude/skills/antialgorithm/visuals.md`.

## Settle in the brief

- **The list:** each icon, the action or object it stands for, and the product's own word for it (menu labels, docs, code). If the product says "archive", the icon is not a trash can.
- **Grid:** 24 or 20 units.
- **Style:** stroke or fill, one for the whole set. A second style only as a named variant (such as "selected"), for every icon that needs it.
- **Character from the brand:** sharp or round corners, open or closed shapes, one detail that may repeat across the set.
- **Where they sit:** sizes in use, backgrounds, themes, states, and the delivery form (SVG files, sprite, PNG).

Open metaphors ("what stands for sync here?") go to the `canvas` skill before round one.

## Construction

| Rule | 24 grid | 20 grid |
|---|---|---|
| Padding | 2 | 2 |
| Live area | 20 x 20 | 16 x 16 |
| Stroke (stroke style) | 1.5 or 2 | 1.5 |
| Corner radius | one outer, one inner (such as 2 and 1) | same, smaller |

- **One weight,** one `stroke-linecap`, one `stroke-linejoin` across the set.
- **Keyline shapes** for optical size: round shapes run larger than square ones to look equal. On 24, a start point is a square of 18, a circle of 20, a tall rectangle of 16 x 20, a wide one of 20 x 16. Then judge by eye on the sheet.
- **Optical center** beats math center: a play triangle shifts toward its point.
- **Pixel fit at 1x:** straight strokes land on whole pixels. With an odd or 1 px width the center sits on a half unit; with 2 it sits on a whole unit. 1.5 cannot fit fully at 1x, so put one edge on a whole unit.
- **Smallest gap** between two parts is at least the stroke width, or they merge at 16.
- **Smaller than the grid:** 16 px often needs its own drawing with fewer parts, not a scaled 24. Say which icons got one.
- **Angles** in 15 degree steps unless a tilt is the point.
- **Color:** `currentColor` only, so the app colors the icon. No hex in the files.

## Naming

- Kebab case, named by what is drawn or by the product's action, one scheme for the set: `arrow-left.svg`, `archive.svg`, `archive-filled.svg`.
- Own size drawings carry it: `archive-16.svg`.
- Keep a table in `rounds.md`: file, product word, metaphor. Two words never share a drawing.

## States

State is color or opacity set by the app, not a changed shape: default, hover, active, disabled all reuse the same file. A shape change (outline to filled) is for on and off meanings only, and keeps the same outer silhouette.

## Checks before showing a round

1. Structure: `python3 .claude/scripts/picture.py audit icons/*.svg`. A stroke warning is expected in a stroke set (check the widths listed are one value). Fix any FAIL and look at near-miss angles.
2. The set sheet, one image per size:

```
python3 .claude/scripts/picture.py compare renders/set-16.png icons/*.svg --size 16
python3 .claude/scripts/picture.py compare renders/set-20.png icons/*.svg --size 20
python3 .claude/scripts/picture.py compare renders/set-24.png icons/*.svg --size 24
python3 .claude/scripts/picture.py compare renders/set-32.png icons/*.svg --size 32
```

`compare` loads files as images, so `currentColor` draws black and disappears on its dark row. Read the light row here.

3. Themes and states: a `sheet.html` with the SVG inline on the product's real backgrounds, one row per state, rendered with `bash .claude/skills/mockup/scripts/render.sh sheet.html` (the page reads `?theme=light|dark`).
4. The densest icons and any pair that looks alike: `python3 .claude/scripts/picture.py ladder icons/<name>.svg renders/<name>-ladder.png --sizes 32,24,20,16`.
5. Look at every image. Squint at the 16 sheet: any icon that reads as a blob, or looks heavier or lighter than its neighbors, gets redrawn.
6. Export once accepted, if PNG is asked: `python3 .claude/scripts/picture.py export icons/<name>.svg out/ --sizes 16,20,24,32 --name <name>`.

## Report to the Manager

- Grid, style, weight, radii, caps and joins.
- The files and the set sheets.
- The name, word and metaphor table, with any metaphor that is weak or borrowed from another meaning.
- Icons with their own small-size drawing.
- How states are meant to be colored.
