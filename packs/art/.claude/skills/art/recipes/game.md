# Game assets: sprites, tiles, atlases, pixel art

A game asset is judged moving, small, and next to others. Fix the numbers the engine and the camera impose before drawing. For pixel art, `visuals.md` (antialgorithm) guides subject, palette and composition; the pixel rules below guide the drawing.

## Settle in the brief

- **Engine** and its import needs (filtering, power-of-two, atlas format, pivot convention).
- **View:** side, top-down, three-quarter, isometric.
- **True size:** tile size and sprite size in game pixels, screen scale, camera distance.
- **Style:** pixel art or smooth, the fixed palette, outline or not.
- **Light direction,** one for all assets (such as top left).
- **Animation list:** each action, its frame count, frame rate, loop or one-shot.
- **Backgrounds** the asset will be seen against.

Shape and character options go to a `canvas` board first.

## Sprites and animation

| Action | Frames to start from | Time per frame |
|---|---|---|
| idle | 2 to 4 | 150 to 300 ms |
| walk | 4, 6 or 8 | 100 to 130 ms |
| run | 6 to 8 | 70 to 100 ms |
| attack | 3 to 6 | uneven: long wind-up, short strike, medium recovery |
| hit, death | 2 to 6 | 80 to 150 ms |

- One canvas size per character across all frames, with room for the widest pose.
- **One anchor** (usually bottom center, at the feet) on the same pixel in every frame. Record it.
- Keep volume and part sizes steady between frames; limbs should not grow.
- Draw the key poses first, check them as silhouettes, then fill in between.
- Mirroring saves work but flips the light and any held object. Say when a direction is mirrored.
- Frame names: `hero_walk_right_00.png`, zero-padded.

## Tilesets

- One tile size; opaque ground tiles fill it fully.
- **Seams:** opposite edges match, including the mortar, grain or shadow that crosses them. Keep strong features off the edges.
- Draw 2 to 4 variants of common tiles to break repetition.
- **Autotiles:** pick the scheme the engine reads (16 tiles for edges only, 47 for edges and corners) and lay the sheet out in its order.
- **Test map:** a small page that places the tiles on a grid from a text map, with every corner, inner corner, one-tile path and a large plain field. Render it with `bash .claude/skills/mockup/scripts/render.sh testmap.html` and look for lines, gaps and repeats. Turn smoothing off for pixel art.

## Pixel art

- Draw as data: rows of characters mapped to a fixed palette, and a short script that writes the PNG at 1x.
- No anti-aliasing: whole pixels, alpha 0 or 255, no soft gradients, no scaling or rotation by non-integer amounts.
- Clean lines: even step patterns, no doubled corner pixels, no stray single pixels without a job.
- Keep the palette small (often 8 to 32 colors), shared across assets. Ramps shift hue as they darken.
- Preview: `python3 .claude/skills/art/scripts/art.py pixel idle_00.png renders/idle_00-x4.png --scale 4`. The color count it reports should not exceed the palette (plus transparency).

## Readability

- **Silhouette test:** fill the sprite in one flat color at true size. Player, enemy, pickup and hazard must be told apart, and each pose too.
- Put the sprites on the real backgrounds at the real screen scale, in a mock scene rendered with the render script. Characters separate from ground by value, not hue alone.
- For smooth SVG sprites: `python3 .claude/scripts/picture.py ladder hero.svg renders/hero-ladder.png --sizes 128,64,48,32`.

## Atlas

```
python3 .claude/skills/art/scripts/art.py atlas out/hero.png frames/hero_*.png --padding 2 --power-of-two
```

- Writes `out/hero.json` with each frame's x, y, w, h. Use `--power-of-two` when the engine wants it.
- Padding stops neighbors bleeding when the engine filters or scales. If edges still show dark or light lines, pack with `--extrude 1` (or 2 for mipmapped textures): each sprite's border pixels are repeated outward, and the frame coordinates stay the inner size.
- Keep one atlas per group loaded together (a character, a tileset).

## Checks before showing a round

1. Every frame has the same canvas size and anchor.
2. Frames side by side: `python3 .claude/scripts/picture.py compare renders/walk.png frames/hero_walk_*.png --size 128` (for pixel art, pass the upscaled previews).
3. Motion: a preview page that plays each animation at its timing and at true scale times the game zoom, for the owner to open.
4. Silhouettes, the mock scene, the test map, the color count. Look at every image.
5. Smooth assets: `python3 .claude/scripts/picture.py export hero.svg frames/ --sizes 64 --name hero`.

## Report to the Manager

- Files, atlas and JSON, sizes and color count.
- Per animation: frames, timing, loop, anchor.
- What the owner sets at import: filtering (nearest for pixel art), no lossy compression, mipmaps off for 2D pixel art, pivot, pixels per unit, slice from the JSON, tile size and autotile layout, padding.
- What reads poorly at gameplay distance.
- The preview page to open.
