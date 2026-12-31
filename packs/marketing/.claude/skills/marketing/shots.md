# The shot list

Read by the `marketing` skill and by anyone editing a project's `shots.json`. The shot list is the one file that says how every image and animation of the product is made, so `capture.py` and `compose.py` can make them again after any change. It is the product's own file, committed beside the media it describes.

All paths in it are relative to its own folder. The scripts live in `.claude/skills/marketing/scripts/`; below, `$M` is that folder.

```bash
python3 $M/capture.py docs/media/shots.json            # every shot
python3 $M/capture.py docs/media/shots.json --only hero,tour
python3 $M/compose.py docs/media/shots.json            # frame the stills
python3 $M/capture.py docs/media/shots.json --list     # what the list holds
```

## 1. The file

```json
{
  "base": "http://localhost:5173",
  "media": ".",
  "captures": "captures",
  "defaults": { "size": "1280x800", "scale": 2, "theme": "light", "clock": "2026-03-14T09:30:00" },
  "stage": { "template": "stage.html", "frame": "window", "layout": "top", "title": "Product", "vars": { "--ground": "#f3efe6" } },
  "shots": [ ... ]
}
```

| Key | Meaning |
| --- | --- |
| `base` | Prefixed to a shot's `url` that has no scheme: the running product. Leave it out for files. |
| `media` | Where finished files go: animations from `capture.py`, framed stills from `compose.py`. |
| `captures` | Raw captures, recorded frames, and generated pages. A build product: git-ignored. |
| `defaults` | Any shot key, applied to every shot that does not set it. |
| `stage` | The framing: the project's stage page, the default frame and layout, the window title, and CSS variables (the brand's colors and fonts). |

## 2. A shot

| Key | Meaning |
| --- | --- |
| `id` | Names every file the shot makes. Lowercase words with hyphens. |
| `note` | What the shot shows, in a few words; printed by `--list`. |
| `url` | The page, relative to `base`, or a file path. |
| `terminal` | Instead of `url`: a scripted terminal session (section 4). |
| `size` | The viewport, `WIDTHxHEIGHT` in CSS pixels. |
| `scale` | Device pixel ratio for stills (2 gives sharp images on high-density screens). Recordings always use 1. |
| `theme` | `light` or `dark`: the page's `prefers-color-scheme`. |
| `clock` | A start time the page's clock is frozen to (it still moves forward from there), so "today" and "2 hours ago" read the same on every run. |
| `init` | JavaScript run before the page's own scripts: seed `localStorage`, set a flag that loads the demo data. |
| `wait_for` | A selector to wait for after loading. |
| `steps` | What happens before the image is taken, or during the recording (section 3). |
| `clip` | A selector: capture only that element. |
| `settle` | Milliseconds to wait before a still is taken (default 300). |
| `record` | Makes the shot a recording (section 5). |
| `compose` | The framed images made from this shot (section 6). |

## 3. Steps

Each step is one object. Every step waits a little after itself (`then`, in milliseconds) so the page can react.

| Step | Does |
| --- | --- |
| `{"click": "#save"}` | Moves the pointer there and clicks. |
| `{"hover": ".card"}` | Moves the pointer there. |
| `{"type": "Buy bread", "into": "#new", "delay": 70}` | Clicks the field, then types, a key at a time. |
| `{"press": "Enter"}` | A key: `Enter`, `Tab`, `Escape`, `Backspace`, the arrows, `Home`, `End`, `PageUp`, `PageDown`, `Space`, or one character. |
| `{"scroll": "#pricing"}` or `{"scroll": 600}` | Scrolls smoothly to an element or a height. |
| `{"wait": 800}` | Waits, in milliseconds. In a recording, this is a pause the viewer sees. |
| `{"wait_for": ".toast"}` | Waits until the selector matches (`timeout`, seconds, default 30). |
| `{"eval": "app.openPanel()"}` | Runs JavaScript in the page. |
| `{"shot": "open"}` | In a still: also keeps the image at this point, as `<id>-open.png`. |

## 4. Terminal sessions

```json
{ "id": "cli", "size": "900x460",
  "terminal": { "commands": ["tool init demo", {"cmd": "tool build", "show": "tool build --release"}],
                "cwd": "examples/demo", "prompt": "$ ", "columns": 88 } }
```

Each command runs for real through bash, colors kept, in `cwd`. `show` is what the viewer reads when it differs from what runs. `output` replaces running it, for a command that cannot run during a capture (a deploy, a long download): then the output is written by hand and must be true to what the command prints. Optional looks: `bg`, `fg`, `palette` (16 colors), `prompt_color`, `font`, `font_size`, `pad`, and the pacing `type_ms`, `line_ms`, `pause`. A still shows the whole session; a recording types it.

## 5. Recordings

```json
"record": { "fps": 15, "width": 960, "formats": ["gif", "mp4"], "hold": 1500, "cursor": true }
```

The page is recorded while the steps run, a frame each time it repaints. `formats`: `gif`, `webp`, `mp4`, `webm`, `apng`. `width` scales the result. `hold` keeps the last frame on screen before the loop starts again. `cursor` draws a pointer (on by default, off for terminal sessions); `cursor_from` is its start, `[x, y]`. `lead` and `tail` are the quiet milliseconds before the first step and after the last.

Without ffmpeg only `apng` can be built, at the recorded size and timing, so set `size` to the width you publish.

## 6. Framed images

```json
"compose": [
  { "name": "readme", "size": "1600x1000", "caption": "Every task, one list", "sub": "Type, press Enter, done." },
  { "name": "og", "size": "1200x630", "layout": "left", "caption": "Tasks", "frame": "browser" },
  { "name": "store-1", "size": "1366x768", "capture": "hero-open", "layout": "none" }
]
```

Each entry makes `<id>-<name>.png` in `media`: the capture (or the step still named in `capture`) set on the stage at `size`. `frame`: `window`, `browser`, `phone`, or `none`. `layout`: `top` or `bottom` (the caption above or below, the image running off the far edge), `left` (the caption beside), or `none` (the image alone on the ground). `scale` renders at a higher density. The stage itself, `stage.template`, is a page the project owns (the skill's step 3).
