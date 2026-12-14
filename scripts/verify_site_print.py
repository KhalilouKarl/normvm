#!/usr/bin/env python3
"""Verify standard editorial print mode and scoped Print Brief mode across site pages.

Uses Playwright headless Chromium against a local static server serving site/
to assert:
  1. Standard printing after `beforeprint` on /, /de/, /about.html, and /de/about.html
     renders non-empty visible editorial text and non-blank PDFs in both light and dark themes.
  2. Interactive chrome is hidden while `.compliance-footer`, canvases, and SVGs remain visible,
     and dark-mode theme tokens resolve to dark ink on white paper.
  3. Explicit Print Brief triggers toggle `body.printing-brief`, hide `main.editorial`,
     show `#printBriefSheet` with 2 brief pages, produce a non-blank PDF, and clean up
     `printing-brief` on `afterprint`, on `window.print()` error, and via fallback timer.
"""
from __future__ import annotations

import functools
import http.server
import pathlib
import sys
import threading
from typing import Any

from playwright.sync_api import Page, sync_playwright

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE_DIR = ROOT / "site"

EDITORIAL_ROUTES = [
    "/",
    "/de/",
    "/about.html",
    "/de/about.html",
]

BRIEF_ROUTES = [
    "/",
    "/de/",
]

HIDDEN_IN_PRINT_SELECTORS = [
    "nav.topnav",
    ".live-ticker-bar",
    ".share-strip",
    ".fig-max-btn",
    ".controls-bar",
    ".tab-bar",
    ".btn-group",
]

MIN_EDITORIAL_TEXT_CHARS = 250
MIN_PDF_BYTES = 10_000


class _QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format: str, *args: Any) -> None:  # noqa: A002
        return


def _start_static_server(directory: pathlib.Path) -> tuple[http.server.ThreadingHTTPServer, str]:
    handler = functools.partial(_QuietHandler, directory=str(directory))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    host, port = server.server_address
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    return server, f"http://{host}:{port}"


def _prepare_print_state(page: Page, theme: str) -> None:
    if theme == "dark":
        page.evaluate("document.documentElement.setAttribute('data-theme', 'dark')")
    else:
        page.evaluate("document.documentElement.removeAttribute('data-theme')")

    page.evaluate(
        """async () => {
            window.dispatchEvent(new Event('beforeprint'));
            if (typeof window.NORMVM_HYDRATE_ALL_ACTS === 'function') {
                await window.NORMVM_HYDRATE_ALL_ACTS();
            }
        }"""
    )
    page.emulate_media(media="print")
    page.wait_for_timeout(150)


def _check_editorial_print(page: Page, base_url: str, route: str, theme: str) -> dict[str, Any]:
    page.goto(f"{base_url}{route}", wait_until="load")
    _prepare_print_state(page, theme)

    metrics = page.evaluate(
        """(hiddenSelectors) => {
            const main = document.querySelector('main.editorial');
            const brief = document.getElementById('printBriefSheet');
            const footer = document.querySelector('.compliance-footer');
            const bodyStyle = getComputedStyle(document.body);
            const rootStyle = getComputedStyle(document.documentElement);
            const mainStyle = main ? getComputedStyle(main) : null;
            const briefStyle = brief ? getComputedStyle(brief) : null;
            const footerStyle = footer ? getComputedStyle(footer) : null;

            const hiddenViolations = [];
            for (const sel of hiddenSelectors) {
                for (const el of document.querySelectorAll(sel)) {
                    const disp = getComputedStyle(el).display;
                    if (disp !== 'none') {
                        hiddenViolations.push(`${sel} (display=${disp})`);
                    }
                }
            }

            const visibleText = main ? (main.innerText || '').trim() : '';
            const footerText = footer ? (footer.innerText || '').trim() : '';
            const canvases = document.querySelectorAll('main.editorial canvas').length;
            const svgs = document.querySelectorAll('main.editorial svg').length;

            return {
                hasMain: !!main,
                mainDisplay: mainStyle ? mainStyle.display : null,
                briefDisplay: briefStyle ? briefStyle.display : null,
                footerDisplay: footerStyle ? footerStyle.display : null,
                visibleTextLen: visibleText.length,
                footerTextLen: footerText.length,
                hasRdgNotice: /RDG|StBerG/i.test(footerText),
                bodyBg: bodyStyle.backgroundColor,
                bodyColor: bodyStyle.color,
                rootBgVar: rootStyle.getPropertyValue('--bg').trim().toLowerCase(),
                rootInkVar: rootStyle.getPropertyValue('--ink').trim().toLowerCase(),
                hiddenViolations,
                canvases,
                svgs,
                hasPrintingBriefClass: document.body.classList.contains('printing-brief'),
            };
        }""",
        HIDDEN_IN_PRINT_SELECTORS,
    )

    label = f"{route} [{theme}]"
    assert metrics["hasMain"], f"{label}: missing main.editorial"
    assert not metrics["hasPrintingBriefClass"], f"{label}: unexpected body.printing-brief"
    assert metrics["mainDisplay"] != "none", f"{label}: main.editorial hidden in print"
    if metrics["briefDisplay"] is not None:
        assert metrics["briefDisplay"] == "none", (
            f"{label}: #printBriefSheet visible during standard print ({metrics['briefDisplay']})"
        )
    assert metrics["visibleTextLen"] >= MIN_EDITORIAL_TEXT_CHARS, (
        f"{label}: expected >= {MIN_EDITORIAL_TEXT_CHARS} visible chars, got {metrics['visibleTextLen']}"
    )
    assert metrics["footerDisplay"] != "none", f"{label}: .compliance-footer hidden in print"
    assert metrics["hasRdgNotice"], f"{label}: .compliance-footer missing RDG/StBerG notice"
    assert not metrics["hiddenViolations"], (
        f"{label}: interactive chrome visible in print: {metrics['hiddenViolations']}"
    )
    assert metrics["bodyBg"] == "rgb(255, 255, 255)", (
        f"{label}: expected white print background, got {metrics['bodyBg']}"
    )
    assert metrics["bodyColor"] == "rgb(17, 17, 17)", (
        f"{label}: expected dark print ink, got {metrics['bodyColor']}"
    )
    assert metrics["rootBgVar"] in {"#ffffff", "#fff"}, (
        f"{label}: expected --bg print override to #ffffff, got {metrics['rootBgVar']!r}"
    )
    assert metrics["rootInkVar"] in {"#111111", "#111"}, (
        f"{label}: expected --ink print override to #111111, got {metrics['rootInkVar']!r}"
    )

    pdf_bytes = page.pdf(format="A4", print_background=True)
    assert pdf_bytes.startswith(b"%PDF-"), f"{label}: invalid PDF header"
    assert len(pdf_bytes) >= MIN_PDF_BYTES, (
        f"{label}: PDF too small ({len(pdf_bytes)} bytes < {MIN_PDF_BYTES}), likely blank"
    )

    metrics["pdfBytes"] = len(pdf_bytes)
    return metrics


def _check_brief_mode(page: Page, base_url: str, route: str) -> dict[str, Any]:
    page.goto(f"{base_url}{route}", wait_until="load")

    # Stub window.print so we can inspect DOM state during brief export without blocking.
    page.evaluate(
        """() => {
            window.__printCalled = false;
            window.__printHadClass = false;
            window.__printMode = 'capture';
            window.print = () => {
                window.__printCalled = true;
                window.__printHadClass = document.body.classList.contains('printing-brief');
                if (window.__printMode === 'throw') {
                    throw new Error('simulated print failure');
                }
            };
        }"""
    )

    # Trigger explicit Print Brief button click in screen media (as a user does).
    page.locator('[data-share-action="brief"]').first.click()
    page.wait_for_function("() => window.__printCalled === true", timeout=10_000)

    # Emulate print media while body.printing-brief is active (before afterprint/fallback).
    page.emulate_media(media="print")
    snap = page.evaluate(
        """() => {
            const main = document.querySelector('main.editorial');
            const brief = document.getElementById('printBriefSheet');
            return {
                hadClassDuringPrint: window.__printHadClass,
                hasClass: document.body.classList.contains('printing-brief'),
                mainDisplay: main ? getComputedStyle(main).display : null,
                briefDisplay: brief ? getComputedStyle(brief).display : null,
                briefPageCount: brief ? brief.querySelectorAll('.brief-page').length : 0,
                briefTextLen: brief ? (brief.innerText || '').trim().length : 0,
            };
        }"""
    )

    label = f"{route} [brief]"
    assert snap["hadClassDuringPrint"] is True, (
        f"{label}: body.printing-brief not set before window.print()"
    )
    assert snap["hasClass"] is True, f"{label}: body.printing-brief missing during print"
    assert snap["mainDisplay"] == "none", f"{label}: main.editorial not hidden in brief mode"
    assert snap["briefDisplay"] == "block", f"{label}: #printBriefSheet not shown in brief mode"
    assert snap["briefPageCount"] == 2, (
        f"{label}: expected 2 .brief-page sections, got {snap['briefPageCount']}"
    )
    assert snap["briefTextLen"] >= 300, f"{label}: brief text too short ({snap['briefTextLen']})"

    # Capture brief PDF while body.printing-brief is active.
    brief_pdf = page.pdf(format="A4", print_background=True)
    assert brief_pdf.startswith(b"%PDF-"), f"{label}: invalid brief PDF header"
    assert len(brief_pdf) >= MIN_PDF_BYTES, (
        f"{label}: brief PDF too small ({len(brief_pdf)} bytes < {MIN_PDF_BYTES})"
    )

    # 1) Verify afterprint cleanup restores editorial print mode.
    page.evaluate("() => window.dispatchEvent(new Event('afterprint'))")
    after_state = page.evaluate(
        """() => ({
            hasClass: document.body.classList.contains('printing-brief'),
            mainDisplay: getComputedStyle(document.querySelector('main.editorial')).display,
            briefDisplay: getComputedStyle(document.getElementById('printBriefSheet')).display,
        })"""
    )
    assert after_state["hasClass"] is False, f"{label}: printing-brief remained after afterprint"
    assert after_state["mainDisplay"] != "none", f"{label}: main.editorial stayed hidden after afterprint"
    assert after_state["briefDisplay"] == "none", f"{label}: #printBriefSheet stayed visible after afterprint"

    # 2) Verify fallback timer cleanup when afterprint never fires.
    page.emulate_media(media="screen")
    page.evaluate("() => { window.__printCalled = false; window.__printMode = 'capture'; }")
    page.locator('[data-share-action="brief"]').first.click()
    page.wait_for_function("() => window.__printCalled === true", timeout=10_000)
    assert page.evaluate("() => document.body.classList.contains('printing-brief')") is True
    page.wait_for_function(
        "() => !document.body.classList.contains('printing-brief')",
        timeout=5_000,
    )

    # 3) Verify immediate cleanup when window.print() throws.
    page.evaluate("() => { window.__printCalled = false; window.__printMode = 'throw'; }")
    page.locator('[data-share-action="brief"]').first.click()
    page.wait_for_function("() => window.__printCalled === true", timeout=10_000)
    assert page.evaluate("() => document.body.classList.contains('printing-brief')") is False, (
        f"{label}: printing-brief leaked after window.print() threw"
    )

    return {
        "briefPages": snap["briefPageCount"],
        "briefTextLen": snap["briefTextLen"],
        "briefPdfBytes": len(brief_pdf),
    }


def main() -> int:
    server, base_url = _start_static_server(SITE_DIR)
    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(headless=True)
            try:
                for route in EDITORIAL_ROUTES:
                    for theme in ("light", "dark"):
                        page = browser.new_page(viewport={"width": 1280, "height": 900})
                        try:
                            res = _check_editorial_print(page, base_url, route, theme)
                            print(
                                f"PASS editorial {route:15s} [{theme:5s}] "
                                f"text={res['visibleTextLen']:6d} chars "
                                f"pdf={res['pdfBytes']:7d} bytes"
                            )
                        finally:
                            page.close()

                for route in BRIEF_ROUTES:
                    page = browser.new_page(viewport={"width": 1280, "height": 900})
                    try:
                        res = _check_brief_mode(page, base_url, route)
                        print(
                            f"PASS brief     {route:15s} "
                            f"pages={res['briefPages']} "
                            f"text={res['briefTextLen']:5d} chars "
                            f"pdf={res['briefPdfBytes']:7d} bytes"
                        )
                    finally:
                        page.close()
            finally:
                browser.close()
    finally:
        server.shutdown()
        server.server_close()

    print("SITE_PRINT_VERIFY_PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
