#!/usr/bin/env python3
"""The canvas: an exploration board of many cheap ideas, before any round.

    python3 canvas.py init   <dir> --title "Logo directions" --question "What could the mark be made of?"
    python3 canvas.py add    <dir> --type svg|image|html|swatch|type|note --cluster "Letters" --label "K as a hinge"
                                    [--src files/k-hinge.svg] [--colors "#2f6f5e,#e2a33b"] [--text "..."]
                                    [--font "Inter"] [--size 28] [--w 220] [--h 200] [--default]
    python3 canvas.py cluster <dir> "Letters" --note "marks built from the initial"
    python3 canvas.py remove <dir> <id>...
    python3 canvas.py list   <dir>
    python3 canvas.py render <dir> <out.png> [--cluster "Letters"] [--clusters] [--width 1600] [--height 1000]

A board is <dir>/canvas.html (the page, copied by init) and <dir>/board.js (its items, written only by this
script). Sources an item shows live under <dir>/files/. A board holds at most 60 items: past that, it is two
questions. Pictures are taken by Playwright's own headless Chromium, never the installed Edge or Chrome.
"""
import argparse
import json
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PAGE = HERE.parent / "assets" / "canvas.html"
CAP = 60
TYPES = ("svg", "image", "html", "swatch", "type", "note")
MISSING = ("canvas: Playwright is not installed. Ask the owner to run: python -m pip install playwright, "
           "then python -m playwright install chromium")


def board_path(d):
    return Path(d) / "board.js"


def read(d):
    p = board_path(d)
    if not p.exists():
        sys.exit(f"canvas: no board in {d}; run: python3 canvas.py init {d} --title ...")
    text = p.read_text(encoding="utf-8")
    m = re.search(r"CANVAS\((.*)\);\s*$", text, re.S)
    if not m:
        sys.exit(f"canvas: {p} is not a board file (it must hold CANVAS({{...}});)")
    return json.loads(m.group(1))


def write(d, board):
    body = json.dumps(board, indent=1, ensure_ascii=True)
    board_path(d).write_text("// The board's items, written by canvas.py. Edit through the script.\nCANVAS(" + body + ");\n", encoding="utf-8")


def cmd_init(a):
    d = Path(a.dir)
    (d / "files").mkdir(parents=True, exist_ok=True)
    if board_path(d).exists():
        print(f"kept      {board_path(d)}")
    else:
        write(d, {"title": a.title, "question": a.question or "", "clusters": [], "items": []})
        print(f"added     {board_path(d)}")
    target = d / "canvas.html"
    shutil.copyfile(PAGE, target)
    print(f"page      {target}")


def next_id(board):
    used = {int(i["id"][1:]) for i in board["items"] if re.fullmatch(r"c\d+", i.get("id", ""))}
    n = 1
    while n in used:
        n += 1
    return f"c{n}"


def cmd_add(a):
    board = read(a.dir)
    if len(board["items"]) >= CAP:
        sys.exit(f"canvas: the board holds {CAP} items already. Pick from it, or start a second board for another question.")
    item = {"id": next_id(board), "type": a.type, "cluster": a.cluster or "Loose", "label": a.label or ""}
    if a.type in ("svg", "image", "html"):
        if not a.src:
            sys.exit(f"canvas: a {a.type} item needs --src, a path relative to {a.dir}")
        src = Path(a.dir) / a.src
        if not src.exists():
            sys.exit(f"canvas: {src} does not exist; write the file first")
        if re.match(r"https?:", a.src):
            sys.exit("canvas: a board loads nothing from the network; save the file under files/")
        item["src"] = a.src.replace("\\", "/")
    if a.type == "swatch":
        cols = [c.strip() for c in (a.colors or "").split(",") if c.strip()]
        if not cols:
            sys.exit("canvas: a swatch needs --colors")
        item["colors"] = cols
    if a.type in ("type", "note"):
        item["text"] = a.text or ""
    if a.type == "type":
        item.update({k: v for k, v in (("font", a.font), ("size", a.size), ("weight", a.weight)) if v})
    for k in ("w", "h"):
        if getattr(a, k):
            item[k] = getattr(a, k)
    if a.default:
        item["default"] = True
    board["items"].append(item)
    write(a.dir, board)
    print(f"{item['id']}  {item['type']:6} {item['cluster']}: {item['label']}  ({len(board['items'])}/{CAP})")


def cmd_cluster(a):
    board = read(a.dir)
    found = next((c for c in board["clusters"] if c["name"] == a.name), None)
    if found:
        found["note"] = a.note or ""
    else:
        board["clusters"].append({"name": a.name, "note": a.note or ""})
    write(a.dir, board)
    print(f"cluster   {a.name}")


def cmd_remove(a):
    board = read(a.dir)
    before = len(board["items"])
    board["items"] = [i for i in board["items"] if i["id"] not in a.ids]
    write(a.dir, board)
    print(f"removed {before - len(board['items'])}")


def cmd_list(a):
    board = read(a.dir)
    print(f"{board['title']}: {board.get('question', '')}  ({len(board['items'])}/{CAP})")
    for c in sorted({i['cluster'] for i in board['items']}, key=lambda n: [x['name'] for x in board['clusters']].index(n) if n in [x['name'] for x in board['clusters']] else 99):
        print(f"  {c}")
        for i in board["items"]:
            if i["cluster"] == c:
                print(f"    {i['id']:4} {i['type']:6} {'(default) ' if i.get('default') else ''}{i['label']}")


def cmd_render(a):
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        sys.exit(MISSING)
    board = read(a.dir)
    page_file = (Path(a.dir) / "canvas.html").resolve()
    if not page_file.exists():
        sys.exit(f"canvas: {page_file} is missing; run init again")
    names = [None]
    if a.cluster:
        names = [a.cluster]
    elif a.clusters:
        names = [None] + list(dict.fromkeys(i["cluster"] for i in board["items"]))
    out = Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    with sync_playwright() as pw:
        b = pw.chromium.launch(headless=True, args=["--hide-scrollbars"])
        page = b.new_page(viewport={"width": a.width, "height": a.height})
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        for name in names:
            q = "?bare=1&fit=1" + (f"&cluster={name}" if name else "")
            page.goto(page_file.as_uri() + q.replace(" ", "%20"), wait_until="load")
            page.wait_for_selector("body[data-ready='1']", timeout=60000)
            page.evaluate("() => Promise.all([...document.images].map(i => i.decode ? i.decode().catch(() => 0) : 0))")
            page.wait_for_timeout(400)  # live tiles draw their first frames
            target = out if not name else out.with_name(f"{out.stem}-{re.sub(r'[^a-z0-9]+', '-', name.lower()).strip('-')}{out.suffix}")
            page.screenshot(path=str(target))
            print(target)
        errors += page.evaluate("() => window.CANVAS_ERRORS || []")
        b.close()
    for e in errors:
        print(f"WARN  {e}")


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="command", required=True)
    p = sub.add_parser("init"); p.add_argument("dir"); p.add_argument("--title", required=True); p.add_argument("--question")
    p = sub.add_parser("add"); p.add_argument("dir"); p.add_argument("--type", choices=TYPES, required=True)
    p.add_argument("--cluster"); p.add_argument("--label"); p.add_argument("--src"); p.add_argument("--colors")
    p.add_argument("--text"); p.add_argument("--font"); p.add_argument("--size", type=int); p.add_argument("--weight")
    p.add_argument("--w", type=int); p.add_argument("--h", type=int); p.add_argument("--default", action="store_true")
    p = sub.add_parser("cluster"); p.add_argument("dir"); p.add_argument("name"); p.add_argument("--note")
    p = sub.add_parser("remove"); p.add_argument("dir"); p.add_argument("ids", nargs="+")
    p = sub.add_parser("list"); p.add_argument("dir")
    p = sub.add_parser("render"); p.add_argument("dir"); p.add_argument("out"); p.add_argument("--cluster")
    p.add_argument("--clusters", action="store_true"); p.add_argument("--width", type=int, default=1600); p.add_argument("--height", type=int, default=1000)
    a = ap.parse_args()
    {"init": cmd_init, "add": cmd_add, "cluster": cmd_cluster, "remove": cmd_remove, "list": cmd_list, "render": cmd_render}[a.command](a)


if __name__ == "__main__":
    main()
