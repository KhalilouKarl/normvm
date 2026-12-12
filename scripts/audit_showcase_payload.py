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

# Initial boot ceiling (< 250 KB raw) including lean app.js bootstrap and shared UI/a11y scripts
# alongside German edition parity.
MAX_INITIAL_BYTES = 250_000
MAX_INITIAL_REQUESTS = 9

LAZY_DATA_CHUNKS = (
    "forensics_core.js",
    "forensics_graph.js",
    "forensics_dna.js",
    "statutes_6153.js",
    "progress_atlas.js",
    "leaderboard.js",
)
LAZY_UI_MODULES = (
    "evaluators.js",
    "i18n_prose.js",
    "progress_explorer.js",
    "share_engine.js",
    "section_progress.js",
    "section_defects.js",
    "section_cliffs.js",
    "section_dilemmas.js",
    "section_corpus.js",
    "section_architecture.js",
)


def audit_static() -> None:
    print("==> [1/6] Static bundle & dead-key audit")
    for html_rel in ("index.html", "de/index.html"):
        html = (SITE_DIR / html_rel).read_text(encoding="utf-8")
        for forbidden in ("forensics_v2.js", "progress_atlas.js", "leaderboard.js", "statutes_6153.js", "evaluators.js", "i18n_prose.js"):
            assert forbidden not in html, f"{html_rel} still references {forbidden} synchronously"

    for js_rel in ("app.js", "share_engine.js", *LAZY_UI_MODULES):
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

    # Verify unified statutes_6153.js shape
    s6_txt = (DATA_DIR / "statutes_6153.js").read_text(encoding="utf-8")
    assert s6_txt.startswith("window.NORMVM_STATUTES_6153="), "statutes_6153.js prefix mismatch"
    s6_rows = json.loads(s6_txt[len("window.NORMVM_STATUTES_6153="):].strip().rstrip(";"))
    assert len(s6_rows) == 6153, f"Expected 6153 rows in statutes_6153.js, got {len(s6_rows)}"
    assert all(len(r) == 12 for r in s6_rows), "Not all statutes_6153.js rows have 12 unified columns"

    # Verify pruned progress_atlas.js omits duplicated/unused keys
    pa_txt = (DATA_DIR / "progress_atlas.js").read_text(encoding="utf-8")
    for dead_key in ('"statutes_catalog"', '"fuzz_summary"', '"domain_id"', '"waves"'):
        assert dead_key not in pa_txt, f"Forbidden key {dead_key} reappeared in progress_atlas.js"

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

    # Verify forensics_graph.js omits duplicated rows & cols, retaining edges only
    fg_txt = (DATA_DIR / "forensics_graph.js").read_text(encoding="utf-8")
    assert '"cols":' not in fg_txt, "compact_6153.cols reappeared in forensics_graph.js"
    m = re.search(r"window\.NORMVM_FORENSICS=Object\.assign\(window\.NORMVM_FORENSICS\|\|\{\},(\{.*\})\);", fg_txt)
    assert m, "Could not parse forensics_graph.js payload"
    fg_obj = json.loads(m.group(1))
    assert "rows" not in fg_obj["compact_6153"], "compact_6153.rows duplicated in forensics_graph.js"
    assert len(fg_obj["compact_6153"]["edges"]) > 6000, "compact_6153.edges missing from forensics_graph.js"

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

        def do_GET(self):
            if self.path.split("?", 1)[0] == "/favicon.ico":
                self.send_response(204)
                self.end_headers()
                return
            super().do_GET()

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
            launch_kwargs = {"headless": True, "args": ["--no-sandbox", "--disable-gpu"]}
            if os.path.exists("/usr/bin/google-chrome"):
                launch_kwargs["executable_path"] = "/usr/bin/google-chrome"
            browser = p.chromium.launch(**launch_kwargs)

            # 2. Initial load + CSP + Scroll hydration
            print("==> [2/6] Initial 1440x900 load & CSP connect-src 'none' audit")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            reqs: list[tuple[str, int, int, str]] = []
            errors: list[str] = []

            def on_resp(r):
                reqs.append((r.url, r.status, len(r.body()) if r.ok and r.status != 204 else 0, r.request.resource_type))

            page.on("response", on_resp)
            page.on("console", lambda m: errors.append(f"console.{m.type}: {m.text}") if m.type == "error" else None)
            page.on("pageerror", lambda e: errors.append(f"pageerror: {e}"))

            page.goto(f"{base_url}/index.html", wait_until="networkidle")
            page.wait_for_timeout(400)

            init_reqs = [(u, st, b, rt) for (u, st, b, rt) in reqs if not u.endswith("/favicon.ico")]
            init_total = sum(b for _, _, b, _ in init_reqs)
            print(f"  Initial requests: {len(init_reqs)}, total = {init_total:,} B ({init_total / 1024:.2f} KB)")
            for url, st, b, rtype in init_reqs:
                print(f"    [{st}] {b:10,d} B  ({rtype}) {url}")

            assert len(init_reqs) <= MAX_INITIAL_REQUESTS, f"Expected <= {MAX_INITIAL_REQUESTS} initial requests, got {len(init_reqs)}"
            assert init_total <= MAX_INITIAL_BYTES, f"Initial transfer {init_total} B exceeds {MAX_INITIAL_BYTES} B"
            for url, _, _, rtype in init_reqs:
                assert rtype not in ("fetch", "xhr"), f"Forbidden {rtype} request: {url}"
                for chunk in ("forensics_v2.js", *LAZY_DATA_CHUNKS, *LAZY_UI_MODULES):
                    assert chunk not in url, f"Lazy chunk {chunk} loaded prematurely on initial load"
            assert not errors, f"Initial load errors: {errors}"

            # 3. Scroll through all sections and verify each chunk loads at most once
            print("==> [3/6] Scroll hydration audit (#progress -> #architecture)")
            for sec_id in ("progress", "leaderboardStage", "progressLedgerStage", "defects", "cliffs", "dilemmas", "corpus", "architecture"):
                page.evaluate(f"document.getElementById('{sec_id}')?.scrollIntoView({{ behavior: 'instant' }})")
                page.wait_for_timeout(350)
            # Also scroll to bottom of corpus for Jenga + DNA
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView({ behavior: 'instant' })")
            page.wait_for_timeout(350)
            page.evaluate("document.getElementById('corpPanelRead')?.scrollIntoView({ behavior: 'instant' })")
            page.wait_for_timeout(450)

            expected_scroll_chunks = (
                *LAZY_DATA_CHUNKS,
                "evaluators.js",
                "progress_explorer.js",
                "section_progress.js",
                "section_defects.js",
                "section_cliffs.js",
                "section_dilemmas.js",
                "section_corpus.js",
                "section_architecture.js",
            )
            chunk_counts: dict[str, int] = {}
            for url, st, _, rtype in reqs:
                assert rtype not in ("fetch", "xhr"), f"Forbidden {rtype} request during scroll: {url}"
                for chunk in expected_scroll_chunks:
                    if url.split("?", 1)[0].endswith("/" + chunk):
                        chunk_counts[chunk] = chunk_counts.get(chunk, 0) + 1
            print(f"  Chunk load counts: {chunk_counts}")
            for chunk in expected_scroll_chunks:
                assert chunk_counts.get(chunk, 0) == 1, f"Expected {chunk} to load exactly once, got {chunk_counts.get(chunk, 0)}"
            assert not any("i18n_prose.js" in u for u, _, _, _ in reqs), "i18n_prose.js loaded without language switch"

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

            # Verify manual Refresh when atlas_synced_utc is unchanged reloads ONLY showcase_data.js
            before_refresh = len(reqs)
            page.click("#tickerRefreshBtn")
            page.wait_for_timeout(500)
            refresh_urls = [u for (u, _, _, _) in reqs[before_refresh:] if not u.endswith("/favicon.ico")]
            print(f"  Manual refresh (unchanged timestamp) requests: {refresh_urls}")
            assert any("showcase_data.js" in u for u in refresh_urls), "Manual refresh did not reload showcase_data.js"
            assert not any("progress_atlas.js" in u for u in refresh_urls), "Manual refresh unnecessarily reloaded progress_atlas.js"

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
            assert not any("statutes_6153.js" in u for u in s_reqs), "statutes_6153.js loaded before pressing '/'"
            page.keyboard.press("/")
            page.wait_for_timeout(500)
            assert any("statutes_6153.js" in u for u in s_reqs), "Pressing '/' did not load statutes_6153.js"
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
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView({ behavior: 'instant' })")
            has_graph = False
            for _ in range(15):
                page.wait_for_timeout(200)
                has_graph = page.evaluate("Boolean(window.NORMVM_STATUTES_6153 && window.NORMVM_FORENSICS && window.NORMVM_FORENSICS.compact_6153)")
                if has_graph:
                    break
            assert has_graph, "file:// offline mode failed to lazy-load statutes_6153.js & forensics_graph.js"
            assert not f_errs, f"file:// errors: {f_errs}"
            page.close()

            page = browser.new_page(viewport={"width": 1440, "height": 900})
            de_reqs: list[tuple[str, int]] = []
            de_errs: list[str] = []
            page.on("response", lambda r: de_reqs.append((r.url, len(r.body()) if r.ok and r.status != 204 else 0)))
            page.on("console", lambda m: de_errs.append(m.text) if m.type == "error" else None)
            page.on("pageerror", lambda e: de_errs.append(str(e)))
            page.goto(f"{base_url}/de/index.html", wait_until="networkidle")
            page.wait_for_timeout(300)
            de_init = [(u, b) for (u, b) in de_reqs if not u.endswith("/favicon.ico")]
            de_total = sum(b for _, b in de_init)
            print(f"  de/index.html initial: {len(de_init)} requests, {de_total:,} B ({de_total/1024:.2f} KB)")
            assert len(de_init) <= MAX_INITIAL_REQUESTS, f"de/index.html had {len(de_init)} initial requests"
            assert de_total <= MAX_INITIAL_BYTES, f"de/index.html initial transfer {de_total} B exceeds {MAX_INITIAL_BYTES} B"
            assert not any("forensics_" in u or "statutes_6153" in u or "section_" in u for u, _ in de_init), "de/index.html loaded lazy chunk prematurely"
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView({ behavior: 'instant' })")
            de_has_graph = False
            for _ in range(15):
                page.wait_for_timeout(200)
                de_has_graph = page.evaluate("Boolean(window.NORMVM_STATUTES_6153 && window.NORMVM_FORENSICS && window.NORMVM_FORENSICS.compact_6153)")
                if de_has_graph:
                    break
            assert de_has_graph, "de/index.html failed to load statutes_6153.js & forensics_graph.js"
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
