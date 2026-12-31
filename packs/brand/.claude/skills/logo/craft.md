# Craft: how a mark is designed and built

Checks for the result are in `tests.md`. What gets delivered once a direction is chosen is in `kit.md`.

## 1. Principles

| Principle | What it means in practice |
|---|---|
| Identify, do not explain | The mark points to the organisation and hints at its attitude. The product, the service list and the founding story live elsewhere in the identity. |
| One idea | It fits in one sentence. A small discovery helps memory; a riddle that needs a caption does not. |
| Small and large | It holds at 16 px and on a building, in one flat colour, reversed, stitched or engraved. |
| Distinct in its category | It stands apart from competitors while keeping enough cues to read as belonging to the right world. |
| Relevant, not literal | Tone and shape fit the organisation. A tooth for a dentist is something every competitor could use. |
| Simple, not plain | Reduce until the idea is clear, then make one detail ownable. |
| Built to last | An idea outlives an effect. Gradients, bevels and the typeface of the moment date a mark. |

Shape and colour are what people remember first, so settle the silhouette before anything else.

## 2. Discovery inputs that matter

| Input | What to capture |
|---|---|
| Name | Exact spelling and casing, how it sounds, nickname in use, tagline |
| What it does | One line, plus what it really sells (a gym sells confidence) |
| Audience | Who must notice and trust it, and where they meet it |
| Character | 3 to 5 words, each with its opposite ("calm, not sleepy"; "precise, not cold"). The most useful input for concepts. |
| Competitors | Their marks, colours and type: what they share, and what is still open |
| Constraints | Colours to keep or avoid, existing equity, surfaces (favicon, app icon, embroidery, signage), who decides |

For a quick start, ask at most five questions in one message: name and activity, audience, character words, competitors, constraints. Where an answer is missing, state the assumption and carry on.

Write a short brief from the answers: summary, audience, character, promise, category picture, must-work-on list, constraints, success criteria, decision-maker, assumptions. It is the reference when opinions differ.

Worth raising early: "show everything we do" (the identity system carries that), "make it modern or clean" (ask for examples), and a problem that sits in the product or message rather than the logo.

## 3. Word map

1. Write the core words: name, offering, character words, promise.
2. Branch each into things that can be drawn, then metaphors, opposites, sounds, places, materials, processes.
3. Mark where two branches meet. Distinctive ideas tend to live there.
4. Turn the best meetings into one-line concepts before drawing.

The name is a source too: letters with structure (a, g, k, s, w, R, M), repeated letters, natural joins, a symmetry, a hidden word. Where nothing gives a picture, use words that translate to form: connection, growth, speed, care, balance, openness.

## 4. Category cliches

List them before concepting, for example fintech: blue, rising arrows, shields, globes; coffee: beans, steam, cups. `python3 .claude/skills/logo/scripts/logo.py search` finds library marks by type, technique, industry or subject and shows what a sector already looks like.

A cliche reads instantly, which is its value and its cost. Use one only with a fresh form or a second idea inside it. Otherwise leave it to the others. The library leans toward technology brands, so for other sectors add your own knowledge of the category.

The library in `~/.claude/logo-library/` is for study only: its marks are trademarks of their owners, never traced or imitated.

## 5. Mark types

| Type | Fits when | Risk |
|---|---|---|
| Wordmark | Short, distinctive name that still needs to be learned | Generic in stock type; long names shrink badly |
| Monogram (2+ initials) | Long or hard-to-say names; institutions, fashion | Little built-in meaning; needs exposure |
| Letterform (1 initial) | App icon or avatar is the main surface | Many brands share the letter: the treatment carries the idea |
| Pictorial | Name or story holds a vivid image | Literalness, cliche, too much detail |
| Abstract | A phenomenon (flow, link, growth) or a diverse business | Empty until seen often |
| Negative space | Two related silhouettes can share an edge | Hard to do well; a forced or unclear figure |
| Mascot | Family, food, games, community | Detail, dating, weak when small: draw a head-only version |
| Emblem | Institutions, clubs, craft, heritage | Unreadable when small: keep a simple inner symbol |
| Combination (symbol and name) | Most new brands; the symbol can later stand alone | Two weak halves do not make one strong mark |

## 6. Concept generation

1. Write 8 to 12 one-line concepts across several types, for example "a T whose crossbar is the top edge of a shield". A line that could describe a competitor's mark is not a concept yet.
2. Score each from 1 to 5 on idea clarity, distinction, simplicity, relevance and small-size strength.
3. Pick three that are strong and differ in kind (say a wordmark, a letterform and a pictorial), not three variations of one idea.
4. Check each subject with `logo.py search` so it does not recreate an existing mark, and read a few files that use the same technique to see how they are built.
5. Draw many small rough variants of the three (64 to 128 px forces silhouette thinking). Keep each version in its own file (`concept-a-v1.svg`, `-v2.svg`) and compare in pairs.

## 7. Construction

Describe the build in words first: primitives, centres, radii, angles, unit. For example: "circle r96 at 128,128; 45 degree wedge removed top right; dot r28 in the gap". Then write the SVG.

- Canvas `viewBox="0 0 256 256"` for symbols; lockups keep height 256. Padding about 4 to 8 percent, the same across the set.
- Pick a unit (8 or 16) and snap key dimensions to it. Reuse the same radii.
- Primitives and arcs (`A`) for circular geometry; Beziers with anchors at the extrema and level handles. A quarter circle uses handles of 0.5523 x radius.
- Few anchor points. Clean angles: 0, 15, 30, 45, 60, 90 degrees. A 43 degree line reads as a mistake.
- Consistent stroke widths and corner radii. Monoline: stroke of at least 8 percent of the width if it must read at 24 px.
- Smallest gap at least 1/32 of the width. No detail under 1/48.
- Real holes: one path with `fill-rule="evenodd"`, not a white shape on top.
- Letterforms as paths. Add a `<title>`, and name groups `symbol` and `wordmark`.
- Finals contain no live `<text>`, `<filter>`, raster `<image>`, or avoidable masks. Expand strokes to filled outlines; if that is not possible, note it in the handover.
- Solid black on white until the direction is chosen.

Render and look after each change, then run `logo.py audit` for structure, angles, colours and detail size. SVG written blind tends to hide notches and lumps.

## 8. Optical corrections

Geometry that measures right can look wrong. Correct by eye at the refinement stage.

| Effect | Correction |
|---|---|
| Overshoot: round and pointed shapes look short | Extend past flat edges by 1 to 3 percent; sharp apexes 3 to 6 percent |
| Bone effect: straight sides between round ends look pinched | Ease the curvature in: start the curve earlier, handles about 0.55 to 0.65 of the corner size |
| Horizontals look heavier than verticals | Thin horizontals 5 to 10 percent |
| Optical centre sits above the geometric one | Nudge up; shift pointed shapes toward their mass |
| White on black looks bolder | Thin the reversed version 2 to 5 percent of stroke weight |
| Acute joins clot when small | Thin strokes near the join or cut a small ink trap |
| Same box, different apparent size | Circles slightly larger than squares, triangles larger still |

## 9. Colour

- One or two colours. A third needs a role in the idea.
- Design in one colour first. A mark that only works through colour is not finished.
- Choose after the direction is picked. Look at competitor colours and move away from them unless there is a reason not to; in technology, blue is camouflage.
- Meanings differ between cultures (white is mourning in parts of East Asia, red is celebration in China). Check the audience's.
- Specify HEX, RGB, CMYK and a spot equivalent. Vivid screen colours often print dull, so check early.
- Accessibility: at least 3:1 against the background for the mark's lettering and taglines, 4.5:1 for body text. Never rely on hue alone; segments also differ in value.
- A flat version stays the master if a gradient is used at all.

## 10. Typography and lockups

- Set the name in many faces and cases, shortlist a few, then customise: spacing alone, a few letters, or the whole word drawn on one logic. An untouched stock font can be typed by anyone.
- Custom letters stay recognisable. The further from the familiar shape, the harder to read and the faster it dates.
- Space optically: equal areas between letters, not equal distances. Round letters sit closer than straight ones; diagonals need kerning.
- Never stretch type to fit; pick another width.
- Symbol and name share something (radius, weight, angle) without copying each other. A detailed symbol takes plain type.
- Lock the lockup: derive the gap from a part of the mark (a stem width, the x-height), align by eye to the cap or x-height band, and keep those ratios.
- Two type families at most across the identity.
- Fonts: confirm the licence covers logo and trademark use (SIL OFL is generally safe) and that glyphs cover every language needed.

## 11. Redesign

Change is worth it when the business has changed, the mark fails technically (small, one colour, screens), versions have drifted, or it resembles someone else. Internal boredom is a weak reason.

| | Refresh | Rebrand |
|---|---|---|
| When | Recognition is strong, problems are technical or stylistic | The business or its perception must change |
| Changes | Proportion, weight, curves, spacing, colour tuning, simplification | Concept, name treatment, possibly colour and symbol |
| Risk | Low | High: recognition is rebuilt, the launch needs explaining |

Equity audit: list what people recognise (colour, shape, a letter, the type, a mascot), then sort into must survive, incidental, causes problems. Often the real gap is a missing variant, not the mark. A proposal shows the diagnosis, the audit, 2 or 3 options from light to bold, each before and after at the same sizes, a recommendation and the cost of rollout.

## 12. Critique scorecard

Understand the purpose first, then note the two-second impression. Score 1 to 5 with one line of evidence.

| Dimension | Question |
|---|---|
| Idea | One clear, relevant idea? |
| Simplicity | Does it survive 16 px and a squint? |
| Distinction | Apart from competitors and famous marks? |
| Memorability | One feature someone could describe tomorrow? |
| Tone | Do shape, weight, colour and type match the character words? |
| Craft | Clean geometry, optical corrections, spacing? |
| Versatility | One colour, reversed, small, large, lockups? |
| Longevity | Idea rather than trend? |

Finish with what works, then the three changes with the most impact, each specific ("open the counter from 6 to 12 units"). One fatal flaw outweighs a high total. The critique is about the work, not its maker.
