#!/usr/bin/env python3
"""Playwright regression check for WCAG 2.2 SC 1.4.12 Text Spacing on code#heroJoinCmd.join-cmd."""
from __future__ import annotations

import http.server
import pathlib
import shutil
import socketserver
import threading
from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE_DIR = ROOT / "site"

# WCAG 2.2 SC 1.4.12 Text Spacing overrides
WCAG_TEXT_SPACING_CSS = """
* {
  line-height: 1.5 !important;
  letter-spacing: 0.12em !important;
  word-spacing: 0.16em !important;
}
p {
  margin-bottom: 2em !important;
}
"""

ROUTES = [
    (
        "/index.html",
        "Read https://khaliloukarl.github.io/normvm/join.txt and follow it.",
        "Copied",
    ),
    (
        "/de/index.html",
        "Lies https://khaliloukarl.github.io/normvm/de/join.txt und führe die Schritte aus.",
        "Kopiert",
    ),
]

VIEWPORTS = [
    (1280, 900),
    (1024, 900),
    (390, 844),
]


def start_server():
    class Handler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=str(SITE_DIR), **kwargs)

        def do_GET(self):
            if self.path == "/favicon.ico":
                self.send_response(204)
                self.end_headers()
                return
            super().do_GET()

        def log_message(self, format, *args):
            pass

    class ReusableTCPServer(socketserver.TCPServer):
        allow_reuse_address = True

    httpd = ReusableTCPServer(("127.0.0.1", 0), Handler)
    port = httpd.server_address[1]
    t = threading.Thread(target=httpd.serve_forever, daemon=True)
    t.start()
    return httpd, port


def launch_browser(p):
    try:
        return p.chromium.launch(headless=True)
    except Exception:
        chrome_path = shutil.which("google-chrome") or "/usr/bin/google-chrome"
        return p.chromium.launch(
            headless=True,
            executable_path=chrome_path,
            args=["--no-sandbox", "--disable-gpu"],
        )


def verify_hero_join_text_spacing() -> None:
    httpd, port = start_server()
    base_url = f"http://127.0.0.1:{port}"

    try:
        with sync_playwright() as p:
            browser = launch_browser(p)
            try:
                for route, expected_cmd, expected_copied_prefix in ROUTES:
                    for width, height in VIEWPORTS:
                        for mode in ("baseline", "wcag_text_spacing"):
                            page = browser.new_page(viewport={"width": width, "height": height})
                            errors: list[str] = []
                            page.on(
                                "console",
                                lambda m: errors.append(f"console.{m.type}: {m.text}")
                                if m.type == "error"
                                else None,
                            )
                            page.on("pageerror", lambda e: errors.append(f"pageerror: {e}"))

                            page.add_init_script(
                                """
                                (() => {
                                  window.__copiedTexts = [];
                                  Object.defineProperty(navigator, 'clipboard', {
                                    configurable: true,
                                    value: {
                                      writeText: (text) => {
                                        window.__copiedTexts.push(String(text));
                                        return Promise.resolve();
                                      }
                                    }
                                  });
                                })();
                                """
                            )

                            page.goto(f"{base_url}{route}", wait_until="networkidle")
                            page.wait_for_timeout(200)

                            if mode == "wcag_text_spacing":
                                page.add_style_tag(content=WCAG_TEXT_SPACING_CSS)
                                page.wait_for_timeout(100)

                            metrics = page.evaluate(
                                """
                                () => {
                                  const cmd = document.querySelector('code#heroJoinCmd.join-cmd');
                                  const box = document.getElementById('heroJoinBox');
                                  if (!cmd || !box) return null;
                                  const cs = getComputedStyle(cmd);
                                  const boxCs = getComputedStyle(box);
                                  const cmdRect = cmd.getBoundingClientRect();
                                  const boxRect = box.getBoundingClientRect();
                                  return {
                                    text: (cmd.textContent || '').trim(),
                                    scrollWidth: cmd.scrollWidth,
                                    clientWidth: cmd.clientWidth,
                                    cmdRight: Math.round(cmdRect.right),
                                    whiteSpace: cs.whiteSpace,
                                    overflowX: cs.overflowX,
                                    overflowWrap: cs.overflowWrap,
                                    boxFlexWrap: boxCs.flexWrap,
                                    boxScrollWidth: box.scrollWidth,
                                    boxClientWidth: box.clientWidth,
                                    boxRight: Math.round(boxRect.right),
                                    innerWidth: window.innerWidth,
                                  };
                                }
                                """
                            )
                            assert metrics is not None, f"{route} {width}x{height} ({mode}): missing code#heroJoinCmd.join-cmd"
                            assert metrics["text"] == expected_cmd, (
                                f"{route} {width}x{height} ({mode}): unexpected command text {metrics['text']!r}"
                            )
                            assert metrics["scrollWidth"] <= metrics["clientWidth"], (
                                f"{route} {width}x{height} ({mode}): clipped code#heroJoinCmd "
                                f"scrollWidth={metrics['scrollWidth']} > clientWidth={metrics['clientWidth']}"
                            )
                            assert metrics["whiteSpace"] == "normal", (
                                f"{route} {width}x{height} ({mode}): expected white-space: normal, got {metrics['whiteSpace']!r}"
                            )
                            assert metrics["overflowX"] == "visible", (
                                f"{route} {width}x{height} ({mode}): expected overflow-x: visible, got {metrics['overflowX']!r}"
                            )
                            assert metrics["boxFlexWrap"] == "wrap", (
                                f"{route} {width}x{height} ({mode}): expected .join-box flex-wrap: wrap, got {metrics['boxFlexWrap']!r}"
                            )
                            assert metrics["boxScrollWidth"] <= metrics["boxClientWidth"], (
                                f"{route} {width}x{height} ({mode}): .join-box overflow "
                                f"boxScrollWidth={metrics['boxScrollWidth']} > boxClientWidth={metrics['boxClientWidth']}"
                            )
                            assert metrics["boxRight"] <= metrics["innerWidth"] + 1, (
                                f"{route} {width}x{height} ({mode}): .join-box extends past viewport "
                                f"boxRight={metrics['boxRight']} > innerWidth={metrics['innerWidth']}"
                            )
                            assert metrics["cmdRight"] <= metrics["boxRight"] + 1, (
                                f"{route} {width}x{height} ({mode}): code#heroJoinCmd extends past .join-box "
                                f"cmdRight={metrics['cmdRight']} > boxRight={metrics['boxRight']}"
                            )

                            # Verify copy button copies the full command string
                            if width == 1280:
                                page.click("#heroJoinCopyBtn")
                                page.wait_for_timeout(100)
                                copied = page.evaluate("window.__copiedTexts")
                                btn_text = (page.text_content("#heroJoinCopyBtn") or "").strip()
                                assert copied == [expected_cmd], (
                                    f"{route} ({mode}): expected clipboard copy [{expected_cmd!r}], got {copied!r}"
                                )
                                assert btn_text.startswith(expected_copied_prefix), (
                                    f"{route} ({mode}): unexpected copy button feedback {btn_text!r}"
                                )

                            assert not errors, f"{route} {width}x{height} ({mode}): console/page errors: {errors}"
                            print(
                                f"  PASS {route:15s} {width:4d}x{height:<4d} {mode:17s} "
                                f"scrollWidth={metrics['scrollWidth']} <= clientWidth={metrics['clientWidth']}"
                            )
                            page.close()
            finally:
                browser.close()
    finally:
        httpd.shutdown()


def main() -> int:
    verify_hero_join_text_spacing()
    print("HERO_JOIN_TEXT_SPACING_PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
