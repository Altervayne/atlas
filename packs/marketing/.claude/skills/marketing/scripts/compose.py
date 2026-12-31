#!/usr/bin/env python3
"""Frames the captured stills on the stage and writes the final images, one per destination.

    python3 compose.py <shots.json> [--only id,id]

For each shot's "compose" entry: the capture (the shot's own, or the step still it names) is put
on the stage page with its caption and frame, then rendered at the entry's size into the shot
list's "media" folder as <shot>-<name>.png. The stage is the shot list's "stage.template", or the
skill's plain default when none is set.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from cdp import Browser  # noqa: E402

DEFAULT_STAGE = Path(__file__).resolve().parent.parent / "assets" / "stage.html"


def size_of(text):
    w, h = str(text).lower().split("x")
    return int(w), int(h)


def compose(shot_list, only=None):
    root = shot_list.parent
    data = json.loads(shot_list.read_text(encoding="utf-8"))
    captures = root / data.get("captures", "captures")
    media = root / data.get("media", ".")
    stage = data.get("stage", {})
    template = (root / stage["template"]) if stage.get("template") else DEFAULT_STAGE
    source = template.read_text(encoding="utf-8")
    css_vars = "".join(f"{k}: {v}; " for k, v in stage.get("vars", {}).items())
    jobs = []
    for spec in data["shots"]:
        if only and spec["id"] not in only:
            continue
        for entry in spec.get("compose", []):
            capture = captures / f"{entry.get('capture', spec['id'])}.png"
            if not capture.exists():
                sys.exit(f"{spec['id']}: no capture at {capture}; run capture.py first")
            shot = {"image": capture.name, "caption": entry.get("caption", ""), "sub": entry.get("sub", ""),
                    "frame": entry.get("frame", stage.get("frame", "window")),
                    "layout": entry.get("layout", stage.get("layout", "top")),
                    "title": entry.get("title", stage.get("title", ""))}
            inject = (f"<style>:root {{ {css_vars}}}</style>"
                      f"<script>window.SHOT = {json.dumps(shot)};</script>")
            page = source.replace("</head>", inject + "</head>", 1)
            page_path = captures / f"{spec['id']}-{entry['name']}.stage.html"
            page_path.write_text(page, encoding="utf-8")
            jobs.append((page_path, entry, media / f"{spec['id']}-{entry['name']}.png"))
    made = []
    with Browser() as b:
        for page_path, entry, out in jobs:
            w, h = size_of(entry["size"])
            b.viewport(w, h, entry.get("scale", 1))
            b.goto(page_path.resolve().as_uri())
            b.wait_until("document.body.dataset.ready")
            b.pump(0.2)
            made.append(b.screenshot(out))
    return made


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser()
    ap.add_argument("shots", type=Path)
    ap.add_argument("--only", help="comma-separated shot ids")
    args = ap.parse_args()
    only = set(args.only.split(",")) if args.only else None
    for path in compose(args.shots.resolve(), only):
        print(path)


if __name__ == "__main__":
    main()
