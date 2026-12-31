# Kit: what gets delivered and how it is presented

Order of work: present concepts (section 4), wait for a choice, then build the kit (sections 1 to 3). The kit is most of the effort and only makes sense for an accepted direction. Skip the pause only when the user says to deliver everything without checking in.

## 1. Kit contents

| Item | Content |
|---|---|
| Refined master | Final SVG with optical corrections applied (`craft.md` section 8), flat colour, paths only |
| Small-size cut | Redrawn for 16 to 32 px: fewer elements, heavier strokes, wider gaps |
| Palette | Each colour with name, HEX, RGB, CMYK, spot equivalent and role |
| One-colour versions | Black and one brand colour |
| Reversed version | White, slightly thinned to match the positive by eye |
| Lockups | Horizontal, stacked, symbol only, wordmark only, with relative sizes and spacing locked |
| Tagline lockup | Only if there is a tagline, always with a version without it |
| Favicon and app icons | SVG favicon, `favicon.ico`, PNG sizes, 1024 px app icon, circle-safe avatar |
| Usage guide | One or two pages (section 3) |
| Handover notes | Rationale, test results, font licences, open items (trademark search, print proofing, any strokes left to expand) |

Build order: refine the geometry, choose colour (`craft.md` section 9), finalise type and lockups (`craft.md` section 10), export, write the guide, then run `tests.md` again on the finals.

## 2. Export

`python3 .claude/skills/logo/scripts/logo.py export` produces the variants and icons. Point the favicon at the small-size cut, not the full master. Open what it wrote and look: recolouring can lose a hole or merge two segments.

- Names say brand, part, lockup and colour: `brand-logo-horizontal-color.svg`, `brand-symbol-black.svg`.
- SVG is the master. PNG with transparency for everyday use (512, 1024, 2048 px). PDF, EPS or AI for print only when a tool to make them is available; otherwise list it as open.
- App icons place the symbol on a solid tile at about 60 to 70 percent of the tile, centred by eye.
- Keep a flat master beside any gradient version.

## 3. Usage guide

Written for people who do not design: plain words, more "do" than "do not".

1. **Idea**: one sentence on what the mark means.
2. **Versions and files**: which lockup where, and which file for screen or print.
3. **Clear space**: one unit of a logo element on all sides (the dot's height, the cap height), so it scales with the mark. Never a fixed distance.
4. **Minimum size**: per version, in px and mm, taken from the size test.
5. **Colours**: the table of codes with each colour's role.
6. **Approved backgrounds**: the allowed pairs (full colour on white, white on primary, white on dark, black on white), and the container or calm area for photos.
7. **Typography**: headline and body families (two at most), web fallback, licences.
8. **Misuse**, each shown as a small example: stretched, rotated, recoloured, outlined or shadowed, parts rearranged or resized, placed on a busy ground without a container, wordmark retyped in a font.
9. **Contact** and where the master files live.

## 4. Presenting concepts

- Three directions that differ in kind, each about 80 percent finished and already through `tests.md`.
- Greyscale first: the conversation stays on the idea, not on colour taste. Colour comes after the choice.
- `python3 .claude/skills/logo/scripts/logo.py concepts` builds the overview image: each mark large, with its lockup and true small sizes. Look at it before sharing it.
- One line per concept for the idea, then why it fits, tied to the brief's character words, audience or competitors.
- One recommendation, with an honest risk ("the folded corner gets subtle below 24 px"). Name a risk for the others where it matters.
- End with the offer of the kit and its contents in one line, then wait.

Shape of the message:

| Part | Content |
|---|---|
| Image | The concept overview |
| Each concept | Name, mark type, the idea in one sentence, two or three reasons |
| Recommendation | Which one, why, and its risk |
| Next step | Pick a direction, or say what works in each; offer the kit |

Keep it short: the image does the work. Boards, variants and icon sets come later.

For a fuller client presentation: restate the brief first, show one concept at a time (large, small, reversed, then a few mockups that fit the business: cups for a cafe, a README and a terminal for a developer tool), compare all three at the same size, recommend, and state the next step.

## 5. Handling feedback

| Heard | Likely meaning, and the move |
|---|---|
| "Make it bigger" | It lacks presence: look at weight, contrast and spacing |
| "I do not like the colour" | The tone feels wrong: ask which feeling is missing |
| "Can it also show X?" | A wish to be understood: carry X in the identity (copy, icons, imagery) |
| "Combine A and C" | Ask what each does well, then test whether one mark can hold it without becoming two ideas |
| "Not sure" | Show the marks in use, side by side, against the brief's success criteria |

- Ask why before changing anything, and turn taste into a problem that can be solved.
- Hold the agreed goals, give way on details, and say plainly what a requested change costs (for example, lost legibility at 16 px).
- Know who decides. With a group, collect written notes against the criteria instead of an open debate.
- Keep every version, so an earlier one can come back.
- If they want changes rather than a choice, rework the concepts, rerun the tests and show the overview again.

## 6. Beyond the logo

When the need is wider than a mark, grow the system from it: a pattern or graphic device from its angles or a fragment, icons on the same geometry, a short motion of 1 to 3 seconds that ends on the exact master, and for sub-brands one shared core with a single thing that varies (colour, icon or descriptor).
