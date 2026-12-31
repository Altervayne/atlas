#!/usr/bin/env python3
"""Picture tools shared by the skills that draw: audit an SVG, see a piece at every size, compare rounds,
export exact sizes, and check colors against the project's tokens.

    python3 .claude/scripts/picture.py audit   <file.svg>...                  structure, colors, angles, cost
    python3 .claude/scripts/picture.py ladder  <file.svg|png> <out.png> [--sizes 512,128,64,32,16] [--title T]
    python3 .claude/scripts/picture.py compare <out.png> <file>... [--labels "v1,v2"] [--size 320]
    python3 .claude/scripts/picture.py export  <file.svg|html> <out-dir> [--sizes 16,32,512] [--name icon] [--ico]
                                               [--aspect 16:9] (a width:height ratio; an SVG reads its own viewBox)
    python3 .claude/scripts/picture.py palette <file>... [--tokens .atlas/standards/brand.md] [--tolerance 6]

ladder shows the piece at each size on light and dark, in one color, reversed, squinted (blurred), mirrored,
and turned upside down: the readings that catch a weak mark. Pictures are taken by Playwright's own headless
Chromium, never the installed Edge or Chrome. Exit 1 when audit or palette finds a failure.
"""
import argparse
import html
import math
import re
import struct
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

MISSING = ("picture: Playwright is not installed. Ask the owner to run: python -m pip install playwright, "
           "then python -m playwright install chromium")
NAMED = {"black": "#000000", "white": "#ffffff", "red": "#ff0000", "green": "#008000", "blue": "#0000ff",
         "gray": "#808080", "grey": "#808080", "yellow": "#ffff00", "orange": "#ffa500", "purple": "#800080"}
HEX = re.compile(r"#(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{3})\b")


# -- Rendering, shared with the skills' own scripts --

class Browser:
    """One headless Chromium for a whole command: `with Browser() as b: b.shoot(html, out, w, h)`."""

    def __enter__(self):
        try:
            from playwright.sync_api import sync_playwright
        except ImportError:
            sys.exit(MISSING)
        self.pw = sync_playwright().start()
        try:
            self.browser = self.pw.chromium.launch(headless=True, args=["--hide-scrollbars"])
        except Exception as e:
            self.pw.stop()
            sys.exit(f"{MISSING}\n({str(e).splitlines()[0]})")
        self.work = Path(tempfile.mkdtemp(prefix="picture-"))
        return self

    def __exit__(self, *exc):
        self.browser.close()
        self.pw.stop()

    def page(self, markup, width, height, scale=1):
        """A page holding markup, loaded from a file so local images resolve. Returns the Playwright page."""
        page = self.browser.new_page(viewport={"width": width, "height": height}, device_scale_factor=scale)
        path = self.work / f"p{id(page)}.html"
        path.write_text(markup, encoding="utf-8")
        page.goto(path.as_uri(), wait_until="load")
        page.evaluate("() => Promise.all([...document.images].map(i => i.decode ? i.decode().catch(() => 0) : 0))")
        return page

    def shoot(self, markup, out, width, height, transparent=False, full=True, selector=None):
        page = self.page(markup, width, height)
        out = Path(out)
        out.parent.mkdir(parents=True, exist_ok=True)
        if selector:
            page.locator(selector).first.screenshot(path=str(out), omit_background=transparent)
        else:
            page.screenshot(path=str(out), full_page=full, omit_background=transparent)
        page.close()
        return out


def uri(path):
    return Path(path).resolve().as_uri()


def page_html(body, css="", dark=False):
    base = ("body{margin:0;font:13px/1.35 system-ui,sans-serif;background:%s;color:%s}"
            ".row{display:flex;gap:14px;align-items:flex-end;padding:14px 16px;flex-wrap:wrap}"
            ".cell{display:grid;justify-items:center;gap:6px}.cell img{display:block;object-fit:contain}"
            ".cap{font:11px ui-monospace,monospace;opacity:.7}h2{font-size:13px;margin:10px 16px 0;opacity:.8}"
            ) % (("#16171a", "#eceae6") if dark else ("#f4f3f0", "#1f2228"))
    return f"<!doctype html><meta charset='utf-8'><style>{base}{css}</style><body>{body}</body>"


# -- audit --

def colors_in(text):
    found = set()
    for m in HEX.findall(text):
        found.add(norm_hex(m))
    for name, value in NAMED.items():
        if re.search(rf"(fill|stroke|color|stop-color)\s*[:=]\s*['\"]?{name}\b", text):
            found.add(value)
    return found


def norm_hex(value):
    value = value.lower()
    if len(value) == 4:
        value = "#" + "".join(c * 2 for c in value[1:])
    return value


NUM = r"-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?"


def path_lines(d):
    """Straight segments of a path's d attribute, as ((x1, y1), (x2, y2)). Curves move the pen only."""
    tokens = re.findall(rf"[MmLlHhVvCcSsQqTtAaZz]|{NUM}", d)
    out, i, cmd = [], 0, None
    x = y = sx = sy = 0.0
    counts = {"M": 2, "L": 2, "H": 1, "V": 1, "C": 6, "S": 4, "Q": 4, "T": 2, "A": 7, "Z": 0}
    while i < len(tokens):
        if re.match(r"[A-Za-z]", tokens[i]):
            cmd = tokens[i]
            i += 1
            if cmd in "Zz":
                if (x, y) != (sx, sy):
                    out.append(((x, y), (sx, sy)))
                x, y = sx, sy
                continue
        if cmd is None:
            break
        n = counts[cmd.upper()]
        args = [float(t) for t in tokens[i:i + n]]
        if len(args) < n:
            break
        i += n
        rel = cmd.islower()
        up = cmd.upper()
        if up == "M":
            x, y = (x + args[0], y + args[1]) if rel else (args[0], args[1])
            sx, sy = x, y
            cmd = "l" if rel else "L"  # coordinates after a move are line-tos
        elif up in "LHV":
            nx, ny = x, y
            if up == "L":
                nx, ny = (x + args[0], y + args[1]) if rel else (args[0], args[1])
            elif up == "H":
                nx = x + args[0] if rel else args[0]
            else:
                ny = y + args[0] if rel else args[0]
            out.append(((x, y), (nx, ny)))
            x, y = nx, ny
        else:
            ex, ey = args[-2], args[-1]
            x, y = (x + ex, y + ey) if rel else (ex, ey)
    return out


def audit_one(path):
    problems = []  # (level, text)
    text = Path(path).read_text(encoding="utf-8")
    try:
        root = ET.fromstring(text)
    except ET.ParseError as e:
        return [("FAIL", f"not valid XML: {e}")], {}
    tag = lambda el: el.tag.split("}")[-1]
    els = list(root.iter())
    names = [tag(el) for el in els]
    if not root.get("viewBox"):
        problems.append(("WARN", "no viewBox: the mark cannot scale cleanly"))
    if "text" in names:
        problems.append(("FAIL", "live <text>: letters must be outlined as paths in a finished mark"))
    if "image" in names:
        problems.append(("FAIL", "an embedded raster <image>: a mark is vector only"))
    for bad in ("filter", "mask", "foreignObject", "script"):
        if bad in names:
            problems.append(("FAIL" if bad in ("script", "foreignObject") else "WARN", f"uses <{bad}>"))
    grads = names.count("linearGradient") + names.count("radialGradient")
    if grads:
        problems.append(("WARN", f"{grads} gradient(s): check the one-color version still works"))
    if re.search(r"https?://(?!www\.w3\.org)", text):
        problems.append(("FAIL", "a remote reference"))
    strokes = [el for el in els if (el.get("stroke") not in (None, "none")) or "stroke:" in (el.get("style") or "")]
    if strokes:
        widths = {el.get("stroke-width") for el in strokes}
        problems.append(("WARN", f"{len(strokes)} stroked shape(s), widths {sorted(w or '1' for w in widths)}: outline strokes in the master so they scale with the mark"))
    colors = colors_in(text)
    if len(colors - {"#ffffff"}) > 3:
        problems.append(("WARN", f"{len(colors)} colors: more than three needs a reason"))
    near, anchors = [], 0
    for el in els:
        segs = []
        if tag(el) == "path":
            d = el.get("d") or ""
            anchors += len(re.findall(NUM, d)) // 2
            segs = path_lines(d)
        elif tag(el) in ("polygon", "polyline"):
            pts = [float(v) for v in re.findall(NUM, el.get("points") or "")]
            pairs = list(zip(pts[0::2], pts[1::2]))
            anchors += len(pairs)
            segs = list(zip(pairs, pairs[1:] + (pairs[:1] if tag(el) == "polygon" else [])))
        elif tag(el) == "line":
            segs = [((float(el.get("x1", 0)), float(el.get("y1", 0))), (float(el.get("x2", 0)), float(el.get("y2", 0))))]
        for (x1, y1), (x2, y2) in segs:
            length = math.hypot(x2 - x1, y2 - y1)
            if length < 6:
                continue
            angle = math.degrees(math.atan2(y2 - y1, x2 - x1)) % 180
            off = min(angle % 15, 15 - angle % 15)
            if 0.3 < off < 3:
                near.append(round(angle, 1))
    if near:
        problems.append(("WARN", f"{len(near)} straight edge(s) a little off a clean angle ({', '.join(map(str, sorted(set(near))[:6]))} deg): snap them to 0/15/30/45/60/90 or make the tilt deliberate"))
    if anchors > 220:
        problems.append(("WARN", f"about {anchors} anchor points: simplify, or the curves will read lumpy"))
    facts = {"colors": sorted(colors), "anchors": anchors, "elements": len(els), "bytes": len(text.encode())}
    return problems, facts


def cmd_audit(args):
    failed = False
    for f in args.files:
        problems, facts = audit_one(f)
        print(f"{f}: {facts.get('elements', '?')} elements, {facts.get('anchors', '?')} anchors, "
              f"{facts.get('bytes', '?')} bytes, colors {' '.join(facts.get('colors', []))}")
        for level, text in problems:
            print(f"  {level}  {text}")
            failed |= level == "FAIL"
        if not problems:
            print("  ok")
    sys.exit(1 if failed else 0)


# -- ladder, compare, export --

VARIANTS = [
    ("as drawn", ""), ("one color", "filter:brightness(0)"), ("squint", "filter:blur(3px)"),
    ("mirrored", "transform:scaleX(-1)"), ("upside down", "transform:rotate(180deg)"),
]


def ladder_html(src, sizes, title=""):
    s = uri(src)
    rows = []
    for dark in (False, True):
        bg, fg = ("#ffffff", "#1f2228") if not dark else ("#16171a", "#eceae6")
        cells = "".join(f"<div class='cell'><img src='{s}' style='width:{n}px;height:{n}px{';filter:brightness(0) invert(1)' if dark else ''}'><span class='cap'>{n}</span></div>" for n in sizes)
        rows.append(f"<h2>{'reversed on dark' if dark else 'on light'}</h2><div class='row' style='background:{bg};color:{fg}'>{cells}</div>")
    big = max(64, min(sizes[0], 160))
    cells = "".join(f"<div class='cell'><img src='{s}' style='width:{big}px;height:{big}px;{css}'><span class='cap'>{html.escape(name)}</span></div>" for name, css in VARIANTS)
    rows.append(f"<h2>readings</h2><div class='row' style='background:#fff'>{cells}</div>")
    # True small pixels: draw at 16 and 32, then enlarge without smoothing, as a browser tab shows it.
    px = "".join(f"<div class='cell'><canvas data-src='{s}' data-n='{n}' width='{n}' height='{n}' style='width:{n * 6}px;height:{n * 6}px;image-rendering:pixelated;border:1px solid #ddd;background:#fff'></canvas><span class='cap'>{n} px, x6</span></div>" for n in (16, 32))
    rows.append(f"<h2>pixels</h2><div class='row' style='background:#fff'>{px}</div>")
    script = ("<script>for(const c of document.querySelectorAll('canvas[data-src]')){const i=new Image();"
              "i.onload=()=>{c.getContext('2d').drawImage(i,0,0,+c.dataset.n,+c.dataset.n)};i.src=c.dataset.src}</script>")
    head = f"<h2 style='font-size:15px'>{html.escape(title)}</h2>" if title else ""
    return page_html(head + "".join(rows) + script)


def cmd_ladder(args):
    sizes = [int(n) for n in args.sizes.split(",")]
    with Browser() as b:
        width = max(900, sum(sizes) + 40 * len(sizes) + 60)
        page = b.page(ladder_html(args.src, sizes, args.title or Path(args.src).name), width, 600)
        page.wait_for_timeout(150)
        Path(args.out).parent.mkdir(parents=True, exist_ok=True)
        page.screenshot(path=args.out, full_page=True)
    print(args.out)


def cmd_compare(args):
    labels = args.labels.split(",") if args.labels else [Path(f).stem for f in args.files]
    n = args.size
    cells = "".join(f"<div class='cell'><img src='{uri(f)}' style='width:{n}px;height:{n}px'><span class='cap'>{html.escape(l)}</span></div>" for f, l in zip(args.files, labels))
    markup = page_html(f"<div class='row' style='background:#fff'>{cells}</div><div class='row' style='background:#16171a;color:#eceae6'>{cells}</div>")
    with Browser() as b:
        b.shoot(markup, args.out, min(1800, (n + 20) * len(args.files) + 60), 400)
    print(args.out)


def write_ico(pngs, out):
    """An .ico holding each PNG as is (PNG-compressed entries, read by every current browser and OS)."""
    blobs = [Path(p).read_bytes() for p in pngs]
    sizes = []
    for blob in blobs:
        w, h = struct.unpack(">II", blob[16:24])
        sizes.append((w, h))
    header = struct.pack("<HHH", 0, 1, len(blobs))
    offset = 6 + 16 * len(blobs)
    entries, data = b"", b""
    for (w, h), blob in zip(sizes, blobs):
        entries += struct.pack("<BBBBHHII", w if w < 256 else 0, h if h < 256 else 0, 0, 0, 1, 32, len(blob), offset + len(data))
        data += blob
    Path(out).write_bytes(header + entries + data)


def export_sizes(b, src, out_dir, sizes, name, aspect=1.0):
    """PNG files of src at each size, transparent. Returns their paths."""
    out_dir = Path(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    made = []
    for n in sizes:
        w, h = n, max(1, round(n / aspect))
        if str(src).lower().endswith((".html", ".htm")):
            page = b.browser.new_page(viewport={"width": w, "height": h})
            page.goto(uri(src), wait_until="load")
        else:
            page = b.page(f"<!doctype html><style>html,body{{margin:0;background:transparent}}img{{display:block;width:{w}px;height:{h}px}}</style><img src='{uri(src)}'>", w, h)
        target = out_dir / f"{name}-{n}.png"
        page.screenshot(path=str(target), omit_background=True, clip={"x": 0, "y": 0, "width": w, "height": h})
        page.close()
        made.append(target)
    return made


def svg_aspect(src):
    try:
        root = ET.fromstring(Path(src).read_text(encoding="utf-8"))
        vb = [float(v) for v in re.findall(NUM, root.get("viewBox") or "")]
        if len(vb) == 4 and vb[3]:
            return vb[2] / vb[3]
    except Exception:
        pass
    return 1.0


def cmd_export(args):
    sizes = [int(n) for n in args.sizes.split(",")]
    if args.aspect:
        w, _, h = args.aspect.partition(":")
        aspect = float(w) / float(h or 1)
    else:
        aspect = svg_aspect(args.src) if args.src.lower().endswith(".svg") else 1.0
    with Browser() as b:
        made = export_sizes(b, args.src, args.out_dir, sizes, args.name or Path(args.src).stem, aspect)
    for p in made:
        print(p)
    if args.ico:
        small = [p for p, n in zip(made, sizes) if n in (16, 32, 48)]
        if not small:
            sys.exit("picture: --ico needs 16, 32, or 48 among the sizes")
        ico = Path(args.out_dir) / "favicon.ico"
        write_ico(small, ico)
        print(ico)


# -- palette --

def to_lab(hexv):
    r, g, b = (int(hexv[i:i + 2], 16) / 255 for i in (1, 3, 5))
    lin = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = lin(r), lin(g), lin(b)
    x = (r * 0.4124 + g * 0.3576 + b * 0.1805) / 0.95047
    y = r * 0.2126 + g * 0.7152 + b * 0.0722
    z = (r * 0.0193 + g * 0.1192 + b * 0.9505) / 1.08883
    f = lambda t: t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    return 116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))


def delta(a, b):
    return math.dist(to_lab(a), to_lab(b))


def cmd_palette(args):
    token_files = args.tokens or [p for p in (".atlas/standards/brand.md", ".atlas/standards/design.md") if Path(p).exists()]
    tokens = set()
    for t in token_files:
        tokens |= {norm_hex(m) for m in HEX.findall(Path(t).read_text(encoding="utf-8"))}
    if not tokens:
        sys.exit("picture: no token colors found (give --tokens, or write .atlas/standards/brand.md or design.md)")
    failed = False
    for f in args.files:
        used = colors_in(Path(f).read_text(encoding="utf-8", errors="replace"))
        off = []
        for c in sorted(used):
            nearest = min(tokens, key=lambda t: delta(c, t))
            d = delta(c, nearest)
            if d > args.tolerance:
                off.append(f"{c} (nearest token {nearest}, delta {d:.1f})")
        print(f"{f}: {len(used)} colors, {len(used) - len(off)} on the palette")
        for o in off:
            print(f"  FAIL  {o}")
        failed |= bool(off)
    sys.exit(1 if failed else 0)


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="command", required=True)
    p = sub.add_parser("audit"); p.add_argument("files", nargs="+")
    p = sub.add_parser("ladder"); p.add_argument("src"); p.add_argument("out")
    p.add_argument("--sizes", default="512,128,64,32,16"); p.add_argument("--title")
    p = sub.add_parser("compare"); p.add_argument("out"); p.add_argument("files", nargs="+")
    p.add_argument("--labels"); p.add_argument("--size", type=int, default=320)
    p = sub.add_parser("export"); p.add_argument("src"); p.add_argument("out_dir")
    p.add_argument("--sizes", default="16,32,48,180,192,512"); p.add_argument("--name"); p.add_argument("--ico", action="store_true"); p.add_argument("--aspect")
    p = sub.add_parser("palette"); p.add_argument("files", nargs="+")
    p.add_argument("--tokens", action="append"); p.add_argument("--tolerance", type=float, default=6.0)
    args = ap.parse_args()
    {"audit": cmd_audit, "ladder": cmd_ladder, "compare": cmd_compare, "export": cmd_export, "palette": cmd_palette}[args.command](args)


if __name__ == "__main__":
    main()
