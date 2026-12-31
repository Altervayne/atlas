#!/usr/bin/env python3
"""Screenshots for render.sh: one headless Playwright Chromium takes every shot it is given.

    python render.py <width> <height> <url> <file> [<url> <file>...]

Prints each file written; exits 1 if any shot failed. Never the installed Edge or Chrome: Playwright's
own Chromium has no account, so no sign-in prompt can lock the owner out of their computer.
"""
import sys
from pathlib import Path

MISSING = ("render: Playwright is not installed. Ask the owner to run: python -m pip install playwright, "
           "then python -m playwright install chromium")

# Finite animations and transitions run to their end, for at most two seconds, before the shot.
SETTLE = """() => Promise.race([
  new Promise(r => setTimeout(r, 2000)),
  Promise.all(document.getAnimations()
    .filter(a => a.effect && a.effect.getComputedTiming().endTime !== Infinity)
    .map(a => a.finished.catch(() => null)))
])"""


def main(args):
    if len(args) < 4 or len(args) % 2:
        sys.exit("usage: render.py <width> <height> <url> <file> [<url> <file>...]")
    width, height = int(args[0]), int(args[1])
    shots = list(zip(args[2::2], args[3::2]))
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        sys.exit(MISSING)
    failed = 0
    with sync_playwright() as pw:
        try:
            browser = pw.chromium.launch(headless=True, args=["--hide-scrollbars", "--enable-unsafe-swiftshader"])
        except Exception as e:  # the package without its browser
            sys.exit(f"{MISSING}\n({str(e).splitlines()[0]})")
        for url, file in shots:
            # One page per shot, with the theme's color scheme, so no state leaks from the last one.
            dark = "theme=dark" in url
            page = browser.new_page(viewport={"width": width, "height": height},
                                    color_scheme="dark" if dark else "light")
            try:
                page.goto(url, wait_until="load", timeout=30000)
                page.evaluate("() => document.fonts ? document.fonts.ready.then(() => true) : true")
                page.evaluate(SETTLE)
                Path(file).parent.mkdir(parents=True, exist_ok=True)
                page.screenshot(path=file)
                print(file, flush=True)
            except Exception as e:
                failed += 1
                print(f"render: failed {Path(file).stem}: {str(e).splitlines()[0]}", file=sys.stderr, flush=True)
            finally:
                page.close()
        browser.close()
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main(sys.argv[1:])
