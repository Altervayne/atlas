#!/usr/bin/env python3
"""Captures the shots a shot list describes: stills as PNG, recordings as frames turned into animations.

    python3 capture.py <shots.json> [--only id,id] [--list]

The shot list's format is in the marketing skill's shots.md. Paths in it are relative to its own
folder. Raw captures go to its "captures" folder (git-ignored); animations go to its "media" folder,
built by animate.py. Compose the stills into framed images afterwards with compose.py.
"""
import argparse
import base64
import json
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import animate  # noqa: E402
import term  # noqa: E402
from cdp import Browser, to_url  # noqa: E402

# A frozen start time that still moves forward, so relative dates read the same on every run.
CLOCK = """(() => {
  const fixed = new Date(%s).getTime(), start = Date.now(), Real = Date;
  class Fixed extends Real {
    constructor(...a) { if (a.length === 0) super(fixed + (Real.now() - start)); else super(...a); }
    static now() { return fixed + (Real.now() - start); }
  }
  window.Date = Fixed;
})();"""

# A visible pointer for recordings; the headless browser draws none of its own.
CURSOR = """(() => {
  if (document.getElementById('mkt-cursor')) return true;
  const c = document.createElement('div');
  c.id = 'mkt-cursor';
  c.innerHTML = '<svg width="22" height="22" viewBox="0 0 22 22"><path d="M3 2 L3 18 L7.5 14 L10.5 20.5 L13 19.4 L10.2 13 L16 13 Z" fill="#111" stroke="#fff" stroke-width="1.4" stroke-linejoin="round"/></svg>';
  Object.assign(c.style, {position: 'fixed', left: '%dpx', top: '%dpx', zIndex: 2147483647,
    pointerEvents: 'none', transition: 'left .45s ease, top .45s ease, transform .12s ease'});
  document.documentElement.appendChild(c);
  return true;
})()"""

KEYS = {
    "Enter": (13, "\r"), "Tab": (9, ""), "Escape": (27, ""), "Backspace": (8, ""), "Delete": (46, ""),
    "ArrowUp": (38, ""), "ArrowDown": (40, ""), "ArrowLeft": (37, ""), "ArrowRight": (39, ""),
    "Home": (36, ""), "End": (35, ""), "PageUp": (33, ""), "PageDown": (34, ""), "Space": (32, " "),
}


def size_of(text):
    w, h = str(text).lower().split("x")
    return int(w), int(h)


class Shot:
    def __init__(self, browser, spec, recording):
        self.b = browser
        self.spec = spec
        self.recording = recording
        self.cursor = recording and spec.get("record", {}).get("cursor", "terminal" not in spec)

    def center(self, selector):
        box = self.b.eval(
            f"(() => {{ const e = document.querySelector({json.dumps(selector)}); if (!e) return null;"
            " e.scrollIntoView({block: 'nearest'}); const r = e.getBoundingClientRect();"
            " return [r.left + r.width / 2, r.top + r.height / 2]; })()")
        if not box:
            raise RuntimeError(f"shot {self.spec['id']}: nothing matches {selector}")
        return box

    def move(self, x, y):
        self.b.send("Input.dispatchMouseEvent", type="mouseMoved", x=x, y=y)
        if self.cursor:
            self.b.eval(f"(() => {{ const c = document.getElementById('mkt-cursor'); if (c) {{"
                        f" c.style.left = '{x - 3}px'; c.style.top = '{y - 2}px'; }} }})()")
            self.b.pump(0.55)

    def click(self, selector):
        x, y = self.center(selector)
        self.move(x, y)
        if self.cursor:
            self.b.eval("document.getElementById('mkt-cursor').style.transform = 'scale(.82)'")
        for kind in ("mousePressed", "mouseReleased"):
            self.b.send("Input.dispatchMouseEvent", type=kind, x=x, y=y, button="left", clickCount=1)
        if self.cursor:
            self.b.pump(0.12)
            self.b.eval("document.getElementById('mkt-cursor').style.transform = ''")

    def key(self, name):
        code, text = KEYS.get(name, (0, name if len(name) == 1 else ""))
        down = {"type": "keyDown", "key": name, "windowsVirtualKeyCode": code}
        if text:
            down["text"] = text
        self.b.send("Input.dispatchKeyEvent", **down)
        self.b.send("Input.dispatchKeyEvent", type="keyUp", key=name, windowsVirtualKeyCode=code)

    def type(self, text, delay_ms):
        for ch in text:
            self.b.send("Input.dispatchKeyEvent", type="keyDown", key=ch, text=ch)
            self.b.send("Input.dispatchKeyEvent", type="keyUp", key=ch)
            self.b.pump(delay_ms / 1000)

    def run(self, steps, out_dir):
        stills = []
        for step in steps:
            if "click" in step:
                self.click(step["click"])
            elif "hover" in step:
                self.move(*self.center(step["hover"]))
            elif "type" in step:
                if "into" in step:
                    self.click(step["into"])
                self.type(step["type"], step.get("delay", 70 if self.recording else 0))
            elif "press" in step:
                self.key(step["press"])
            elif "scroll" in step:
                target = step["scroll"]
                if isinstance(target, (int, float)):
                    self.b.eval(f"window.scrollTo({{top: {target}, behavior: 'smooth'}})")
                else:
                    self.b.eval(f"document.querySelector({json.dumps(target)})"
                                ".scrollIntoView({behavior: 'smooth', block: 'center'})")
                self.b.pump(step.get("wait", 900) / 1000)
                continue
            elif "wait_for" in step:
                self.b.wait_until(f"document.querySelector({json.dumps(step['wait_for'])})",
                                  step.get("timeout", 30))
            elif "wait" in step:
                self.b.pump(step["wait"] / 1000)
                continue
            elif "eval" in step:
                self.b.eval(step["eval"])
            elif "shot" in step:
                path = out_dir / f"{self.spec['id']}-{step['shot']}.png"
                self.b.screenshot(path)
                stills.append(path)
                continue
            else:
                raise RuntimeError(f"shot {self.spec['id']}: unknown step {step}")
            self.b.pump(step.get("then", 250 if self.recording else 100) / 1000)
        return stills


def target_url(spec, root, base):
    if "terminal" in spec:
        page = term.render(spec, root, root / "captures")
        return to_url(str(page)) + ("#play" if "record" in spec else "")
    url = spec["url"]
    if base and "://" not in url:
        return base.rstrip("/") + "/" + url.lstrip("/")
    return to_url(url, root)


def capture(shot_list, only=None):
    root = shot_list.parent
    data = json.loads(shot_list.read_text(encoding="utf-8"))
    defaults = data.get("defaults", {})
    captures = root / data.get("captures", "captures")
    media = root / data.get("media", ".")
    made = []
    for spec in data["shots"]:
        if only and spec["id"] not in only:
            continue
        spec = {**defaults, **spec}
        recording = "record" in spec
        if "terminal" in spec and "steps" not in spec:
            spec["steps"] = [{"wait_for": "body[data-done]", "timeout": 300}]
        w, h = size_of(spec.get("size", "1280x800"))
        scale = 1 if recording else spec.get("scale", 2)
        with Browser() as b:
            b.viewport(w, h, scale, dark=spec.get("theme") == "dark")
            b.send("Emulation.setScrollbarsHidden", hidden=True)
            if spec.get("clock"):
                b.before_load(CLOCK % json.dumps(spec["clock"]))
            if spec.get("init"):
                b.before_load(spec["init"])
            b.goto(target_url(spec, root, data.get("base")))
            if spec.get("wait_for"):
                b.wait_until(f"document.querySelector({json.dumps(spec['wait_for'])})")
            shot = Shot(b, spec, recording)
            if not recording:
                made += shot.run(spec.get("steps", []), captures)
                clip = None
                if spec.get("clip"):
                    x, y, cw, ch = b.eval(
                        f"(() => {{ const r = document.querySelector({json.dumps(spec['clip'])})"
                        ".getBoundingClientRect(); return [r.left, r.top, r.width, r.height]; })()")
                    clip = {"x": x, "y": y, "width": cw, "height": ch}
                b.pump(spec.get("settle", 300) / 1000)
                made.append(b.screenshot(captures / f"{spec['id']}.png", clip))
                continue
            rec = spec["record"]
            frames_dir = captures / f"{spec['id']}.frames"
            shutil.rmtree(frames_dir, ignore_errors=True)
            frames_dir.mkdir(parents=True)
            frames = []

            def on_frame(params):
                n = len(frames) + 1
                name = f"{n:05d}.png"
                (frames_dir / name).write_bytes(base64.b64decode(params["data"]))
                frames.append({"file": name, "t": params["metadata"]["timestamp"]})
                b.notify("Page.screencastFrameAck", sessionId=params["sessionId"])

            b.on["Page.screencastFrame"] = on_frame
            if shot.cursor:
                start = rec.get("cursor_from", [w // 2, h - 60])
                b.eval(CURSOR % (start[0], start[1]))
            b.send("Page.startScreencast", format="png", everyNthFrame=1, maxWidth=w, maxHeight=h)
            b.pump(rec.get("lead", 600) / 1000)
            shot.run(spec.get("steps", []), captures)
            b.pump(rec.get("tail", 400) / 1000)
            b.send("Page.stopScreencast")
            b.pump(0.2)
            if not frames:
                raise RuntimeError(f"shot {spec['id']}: the recording caught no frame")
            frames[-1]["hold"] = rec.get("hold", 1500)
            (frames_dir / "frames.json").write_text(json.dumps(frames, indent=1), encoding="utf-8")
            for fmt in rec.get("formats", ["gif"]):
                out = media / f"{spec['id']}.{fmt}"
                animate.build(frames_dir, out, fps=rec.get("fps", 15), width=rec.get("width"))
                made.append(out)
    return made


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser()
    ap.add_argument("shots", type=Path)
    ap.add_argument("--only", help="comma-separated shot ids")
    ap.add_argument("--list", action="store_true", help="list the shots and stop")
    args = ap.parse_args()
    data = json.loads(args.shots.read_text(encoding="utf-8"))
    if args.list:
        for spec in data["shots"]:
            kind = "recording" if "record" in spec else "still"
            print(f"{spec['id']}\t{kind}\t{spec.get('note', '')}")
        return
    only = set(args.only.split(",")) if args.only else None
    for path in capture(args.shots.resolve(), only):
        print(path)


if __name__ == "__main__":
    main()
