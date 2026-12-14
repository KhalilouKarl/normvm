#!/usr/bin/env python3
"""Verify canonical inline reflow CSS parity, air-gapped CSP, and <=320px scrollWidth across all explorers."""
from __future__ import annotations

import base64
import hashlib
import json
import os
import pathlib
import re
import shutil
import socket
import struct
import subprocess
import sys
import tempfile
import time
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
EXPLORERS_DIR = ROOT / "site" / "explorers"
EXPLORER_FILES = [
    "pflichtenkollision_de_explorer.html",
    "corporate_deal_de_explorer.html",
    "all_laws_coverage_treemap.html",
    "sgb2_reform_2026_sidecar.html",
]
TABLE_SCROLL_FILES = [
    "pflichtenkollision_de_explorer.html",
    "corporate_deal_de_explorer.html",
    "sgb2_reform_2026_sidecar.html",
]

START_MARKER = "/* BEGIN CANONICAL EXPLORER REFLOW CSS */"
END_MARKER = "/* END CANONICAL EXPLORER REFLOW CSS */"
CONTRAST_START_MARKER = "/* BEGIN CANONICAL EXPLORER CONTRAST CSS */"
CONTRAST_END_MARKER = "/* END CANONICAL EXPLORER CONTRAST CSS */"
VIEWPORT_WIDTH = 320
VIEWPORT_HEIGHT = 568

REQUIRED_CSS_TOKENS = [
    "minmax(0, 1fr)",
    "overflow-wrap: anywhere",
    "word-break: break-word",
    "min-width: 0",
    ".table-scroll",
    ".diff-grid",
    ".share-inp",
    ".fx-sel",
    "max-width: 100%",
    "contain: layout style",
    ".explorer-topbar",
    '[data-theme="light"]',
    '[data-theme="dark"]',
]

PILL_ROLES = ("ok", "warn", "err", "cyan", "indigo")
PAIRED_TEXT_TOKENS = ("readout", "depth-d4", "depth-d3", "dir-toggle-active")
CONTROL_BORDER_SURFACES: dict[str, tuple[str, ...]] = {
    "--control-border-light": ("#ffffff", "#f6f4ef", "#efece5"),
    "--control-border-dark": ("#090e1a", "#101827", "#162033"),
    "--control-border-treemap": ("#ffffff", "#f8fafc"),
}
MIN_TEXT_CONTRAST = 4.5
MIN_LARGE_TEXT_CONTRAST = 3.0
MIN_NON_TEXT_CONTRAST = 3.0

DUAL_THEME_CONTRAST_SELECTORS = [
    ".phase-readout-text",
    ".card-v",
    ".b-d4",
    ".b-d3",
    "button.flt.active",
    "button.dir-toggle.active",
    "button.dir-btn.active",
]
REQUIRED_CONTRAST_SELECTORS_BY_EXPLORER: dict[str, tuple[str, ...]] = {
    "pflichtenkollision_de_explorer.html": (".phase-readout-text",),
    "corporate_deal_de_explorer.html": (".phase-readout-text",),
    "all_laws_coverage_treemap.html": (".card-v", ".b-d4", ".b-d3", "button.flt.active"),
}

CLS_MAX = 0.01
CLS_VIEWPORTS = [
    ("desktop", 1440, 900),
    ("mobile", 390, 844),
]
CLS_OBSERVER_INIT = r"""
window.__cls = 0;
new PerformanceObserver((list) => {
  for (const entry of list.getEntries()) {
    if (!entry.hadRecentInput) {
      window.__cls += entry.value;
    }
  }
}).observe({ type: "layout-shift", buffered: true });
"""


def _hex_to_rgb(hex_color: str) -> tuple[int, int, int]:
    cleaned = hex_color.strip().lstrip("#")
    if len(cleaned) != 6 or not re.fullmatch(r"[0-9a-fA-F]{6}", cleaned):
        raise AssertionError(f"Invalid 6-digit hex color: {hex_color!r}")
    return int(cleaned[0:2], 16), int(cleaned[2:4], 16), int(cleaned[4:6], 16)


def _relative_luminance(hex_color: str) -> float:
    def _channel(val: int) -> float:
        srgb = val / 255.0
        return srgb / 12.92 if srgb <= 0.04045 else ((srgb + 0.055) / 1.055) ** 2.4

    r, g, b = _hex_to_rgb(hex_color)
    return 0.2126 * _channel(r) + 0.7152 * _channel(g) + 0.0722 * _channel(b)


def contrast_ratio(fg_hex: str, bg_hex: str) -> float:
    l1 = _relative_luminance(fg_hex)
    l2 = _relative_luminance(bg_hex)
    hi, lo = max(l1, l2), min(l1, l2)
    return (hi + 0.05) / (lo + 0.05)


def extract_marker_block(
    path: pathlib.Path,
    text: str,
    start_marker: str,
    end_marker: str,
    label: str,
) -> str:
    start_count = text.count(start_marker)
    end_count = text.count(end_marker)
    if start_count != 1 or end_count != 1:
        raise AssertionError(
            f"{path.name}: expected 1 start/end {label} marker pair, "
            f"found start={start_count}, end={end_count}"
        )
    start_idx = text.index(start_marker) + len(start_marker)
    end_idx = text.index(end_marker)
    if end_idx <= start_idx:
        raise AssertionError(f"{path.name}: {label} end marker precedes start marker")
    block = text[start_idx:end_idx].strip()
    if not block:
        raise AssertionError(f"{path.name}: {label} block is empty")
    return block


def extract_canonical_block(path: pathlib.Path, text: str) -> str:
    return extract_marker_block(path, text, START_MARKER, END_MARKER, "canonical reflow CSS")


def extract_canonical_contrast_block(path: pathlib.Path, text: str) -> str:
    return extract_marker_block(
        path, text, CONTRAST_START_MARKER, CONTRAST_END_MARKER, "canonical contrast CSS"
    )


def _verify_contrast_tokens(contrast_block: str) -> None:
    tokens = dict(
        re.findall(r"(--[a-z0-9-]+)\s*:\s*(#[0-9a-fA-F]{6})\s*;", contrast_block)
    )
    for theme in ("light", "dark"):
        for role in PILL_ROLES:
            fg_key = f"--pill-{role}-fg-{theme}"
            bg_key = f"--pill-{role}-bg-{theme}"
            if fg_key not in tokens or bg_key not in tokens:
                raise AssertionError(
                    f"Canonical contrast CSS missing required token pair ({fg_key}, {bg_key})"
                )
            ratio = contrast_ratio(tokens[fg_key], tokens[bg_key])
            if ratio < MIN_TEXT_CONTRAST:
                raise AssertionError(
                    f"Canonical contrast token pair {fg_key}={tokens[fg_key]} on "
                    f"{bg_key}={tokens[bg_key]} has contrast {ratio:.2f}:1 < {MIN_TEXT_CONTRAST}:1"
                )
        for prefix in PAIRED_TEXT_TOKENS:
            fg_key = f"--{prefix}-fg-{theme}"
            bg_key = f"--{prefix}-bg-{theme}"
            if fg_key not in tokens or bg_key not in tokens:
                raise AssertionError(
                    f"Canonical contrast CSS missing required token pair ({fg_key}, {bg_key})"
                )
            ratio = contrast_ratio(tokens[fg_key], tokens[bg_key])
            if ratio < MIN_TEXT_CONTRAST:
                raise AssertionError(
                    f"Canonical contrast token pair {fg_key}={tokens[fg_key]} on "
                    f"{bg_key}={tokens[bg_key]} has contrast {ratio:.2f}:1 < {MIN_TEXT_CONTRAST}:1"
                )

    for border_key, surfaces in CONTROL_BORDER_SURFACES.items():
        if border_key not in tokens:
            raise AssertionError(f"Canonical contrast CSS missing required token {border_key}")
        for surface in surfaces:
            ratio = contrast_ratio(tokens[border_key], surface)
            if ratio < MIN_NON_TEXT_CONTRAST:
                raise AssertionError(
                    f"Canonical control border {border_key}={tokens[border_key]} on "
                    f"{surface} has contrast {ratio:.2f}:1 < {MIN_NON_TEXT_CONTRAST}:1"
                )


def _verify_inline_script_csp_hashes(name: str, text: str, csp: str) -> None:
    csp_hashes = re.findall(r"sha256-[A-Za-z0-9+/=]+", csp)
    if not csp_hashes:
        return
    scripts = [
        s for s in re.findall(r"<script(?:\s[^>]*)?>(.*?)</script>", text, re.S) if s != ""
    ]
    computed = [
        "sha256-" + base64.b64encode(hashlib.sha256(s.encode("utf-8")).digest()).decode("ascii")
        for s in scripts
    ]
    if csp_hashes != computed:
        raise AssertionError(
            f"{name}: inline <script> CSP SHA-256 mismatch: csp={csp_hashes} computed={computed}"
        )


def _verify_explorer_svg_contrast(name: str, text: str) -> None:
    if name in ("pflichtenkollision_de_explorer.html", "corporate_deal_de_explorer.html"):
        if 'fill="#090e1a"' not in text or 'fill="#7dd3fc"' not in text:
            raise AssertionError(
                f"{name}: missing #090e1a cliff label backdrop or #7dd3fc cliff label text"
            )
        if contrast_ratio("#f8fafc", "#090e1a") < MIN_TEXT_CONTRAST:
            raise AssertionError(f"{name}: cliff label #f8fafc on #090e1a below {MIN_TEXT_CONTRAST}:1")
        if contrast_ratio("#7dd3fc", "#090e1a") < MIN_TEXT_CONTRAST:
            raise AssertionError(f"{name}: cliff label #7dd3fc on #090e1a below {MIN_TEXT_CONTRAST}:1")
        if re.search(r'inactive\s*:\s*\{[^}]*bd\s*:\s*"#334155"', text) or ': "#334155"' in text:
            raise AssertionError(
                f"{name}: inactive deontic edges/nodes still use low-contrast #334155"
            )
        if contrast_ratio("#64748b", "#070b14") < MIN_NON_TEXT_CONTRAST:
            raise AssertionError(f"{name}: inactive deontic edge #64748b on #070b14 below 3.0:1")

    if name == "all_laws_coverage_treemap.html":
        d3_match = re.search(r"--d3\s*:\s*(#[0-9a-fA-F]{6})\s*;", text)
        if not d3_match:
            raise AssertionError(f"{name}: missing --d3 CSS token")
        d3_hex = d3_match.group(1)
        if contrast_ratio("#ffffff", d3_hex) < MIN_TEXT_CONTRAST:
            raise AssertionError(
                f"{name}: --d3={d3_hex} with #ffffff text fails 4.5:1 ({contrast_ratio('#ffffff', d3_hex):.2f}:1)"
            )
        if f'DEPTH_3_LAYER_A_LEAN_DIFFSAT: "{d3_hex}"' not in text:
            raise AssertionError(f"{name}: JS DEPTH_3_LAYER_A_LEAN_DIFFSAT does not match --d3={d3_hex}")
        if 'fill: darkText ? "#1e293b" : "#ffffff"' not in text:
            raise AssertionError(f"{name}: Depth 3 tile subtitle fill is not #ffffff")

        for theme, expected_fg, surface_bg in (
            ("light", "#ffffff", "#ffffff"),
            ("dark", "#090e1a", "#0f1624"),
        ):
            theme_block = re.search(
                rf':root\[data-theme="{theme}"\]\s*\{{([^}}]+)\}}',
                text,
                re.S,
            )
            if not theme_block:
                raise AssertionError(f'{name}: missing :root[data-theme="{theme}"] token block')
            theme_tokens = dict(
                re.findall(r"(--[a-z0-9-]+)\s*:\s*(#[0-9a-fA-F]{6})\s*;", theme_block.group(1))
            )
            for depth_key in ("--d4", "--d3"):
                if depth_key not in theme_tokens:
                    raise AssertionError(f'{name}: missing {depth_key} in :root[data-theme="{theme}"]')
                depth_hex = theme_tokens[depth_key]
                badge_ratio = contrast_ratio(expected_fg, depth_hex)
                if badge_ratio < MIN_TEXT_CONTRAST:
                    raise AssertionError(
                        f"{name}: {theme} {depth_key}={depth_hex} with {expected_fg} fails "
                        f"{MIN_TEXT_CONTRAST}:1 ({badge_ratio:.2f}:1)"
                    )
                surface_ratio = contrast_ratio(depth_hex, surface_bg)
                if surface_ratio < MIN_TEXT_CONTRAST:
                    raise AssertionError(
                        f"{name}: {theme} {depth_key}={depth_hex} on surface {surface_bg} fails "
                        f"{MIN_TEXT_CONTRAST}:1 ({surface_ratio:.2f}:1)"
                    )

        d1_bar_match = re.search(r"--d1-bar\s*:\s*(#[0-9a-fA-F]{6})\s*;", text)
        if not d1_bar_match:
            raise AssertionError(f"{name}: missing --d1-bar CSS token for Depth 1 stacked bar")
        d1_bar_hex = d1_bar_match.group(1)
        if contrast_ratio(d1_bar_hex, "#f1f5f9") < MIN_NON_TEXT_CONTRAST:
            raise AssertionError(
                f"{name}: --d1-bar={d1_bar_hex} on #f1f5f9 fails 3.0:1 ({contrast_ratio(d1_bar_hex, '#f1f5f9'):.2f}:1)"
            )

        hatch_match = re.search(
            r'<pattern\s+id="manifestHatch"[^>]*>.*?fill="(#[0-9a-fA-F]{6})".*?stroke="(#[0-9a-fA-F]{6})"',
            text,
            re.S,
        )
        if not hatch_match:
            raise AssertionError(f"{name}: missing #manifestHatch fill/stroke colors")
        hatch_bg, hatch_fg = hatch_match.group(1), hatch_match.group(2)
        if contrast_ratio(hatch_fg, hatch_bg) < MIN_NON_TEXT_CONTRAST:
            raise AssertionError(
                f"{name}: #manifestHatch {hatch_fg} on {hatch_bg} fails 3.0:1 "
                f"({contrast_ratio(hatch_fg, hatch_bg):.2f}:1)"
            )


def check_static_invariants() -> None:
    blocks: dict[str, str] = {}
    contrast_blocks: dict[str, str] = {}
    for name in EXPLORER_FILES:
        path = EXPLORERS_DIR / name
        if not path.is_file():
            raise AssertionError(f"Missing explorer file: {path}")
        text = path.read_text(encoding="utf-8")

        # 1. Air-gapped CSP check & inline script SHA-256 verification
        csp_match = re.search(
            r'<meta\s+http-equiv="Content-Security-Policy"\s+content="([^"]+)"',
            text,
            re.IGNORECASE,
        )
        if not csp_match:
            raise AssertionError(f"{name}: missing Content-Security-Policy meta tag")
        csp = csp_match.group(1)
        for directive in ("default-src 'none'", "style-src 'unsafe-inline'", "connect-src 'none'"):
            if directive not in csp:
                raise AssertionError(f"{name}: CSP missing required directive {directive!r}")
        _verify_inline_script_csp_hashes(name, text, csp)

        # 2. Shared explorer chrome script check
        if '<script src="../explorer_chrome.js"></script>' not in text:
            raise AssertionError(f"{name}: missing <script src=\"../explorer_chrome.js\"></script>")

        # 3. Canonical reflow & contrast CSS block extraction
        block = extract_canonical_block(path, text)
        blocks[name] = block
        contrast_blocks[name] = extract_canonical_contrast_block(path, text)

        # 2b. Explorer-specific SVG/chart contrast invariants
        _verify_explorer_svg_contrast(name, text)

        # 3. Accessible .table-scroll wrapper check on WASM explorers
        if name in TABLE_SCROLL_FILES:
            if not re.search(
                r'<div\b[^>]*class="[^"]*\btable-scroll\b[^"]*"[^>]*>',
                text,
            ):
                raise AssertionError(f"{name}: missing .table-scroll wrapper")
            div_match = re.search(
                r'<div\b[^>]*class="[^"]*\btable-scroll\b[^"]*"[^>]*>',
                text,
            )
            assert div_match is not None
            tag = div_match.group(0)
            for attr in ('tabindex="0"', 'role="region"', 'aria-label="'):
                if attr not in tag:
                    raise AssertionError(f"{name}: .table-scroll wrapper missing {attr}")

    # 4. Byte-for-byte parity across all four files (reflow + contrast)
    reference_name = EXPLORER_FILES[0]
    reference_block = blocks[reference_name]
    reference_contrast_block = contrast_blocks[reference_name]
    for name in EXPLORER_FILES[1:]:
        if blocks[name] != reference_block:
            raise AssertionError(
                f"Canonical reflow CSS mismatch between {reference_name} and {name}"
            )
        if contrast_blocks[name] != reference_contrast_block:
            raise AssertionError(
                f"Canonical contrast CSS mismatch between {reference_name} and {name}"
            )

    # 5. Required WCAG tokens & F102 no-overflow-hidden guardrail
    for token in REQUIRED_CSS_TOKENS:
        if token not in reference_block:
            raise AssertionError(f"Canonical reflow CSS block missing required token: {token!r}")
    if re.search(r"overflow-x\s*:\s*hidden", reference_block, re.IGNORECASE):
        raise AssertionError("Canonical reflow CSS must not use overflow-x: hidden (WCAG F102)")

    # 6. WCAG 2.2 AA contrast ratio verification across all canonical token pairs
    _verify_contrast_tokens(reference_contrast_block)


def _evaluate_theme_contrast(page, name: str, theme: str | None) -> None:
    report = page.evaluate(
        """(args) => {
            const { selectors, minNormal, minLarge } = args;
            function parseRgba(str) {
                const m = str && str.match(/rgba?\\(\\s*([\\d.]+),\\s*([\\d.]+),\\s*([\\d.]+)(?:,\\s*([\\d.]+))?\\s*\\)/);
                if (!m) return null;
                return [
                    parseFloat(m[1]),
                    parseFloat(m[2]),
                    parseFloat(m[3]),
                    m[4] === undefined ? 1 : parseFloat(m[4]),
                ];
            }
            function blend(fg, bg) {
                const a = fg[3];
                return [
                    fg[0] * a + bg[0] * (1 - a),
                    fg[1] * a + bg[1] * (1 - a),
                    fg[2] * a + bg[2] * (1 - a),
                    1,
                ];
            }
            function effectiveBg(el) {
                const layers = [];
                let cur = el;
                while (cur && cur.nodeType === 1) {
                    const c = parseRgba(getComputedStyle(cur).backgroundColor);
                    if (c && c[3] > 0) layers.push(c);
                    cur = cur.parentElement;
                }
                let bg = [255, 255, 255, 1];
                for (let i = layers.length - 1; i >= 0; i--) {
                    bg = blend(layers[i], bg);
                }
                return bg;
            }
            function lum(rgb) {
                const f = (v) => {
                    const s = v / 255;
                    return s <= 0.04045 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
                };
                return 0.2126 * f(rgb[0]) + 0.7152 * f(rgb[1]) + 0.0722 * f(rgb[2]);
            }
            function ratio(fg, bg) {
                const l1 = lum(fg);
                const l2 = lum(bg);
                return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
            }
            const counts = {};
            const failures = [];
            for (const sel of selectors) {
                const els = Array.from(document.querySelectorAll(sel));
                let visibleCount = 0;
                for (const el of els) {
                    const cs = getComputedStyle(el);
                    if (cs.display === 'none' || cs.visibility === 'hidden' || parseFloat(cs.opacity) === 0) {
                        continue;
                    }
                    const rect = el.getBoundingClientRect();
                    if (rect.width === 0 || rect.height === 0) continue;
                    visibleCount += 1;
                    const fg = parseRgba(cs.color);
                    if (!fg) continue;
                    const bg = effectiveBg(el);
                    const fgEff = fg[3] < 1 ? blend(fg, bg) : fg;
                    const r = ratio(fgEff, bg);
                    const fs = parseFloat(cs.fontSize) || 16;
                    const fw = parseInt(cs.fontWeight, 10) || 400;
                    const isLarge = fs >= 24 || (fs >= 18.66 && fw >= 700);
                    const required = isLarge ? minLarge : minNormal;
                    if (r < required) {
                        failures.push({
                            selector: sel,
                            text: (el.textContent || '').trim().slice(0, 40),
                            fg: cs.color,
                            bg: `rgb(${Math.round(bg[0])}, ${Math.round(bg[1])}, ${Math.round(bg[2])})`,
                            ratio: Math.round(r * 100) / 100,
                            required,
                        });
                    }
                }
                counts[sel] = visibleCount;
            }
            return { counts, failures };
        }""",
        {
            "selectors": DUAL_THEME_CONTRAST_SELECTORS,
            "minNormal": MIN_TEXT_CONTRAST,
            "minLarge": MIN_LARGE_TEXT_CONTRAST,
        },
    )
    for req_sel in REQUIRED_CONTRAST_SELECTORS_BY_EXPLORER.get(name, ()):
        if report["counts"].get(req_sel, 0) < 1:
            raise AssertionError(
                f"{name} ({theme}): expected at least 1 visible element for {req_sel!r}, got {report['counts']}"
            )
    if report["failures"]:
        raise AssertionError(
            f"{name} ({theme}): computed contrast failures: {report['failures']}"
        )


def _check_with_playwright() -> dict[str, int]:
    from playwright.sync_api import sync_playwright

    widths: dict[str, int] = {}
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        try:
            for name in EXPLORER_FILES:
                path = EXPLORERS_DIR / name
                page = browser.new_page(viewport={"width": VIEWPORT_WIDTH, "height": VIEWPORT_HEIGHT})
                external_requests: list[str] = []

                def on_request(req) -> None:
                    if req.url.startswith(("http://", "https://")):
                        external_requests.append(req.url)

                page.on("request", on_request)
                page.goto(path.as_uri(), wait_until="load")
                page.wait_for_timeout(600)

                if external_requests:
                    raise AssertionError(
                        f"{name}: detected external network requests: {external_requests}"
                    )

                scroll_width = int(page.evaluate("document.documentElement.scrollWidth"))
                if scroll_width > VIEWPORT_WIDTH:
                    raise AssertionError(
                        f"{name}: document.documentElement.scrollWidth={scroll_width} > {VIEWPORT_WIDTH}"
                    )

                if name == "corporate_deal_de_explorer.html":
                    diff_check = page.evaluate("""() => {
                        const boxes = Array.from(document.querySelectorAll('#layer-diff-panel .diff-box'));
                        if (boxes.length < 2) return { ok: true, count: boxes.length };
                        const r0 = boxes[0].getBoundingClientRect();
                        const r1 = boxes[1].getBoundingClientRect();
                        return {
                            ok: r1.top >= r0.bottom - 1 && r0.right <= 320.5 && r1.right <= 320.5,
                            r0: { top: r0.top, bottom: r0.bottom, right: r0.right },
                            r1: { top: r1.top, bottom: r1.bottom, right: r1.right },
                        };
                    }""")
                    if not diff_check.get("ok"):
                        raise AssertionError(f"{name}: #layer-diff-panel did not stack cleanly: {diff_check}")

                if name == "all_laws_coverage_treemap.html":
                    insp = page.evaluate("""() => {
                        const el = document.getElementById('inspector');
                        if (!el) return { ok: false, reason: 'missing #inspector' };
                        const r = el.getBoundingClientRect();
                        return {
                            ok: r.right <= 320.5 && el.scrollWidth <= el.clientWidth + 1,
                            right: r.right,
                            scrollWidth: el.scrollWidth,
                            clientWidth: el.clientWidth,
                        };
                    }""")
                    if not insp.get("ok"):
                        raise AssertionError(f"{name}: #inspector overflowed at 320px: {insp}")

                widths[name] = scroll_width

                # Back-link and theme-toggle presence + persistence check
                chrome_info = page.evaluate("""() => {
                    const nav = document.querySelector('[data-explorer-topbar]');
                    const back = nav ? nav.querySelector('a[href^="../index.html"]') : null;
                    const toggle = nav ? nav.querySelector('[data-explorer-theme-toggle]') : null;
                    const vis = (el) => {
                        if (!el) return false;
                        const r = el.getBoundingClientRect();
                        return r.width > 0 && r.height > 0;
                    };
                    return {
                        hasNav: vis(nav),
                        hasBack: vis(back),
                        backHref: back ? back.getAttribute('href') : null,
                        hasToggle: vis(toggle),
                        initialTheme: document.documentElement.dataset.theme || null,
                        initialPressed: toggle ? toggle.getAttribute('aria-pressed') : null,
                    };
                }""")
                if not chrome_info.get("hasNav") or not chrome_info.get("hasBack"):
                    raise AssertionError(f"{name}: missing visible topbar back-to-showcase link: {chrome_info}")
                if not chrome_info.get("hasToggle") or chrome_info.get("initialPressed") not in ("true", "false"):
                    raise AssertionError(f"{name}: missing visible theme toggle with aria-pressed: {chrome_info}")

                _evaluate_theme_contrast(page, name, chrome_info["initialTheme"])

                page.click("[data-explorer-theme-toggle]")
                page.wait_for_timeout(250)
                after_toggle = page.evaluate("""() => {
                    const toggle = document.querySelector('[data-explorer-theme-toggle]');
                    let stored = null;
                    try { stored = window.localStorage.getItem('normvm_theme'); } catch (_) {}
                    return {
                        theme: document.documentElement.dataset.theme || null,
                        pressed: toggle ? toggle.getAttribute('aria-pressed') : null,
                        stored,
                    };
                }""")
                if after_toggle["theme"] == chrome_info["initialTheme"]:
                    raise AssertionError(f"{name}: theme toggle did not change data-theme: {after_toggle}")
                if after_toggle["pressed"] == chrome_info["initialPressed"]:
                    raise AssertionError(f"{name}: theme toggle did not update aria-pressed: {after_toggle}")
                if after_toggle["stored"] is not None and after_toggle["stored"] != after_toggle["theme"]:
                    raise AssertionError(f"{name}: localStorage normvm_theme mismatch: {after_toggle}")

                _evaluate_theme_contrast(page, name, after_toggle["theme"])

                page.close()

            # Desktop & mobile CLS <= 0.01 and zero SVG label overflow checks
            for vp_name, vp_w, vp_h in CLS_VIEWPORTS:
                for name in EXPLORER_FILES:
                    path = EXPLORERS_DIR / name
                    page = browser.new_page(viewport={"width": vp_w, "height": vp_h})
                    page.add_init_script(CLS_OBSERVER_INIT)
                    console_errors: list[str] = []
                    page.on("console", lambda m: console_errors.append(m.text) if m.type == "error" else None)
                    page.on("pageerror", lambda e: console_errors.append(str(e)))
                    page.goto(path.as_uri(), wait_until="load")
                    page.wait_for_timeout(600)

                    if console_errors:
                        raise AssertionError(
                            f"{name} ({vp_name}): console/page errors: {console_errors}"
                        )

                    cls_val = float(page.evaluate("window.__cls || 0"))
                    if cls_val > CLS_MAX:
                        raise AssertionError(
                            f"{name} ({vp_name} {vp_w}x{vp_h}): CLS={cls_val:.4f} > {CLS_MAX:.2f}"
                        )

                    if vp_name == "desktop" and name == "sgb2_reform_2026_sidecar.html":
                        svg_check = page.evaluate("""() => {
                            const svg = document.getElementById('phase-svg');
                            if (!svg) return { ok: false, reason: 'missing #phase-svg' };
                            const rects = Array.from(svg.querySelectorAll('rect')).map(r => r.getBBox());
                            const texts = Array.from(svg.querySelectorAll('text')).map(t => ({
                                text: t.textContent.trim().replace(/\\s+/g, ' '),
                                box: t.getBBox()
                            }));
                            if (rects.length < 3 || texts.length < 3) {
                                return { ok: false, reason: 'missing corridor rects/texts' };
                            }
                            const overflows = [];
                            for (let i = 0; i < 3; i++) {
                                const r = rects[i];
                                const tb = texts[i].box;
                                if (tb.x < r.x - 0.5 || (tb.x + tb.width) > (r.x + r.width) + 0.5) {
                                    overflows.push({
                                        index: i,
                                        text: texts[i].text,
                                        textRange: [tb.x, tb.x + tb.width],
                                        rectRange: [r.x, r.x + r.width],
                                    });
                                }
                            }
                            return { ok: overflows.length === 0, overflows };
                        }""")
                        if not svg_check.get("ok"):
                            raise AssertionError(f"{name}: SVG label overflow detected: {svg_check}")

                    if vp_name == "desktop" and name == "all_laws_coverage_treemap.html":
                        tm_check = page.evaluate("""() => {
                            const frames = Array.from(document.querySelectorAll('[data-group-frame]'));
                            if (!frames.length) return { ok: false, reason: 'missing [data-group-frame]' };
                            const overflows = [];
                            for (const f of frames) {
                                const key = f.getAttribute('data-group-frame');
                                const t = document.querySelector(`[data-group-title="${key}"]`);
                                if (!t) {
                                    overflows.push({ key, reason: 'missing title' });
                                    continue;
                                }
                                const fb = f.getBBox();
                                const tb = t.getBBox();
                                if (tb.x < fb.x - 0.5 || (tb.x + tb.width) > (fb.x + fb.width) + 0.5) {
                                    overflows.push({
                                        key,
                                        text: t.textContent,
                                        textRange: [tb.x, tb.x + tb.width],
                                        frameRange: [fb.x, fb.x + fb.width],
                                    });
                                }
                            }
                            return { ok: overflows.length === 0, overflows };
                        }""")
                        if not tm_check.get("ok"):
                            raise AssertionError(f"{name}: Treemap SVG header overflow detected: {tm_check}")

                    page.close()
        finally:
            browser.close()
    return widths


class _CdpSession:
    """Minimal stdlib RFC6455 WebSocket client for Chrome DevTools Protocol."""

    def __init__(self, ws_url: str) -> None:
        m = re.match(r"^ws://([^:/]+):(\d+)(/.*)$", ws_url)
        if not m:
            raise RuntimeError(f"Unsupported CDP WebSocket URL: {ws_url}")
        host, port_s, path = m.groups()
        self.sock = socket.create_connection((host, int(port_s)), timeout=15)
        self._next_id = 1
        key = base64.b64encode(os.urandom(16)).decode("ascii")
        handshake = (
            f"GET {path} HTTP/1.1\r\n"
            f"Host: {host}:{port_s}\r\n"
            f"Upgrade: websocket\r\n"
            f"Connection: Upgrade\r\n"
            f"Sec-WebSocket-Key: {key}\r\n"
            f"Sec-WebSocket-Version: 13\r\n\r\n"
        )
        self.sock.sendall(handshake.encode("ascii"))
        resp = b""
        while b"\r\n\r\n" not in resp:
            chunk = self.sock.recv(4096)
            if not chunk:
                raise RuntimeError("CDP WebSocket handshake closed")
            resp += chunk
        if b"101 " not in resp.split(b"\r\n", 1)[0]:
            raise RuntimeError(f"CDP WebSocket handshake failed: {resp[:200]!r}")

    def _send_text(self, payload: str) -> None:
        data = payload.encode("utf-8")
        mask = os.urandom(4)
        header = bytearray([0x81])
        n = len(data)
        if n < 126:
            header.append(0x80 | n)
        elif n < 65536:
            header.append(0x80 | 126)
            header.extend(struct.pack("!H", n))
        else:
            header.append(0x80 | 127)
            header.extend(struct.pack("!Q", n))
        header.extend(mask)
        masked = bytes(b ^ mask[i % 4] for i, b in enumerate(data))
        self.sock.sendall(bytes(header) + masked)

    def _recv_exact(self, n: int) -> bytes:
        buf = bytearray()
        while len(buf) < n:
            chunk = self.sock.recv(n - len(buf))
            if not chunk:
                raise RuntimeError("CDP WebSocket closed unexpectedly")
            buf.extend(chunk)
        return bytes(buf)

    def _recv_text(self) -> str:
        while True:
            b1, b2 = self._recv_exact(2)
            opcode = b1 & 0x0F
            length = b2 & 0x7F
            if length == 126:
                length = struct.unpack("!H", self._recv_exact(2))[0]
            elif length == 127:
                length = struct.unpack("!Q", self._recv_exact(8))[0]
            payload = self._recv_exact(length)
            if opcode == 0x8:
                raise RuntimeError("CDP WebSocket closed by server")
            if opcode == 0x1:
                return payload.decode("utf-8")

    def call(self, method: str, params: dict | None = None) -> dict:
        req_id = self._next_id
        self._next_id += 1
        msg: dict = {"id": req_id, "method": method}
        if params is not None:
            msg["params"] = params
        self._send_text(json.dumps(msg))
        while True:
            raw = json.loads(self._recv_text())
            if raw.get("id") == req_id:
                return raw

    def close(self) -> None:
        self.sock.close()


def _check_with_chrome_cdp() -> dict[str, int]:
    chrome_bin = (
        shutil.which("google-chrome")
        or shutil.which("chromium")
        or shutil.which("chromium-browser")
    )
    if not chrome_bin:
        raise RuntimeError("Neither Playwright nor google-chrome/chromium found in PATH")

    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        port = s.getsockname()[1]

    widths: dict[str, int] = {}
    with tempfile.TemporaryDirectory(prefix="normvm-reflow-chrome-") as user_data:
        proc = subprocess.Popen(
            [
                chrome_bin,
                "--headless=new",
                "--no-sandbox",
                "--disable-gpu",
                f"--remote-debugging-port={port}",
                f"--user-data-dir={user_data}",
                f"--window-size={VIEWPORT_WIDTH},{VIEWPORT_HEIGHT}",
                "about:blank",
            ],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        try:
            ws_url = None
            deadline = time.time() + 15.0
            while time.time() < deadline:
                try:
                    with urllib.request.urlopen(f"http://127.0.0.1:{port}/json", timeout=1) as r:
                        targets = json.loads(r.read().decode("utf-8"))
                        for t in targets:
                            if t.get("type") == "page" and t.get("webSocketDebuggerUrl"):
                                ws_url = t["webSocketDebuggerUrl"]
                                break
                        if ws_url:
                            break
                except Exception:
                    time.sleep(0.2)
            if not ws_url:
                raise RuntimeError("Timed out waiting for Chrome DevTools Protocol target")

            session = _CdpSession(ws_url)
            try:
                session.call(
                    "Emulation.setDeviceMetricsOverride",
                    {
                        "width": VIEWPORT_WIDTH,
                        "height": VIEWPORT_HEIGHT,
                        "deviceScaleFactor": 1,
                        "mobile": False,
                    },
                )
                for name in EXPLORER_FILES:
                    path = EXPLORERS_DIR / name
                    session.call("Page.navigate", {"url": path.as_uri()})
                    time.sleep(0.8)
                    res = session.call(
                        "Runtime.evaluate",
                        {
                            "expression": "document.documentElement.scrollWidth",
                            "returnByValue": True,
                        },
                    )
                    scroll_width = int(res["result"]["result"]["value"])
                    if scroll_width > VIEWPORT_WIDTH:
                        raise AssertionError(
                            f"{name}: document.documentElement.scrollWidth={scroll_width} > {VIEWPORT_WIDTH}"
                        )
                    widths[name] = scroll_width
            finally:
                session.close()
        finally:
            proc.terminate()
            try:
                proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                proc.kill()
    return widths


def check_headless_reflow() -> dict[str, int]:
    try:
        import playwright  # noqa: F401
    except ImportError:
        return _check_with_chrome_cdp()
    return _check_with_playwright()


def main() -> int:
    check_static_invariants()
    widths = check_headless_reflow()
    summary = " ".join(f"{name}={w}px" for name, w in widths.items())
    print(f"EXPLORER_REFLOW_VERIFY_PASS viewport={VIEWPORT_WIDTH}x{VIEWPORT_HEIGHT} {summary}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"EXPLORER_REFLOW_VERIFY_FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
