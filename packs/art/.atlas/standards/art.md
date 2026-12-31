# Art Standards

How the visual pieces this product ships are made, kept, and found again: icons, illustrations, backdrops, shader and canvas scenes, game assets. Read by the `artist`, by the `/art` skill, by the `ui` role when a screen uses a piece, and by anyone adding or replacing an asset.

Read with `.atlas/standards/brand.md` and `.atlas/standards/design.md` when they exist: they own the colors, the type, and the shape language; this file owns how pieces are made from them. Written to my writing rules (plain ASCII, no AI tells).

---

## 1. Where pieces live

- **Sources** live in the product's own asset folder, beside what they export: `<assets>/art/<kind>/<name>.svg` (or `.html` for a scene, a folder for a sprite set). The folder is the product's choice, named once in `.atlas/overview/art.md`.
- **Exports** sit next to their source, or where the build expects them, and are regenerated from it, never edited by hand.
- **Rounds** live in `.atlas/mockups/art-<name>/` while a piece is being made: reviewed versions kept as `v<N>/`, a `rounds.md` beside them. Nothing ships from `.atlas/`.
- **The register** is `.atlas/overview/art.md`: one line per shipped piece (section 5).

## 2. Names

- Lowercase kebab-case, the subject first, then the variant: `empty-inbox.svg`, `empty-inbox-dark.svg`, `icon-sync-24.svg`, `hero-walk-03.png`.
- Size in the name only when several sizes are drawn separately (an icon redrawn at 16), never for an export of one master.
- A sprite frame carries its animation and frame number, zero-padded: `hero-walk-03.png`.

## 3. Formats, sizes, and budgets

| Kind | Source | Ships as | Budget, unless the brief says otherwise |
| --- | --- | --- | --- |
| Icon | SVG on a 24 (or 20) grid | SVG; PNG only where the platform wants it | under 2 KB each |
| Spot or empty-state illustration | SVG | SVG | under 30 KB |
| Hero illustration | SVG | SVG, or PNG at 1x and 2x | SVG under 150 KB, PNG under 300 KB at 2x |
| Backdrop or scene | HTML with canvas or WebGL | the scene, with a still PNG fallback | no more than 1.5x the reference's mean frame time |
| Sprite set | PNG frames, or SVG drawn to PNG | one atlas PNG and its JSON | the engine's texture limit, power of two when it asks |
| Pixel art | PNG at true scale | PNG at true scale | a fixed palette, no half-transparent pixels |

Every export comes from Playwright's own Chromium through `.claude/scripts/picture.py export` or the `art.py` tools, never the installed Edge or Chrome.

## 4. Rules every piece follows

- **Colors from the tokens.** Every color is a brand or design token, or listed in the brief with its reason; `picture.py palette` checks it.
- **Both themes** when the product has them: a dark version is redrawn for the dark ground, not inverted.
- **Text-safe.** Nothing important sits where the screen puts text, controls, or data; the brief names those zones.
- **No network, no web fonts.** A piece loads nothing from outside the product.
- **Moving pieces** take time as their only input, respect `prefers-reduced-motion` with a still, and stay within their cost budget.
- **Sources we may use.** A reference image, texture, or font is the product's own, made here, or licensed for this use; the register names the source and license of anything not made here. Real people, brands, and copyrighted characters are never drawn.
- **Accessible.** A piece that carries meaning has a text alternative in the screen that shows it; a decorative one is marked decorative.

## 5. The register

`.atlas/overview/art.md` keeps one line per shipped piece, grouped by kind:

```
- empty-inbox - `assets/art/illustration/empty-inbox.svg` - inbox screen, empty state - made here, 2026-12-31
```

The name, the source path, where the product shows it, and where it came from with the date it last changed. A restyle starts from the register: every piece it lists is checked against the new rules. A piece removed from the product leaves the register in the same pass.

## 6. Quick checklist

- [ ] Source and exports in the product's asset folder; exports regenerated from the source.
- [ ] Every color on the palette; both themes drawn.
- [ ] Within the budget for its kind; a moving piece measured against its reference.
- [ ] Text-safe zones clear; a text alternative where the piece means something.
- [ ] Its line in `.atlas/overview/art.md`, with its source and license when not made here.
