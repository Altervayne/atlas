# Backdrops and shader or canvas scenes

A backdrop is behind work someone is doing. It earns its place when the screen still reads and the machine stays cool. The look follows the subject's physics (artist rules and `~/.claude/skills/antialgorithm/visuals.md`).

## Settle in the brief

- **Working parts:** every title, control and data zone over the piece, per screen size.
- **Presence:** how much it may be noticed (a texture, a place, a centerpiece).
- **Motion:** still, slow ambient, or reacting to input or data. What moves and why.
- **Budget:** the reference it is measured against (a current backdrop, a frame time, a file size) and the weakest device to support.
- **Themes,** and the still fallback.

## Technique

| Need | Start with |
|---|---|
| gradients, a few shapes, slow drift | CSS, or SVG |
| hundreds to a few thousand sprites or strokes | canvas 2D |
| per-pixel light, fluid, noise fields | one WebGL fragment shader |

Take the cheapest one that does the job. No library and no network: fonts, textures and code ship with the page, and textures are generated at load.

## Construction

**Protect the working parts.** Mark the calm zones first, then:

- Lower detail, contrast and motion inside them, in the scene itself (a mask in the shader, no particles spawned there).
- Add a scrim or halo only if the brief accepts it.
- Judge text contrast against the brightest (or darkest) frame behind it, not the average. Aim for 4.5:1 for small text, 3:1 for large.

**Deterministic.** Time is the only input that changes the picture:

- Seeded noise and a seeded random function; never `Math.random()`.
- Each frame is computed from `t`, not added to the previous one. If a simulation needs steps, use a fixed step and replay to `t`.
- Read `t` from the URL or the state to freeze a frame, so two renders match and rounds compare fairly.

**Cost.**

- Cap the pixel ratio (1 or 1.5); render soft layers at half size and scale up.
- Draw static layers once to an offscreen canvas.
- In shaders, keep loop counts constant and small; count noise octaves.
- Stop the loop when the page is hidden. Consider 30 fps for slow motion.
- Allocate nothing per frame.

**Still fallback.** One frame chosen on purpose (a good `t`, not zero), used when:

- `prefers-reduced-motion: reduce` is set (listen for changes too);
- the device is weak: no WebGL, lost context, or frames over budget for a few seconds;
- the owner offers a setting to turn motion off.

It is the same code drawing once, or an exported PNG when WebGL is the problem.

**Dark and light** are two settings of the scene, not one inverted. Light theme usually means less glow, darker marks on a pale ground, and weaker contrast behind text. Read `?theme=light|dark`, and take colors from tokens.

## Page setup for rendering

Mark two states so the render script captures each:

```html
<section data-scene="backdrop">
  <div data-state="motion"></div>
  <div data-state="still"></div>
  <div data-state="late"></div>
</section>
```

The page reads `?scene=&state=&theme=`: `motion` runs from a fixed start, `still` is the fallback, `late` freezes a far `t` (such as 600 s) to show drift, clumping or precision loss.

## Checks before showing a round

1. `bash .claude/skills/mockup/scripts/render.sh backdrop.html`, then again with `--size 390x844 --out renders-narrow`. Real titles and controls sit on top in the render.
2. Cost: `python3 .claude/skills/art/scripts/art.py frame-time backdrop.html --seconds 5 --width 1280 --height 720`, then at the largest target size. Report median and p95. Run the reference the same way and compare. Headless numbers are not the user's GPU: they rank versions, they do not promise a frame rate.
3. A p95 far above the median means hitches: look for per-frame allocation or a periodic rebuild.
4. Weight: the file sizes of the page and its assets.
5. Palette: `python3 .claude/scripts/picture.py palette backdrop.html` (hex colors written in the file only).
6. Look at every image: calm zones, both themes, still and late frames. Round against round: `python3 .claude/scripts/picture.py compare rounds.png v1.png v2.png --labels "v1,v2" --size 480` (square cells; the picture keeps its shape inside).

Motion does not show in a still. Give the owner the page path to open, and say what to watch for.

## Report to the Manager

- Technique, and why not a cheaper one.
- Frame time median and p95 at each size, against the reference, and the file weight.
- Renders per theme and state.
- How each working part reads over the piece, with any scrim added.
- When the fallback takes over, and what was not tested on real hardware.
- The page to open, and what moves.
