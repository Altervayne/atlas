#!/usr/bin/env python3
"""Logo tools: study the library, audit and test a mark, show concepts, catch lookalikes, export the kit.

    python3 logo.py search   [--type abstract] [--technique negative-space] [--geometry circle] [--subject bird]
                             [--industry payments-fintech] [--mood calm] [--color blue] [--exemplary] [--query text]
                             [--limit 20] [--summary] [--extract <dir>]
    python3 logo.py audit    <mark.svg>...
    python3 logo.py sheet    <mark.svg> <out.png> [--lockup <lockup.svg>] [--industry <industry>] [--peers 4]
    python3 logo.py concepts <out.png> <a.svg> <b.svg> [<c.svg>] --names "A,B,C" [--notes "...|...|..."]
                             [--lockups a.svg,b.svg,c.svg] [--recommend 1] [--greyscale]
    python3 logo.py similar  <mark.svg>... [--top 5] [--threshold 0.8] [--near 0.7]
    python3 logo.py export   <master.svg> <out-dir> --title "Name logo" [--mono "#2f6f5e"] [--icon-bg "#2f6f5e"]
                             [--web-icons] [--favicon-source <small.svg>] [--png 1200]

The library is the logo-library user pack in ~/.claude/logo-library/ (catalog.json, and marks.json holding
every SVG). Its marks are trademarks of their owners: study them, never trace or imitate them. similar
compares a mark's silhouette with all 1,432 at 48 px and exits 1 when one comes within the threshold.
Pictures are taken by Playwright's own headless Chromium (the UI pack's .claude/scripts/picture.py).
"""
import argparse
import base64
import collections
import hashlib
import html
import json
import os
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve()
sys.path.insert(0, str(HERE.parents[3] / "scripts"))
try:
    import picture  # the UI pack's shared picture tools
except ImportError:
    sys.exit("logo: .claude/scripts/picture.py is missing; the Brand pack needs the UI pack (atlas.sh update --add ui)")

# Atlas installs into bash's HOME, which on Windows can differ from the profile folder Python knows.
HOME = Path(os.environ["HOME"]) if os.environ.get("HOME") else Path.home()
LIBRARY = HOME / ".claude" / "logo-library"
CACHE = HOME / ".cache" / "atlas-logo-library"
MASK = 48


def library():
    cat, marks = LIBRARY / "catalog.json", LIBRARY / "marks.json"
    if not cat.exists() or not marks.exists():
        sys.exit(f"logo: the library is not installed in {LIBRARY}; run: bash <atlas>/atlas.sh user --add logo-library")
    return json.loads(cat.read_text(encoding="utf-8")), json.loads(marks.read_text(encoding="utf-8"))


def data_uri(svg_text):
    return "data:image/svg+xml;base64," + base64.b64encode(svg_text.encode("utf-8")).decode("ascii")


# -- search --

def matches(e, a):
    def has(field, want):
        value = e.get(field)
        if want is None:
            return True
        if isinstance(value, list):
            return any(want.lower() in str(v).lower() for v in value)
        return want.lower() in str(value or "").lower()
    ok = (has("mark_type", a.type) and has("techniques", a.technique) and has("geometry", a.geometry)
          and has("subject", a.subject) and has("industry", a.industry) and has("mood", a.mood)
          and has("color_families", a.color))
    if a.exemplary and not e.get("exemplary"):
        ok = False
    if a.query:
        blob = " ".join(str(v) for v in e.values()).lower()
        ok = ok and all(w in blob for w in a.query.lower().split())
    return ok


def cmd_search(a):
    cat, marks = library()
    found = [e for e in cat if matches(e, a)]
    found.sort(key=lambda e: (not e.get("exemplary"), e["file"]))
    print(f"{len(found)} of {len(cat)} marks match.")
    if a.summary:
        for field in ("mark_type", "techniques", "geometry", "color_families", "mood", "type_style"):
            counts = collections.Counter()
            for e in found:
                v = e.get(field)
                counts.update(v if isinstance(v, list) else [v] if v else [])
            print(f"  {field}: " + ", ".join(f"{k} {n}" for k, n in counts.most_common(8)))
    for e in found[:a.limit]:
        star = "*" if e.get("exemplary") else " "
        print(f" {star} {e['file']:34} {e.get('mark_type', ''):12} {e.get('industry', ''):24} {e.get('subject', '')}")
    if a.extract:
        out = Path(a.extract)
        out.mkdir(parents=True, exist_ok=True)
        for e in found[:a.limit]:
            (out / e["file"]).write_text(marks[e["file"]], encoding="utf-8")
        print(f"wrote {min(len(found), a.limit)} marks to {out} (study only; never copy or trace them)")


# -- audit --

def cmd_audit(a):
    failed = False
    for f in a.files:
        problems, facts = picture.audit_one(f)
        aspect = picture.svg_aspect(f)
        if 1.35 < aspect < 2.2 or 0.45 < aspect < 0.74:
            problems.append(("WARN", f"aspect {aspect:.2f}: a symbol sits best near square; a lockup is wider (2.2 and up)"))
        if "<title" not in Path(f).read_text(encoding="utf-8"):
            problems.append(("WARN", "no <title>: screen readers and file browsers have no name for the mark"))
        print(f"{f}: {facts.get('elements', '?')} elements, {facts.get('anchors', '?')} anchors, colors {' '.join(facts.get('colors', []))}")
        for level, text in problems:
            print(f"  {level}  {text}")
            failed |= level == "FAIL"
        if not problems:
            print("  ok")
    sys.exit(1 if failed else 0)


# -- sheet and concepts --

def img(src, size, css=""):
    return f"<img src='{src}' style='width:{size}px;height:{size}px;object-fit:contain;{css}'>"


def cmd_sheet(a):
    mark = picture.uri(a.mark)
    sizes = [512, 128, 64, 32, 16]
    body = picture.ladder_html(a.mark, sizes, Path(a.mark).name)
    rows = []
    if a.lockup:
        lk = picture.uri(a.lockup)
        rows.append("<h2>lockup</h2><div class='row' style='background:#fff'>" + "".join(
            f"<div class='cell'><img src='{lk}' style='height:{h}px'><span class='cap'>{h} px tall</span></div>" for h in (96, 48, 24)) + "</div>")
    cat, marks = library()
    pool = [e for e in cat if e.get("exemplary") and e.get("aspect_class") != "horizontal"]
    if a.industry:
        same = [e for e in cat if a.industry.lower() in str(e.get("industry", "")).lower() and e.get("aspect_class") != "horizontal"]
    else:
        same = []
    # Stable picks, so two sheets of the same mark show the same company.
    pick = lambda seq, n, salt: sorted(seq, key=lambda e: hashlib.md5((salt + e["file"]).encode()).hexdigest())[:n]
    peers = pick(pool, a.peers, Path(a.mark).name)
    cells = [f"<div class='cell'>{img(mark, 96)}<span class='cap'>yours</span></div>"]
    cells += [f"<div class='cell'>{img(data_uri(marks[e['file']]), 96)}<span class='cap'>{html.escape(e['file'][:-4])}</span></div>" for e in peers]
    rows.append("<h2>peers: strong marks at the same size (does yours look as resolved?)</h2><div class='row' style='background:#fff'>" + "".join(cells) + "</div>")
    if same:
        shelf = pick(same, 9, "shelf")
        cells = [f"<div class='cell'>{img(data_uri(marks[e['file']]), 48)}</div>" for e in shelf[:4]]
        cells.append(f"<div class='cell'>{img(mark, 48)}<span class='cap'>yours</span></div>")
        cells += [f"<div class='cell'>{img(data_uri(marks[e['file']]), 48)}</div>" for e in shelf[4:]]
        rows.append(f"<h2>shelf: {html.escape(a.industry)} at 48 px (does yours stand out, or blend in?)</h2><div class='row' style='background:#fff'>" + "".join(cells) + "</div>")
        cells_mono = "".join(c.replace("object-fit:contain;", "object-fit:contain;filter:brightness(0);") for c in cells)
        rows.append(f"<h2>shelf in one color</h2><div class='row' style='background:#fff'>{cells_mono}</div>")
    body = body.replace("</body>", "".join(rows) + "</body>")
    with picture.Browser() as b:
        page = b.page(body, 1100, 700)
        page.wait_for_timeout(150)
        Path(a.out).parent.mkdir(parents=True, exist_ok=True)
        page.screenshot(path=a.out, full_page=True)
    print(a.out)


def cmd_concepts(a):
    names = [n.strip() for n in a.names.split(",")]
    notes = [n.strip() for n in (a.notes or "").split("|")] if a.notes else [""] * len(a.marks)
    lockups = [l.strip() for l in (a.lockups or "").split(",")] if a.lockups else []
    if len(names) != len(a.marks):
        sys.exit("logo: give one name per mark in --names")
    grey = "filter:grayscale(1) contrast(1.05);" if a.greyscale else ""
    cols = []
    for i, m in enumerate(a.marks):
        u = picture.uri(m)
        rec = " (recommended)" if a.recommend == i + 1 else ""
        lock = f"<img src='{picture.uri(lockups[i])}' style='height:56px;max-width:100%;{grey}'>" if i < len(lockups) and lockups[i] else ""
        small = "".join(f"<div class='cell'>{img(u, n, grey)}<span class='cap'>{n}</span></div>" for n in (64, 32, 16))
        cols.append(f"<div style='flex:1;min-width:300px;background:#fff;border-radius:12px;padding:18px;display:grid;gap:12px;align-content:start;{'outline:3px solid #3b6fd8;' if rec else ''}'>"
                    f"<b style='font-size:15px'>{chr(65 + i)} - {html.escape(names[i])}{rec}</b>"
                    f"<div style='display:grid;place-items:center;height:260px'>{img(u, 240, grey)}</div>"
                    f"<div style='display:flex;gap:14px;align-items:flex-end'>{small}</div>{lock}"
                    f"<div style='font-size:13px;opacity:.8'>{html.escape(notes[i] if i < len(notes) else '')}</div>"
                    f"<div style='background:#16171a;border-radius:8px;padding:10px;display:flex;gap:14px;align-items:center'>{img(u, 64, 'filter:brightness(0) invert(1)')}{img(u, 32, 'filter:brightness(0) invert(1)')}</div></div>")
    body = picture.page_html(f"<div style='display:flex;gap:16px;padding:16px'>{''.join(cols)}</div>")
    with picture.Browser() as b:
        b.shoot(body, a.out, 340 * len(a.marks) + 60, 700)
    print(a.out)


# -- similar --

MASK_JS = r"""
async ({items, n}) => {
  const out = {};
  const big = 192;
  const c1 = document.createElement('canvas'); c1.width = c1.height = big;
  const x1 = c1.getContext('2d', { willReadFrequently: true });
  const c2 = document.createElement('canvas'); c2.width = c2.height = n;
  const x2 = c2.getContext('2d', { willReadFrequently: true });
  for (const [key, src] of items) {
    try {
      const im = new Image(); im.src = src; await im.decode();
      const w = im.naturalWidth || big, h = im.naturalHeight || big, s = big / Math.max(w, h);
      x1.clearRect(0, 0, big, big); x1.drawImage(im, (big - w * s) / 2, (big - h * s) / 2, w * s, h * s);
      const d = x1.getImageData(0, 0, big, big).data;
      let minx = big, miny = big, maxx = -1, maxy = -1;
      for (let y = 0; y < big; y++) for (let x = 0; x < big; x++) if (d[(y * big + x) * 4 + 3] > 40) { if (x < minx) minx = x; if (x > maxx) maxx = x; if (y < miny) miny = y; if (y > maxy) maxy = y; }
      if (maxx < 0) { out[key] = null; continue; }
      const bw = maxx - minx + 1, bh = maxy - miny + 1, t = n / Math.max(bw, bh);
      x2.clearRect(0, 0, n, n);
      x2.drawImage(c1, minx, miny, bw, bh, (n - bw * t) / 2, (n - bh * t) / 2, bw * t, bh * t);
      const e = x2.getImageData(0, 0, n, n).data;
      // Ink: opaque and not near-white, so white art inside a colored badge reads as a hole. A mark drawn
      // all in white has almost no ink; its whole silhouette stands in.
      let ink = '', shape = '', inks = 0, shapes = 0;
      const L = new Float32Array(n * n);
      for (let i = 0; i < n * n; i++) {
        const al = e[i * 4 + 3] / 255, lum = (0.299 * e[i * 4] + 0.587 * e[i * 4 + 1] + 0.114 * e[i * 4 + 2]) / 255;
        L[i] = 1 - al + al * lum;  // over white
        const a = al > 0.4, k = a && lum < 0.86;
        ink += k ? '1' : '0'; shape += a ? '1' : '0'; inks += k; shapes += a;
      }
      // Edges: where light meets dark, thickened by a pixel so a small shift still overlaps.
      const raw = new Uint8Array(n * n), edge = new Uint8Array(n * n);
      for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
        const i = y * n + x, r = x + 1 < n ? L[i + 1] : 1, d = y + 1 < n ? L[i + n] : 1;
        raw[i] = Math.abs(L[i] - r) > 0.22 || Math.abs(L[i] - d) > 0.22 ? 1 : 0;
      }
      for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
        let v = 0;
        for (let dy = -1; dy <= 1 && !v; dy++) for (let dx = -1; dx <= 1 && !v; dx++) {
          const yy = y + dy, xx = x + dx;
          if (yy >= 0 && yy < n && xx >= 0 && xx < n && raw[yy * n + xx]) v = 1;
        }
        edge[y * n + x] = v;
      }
      out[key] = { bits: inks > shapes * 0.08 ? ink : shape, edges: Array.from(edge).join(''), aspect: +(bw / bh).toFixed(3) };
    } catch (err) { out[key] = null; }
  }
  return out;
}
"""


def masks(b, items):
    page = b.page("<!doctype html><body></body>", 300, 300)
    result = {}
    for i in range(0, len(items), 200):
        result.update(page.evaluate(MASK_JS, {"items": items[i:i + 200], "n": MASK}))
    page.close()
    return result


def iou(a, b):
    inter = union = 0
    for x, y in zip(a, b):
        if x == "1" or y == "1":
            union += 1
            if x == y:
                inter += 1
    return inter / union if union else 0.0


def mirror(bits):
    return "".join(bits[r * MASK:(r + 1) * MASK][::-1] for r in range(MASK))


def cmd_similar(a):
    cat, marks = library()
    key = hashlib.md5((LIBRARY / "marks.json").read_bytes()).hexdigest()[:12]
    cache = CACHE / f"masks-v3-{MASK}-{key}.json"
    with picture.Browser() as b:
        if cache.exists():
            lib = json.loads(cache.read_text(encoding="utf-8"))
        else:
            print(f"Measuring the library once ({len(marks)} marks); later runs read {cache}.")
            lib = masks(b, [(f, data_uri(s)) for f, s in marks.items()])
            CACHE.mkdir(parents=True, exist_ok=True)
            cache.write_text(json.dumps(lib), encoding="utf-8")
        # As data URIs: a file:// image taints the canvas, and its pixels could not be read.
        mine = masks(b, [(f, data_uri(Path(f).read_text(encoding="utf-8"))) for f in a.marks])
    by_file = {e["file"]: e for e in cat}
    flagged = False
    for f in a.marks:
        m = mine.get(f)
        if not m:
            print(f"{f}: could not be measured (empty or invalid SVG)")
            flagged = True
            continue
        scores = []
        for name, other in lib.items():
            if not other:
                continue
            if max(m["aspect"], other["aspect"]) / max(1e-6, min(m["aspect"], other["aspect"])) > 1.6:
                continue  # a wordmark and a square symbol are not lookalikes
            # Shape and edges must both match: a shared outline alone (every disc-shaped badge) is not a copy.
            s = max((iou(m["bits"], other["bits"]) * iou(m["edges"], other["edges"])) ** 0.5,
                    (iou(mirror(m["bits"]), other["bits"]) * iou(mirror(m["edges"]), other["edges"])) ** 0.5)
            scores.append((s, name))
        scores.sort(reverse=True)
        print(f"{f}: closest library marks (shape and edge overlap, 1.0 = the same mark)")
        for s, name in scores[:a.top]:
            e = by_file.get(name, {})
            mark = "  CLOSE" if s >= a.threshold else "  near" if s >= a.near else ""
            print(f"  {s:.2f}  {name:34} {e.get('mark_type', '')}: {e.get('subject', '')}{mark}")
        if scores and scores[0][0] >= a.threshold:
            flagged = True
            print(f"  FAIL  {scores[0][1]} is within {a.threshold}: show both to the owner side by side before this concept goes further")
        elif scores and scores[0][0] >= a.near:
            print(f"  WARN  {scores[0][1]} is near: look at both side by side (search --query {scores[0][1][:-4]} --extract) and say why yours differs")
    sys.exit(1 if flagged else 0)


# -- export --

COLOR_ATTR = re.compile(r'((?:fill|stroke|stop-color|color)\s*=\s*")([^"]*)(")')
COLOR_CSS = re.compile(r"((?:fill|stroke|stop-color|color)\s*:\s*)([^;\"']+)")


def recolor(svg, color):
    keep = lambda v: v.strip().lower() in ("none", "transparent", "currentcolor", "inherit") or v.strip().startswith("url(")
    svg = COLOR_ATTR.sub(lambda m: m.group(0) if keep(m.group(2)) else m.group(1) + color + m.group(3), svg)
    svg = COLOR_CSS.sub(lambda m: m.group(0) if keep(m.group(2)) else m.group(1) + color, svg)
    # Shapes with no fill of their own draw black: give the root the color so they follow.
    return re.sub(r"<svg\b(?![^>]*\sfill=)", f'<svg fill="{color}"', svg, count=1)


def with_title(svg, title):
    svg = re.sub(r"<title>.*?</title>", "", svg, flags=re.S)
    return re.sub(r"(<svg\b[^>]*>)", rf"\1<title>{html.escape(title)}</title>", svg, count=1)


def framed(svg, side, pad, bg=None, radius=0):
    """The mark centered in a square of `side`, `pad` percent margin on each side, on an optional background."""
    vb = [float(v) for v in re.findall(picture.NUM, (re.search(r'viewBox="([^"]+)"', svg) or [None, "0 0 256 256"])[1])]
    x, y, w, h = vb if len(vb) == 4 else (0, 0, 256, 256)
    inner = side * (1 - 2 * pad / 100)
    s = inner / max(w, h)
    tx, ty = (side - w * s) / 2 - x * s, (side - h * s) / 2 - y * s
    body = re.sub(r"^.*?<svg\b[^>]*>|</svg>\s*$", "", svg, flags=re.S)
    back = f'<rect width="{side}" height="{side}" rx="{radius}" fill="{bg}"/>' if bg else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {side} {side}">{back}'
            f'<g transform="translate({tx:.2f} {ty:.2f}) scale({s:.4f})">{body}</g></svg>')


def cmd_export(a):
    src = Path(a.master).read_text(encoding="utf-8")
    out = Path(a.out_dir)
    out.mkdir(parents=True, exist_ok=True)
    stem = Path(a.master).stem
    made = {}
    made[f"{stem}.svg"] = with_title(src, a.title)
    made[f"{stem}-black.svg"] = with_title(recolor(src, "#000000"), a.title)
    made[f"{stem}-white.svg"] = with_title(recolor(src, "#ffffff"), a.title)
    if a.mono:
        made[f"{stem}-mono.svg"] = with_title(recolor(src, a.mono), a.title)
    aspect = picture.svg_aspect(a.master)
    if 0.74 <= aspect <= 1.35:
        made[f"{stem}-square.svg"] = with_title(framed(src, 512, 8), a.title)
    for name, text in made.items():
        (out / name).write_text(text, encoding="utf-8")
        print(out / name)
    with picture.Browser() as b:
        if a.png:
            for name in list(made):
                p = picture.export_sizes(b, out / name, out, [a.png], Path(name).stem, picture.svg_aspect(out / name))
                print(p[0])
        if a.web_icons:
            small_src = Path(a.favicon_source).read_text(encoding="utf-8") if a.favicon_source else src
            bg = a.icon_bg or "#ffffff"
            fav = framed(small_src, 64, 4)
            (out / "favicon.svg").write_text(with_title(fav, a.title), encoding="utf-8")
            # On a brand background the mark turns white; on the default white ground it stays as drawn.
            on_bg = recolor(src, "#ffffff") if a.icon_bg else src
            app = framed(on_bg, 512, 18, bg, 0)
            mask = framed(on_bg, 512, 24, bg, 0)  # the maskable safe zone is the middle 80 percent
            (out / "app-icon.svg").write_text(app, encoding="utf-8")
            (out / "maskable.svg").write_text(mask, encoding="utf-8")
            icons = picture.export_sizes(b, out / "favicon.svg", out, [16, 32, 48], "favicon")
            picture.write_ico(icons, out / "favicon.ico")
            for p in icons:
                p.unlink()
            picture.export_sizes(b, out / "app-icon.svg", out, [180], "apple-touch-icon")
            picture.export_sizes(b, out / "app-icon.svg", out, [192, 512], "icon")
            picture.export_sizes(b, out / "maskable.svg", out, [512], "icon-maskable")
            manifest = {"name": a.title.replace(" logo", ""), "icons": [
                {"src": "icon-192.png", "sizes": "192x192", "type": "image/png"},
                {"src": "icon-512.png", "sizes": "512x512", "type": "image/png"},
                {"src": "icon-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable"}],
                "theme_color": bg, "background_color": bg}
            (out / "site.webmanifest").write_text(json.dumps(manifest, indent=1), encoding="utf-8")
            (out / "head.html").write_text(
                '<link rel="icon" href="/favicon.ico" sizes="32x32">\n<link rel="icon" href="/favicon.svg" type="image/svg+xml">\n'
                '<link rel="apple-touch-icon" href="/apple-touch-icon-180.png">\n<link rel="manifest" href="/site.webmanifest">\n', encoding="utf-8")
            for name in ("favicon.svg", "favicon.ico", "apple-touch-icon-180.png", "icon-192.png", "icon-512.png", "icon-maskable-512.png", "site.webmanifest", "head.html"):
                print(out / name)


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="command", required=True)
    p = sub.add_parser("search")
    for f in ("type", "technique", "geometry", "subject", "industry", "mood", "color", "query", "extract"):
        p.add_argument("--" + f)
    p.add_argument("--exemplary", action="store_true"); p.add_argument("--summary", action="store_true"); p.add_argument("--limit", type=int, default=20)
    p = sub.add_parser("audit"); p.add_argument("files", nargs="+")
    p = sub.add_parser("sheet"); p.add_argument("mark"); p.add_argument("out"); p.add_argument("--lockup")
    p.add_argument("--industry"); p.add_argument("--peers", type=int, default=4)
    p = sub.add_parser("concepts"); p.add_argument("out"); p.add_argument("marks", nargs="+"); p.add_argument("--names", required=True)
    p.add_argument("--notes"); p.add_argument("--lockups"); p.add_argument("--recommend", type=int); p.add_argument("--greyscale", action="store_true")
    p = sub.add_parser("similar"); p.add_argument("marks", nargs="+"); p.add_argument("--top", type=int, default=5); p.add_argument("--threshold", type=float, default=0.8)
    p.add_argument("--near", type=float, default=0.7)
    p = sub.add_parser("export"); p.add_argument("master"); p.add_argument("out_dir"); p.add_argument("--title", required=True)
    p.add_argument("--mono"); p.add_argument("--icon-bg"); p.add_argument("--web-icons", action="store_true")
    p.add_argument("--favicon-source"); p.add_argument("--png", type=int)
    a = ap.parse_args()
    {"search": cmd_search, "audit": cmd_audit, "sheet": cmd_sheet, "concepts": cmd_concepts, "similar": cmd_similar, "export": cmd_export}[a.command](a)


if __name__ == "__main__":
    main()
