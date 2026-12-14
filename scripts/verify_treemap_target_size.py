#!/usr/bin/env python3
"""Verify WCAG 2.2 SC 2.5.8 equivalent >=24x24 CSS px controls in all_laws_coverage_treemap.html.

Checks:
1. Inline <script> SHA-256 matches the CSP meta tag (air-gapped, connect-src 'none').
2. Toolbar controls (#statute-select, #statute-dir-toggle) are visible and >=24x24 CSS px
   at both desktop (1280x800) and mobile (320x568) viewports.
3. Expanding #statute-dir-toggle exposes a visible >=24x24 CSS px <button class="dir-btn">
   (and <option> in #statute-select) for every single statute in DATA across ALL, L0, L1, L2.
4. Activating directory buttons and changing #statute-select updates #inspector and highlights
   the matching tile in #treemap-svg; switching views clears stale highlights.
5. Zero console/page/CSP errors, zero external network requests, and <=320px scrollWidth
   at 320x568 with the directory both collapsed and expanded.
"""
from __future__ import annotations

import base64
import hashlib
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
TREEMAP_PATH = ROOT / "site" / "explorers" / "all_laws_coverage_treemap.html"
MIN_TARGET_PX = 24.0


def verify_csp_hash(html_text: str) -> str:
    m_script = re.search(r"<script>(.*?)</script>", html_text, re.S)
    if not m_script:
        raise AssertionError("Inline <script> block not found")
    expected_digest = base64.b64encode(
        hashlib.sha256(m_script.group(1).encode("utf-8")).digest()
    ).decode("ascii")
    m_csp = re.search(
        r'<meta\s+http-equiv="Content-Security-Policy"\s+content="([^"]+)"',
        html_text,
        re.IGNORECASE,
    )
    if not m_csp:
        raise AssertionError("CSP meta tag not found")
    csp = m_csp.group(1)
    for directive in ("default-src 'none'", "connect-src 'none'", f"'sha256-{expected_digest}'"):
        if directive not in csp:
            raise AssertionError(f"CSP missing expected token {directive!r}; got: {csp}")
    return expected_digest


def extract_data(html_text: str) -> dict[str, list[dict]]:
    m = re.search(r"const DATA = (\{.*?\});", html_text)
    if not m:
        raise AssertionError("Embedded DATA object not found")
    return json.loads(m.group(1))


def run_playwright_checks(data: dict[str, list[dict]]) -> None:
    from playwright.sync_api import sync_playwright

    expected_by_view = {
        "ALL": data["L0"] + data["L1"] + data["L2"],
        "L0": data["L0"],
        "L1": data["L1"],
        "L2": data["L2"],
    }

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        try:
            # 1. Desktop 1280x800 full interactive & target-size check
            page = browser.new_page(viewport={"width": 1280, "height": 800})
            errors: list[str] = []
            external_requests: list[str] = []

            page.on("pageerror", lambda err: errors.append(f"pageerror: {err}"))
            page.on(
                "console",
                lambda msg: errors.append(f"console.{msg.type}: {msg.text}")
                if msg.type == "error"
                else None,
            )
            page.on(
                "request",
                lambda req: external_requests.append(req.url)
                if req.url.startswith(("http://", "https://"))
                else None,
            )

            page.goto(TREEMAP_PATH.as_uri(), wait_until="load")
            page.wait_for_timeout(300)

            if errors:
                raise AssertionError(f"Console/page errors on load: {errors}")
            if external_requests:
                raise AssertionError(f"External requests detected: {external_requests}")

            # Verify toolbar controls size & initial disclosure state
            toolbar_metrics = page.evaluate("""() => {
                const sel = document.getElementById('statute-select');
                const tog = document.getElementById('statute-dir-toggle');
                const panel = document.getElementById('statute-directory');
                const sr = sel.getBoundingClientRect();
                const tr = tog.getBoundingClientRect();
                return {
                    select: { w: sr.width, h: sr.height },
                    toggle: { w: tr.width, h: tr.height, expanded: tog.getAttribute('aria-expanded'), controls: tog.getAttribute('aria-controls') },
                    panelHidden: panel.hidden,
                };
            }""")
            assert toolbar_metrics["select"]["w"] >= MIN_TARGET_PX and toolbar_metrics["select"]["h"] >= MIN_TARGET_PX, (
                f"#statute-select below 24x24: {toolbar_metrics['select']}"
            )
            assert toolbar_metrics["toggle"]["w"] >= MIN_TARGET_PX and toolbar_metrics["toggle"]["h"] >= MIN_TARGET_PX, (
                f"#statute-dir-toggle below 24x24: {toolbar_metrics['toggle']}"
            )
            assert toolbar_metrics["toggle"]["expanded"] == "false", toolbar_metrics
            assert toolbar_metrics["toggle"]["controls"] == "statute-directory", toolbar_metrics
            assert toolbar_metrics["panelHidden"] is True, toolbar_metrics

            # Expand directory
            page.click("#statute-dir-toggle")
            assert page.get_attribute("#statute-dir-toggle", "aria-expanded") == "true"
            assert page.is_visible("#statute-directory")

            # Verify every statute in every view has >=24x24 equivalent button and <select> option
            for view, items in expected_by_view.items():
                page.click(f'button.flt[data-view="{view}"]')
                expected_ids = {it["id"] for it in items}

                check = page.evaluate("""() => {
                    const btns = Array.from(document.querySelectorAll('#statute-dir-list button.dir-btn'));
                    const opts = Array.from(document.querySelectorAll('#statute-select option')).filter(o => o.value);
                    const btnInfo = btns.map(b => {
                        const r = b.getBoundingClientRect();
                        return { id: b.getAttribute('data-statute-id'), w: r.width, h: r.height };
                    });
                    const optIds = opts.map(o => o.value);
                    const selectedTiles = document.querySelectorAll('rect.tile-rect.tile-selected').length;
                    const listStyle = getComputedStyle(document.getElementById('statute-dir-list'));
                    return {
                        btnInfo,
                        optIds,
                        selectedTiles,
                        gap: parseFloat(listStyle.rowGap || listStyle.gap || '0'),
                    };
                }""")

                btn_ids = {b["id"] for b in check["btnInfo"]}
                opt_ids = set(check["optIds"])
                assert btn_ids == expected_ids, (
                    f"View {view}: directory buttons mismatch (got {len(btn_ids)}, expected {len(expected_ids)})"
                )
                assert opt_ids == expected_ids, (
                    f"View {view}: select options mismatch (got {len(opt_ids)}, expected {len(expected_ids)})"
                )
                assert check["selectedTiles"] == 0, f"View {view}: stale tile highlight not cleared"
                assert check["gap"] >= 6.0, f"View {view}: directory button gap {check['gap']} < 6px"

                undersized = [
                    b for b in check["btnInfo"] if b["w"] < MIN_TARGET_PX or b["h"] < MIN_TARGET_PX
                ]
                assert not undersized, f"View {view}: undersized directory buttons: {undersized[:5]}"

            # Switch back to ALL and test clicking an undersized tile's directory button (SolzG)
            page.click('button.flt[data-view="ALL"]')
            page.click('button.dir-btn[data-statute-id="solzg_1995"]')
            insp_text = page.inner_text("#inspector")
            assert "SolzG" in insp_text, f"#inspector did not update for SolzG: {insp_text}"
            assert page.eval_on_selector("#statute-select", "el => el.value") == "solzg_1995"
            assert page.get_attribute('button.dir-btn[data-statute-id="solzg_1995"]', "aria-pressed") == "true"
            assert page.locator('rect.tile-rect.tile-selected[data-tile-id="solzg_1995"]').count() == 1

            # Test selecting via #statute-select dropdown (another undersized statute: BRKG)
            page.select_option("#statute-select", "brkg_2005")
            insp_text = page.inner_text("#inspector")
            assert "BRKG" in insp_text, f"#inspector did not update for BRKG: {insp_text}"
            assert page.get_attribute('button.dir-btn[data-statute-id="brkg_2005"]', "aria-pressed") == "true"
            assert page.get_attribute('button.dir-btn[data-statute-id="solzg_1995"]', "aria-pressed") == "false"
            assert page.locator('rect.tile-rect.tile-selected[data-tile-id="brkg_2005"]').count() == 1

            # Switching to L0 clears stale L1 selection
            page.click('button.flt[data-view="L0"]')
            assert page.locator("rect.tile-rect.tile-selected").count() == 0
            assert page.eval_on_selector("#statute-select", "el => el.value") == ""

            # Collapse directory and verify disclosure state
            page.click("#statute-dir-toggle")
            assert page.get_attribute("#statute-dir-toggle", "aria-expanded") == "false"
            assert not page.is_visible("#statute-directory")

            if errors:
                raise AssertionError(f"Runtime console/page errors: {errors}")
            page.close()

            # 2. Narrow 320x568 viewport reflow & target-size check (collapsed + expanded)
            mobile = browser.new_page(viewport={"width": 320, "height": 568})
            mobile.goto(TREEMAP_PATH.as_uri(), wait_until="load")
            mobile.wait_for_timeout(300)

            collapsed_w = int(mobile.evaluate("document.documentElement.scrollWidth"))
            assert collapsed_w <= 320, f"320px overflow when collapsed: scrollWidth={collapsed_w}"

            mobile.click("#statute-dir-toggle")
            mobile.wait_for_timeout(150)
            expanded_w = int(mobile.evaluate("document.documentElement.scrollWidth"))
            assert expanded_w <= 320, f"320px overflow when expanded: scrollWidth={expanded_w}"

            mobile_undersized = mobile.evaluate("""() => {
                const els = [
                    document.getElementById('statute-select'),
                    document.getElementById('statute-dir-toggle'),
                    ...document.querySelectorAll('#statute-dir-list button.dir-btn'),
                ];
                return els
                    .map(el => {
                        const r = el.getBoundingClientRect();
                        return { id: el.id || el.getAttribute('data-statute-id'), w: r.width, h: r.height };
                    })
                    .filter(x => x.w < 24 || x.h < 24);
            }""")
            assert not mobile_undersized, f"320px undersized controls: {mobile_undersized[:5]}"
            mobile.close()
        finally:
            browser.close()


def main() -> int:
    html_text = TREEMAP_PATH.read_text(encoding="utf-8")
    digest = verify_csp_hash(html_text)
    data = extract_data(html_text)
    run_playwright_checks(data)
    total = len(data["L0"]) + len(data["L1"]) + len(data["L2"])
    print(
        f"TREEMAP_TARGET_SIZE_VERIFY_PASS total={total} "
        f"(L0={len(data['L0'])}, L1={len(data['L1'])}, L2={len(data['L2'])}) "
        f"min_px>=24 csp_sha256={digest}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
