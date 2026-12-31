#!/usr/bin/env python3
"""Turns a scripted terminal session into an HTML page that capture.py shoots like any other.

    python3 term.py <shots.json> <shot-id>     writes the page and prints its path

The commands run for real, in the shot list's folder unless "cwd" says otherwise, and their
output (colors included) is kept. A command may carry its "output" instead, for one that cannot
run during a capture. Opened with #play, the page types each command and reveals its output,
then sets data-done on the body; without it, the page shows the whole session at once.
"""
import html
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

PALETTE = ["#1d1f21", "#cc6666", "#8fb573", "#e0b55c", "#6f9fd6", "#b48ad1", "#6cb8b8", "#c5c8c6",
           "#666a6e", "#ef8a8a", "#a8d08d", "#f0c674", "#8fbaea", "#c9a2e2", "#8bd0d0", "#ffffff"]

PAGE = """<!doctype html>
<html><head><meta charset="utf-8"><title>%(title)s</title>
<style>
:root { --bg: %(bg)s; --fg: %(fg)s; --prompt: %(prompt_color)s; %(palette)s }
html, body { margin: 0; height: 100%%; background: var(--bg); }
body { color: var(--fg); font: %(font_size)spx/1.5 %(font)s; padding: %(pad)spx; box-sizing: border-box;
  white-space: pre-wrap; overflow: hidden; }
.prompt { color: var(--prompt); }
.caret { display: inline-block; width: .6em; height: 1.15em; vertical-align: text-bottom;
  background: var(--fg); opacity: .8; }
.b { font-weight: 700; } .d { opacity: .65; } .i { font-style: italic; } .u { text-decoration: underline; }
[hidden] { display: none; }
</style></head>
<body><div id="s">%(body)s</div><span class="caret" id="caret"></span>
<script>
const play = location.hash === '#play';
const caret = document.getElementById('caret');
const steps = [...document.querySelectorAll('[data-step]')];
const sleep = ms => new Promise(r => setTimeout(r, ms));
async function run() {
  if (!play) { document.body.dataset.done = '1'; return; }
  steps.forEach(e => e.hidden = true);
  for (const e of steps) {
    e.hidden = false;
    if (e.dataset.step === 'cmd') {
      const text = e.querySelector('.typed'), full = text.textContent;
      text.textContent = '';
      e.after(caret);
      await sleep(%(pause)s);
      for (const ch of full) { text.textContent += ch; await sleep(%(type_ms)s); }
      await sleep(%(pause)s);
    } else {
      for (const line of e.querySelectorAll('.line')) line.hidden = true;
      e.after(caret);
      for (const line of e.querySelectorAll('.line')) { line.hidden = false; await sleep(%(line_ms)s); }
    }
  }
  document.getElementById('s').after(caret);
  await sleep(%(pause)s);
  document.body.dataset.done = '1';
}
run();
</script></body></html>
"""

SGR = re.compile(r"\x1b\[([0-9;]*)m")
OTHER_ESCAPES = re.compile(r"\x1b(\[[0-9;?]*[A-Za-ln-z]|\][^\x07]*\x07|[()][A-Z0-9])")


def color(index):
    return f"var(--c{index})"


def ansi_to_html(text):
    """SGR colors and styles become spans; other escape sequences are dropped."""
    text = OTHER_ESCAPES.sub("", text)
    out, state, pos = [], {}, 0

    def emit(chunk):
        if not chunk:
            return
        chunk = html.escape(chunk)
        classes = " ".join(k for k in ("b", "d", "i", "u") if state.get(k))
        style = ""
        if "fg" in state:
            style += f"color:{state['fg']};"
        if "bg" in state:
            style += f"background:{state['bg']};"
        if classes or style:
            out.append(f'<span class="{classes}" style="{style}">{chunk}</span>')
        else:
            out.append(chunk)

    for m in SGR.finditer(text):
        emit(text[pos:m.start()])
        pos = m.end()
        codes = [int(c) if c else 0 for c in m.group(1).split(";")] if m.group(1) else [0]
        i = 0
        while i < len(codes):
            c = codes[i]
            if c == 0:
                state = {}
            elif c in (1, 2, 3, 4):
                state["bdiu"[c - 1]] = True
            elif c == 22:
                state.pop("b", None)
                state.pop("d", None)
            elif c == 23:
                state.pop("i", None)
            elif c == 24:
                state.pop("u", None)
            elif 30 <= c <= 37:
                state["fg"] = color(c - 30)
            elif 90 <= c <= 97:
                state["fg"] = color(c - 90 + 8)
            elif 40 <= c <= 47:
                state["bg"] = color(c - 40)
            elif 100 <= c <= 107:
                state["bg"] = color(c - 100 + 8)
            elif c == 39:
                state.pop("fg", None)
            elif c == 49:
                state.pop("bg", None)
            elif c in (38, 48) and i + 1 < len(codes):
                key = "fg" if c == 38 else "bg"
                if codes[i + 1] == 5 and i + 2 < len(codes):
                    n = codes[i + 2]
                    state[key] = color(n) if n < 16 else xterm256(n)
                    i += 2
                elif codes[i + 1] == 2 and i + 4 < len(codes):
                    state[key] = "rgb(%d,%d,%d)" % tuple(codes[i + 2:i + 5])
                    i += 4
            i += 1
    emit(text[pos:])
    return "".join(out)


def xterm256(n):
    if n >= 232:
        v = 8 + (n - 232) * 10
        return f"rgb({v},{v},{v})"
    n -= 16
    steps = [0, 95, 135, 175, 215, 255]
    return f"rgb({steps[n // 36]},{steps[(n // 6) % 6]},{steps[n % 6]})"


def settle_lines(text):
    """A carriage return redraws its line, as a progress bar does: keep what was drawn last."""
    lines = text.replace("\r\n", "\n").split("\n")
    return [line.rsplit("\r", 1)[-1] for line in lines]


def find_bash():
    """The bash on the PATH; on Windows never System32's, which launches WSL rather than Git Bash."""
    for candidate in (os.environ.get("SHELL"), "bash"):
        found = candidate and shutil.which(candidate)
        if found and "system32" not in found.lower():
            return found
    for path in (r"C:\Program Files\Git\bin\bash.exe", r"C:\Program Files\Git\usr\bin\bash.exe"):
        if os.path.isfile(path):
            return path
    sys.exit("term: no bash found to run the session's commands")


def run_command(cmd, cwd, columns):
    env = dict(os.environ, FORCE_COLOR="1", CLICOLOR_FORCE="1", COLUMNS=str(columns), TERM="xterm-256color")
    done = subprocess.run([find_bash(), "-c", cmd], cwd=cwd, env=env, capture_output=True, timeout=300)
    text = (done.stdout + done.stderr).decode("utf-8", errors="replace")
    return text.rstrip("\n")


def render(spec, root, out_dir):
    t = spec["terminal"]
    cwd = (root / t.get("cwd", ".")).resolve()
    prompt = html.escape(t.get("prompt", "$ "))
    parts = []
    for item in t["commands"]:
        item = {"cmd": item} if isinstance(item, str) else item
        shown = item.get("show", item["cmd"])
        output = item["output"] if "output" in item else run_command(item["cmd"], cwd, t.get("columns", 88))
        parts.append(f'<div data-step="cmd"><span class="prompt">{prompt}</span>'
                     f'<span class="typed">{html.escape(shown)}</span></div>')
        lines = settle_lines(output)
        if output:
            body = "".join(f'<div class="line">{ansi_to_html(line) or "&#8203;"}</div>' for line in lines)
            parts.append(f'<div data-step="out">{body}</div>')
    palette = t.get("palette", PALETTE)
    page = PAGE % {
        "title": html.escape(t.get("title", spec["id"])),
        "bg": t.get("bg", "#141517"), "fg": t.get("fg", "#d8dadc"),
        "prompt_color": t.get("prompt_color", palette[2]),
        "palette": " ".join(f"--c{i}: {c};" for i, c in enumerate(palette)),
        "font": t.get("font", '"Cascadia Mono", "JetBrains Mono", "SF Mono", Menlo, Consolas, monospace'),
        "font_size": t.get("font_size", 16), "pad": t.get("pad", 28),
        "type_ms": t.get("type_ms", 45), "line_ms": t.get("line_ms", 35), "pause": t.get("pause", 450),
        "body": "".join(parts),
    }
    out_dir.mkdir(parents=True, exist_ok=True)
    path = out_dir / f"{spec['id']}.term.html"
    path.write_text(page, encoding="utf-8")
    return path


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: term.py <shots.json> <shot-id>")
    shots = Path(sys.argv[1]).resolve()
    data = json.loads(shots.read_text(encoding="utf-8"))
    spec = next((s for s in data["shots"] if s["id"] == sys.argv[2]), None)
    if not spec or "terminal" not in spec:
        sys.exit(f"no terminal shot named {sys.argv[2]}")
    print(render(spec, shots.parent, shots.parent / data.get("captures", "captures")))


if __name__ == "__main__":
    main()
