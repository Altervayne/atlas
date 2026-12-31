#!/usr/bin/env python3
"""Art tools beside the UI pack's picture.py: the cost of a moving scene, sprite atlases, pixel art.

    python3 art.py frame-time <page.html> [--seconds 5] [--width 1280] [--height 720] [--reference <page.html>]
    python3 art.py atlas      <out.png> <sprite.png>... [--padding 2] [--extrude 1] [--power-of-two] [--max 4096]
    python3 art.py pixel      <in.png> <out.png> [--scale 4]

frame-time runs an animated page (canvas, WebGL, CSS) in headless Chromium and reports frames per second,
the mean, 95th percentile, and worst frame, and the share of late frames (over 17.5 ms). Headless numbers are relative: compare a
piece with its reference on the same machine, as --reference does. atlas packs sprites into one sheet and
writes <out>.json with each frame's x, y, w, h. pixel enlarges without smoothing and counts the colors, and
the half-transparent pixels that betray anti-aliasing. Pictures and measures come from Playwright's own
headless Chromium, never the installed Edge or Chrome.
"""
import argparse
import base64
import json
import statistics
import sys
from pathlib import Path

MISSING = ("art: Playwright is not installed. Ask the owner to run: python -m pip install playwright, "
           "then python -m playwright install chromium")


def chromium():
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        sys.exit(MISSING)
    pw = sync_playwright().start()
    try:
        # SwiftShader gives WebGL in a headless run without a GPU; the numbers stay comparable between pieces.
        return pw, pw.chromium.launch(headless=True, args=["--hide-scrollbars", "--enable-unsafe-swiftshader", "--use-angle=swiftshader"])
    except Exception as e:
        pw.stop()
        sys.exit(f"{MISSING}\n({str(e).splitlines()[0]})")


def data_uri(path):
    return "data:image/png;base64," + base64.b64encode(Path(path).read_bytes()).decode("ascii")


# -- frame-time --

MEASURE = r"""
(seconds) => new Promise((done) => {
  const times = []; let last = performance.now(); const end = last + seconds * 1000;
  const tick = (now) => { times.push(now - last); last = now; if (now < end) requestAnimationFrame(tick); else done(times.slice(5)); };
  requestAnimationFrame(tick);
})
"""


def measure(b, page_path, seconds, width, height):
    page = b.new_page(viewport={"width": width, "height": height})
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto(Path(page_path).resolve().as_uri(), wait_until="load")
    page.wait_for_timeout(500)  # shaders compile, the first frames settle
    times = page.evaluate(MEASURE, seconds)
    page.close()
    if not times:
        return None, errors
    times.sort()
    pick = lambda q: times[min(len(times) - 1, int(q * len(times)))]
    # A slow page in headless Chromium skips frames rather than stretching them, so the median can sit at
    # 16.7 ms while the page draws a fraction of the frames: frames per second and the mean tell the cost.
    total = sum(times)
    return {"frames": len(times), "fps": len(times) / (total / 1000), "mean": total / len(times),
            "p95": pick(0.95), "worst": times[-1], "late": sum(t > 17.5 for t in times) / len(times)}, errors


def cmd_frame_time(a):
    pw, b = chromium()
    try:
        rows = [("piece", a.page)] + ([("reference", a.reference)] if a.reference else [])
        results = {}
        for name, path in rows:
            r, errors = measure(b, path, a.seconds, a.width, a.height)
            results[name] = r
            if r:
                print(f"{name:9} {Path(path).name}: {r['fps']:.0f} fps, mean {r['mean']:.1f} ms, p95 {r['p95']:.1f} ms, "
                      f"worst {r['worst']:.1f} ms, {r['late'] * 100:.0f}% of frames late")
            else:
                print(f"{name:9} {Path(path).name}: no frames measured")
            for e in errors:
                print(f"  WARN  page error: {e}")
        if a.reference and results.get("piece") and results.get("reference"):
            ratio = results["piece"]["mean"] / max(0.01, results["reference"]["mean"])
            print(f"mean frame time against the reference: x{ratio:.2f}")
    finally:
        b.close()
        pw.stop()


# -- atlas --

PACK = r"""
async ({items, padding, extrude, pot, max}) => {
  const imgs = [];
  for (const [name, src] of items) { const im = new Image(); im.src = src; await im.decode(); imgs.push({ name, im, w: im.naturalWidth, h: im.naturalHeight }); }
  imgs.sort((a, b) => b.h - a.h || b.w - a.w);
  const area = imgs.reduce((s, i) => s + (i.w + padding) * (i.h + padding), 0);
  let width = Math.max(Math.ceil(Math.sqrt(area) * 1.15), ...imgs.map((i) => i.w + padding * 2));
  if (pot) width = 2 ** Math.ceil(Math.log2(width));
  width = Math.min(width, max);
  let x = padding, y = padding, row = 0; const frames = {};
  for (const i of imgs) {
    if (x + i.w + padding > width) { x = padding; y += row + padding; row = 0; }
    frames[i.name] = { x, y, w: i.w, h: i.h }; i.x = x; i.y = y;
    x += i.w + padding; row = Math.max(row, i.h);
  }
  let height = y + row + padding;
  if (pot) height = 2 ** Math.ceil(Math.log2(height));
  if (height > max) return { error: `the sprites need ${width} x ${height}, over --max ${max}` };
  const c = document.createElement('canvas'); c.width = width; c.height = height;
  const x2 = c.getContext('2d'); x2.imageSmoothingEnabled = false;
  for (const i of imgs) {
    // Extrusion: each sprite's border pixels repeated outward, so filtering at its edge never samples a neighbour.
    for (let e = 1; e <= extrude; e++) {
      x2.drawImage(i.im, 0, 0, i.w, 1, i.x, i.y - e, i.w, 1); x2.drawImage(i.im, 0, i.h - 1, i.w, 1, i.x, i.y + i.h - 1 + e, i.w, 1);
      x2.drawImage(i.im, 0, 0, 1, i.h, i.x - e, i.y, 1, i.h); x2.drawImage(i.im, i.w - 1, 0, 1, i.h, i.x + i.w - 1 + e, i.y, 1, i.h);
    }
    x2.drawImage(i.im, i.x, i.y);
  }
  return { png: c.toDataURL('image/png'), frames, width, height };
}
"""


def cmd_atlas(a):
    wrong = [p for p in a.sprites if Path(p).suffix.lower() != ".png"]
    if wrong:
        sys.exit(f"art: atlas packs PNG frames; not PNG: {', '.join(wrong[:3])}")
    pw, b = chromium()
    try:
        page = b.new_page()
        page.set_content("<!doctype html><body></body>")
        r = page.evaluate(PACK, {"items": [(Path(p).stem, data_uri(p)) for p in a.sprites], "padding": max(a.padding, a.extrude * 2), "extrude": a.extrude, "pot": a.power_of_two, "max": a.max})
    finally:
        b.close()
        pw.stop()
    if r.get("error"):
        sys.exit(f"art: {r['error']}")
    out = Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(base64.b64decode(r["png"].split(",", 1)[1]))
    sheet = {"image": out.name, "size": {"w": r["width"], "h": r["height"]}, "padding": a.padding, "frames": r["frames"]}
    out.with_suffix(".json").write_text(json.dumps(sheet, indent=1), encoding="utf-8")
    used = sum(f["w"] * f["h"] for f in r["frames"].values())
    print(f"{out} ({r['width']} x {r['height']}, {len(r['frames'])} sprites, {used / (r['width'] * r['height']) * 100:.0f}% filled)")
    print(out.with_suffix(".json"))


# -- pixel --

PIXEL = r"""
async ({src, scale}) => {
  const im = new Image(); im.src = src; await im.decode();
  const w = im.naturalWidth, h = im.naturalHeight;
  const c = document.createElement('canvas'); c.width = w; c.height = h;
  const x = c.getContext('2d'); x.drawImage(im, 0, 0);
  const d = x.getImageData(0, 0, w, h).data;
  const colors = new Set(); let half = 0;
  for (let i = 0; i < d.length; i += 4) {
    if (d[i + 3] === 255) colors.add((d[i] << 16) | (d[i + 1] << 8) | d[i + 2]);
    else if (d[i + 3] > 0) half += 1;
  }
  const o = document.createElement('canvas'); o.width = w * scale; o.height = h * scale;
  const ox = o.getContext('2d'); ox.imageSmoothingEnabled = false; ox.drawImage(im, 0, 0, w * scale, h * scale);
  return { png: o.toDataURL('image/png'), w, h, colors: colors.size, half };
}
"""


def cmd_pixel(a):
    if Path(a.src).suffix.lower() != ".png":
        sys.exit("art: pixel reads a PNG at true scale; render a vector piece with picture.py export first")
    pw, b = chromium()
    try:
        page = b.new_page()
        page.set_content("<!doctype html><body></body>")
        r = page.evaluate(PIXEL, {"src": data_uri(a.src), "scale": a.scale})
    finally:
        b.close()
        pw.stop()
    out = Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(base64.b64decode(r["png"].split(",", 1)[1]))
    print(f"{out} ({r['w']} x {r['h']} at x{a.scale})")
    print(f"  {r['colors']} opaque colors")
    if r["half"]:
        print(f"  WARN  {r['half']} half-transparent pixels: pixel art keeps every pixel fully on or off, or it was smoothed somewhere")


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="command", required=True)
    p = sub.add_parser("frame-time"); p.add_argument("page"); p.add_argument("--seconds", type=float, default=5)
    p.add_argument("--width", type=int, default=1280); p.add_argument("--height", type=int, default=720); p.add_argument("--reference")
    p = sub.add_parser("atlas"); p.add_argument("out"); p.add_argument("sprites", nargs="+"); p.add_argument("--padding", type=int, default=2)
    p.add_argument("--extrude", type=int, default=0)
    p.add_argument("--power-of-two", action="store_true"); p.add_argument("--max", type=int, default=4096)
    p = sub.add_parser("pixel"); p.add_argument("src"); p.add_argument("out"); p.add_argument("--scale", type=int, default=4)
    a = ap.parse_args()
    {"frame-time": cmd_frame_time, "atlas": cmd_atlas, "pixel": cmd_pixel}[a.command](a)


if __name__ == "__main__":
    main()
