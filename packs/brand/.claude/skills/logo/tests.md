# Tests: every check before a mark is shown

Run these on each concept before anyone sees it, and again on the final artwork. Construction and corrections are in `craft.md` sections 7 and 8.

## 1. Tools

| Command | What it gives |
|---|---|
| `python3 .claude/skills/logo/scripts/logo.py audit` | Structure and geometry: live text, rasters, filters, strokes, colour count, near-miss angles, anchor count, aspect, a missing title. Tiny details show in the sheet's pixel row |
| `python3 .claude/skills/logo/scripts/logo.py sheet` | The test sheet: size ladder, one-colour, reversed, squint, mirror, peer and shelf rows |
| `python3 .claude/skills/logo/scripts/logo.py similar` | Compares the mark's shape and edges with the 1,400+ library marks at 48 px, mirrored too. 0.8 and up fails, 0.7 and up is "near". A bare primitive (a plain disc or square) comes back close to many: it has no ownable detail yet |
| `python3 .claude/skills/logo/scripts/logo.py search` | Finds library marks by type, technique, industry or subject, for peer and shelf rows |

Render the sheet and look at it. A check counts only if the image was actually seen; where rendering is not possible, say which checks were not run. Library marks are trademarks of their owners: they are there for comparison, never for copying.

## 2. Checks

| # | Check | What to look at | Failing looks like |
|---|---|---|---|
| 1 | Size ladder | 256, 128, 64, 32, 24, 16 px at true size | At 16 px: mush, gaps closed, strokes gone, the idea unreadable |
| 2 | One colour | Solid black on white, then one brand colour | Parts merge; the idea depended on colour or a gradient |
| 3 | Reversed | White on black and on the brand colour, beside the positive | Looks bolder or bigger than the black one; counters fill in |
| 4 | Greyscale | Colour segments side by side in grey | Two segments share a value and become one shape |
| 5 | Photos and busy grounds | Over a light photo, a dark photo and a pattern | Edges dissolve and there is no container or outline version to fall back on |
| 6 | Squint and blur | The blurred silhouette alone | A featureless blob that could be any mark |
| 7 | Mirror | The flipped mark | Lopsided curves, a lean or uneven weight the eye had stopped seeing |
| 8 | Rotate 180 (and 90) | Turned, tiny, and from a distance | A face, body part, letter, hazard sign, religious or political symbol nobody intended |
| 9 | Letter test | Ask of each altered letter: what letter is this? | A K that reads as h, an N that reads as a lightning bolt, a name that needs a second try |
| 10 | Junctions | Zoom into every place shapes meet or overlap | Notches, slivers, lumps, hairline seams, dark clots, accidental ink traps |
| 11 | Geometry | `audit` output and the outline | Angles 1 or 2 degrees off, uneven radii or stroke widths, wobbly curves from extra anchors |
| 12 | Balance | The mark alone in a square | Accidental tilt, top-heavy mass, sitting low, a footprint too wide to lock up |
| 13 | Peer test | Beside 3 or 4 strong library marks of the same type, same size | Looks like a draft next to them: thinner, busier, less resolved |
| 14 | Shelf test | Among competitors, same size and treatment | Blends in: same colour, same shape, same gesture |
| 15 | Familiarity | `similar` results, then memory: does it remind you of anything? | A close match, or an "I have seen this" feeling |
| 16 | Literalness | Say what is drawn, then what it means | It is simply the product (a cup for coffee) with no twist |

## 3. Notes on the judgement checks

- **Size**: if the full mark fails at 16 px, draw a small-size cut with fewer elements, thicker strokes and wider gaps (`kit.md` section 1). The smallest size where the mark keeps its identity is its documented minimum.
- **Large**: view at 1024 px or more. Flat spots and kinks that vanish on a favicon are obvious on a wall.
- **Grounds and turns**: where the sheet has no row for a check, such as photos or rotation, render that view separately and look.
- **Fresh eyes**: rotated and letter readings are best confirmed by someone who has not seen the brief. Ask them what they see before saying what it is.
- **Familiarity**: `similar` catches look-alikes inside the library only. If something feels familiar and is not yours, change it substantially or drop it. A trademark search and a reverse image search remain the user's step before launch: these checks give no legal clearance.
- **Fit**: the idea fits one sentence, the tone matches the character words, the mark still holds if the business widens, and its colours and symbols carry no unwanted meaning for the audience.

## 4. Media and final files

| Surface | Watch for |
|---|---|
| Embroidery | No hairlines; gaps of about 1 mm or more at chest size |
| Engraving, vinyl cutting | Merged outlines, no overlapping shapes, one colour |
| App icon | Sized by eye inside the rounded tile; no fine text |
| Social avatar | Survives a circular crop |
| Lockups | Each one tested at its own intended size |
| Master file | Vector only, letters as paths, strokes expanded, clean viewBox, `audit` with no failure |

## 5. Recording results

Report briefly what passed, what was changed and by how much ("counter gap opened from 6 to 10 units to survive 16 px"), and what is still open. Loop at least twice: fix, render, run again.
