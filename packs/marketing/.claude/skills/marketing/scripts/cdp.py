#!/usr/bin/env python3
"""A headless Chromium from Playwright, driven over the DevTools protocol.

Used by capture.py and compose.py. Needs the playwright package and its Chromium; never the installed
Edge or Chrome, whose sign-in prompt can lock the owner out of their computer. Events go to the
handlers in Browser.on while the steps run, so a recording keeps its frames.
"""
import base64
import sys
import time
from pathlib import Path

MISSING = ("Playwright is not installed. Ask the owner to run: python -m pip install playwright, "
           "then python -m playwright install chromium")


def to_url(target, base=None):
    """A URL stays as it is; a file path becomes a file URL, relative to base when given."""
    if "://" in target or target.startswith(("about:", "data:")):
        return target
    path = Path(base or ".") / target
    return path.resolve().as_uri()


class Browser:
    """One headless Playwright Chromium with one page, driven over its DevTools session. Use it as a
    context manager. Never the installed Edge or Chrome: Playwright's own Chromium has no account."""

    def __init__(self):
        self.pw = None
        self.browser = None
        self.page = None
        self.cdp = None
        self.on = {}
        self._wired = set()

    def __enter__(self):
        try:
            from playwright.sync_api import sync_playwright
        except ImportError:
            sys.exit(MISSING)
        self.pw = sync_playwright().start()
        try:
            self.browser = self.pw.chromium.launch(
                headless=True, args=["--hide-scrollbars", "--enable-unsafe-swiftshader"])
        except Exception as e:  # the package without its browser
            self.pw.stop()
            sys.exit(f"{MISSING}\n({str(e).splitlines()[0]})")
        self.page = self.browser.new_page()
        self.cdp = self.page.context.new_cdp_session(self.page)
        for domain in ("Page", "Runtime"):
            self.send(f"{domain}.enable")
        return self

    def __exit__(self, *exc):
        for close in (lambda: self.browser.close(), lambda: self.pw.stop()):
            try:
                close()
            except Exception:
                pass

    def _wire(self):
        """Hands the events named in self.on to their handlers, each wired once."""
        for method in self.on:
            if method not in self._wired:
                self._wired.add(method)
                self.cdp.on(method, lambda params, m=method: self.on[m](params))

    def send(self, method, **params):
        self._wire()
        try:
            return self.cdp.send(method, params) or {}
        except Exception as e:
            raise RuntimeError(f"{method}: {str(e).splitlines()[0]}") from None

    def pump(self, seconds):
        """Wait, handling events as they come (recorded frames among them)."""
        self._wire()
        self.page.wait_for_timeout(seconds * 1000)

    def notify(self, method, **params):
        """Send from inside an event handler, where the answer is not needed."""
        try:
            self.cdp.send(method, params)
        except Exception:
            pass

    def eval(self, expression):
        result = self.send("Runtime.evaluate", expression=expression, returnByValue=True, awaitPromise=True)
        if "exceptionDetails" in result:
            raise RuntimeError(f"script failed: {result['exceptionDetails'].get('text')} in {expression[:80]}")
        return result.get("result", {}).get("value")

    def viewport(self, width, height, scale=1, dark=False):
        self.send("Emulation.setDeviceMetricsOverride", width=width, height=height,
                  deviceScaleFactor=scale, mobile=False)
        self.send("Emulation.setEmulatedMedia",
                  features=[{"name": "prefers-color-scheme", "value": "dark" if dark else "light"}])

    def before_load(self, source):
        self.send("Page.addScriptToEvaluateOnNewDocument", source=source)

    def goto(self, url, timeout=30):
        self.send("Page.navigate", url=url)
        self.wait_until("document.readyState === 'complete'", timeout)
        self.eval("document.fonts ? document.fonts.ready.then(() => true) : true")

    def wait_until(self, condition, timeout=30):
        end = time.monotonic() + timeout
        while time.monotonic() < end:
            try:
                if self.eval(f"!!({condition})"):
                    return
            except RuntimeError:
                pass
            self.pump(0.1)
        raise TimeoutError(f"still false after {timeout}s: {condition}")

    def screenshot(self, path, clip=None):
        params = {"format": "png", "captureBeyondViewport": False}
        if clip:
            params["clip"] = dict(clip, scale=1)
        data = self.send("Page.captureScreenshot", **params)["data"]
        Path(path).parent.mkdir(parents=True, exist_ok=True)
        Path(path).write_bytes(base64.b64decode(data))
        return path
