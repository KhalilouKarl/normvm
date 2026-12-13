#!/usr/bin/env python3
"""Reproducible Showcase payload, lazy-loading, CSP, and file:// offline audit."""
from __future__ import annotations

import http.server
import json
import os
import pathlib
import re
import socketserver
import sys
import threading
from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE_DIR = ROOT / "site"
DATA_DIR = SITE_DIR / "data"

# Initial boot ceiling including shared UI/a11y scripts (dialog_manager, a11y_helpers, a11y_viz, nav)
# alongside German edition parity, retaining ~88% initial-load reduction vs. unsplit ~4.2 MB data.
MAX_INITIAL_BYTES = 500_000
MAX_INITIAL_REQUESTS = 9

LAZY_JS_CHUNKS = (
    "bigint_evaluators.js",
    "ctrl_progress.js",
    "ctrl_defects.js",
    "ctrl_cliffs.js",
    "ctrl_dilemmas.js",
    "ctrl_corpus.js",
    "ctrl_architecture.js",
)


def audit_static() -> None:
    print("==> [1/6] Static bundle & dead-key audit")
    for html_rel in ("index.html", "de/index.html"):
        html = (SITE_DIR / html_rel).read_text(encoding="utf-8")
        for forbidden in ("forensics_v2.js", "progress_atlas.js", "leaderboard.js"):
            assert forbidden not in html, f"{html_rel} still references {forbidden} synchronously"

    for js_rel in ("app.js", "share_engine.js", "i18n_en.js", "i18n_de.js", *LAZY_JS_CHUNKS):
        src = (SITE_DIR / js_rel).read_text(encoding="utf-8")
        assert not re.search(r"\bfetch\s*\(", src), f"{js_rel} uses forbidden fetch()"
        assert "XMLHttpRequest" not in src, f"{js_rel} uses forbidden XMLHttpRequest"

    # Verify showcase_data.js pruned dead keys
    sd_txt = (DATA_DIR / "showcase_data.js").read_text(encoding="utf-8")
    for dead_key in (
        '"schema_version":', '"morphisms_total":', '"shockwave":', '"tidbits":',
        '"switcher":', '"remainder":', '"last_year":', '"stale_eur":', '"in_cites":',
    ):
        assert dead_key not in sd_txt, f"Dead key {dead_key} reappeared in showcase_data.js"

    # Verify forensics_core.js pruned dead keys and retained decade_series keys
    fc_txt = (DATA_DIR / "forensics_core.js").read_text(encoding="utf-8")
    for dead_key in (
        '"erbstg_curve":', '"cpi_note":', '"generated_utc":', '"last_mod_year":',
        '"s0_cents":', '"vsop_cents":', '"karlsruhe_cemetery":',
        '"stealth_inflation":', '"readability_beeswarm":', '"bundestag_prs":',
    ):
        assert dead_key not in fc_txt, f"Dead key {dead_key} reappeared in forensics_core.js"
    for keep_key in ('"avg_words_per_sentence"', '"exception_per_10k"', '"cites_per_10k"'):
        assert keep_key in fc_txt, f"Required decade_series key {keep_key} missing from forensics_core.js"
    fc_m = re.search(r"window\.NORMVM_FORENSICS=Object\.assign\(window\.NORMVM_FORENSICS\|\|\{\},(\{.*\})\);\n", fc_txt)
    assert fc_m, "Could not parse forensics_core.js payload"
    fc_obj = json.loads(fc_m.group(1))
    assert all("sonstige" not in row for row in fc_obj["era_scorecard"]), "era_scorecard[].sonstige reappeared"

    # Verify forensics_graph.js compact_6153 shape
    fg_txt = (DATA_DIR / "forensics_graph.js").read_text(encoding="utf-8")
    assert '"cols":' not in fg_txt, "compact_6153.cols reappeared in forensics_graph.js"
    m = re.search(r"window\.NORMVM_FORENSICS=Object\.assign\(window\.NORMVM_FORENSICS\|\|\{\},(\{.*\})\);", fg_txt)
    assert m, "Could not parse forensics_graph.js payload"
    fg_obj = json.loads(m.group(1))
    rows = fg_obj["compact_6153"]["rows"]
    assert len(rows) == 6153, f"Expected 6153 rows, got {len(rows)}"
    assert all(len(r) == 8 for r in rows), "Not all compact_6153.rows have 8 retained columns"

    # Verify forensics_dna.js monsters pruning
    fd_txt = (DATA_DIR / "forensics_dna.js").read_text(encoding="utf-8")
    m = re.search(r"window\.NORMVM_FORENSICS=Object\.assign\(window\.NORMVM_FORENSICS\|\|\{\},(\{.*\})\);", fd_txt)
    assert m, "Could not parse forensics_dna.js payload"
    fd_obj = json.loads(m.group(1))
    for slug, entry in fd_obj["dna_barcodes"].items():
        assert len(entry.get("monsters", [])) <= 1, f"dna_barcodes[{slug}].monsters not pruned"

    print("  STATIC_AUDIT_PASS")


def start_server(csp_header: str | None = None):
    class Handler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=str(SITE_DIR), **kwargs)

        def end_headers(self):
            if csp_header:
                self.send_header("Content-Security-Policy", csp_header)
            super().end_headers()

        def log_message(self, format, *args):
            pass

    httpd = socketserver.TCPServer(("127.0.0.1", 0), Handler)
    port = httpd.server_address[1]
    t = threading.Thread(target=httpd.serve_forever, daemon=True)
    t.start()
    return httpd, port


def audit_browser() -> None:
    csp = "default-src 'self' 'unsafe-inline' data: blob:; connect-src 'none';"
    httpd, port = start_server(csp_header=csp)
    base_url = f"http://127.0.0.1:{port}"

    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(headless=True)

            # 2. Initial load + CSP + Scroll hydration
            print("==> [2/6] Initial 1440x900 load & CSP connect-src 'none' audit")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            reqs: list[tuple[str, int, int, str]] = []
            errors: list[str] = []

            def on_resp(r):
                reqs.append((r.url, r.status, len(r.body()) if r.ok else 0, r.request.resource_type))

            page.on("response", on_resp)
            page.on("console", lambda m: errors.append(f"console.{m.type}: {m.text}") if m.type == "error" else None)
            page.on("pageerror", lambda e: errors.append(f"pageerror: {e}"))

            page.goto(f"{base_url}/index.html", wait_until="networkidle")
            page.wait_for_timeout(400)

            init_reqs = list(reqs)
            init_total = sum(b for _, _, b, _ in init_reqs)
            print(f"  Initial requests: {len(init_reqs)}, total = {init_total:,} B ({init_total / 1024:.2f} KB)")
            for url, st, b, rtype in init_reqs:
                print(f"    [{st}] {b:10,d} B  ({rtype}) {url}")

            assert len(init_reqs) <= MAX_INITIAL_REQUESTS, f"Expected <= {MAX_INITIAL_REQUESTS} initial requests, got {len(init_reqs)}"
            assert init_total <= MAX_INITIAL_BYTES, f"Initial transfer {init_total} B exceeds {MAX_INITIAL_BYTES} B"
            for url, _, _, rtype in init_reqs:
                assert rtype not in ("fetch", "xhr"), f"Forbidden {rtype} request: {url}"
                for chunk in (
                    "forensics_v2.js", "forensics_core.js", "forensics_graph.js", "forensics_dna.js",
                    "progress_atlas.js", "leaderboard.js", "i18n_de.js", *LAZY_JS_CHUNKS,
                ):
                    assert chunk not in url, f"Lazy chunk {chunk} loaded prematurely on initial load"
            assert not errors, f"Initial load errors: {errors}"

            # 3. Scroll through all sections and verify each chunk loads at most once
            print("==> [3/6] Scroll hydration audit (#progress -> #architecture)")
            for sec_id in ("progress", "leaderboardStage", "progressLedgerStage", "defects", "cliffs", "dilemmas", "corpus", "architecture"):
                page.evaluate(f"document.getElementById('{sec_id}')?.scrollIntoView()")
                page.wait_for_timeout(350)
            # Also scroll to bottom of corpus for Jenga + DNA
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView()")
            page.wait_for_timeout(350)
            page.evaluate("document.getElementById('corpPanelRead')?.scrollIntoView()")
            page.wait_for_timeout(450)

            chunk_counts: dict[str, int] = {}
            tracked_chunks = ("forensics_core.js", "forensics_graph.js", "forensics_dna.js", "progress_atlas.js", "leaderboard.js", *LAZY_JS_CHUNKS)
            for url, st, _, rtype in reqs:
                assert rtype not in ("fetch", "xhr"), f"Forbidden {rtype} request during scroll: {url}"
                for chunk in tracked_chunks:
                    if url.endswith("/" + chunk):
                        chunk_counts[chunk] = chunk_counts.get(chunk, 0) + 1
            print(f"  Chunk load counts: {chunk_counts}")
            for chunk in tracked_chunks:
                assert chunk_counts.get(chunk, 0) == 1, f"Expected {chunk} to load exactly once, got {chunk_counts.get(chunk, 0)}"

            dom_check = page.evaluate("""() => ({
              ledgerRows: document.querySelectorAll('#progressBody tr').length,
              defectRows: document.querySelectorAll('#defectBody tr').length,
              eraRects: document.querySelectorAll('#eraChartSvg rect').length,
              ggPaths: document.querySelectorAll('#ggRingSvg path').length,
              readCircles: document.querySelectorAll('#readabilitySvg circle').length,
              contrastRows: document.querySelectorAll('#contrastBody tr').length,
              lbRows: document.querySelectorAll('#leaderboardBody tr').length,
            })""")
            print(f"  Hydrated DOM counts: {dom_check}")
            for k, v in dom_check.items():
                assert v > 0, f"Section did not hydrate: {k} == 0"
            assert not errors, f"Scroll hydration errors: {errors}"
            page.close()

            # 4. "/" global search before scrolling
            print("==> [4/6] Global '/' search before scrolling")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            s_reqs: list[str] = []
            s_errs: list[str] = []
            page.on("response", lambda r: s_reqs.append(r.url))
            page.on("console", lambda m: s_errs.append(m.text) if m.type == "error" else None)
            page.on("pageerror", lambda e: s_errs.append(str(e)))
            page.goto(f"{base_url}/index.html", wait_until="networkidle")
            page.wait_for_timeout(200)
            assert not any("forensics_graph.js" in u for u in s_reqs), "forensics_graph.js loaded before pressing '/'"
            page.keyboard.press("/")
            page.wait_for_timeout(500)
            assert any("forensics_graph.js" in u for u in s_reqs), "Pressing '/' did not load forensics_graph.js"
            page.fill("#progressSearch", "BGB")
            page.wait_for_timeout(200)
            note = page.text_content("#progressCountNote") or ""
            rows_cnt = page.locator("#progressBody tr").count()
            print(f"  '/' search for 'BGB': rows={rows_cnt}, note={note!r}")
            assert rows_cnt > 0, "Global '/' search returned 0 rows for 'BGB'"
            assert not s_errs, f"Search errors: {s_errs}"
            page.close()

            # 5. Deep links (#repeal=inso, #phrase=Telefax, #def=Unternehmer, #pr=pr_erbstg_13c, #cliff=erbstg)
            print("==> [5/6] #hash deep-link hydration audit")
            for h in ("#repeal=inso", "#phrase=Telefax", "#def=Unternehmer", "#pr=pr_erbstg_13c", "#cliff=erbstg"):
                page = browser.new_page(viewport={"width": 1440, "height": 900})
                h_errs: list[str] = []
                page.on("console", lambda m: h_errs.append(m.text) if m.type == "error" else None)
                page.on("pageerror", lambda e: h_errs.append(str(e)))
                page.goto(f"{base_url}/index.html{h}", wait_until="networkidle")
                page.wait_for_timeout(600)
                scroll_y = page.evaluate("Math.round(window.scrollY)")
                print(f"  {h:20s} -> scrollY={scroll_y}, errors={len(h_errs)}")
                assert scroll_y > 500, f"Deep link {h} did not scroll to target section (scrollY={scroll_y})"
                assert not h_errs, f"Deep link {h} errors: {h_errs}"
                page.close()

            # 6. Offline file:// and German edition (de/index.html)
            print("==> [6/6] Offline file:// and German edition (de/index.html) audit")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            f_errs: list[str] = []
            page.on("console", lambda m: f_errs.append(m.text) if m.type == "error" else None)
            page.on("pageerror", lambda e: f_errs.append(str(e)))
            page.goto(f"file://{(SITE_DIR / 'index.html').resolve()}", wait_until="load")
            page.wait_for_timeout(300)
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView()")
            has_graph = False
            for _ in range(15):
                page.wait_for_timeout(200)
                has_graph = page.evaluate("Boolean(window.NORMVM_FORENSICS && window.NORMVM_FORENSICS.compact_6153)")
                if has_graph:
                    break
            assert has_graph, "file:// offline mode failed to lazy-load forensics_graph.js"
            assert not f_errs, f"file:// errors: {f_errs}"
            page.close()

            page = browser.new_page(viewport={"width": 1440, "height": 900})
            de_reqs: list[tuple[str, int]] = []
            de_errs: list[str] = []
            page.on("response", lambda r: de_reqs.append((r.url, len(r.body()) if r.ok else 0)))
            page.on("console", lambda m: de_errs.append(m.text) if m.type == "error" else None)
            page.on("pageerror", lambda e: de_errs.append(str(e)))
            page.goto(f"{base_url}/de/index.html", wait_until="networkidle")
            page.wait_for_timeout(300)
            de_total = sum(b for _, b in de_reqs)
            print(f"  de/index.html initial: {len(de_reqs)} requests, {de_total:,} B ({de_total/1024:.2f} KB)")
            assert len(de_reqs) <= MAX_INITIAL_REQUESTS, f"de/index.html had {len(de_reqs)} initial requests"
            assert de_total <= MAX_INITIAL_BYTES, f"de/index.html initial transfer {de_total} B exceeds {MAX_INITIAL_BYTES} B"
            for url, _ in de_reqs:
                for chunk in ("forensics_", "progress_atlas.js", "leaderboard.js", "i18n_en.js", *LAZY_JS_CHUNKS):
                    assert chunk not in url, f"de/index.html loaded {chunk} prematurely: {url}"
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView()")
            de_has_graph = False
            for _ in range(15):
                page.wait_for_timeout(200)
                de_has_graph = page.evaluate("Boolean(window.NORMVM_FORENSICS && window.NORMVM_FORENSICS.compact_6153)")
                if de_has_graph:
                    break
            assert de_has_graph, "de/index.html failed to load forensics_graph.js"
            # Verify clicking EN toggle lazy-loads i18n_en.js once and re-renders in English
            page.click("#langEnBtn")
            page.wait_for_timeout(400)
            en_locale_loads = sum(1 for u, _ in de_reqs if u.endswith("/i18n_en.js"))
            assert en_locale_loads == 1, f"Expected i18n_en.js to load once on EN toggle, got {en_locale_loads}"
            assert page.evaluate("document.documentElement.lang") == "en", "Language toggle did not switch document.lang to 'en'"
            assert not de_errs, f"de/index.html errors: {de_errs}"
            page.close()

            browser.close()
    finally:
        httpd.shutdown()


def main() -> int:
    audit_static()
    audit_browser()
    print("\nSHOWCASE_PAYLOAD_AUDIT_PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
