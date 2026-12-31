#!/usr/bin/env python3
"""Animated frames: set up a frames folder, check a film against the contract, picture it, export it.

    python3 frames.py init   <folder>                       copy the player, viewer and site.css (never overwrites)
    python3 frames.py check  <folder> <id>                  the contract's checks; exit 1 on a failure
    python3 frames.py shoot  <folder> <id> <out.png> [--t 4.2] [--width 1000] [--lang fr] [--theme dark]
    python3 frames.py sheet  <folder> <id> <out.png> [--n 12] [--width 420] [--camera]
    python3 frames.py strip  <folder> <id> <out.png> --from 4.0 --to 5.0 [--n 8] [--width 420]
    python3 frames.py export <folder> <id> <out.gif|.webp|.mp4|.webm|.apng|.png> [--fps 30] [--width 960]

Every picture is taken by Playwright's own headless Chromium, never the installed Edge or Chrome. An
export draws the film frame by frame from its own clock, so no frame is dropped; a .png export is the
film's `still` moment. Animations are encoded by the marketing skill's animate.py (ffmpeg for all but
APNG). Contract: the animated-frame skill's contract.md.
"""
import argparse
import json
import re
import shutil
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ASSETS = HERE.parent / "assets"
SHARED = ["film.js", "film.css", "viewer.html", "site.css"]
MISSING = ("frames: Playwright is not installed. Ask the owner to run: python -m pip install playwright, "
           "then python -m playwright install chromium")

FORBIDDEN_JS = [
    (r"\bDate\b", "Date"), (r"Math\.random", "Math.random"), (r"\bsetTimeout\b", "setTimeout"),
    (r"\bsetInterval\b", "setInterval"), (r"requestAnimationFrame", "requestAnimationFrame"),
    (r"performance\.now", "performance.now"), (r"\bfetch\s*\(", "fetch"), (r"XMLHttpRequest", "XMLHttpRequest"),
    (r"https?://(?!www\.w3\.org)", "a remote URL"),
]
FORBIDDEN_CSS = [
    (r"\banimation(-name)?\s*:", "a CSS animation"), (r"@keyframes", "@keyframes"), (r"\btransition\s*:", "a CSS transition"),
    (r"backdrop-filter", "backdrop-filter"), (r"filter\s*:\s*[^;]*blur", "filter: blur"),
    (r"url\(\s*['\"]?https?:", "a remote URL"), (r"@import", "@import"),
]


def die(message):
    sys.exit(message)


def browser():
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        die(MISSING)
    pw = sync_playwright().start()
    try:
        return pw, pw.chromium.launch(headless=True, args=["--hide-scrollbars", "--enable-unsafe-swiftshader"])
    except Exception as e:  # the package without its browser
        pw.stop()
        die(f"{MISSING}\n({str(e).splitlines()[0]})")


def url(folder, **query):
    from urllib.parse import urlencode
    return (Path(folder).resolve() / "viewer.html").as_uri() + "?" + urlencode({k: v for k, v in query.items() if v is not None})


def need(folder, film):
    folder = Path(folder)
    for name in SHARED:
        if not (folder / name).exists():
            die(f"frames: {folder / name} is missing; run: python3 frames.py init {folder}")
    if not (folder / f"{film}.js").exists():
        die(f"frames: no film {film}: {folder / (film + '.js')} is missing")


def page_at(b, address, width=1400, height=1000, wait="ready"):
    page = b.new_page(viewport={"width": width, "height": height})
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto(address, wait_until="load", timeout=60000)
    page.wait_for_selector(f"body[data-{wait}='1']", timeout=120000)
    page.evaluate("() => document.fonts ? document.fonts.ready.then(() => true) : true")
    return page, errors


# -- Commands --

def cmd_init(args):
    folder = Path(args.folder)
    folder.mkdir(parents=True, exist_ok=True)
    for name in SHARED:
        target = folder / name
        if target.exists():
            print(f"kept      {target}")
        else:
            shutil.copyfile(ASSETS / name, target)
            print(f"added     {target}")
    frames = folder / "frames.js"
    if not frames.exists():
        frames.write_text("// The films of this folder, in the order viewer.html lists them.\nwindow.FRAMES = [];\n", encoding="utf-8")
        print(f"added     {frames}")


def scan(folder, film):
    problems = []
    for suffix, rules in ((".js", FORBIDDEN_JS), (".css", FORBIDDEN_CSS)):
        path = Path(folder) / f"{film}{suffix}"
        if not path.exists():
            if suffix == ".css":
                problems.append(f"{path.name} is missing")
            continue
        source = path.read_text(encoding="utf-8")
        code = re.sub(r"/\*.*?\*/", "", source, flags=re.S)
        if suffix == ".js":
            code = re.sub(r"(^|[^:\\])//[^\n]*", r"\1", code)
        for pattern, name in rules:
            for match in re.finditer(pattern, code):
                line = code[:match.start()].count("\n") + 1
                problems.append(f"{path.name}: {name} (near line {line})")
        if re.search(r"[^\x00-\x7f]", source):
            problems.append(f"{path.name}: a non-ASCII character; write words on screen with \\u escapes")
    return problems


def cmd_check(args):
    need(args.folder, args.film)
    failures, warnings = scan(args.folder, args.film), []
    pw, b = browser()
    try:
        page, errors = page_at(b, url(args.folder, film=args.film, check=1), wait="done")
        report = json.loads(page.inner_text("#out"))
    finally:
        b.close()
        pw.stop()
    failures += [f"error: {e}" for e in report.get("errors", []) + errors]
    for key, value in report.items():
        if not isinstance(value, dict) or "differs" not in value:
            continue
        if value["differs"]:
            failures.append(f"seeking ({key}): a different picture at {', '.join(map(str, value['differs'][:8]))} s")
        if value["animations"]:
            failures.append(f"animations ({key}): the browser runs {value['animations']} CSS animation(s)")
        if value["drawMs"] > 4:
            warnings.append(f"cost ({key}): a moment takes {value['drawMs']} ms to draw")
    if report.get("loopOpen"):
        failures.append(f"loop: these parts differ at the end and at 0: {', '.join(report['loopOpen'][:8])}")
    if not report.get("movesInFirstSecond"):
        failures.append("motion: nothing moves in the first second")
    fastest = report.get("pointerFastest")
    if fastest is not None and fastest > 2500:
        failures.append(f"pointer: it moves {fastest} drawn px a second at its fastest: it jumps")
    smallest = report.get("smallestText")
    if smallest and smallest["px"] < 12:
        failures.append(f"text: \"{smallest['text']}\" is {smallest['px']} px drawn, under 12")
    print(json.dumps({k: v for k, v in report.items() if k != "errors"}, indent=1))
    for w in warnings:
        print(f"WARN  {w}")
    for f in failures:
        print(f"FAIL  {f}")
    print(f"check {args.film}: {len(failures)} failure(s), {len(warnings)} warning(s).")
    sys.exit(1 if failures else 0)


def shoot_element(page, out):
    out = Path(out)
    out.parent.mkdir(parents=True, exist_ok=True)
    page.locator(".fv-host").first.screenshot(path=str(out))
    print(out)


def cmd_shoot(args):
    need(args.folder, args.film)
    pw, b = browser()
    try:
        page, _ = page_at(b, url(args.folder, film=args.film, bare=1, t=args.t, width=args.width, lang=args.lang, theme=args.theme),
                          width=args.width + 40)
        shoot_element(page, args.out)
    finally:
        b.close()
        pw.stop()


def cmd_grid(args, mode):
    need(args.folder, args.film)
    query = {"film": args.film, "width": args.width, "lang": args.lang, "theme": args.theme}
    if mode == "sheet":
        query["sheet"] = args.n
    else:
        query["strip"] = f"{getattr(args, 'from')},{args.to},{args.n}"
    if args.camera:
        query["close"] = 1
    pw, b = browser()
    try:
        page, _ = page_at(b, url(args.folder, **query), width=args.page_width)
        out = Path(args.out)
        out.parent.mkdir(parents=True, exist_ok=True)
        page.screenshot(path=str(out), full_page=True)
        print(out)
    finally:
        b.close()
        pw.stop()


def cmd_export(args):
    need(args.folder, args.film)
    out = Path(args.out)
    pw, b = browser()
    try:
        page, _ = page_at(b, url(args.folder, film=args.film, bare=1, width=args.width, lang=args.lang, theme=args.theme),
                          width=args.width + 40)
        if out.suffix.lower() == ".png" and not args.animated:
            page.evaluate("() => window.FRAME_PLAYER.seek(window.FRAME_PLAYER.film.still || 0)")
            shoot_element(page, out)
            return
        seconds = page.evaluate("() => window.FRAME_PLAYER.film.seconds")
        count = max(1, round(seconds * args.fps))
        work = Path(tempfile.mkdtemp(prefix="frames-"))
        frames = []
        host = page.locator(".fv-host").first
        for i in range(count):
            t = i / args.fps
            page.evaluate(f"() => window.FRAME_PLAYER.seek({t})")
            name = f"{i:05d}.png"
            host.screenshot(path=str(work / name))
            frames.append({"file": name, "t": t})
        frames[-1]["hold"] = round(1000 / args.fps)
        (work / "frames.json").write_text(json.dumps(frames), encoding="utf-8")
    finally:
        b.close()
        pw.stop()
    sys.path.insert(0, str(HERE.parents[1] / "marketing" / "scripts"))
    try:
        import animate
    except ImportError:
        die(f"frames: the marketing skill's animate.py is missing; the frames are in {work}")
    animate.build(work, out, fps=args.fps)
    shutil.rmtree(work, ignore_errors=True)
    print(f"{out} ({count} frames, {seconds:.2f} s at {args.fps} fps)")


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="command", required=True)
    p = sub.add_parser("init")
    p.add_argument("folder")
    p = sub.add_parser("check")
    p.add_argument("folder")
    p.add_argument("film")
    for name in ("shoot", "sheet", "strip", "export"):
        p = sub.add_parser(name)
        p.add_argument("folder")
        p.add_argument("film")
        p.add_argument("out")
        p.add_argument("--lang")
        p.add_argument("--theme", choices=["light", "dark"])
        if name == "shoot":
            p.add_argument("--t", type=float)
            p.add_argument("--width", type=int, default=1000)
        if name in ("sheet", "strip"):
            p.add_argument("--n", type=int, default=12 if name == "sheet" else 8)
            p.add_argument("--width", type=int, default=420)
            p.add_argument("--page-width", type=int, default=1300)
            p.add_argument("--camera", action="store_true", help="frame each moment as a phone would, with the camera")
        if name == "strip":
            p.add_argument("--from", type=float, required=True)
            p.add_argument("--to", type=float, required=True)
        if name == "export":
            p.add_argument("--fps", type=int, default=30)
            p.add_argument("--width", type=int, default=960)
            p.add_argument("--animated", action="store_true", help="a .png export as an animated PNG instead of the still")
    args = ap.parse_args()
    {"init": cmd_init, "check": cmd_check, "shoot": cmd_shoot, "export": cmd_export,
     "sheet": lambda a: cmd_grid(a, "sheet"), "strip": lambda a: cmd_grid(a, "strip")}[args.command](args)


if __name__ == "__main__":
    main()
