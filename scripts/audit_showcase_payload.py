#!/usr/bin/env python3
"""Reproducible Showcase payload, lazy-loading, CSP, and file:// offline audit."""
from __future__ import annotations

import gzip
import http.server
import json
import pathlib
import re
import socketserver
import threading
from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE_DIR = ROOT / "site"
DATA_DIR = SITE_DIR / "data"

# Initial boot ceiling including shared UI/a11y scripts (dialog_manager, a11y_helpers, a11y_viz, nav)
# and post-WCAG/reflow/mobile/live-poll-gating site assets, retaining ~85% initial-load reduction
# vs. unsplit ~4.2 MB data.
MAX_INITIAL_BYTES = 680_000
MAX_INITIAL_REQUESTS = 9

# Article I full-scroll transfer ceiling (raw and gzip bytes) after initial boot
MAX_ARTICLE1_RAW_BYTES = 720_000
MAX_ARTICLE1_GZIP_BYTES = 195_000

ALL_LAZY_CHUNKS = (
    "forensics_v2.js",
    "forensics_core.js",
    "forensics_graph.js",
    "forensics_progress.en.js",
    "forensics_progress.de.js",
    "forensics_defects.js",
    "forensics_cliffs.js",
    "forensics_corpus.js",
    "forensics_jenga.js",
    "forensics_dna.js",
    "forensics_contrast.js",
    "progress_atlas.js",
    "progress_atlas_core.en.js",
    "progress_atlas_core.de.js",
    "progress_atlas_ir.en.js",
    "progress_atlas_ir.de.js",
    "progress_atlas_timeline.en.js",
    "progress_atlas_timeline.de.js",
    "leaderboard.js",
)


def _extract_assign(txt: str, global_name: str) -> dict:
    m = re.search(
        rf"window\.{re.escape(global_name)}=Object\.assign\(window\.{re.escape(global_name)}\|\|\{{\}},(\{{.*?\}})\);",
        txt,
    )
    assert m, f"Could not parse window.{global_name} assignment"
    return json.loads(m.group(1))


def audit_static() -> None:
    print("==> [1/7] Static bundle & dead-key audit")
    for html_rel in ("index.html", "de/index.html"):
        html = (SITE_DIR / html_rel).read_text(encoding="utf-8")
        for forbidden in ("forensics_v2.js", "progress_atlas.js", "progress_atlas_core.", "forensics_progress.", "leaderboard.js"):
            assert forbidden not in html, f"{html_rel} still references {forbidden} synchronously"

    for js_rel in ("app.js", "progress_explorer.js", "share_engine.js"):
        src = (SITE_DIR / js_rel).read_text(encoding="utf-8")
        src_no_comments = re.sub(r"//.*", "", src)
        assert not re.search(r"\bfetch\s*\(", src_no_comments), f"{js_rel} uses forbidden fetch()"
        assert "XMLHttpRequest" not in src_no_comments, f"{js_rel} uses forbidden XMLHttpRequest"

    # Verify showcase_data.js pruned dead keys
    sd_txt = (DATA_DIR / "showcase_data.js").read_text(encoding="utf-8")
    for dead_key in (
        '"schema_version":', '"morphisms_total":', '"shockwave":', '"tidbits":',
        '"switcher":', '"remainder":', '"last_year":', '"stale_eur":', '"in_cites":',
    ):
        assert dead_key not in sd_txt, f"Dead key {dead_key} reappeared in showcase_data.js"

    # Verify article-scoped forensics chunks and dead-key stripping
    for lang in ("en", "de"):
        opp_suffix = "_de" if lang == "en" else "_en"
        fp_txt = (DATA_DIR / f"forensics_progress.{lang}.js").read_text(encoding="utf-8")
        assert f'{opp_suffix}":' not in fp_txt, f"Opposite-locale key leaked into forensics_progress.{lang}.js"
        fp_obj = _extract_assign(fp_txt, "NORMVM_FORENSICS")
        assert "totals" in fp_obj and "progress_ledger" in fp_obj
        fp_data = _extract_assign(fp_txt, "NORMVM_DATA")
        assert len(fp_data.get("statutes", [])) > 0

        pac_txt = (DATA_DIR / f"progress_atlas_core.{lang}.js").read_text(encoding="utf-8")
        assert '"waves":' not in pac_txt, f"Dead key 'waves' reappeared in progress_atlas_core.{lang}.js"
        assert '"ir_draft_statutes":' not in pac_txt, f"ir_draft_statutes leaked into progress_atlas_core.{lang}.js"
        assert '"verification_feed":' not in pac_txt, f"verification_feed leaked into progress_atlas_core.{lang}.js"
        assert '"timeline_series":' not in pac_txt, f"timeline_series leaked into progress_atlas_core.{lang}.js"
        assert f'{opp_suffix}":' not in pac_txt, f"Opposite-locale key leaked into progress_atlas_core.{lang}.js"
        pac_obj = _extract_assign(pac_txt, "NORMVM_PROGRESS_ATLAS")
        cat = pac_obj["statutes_catalog"]
        assert len(cat) == 6153, f"Expected 6153 unified catalog rows, got {len(cat)}"
        assert all(len(r) == 12 for r in cat), "Not all unified statutes_catalog rows have 12 columns"
        assert int(pac_obj.get("verification_feed_count", 0)) > 0, "Missing verification_feed_count"

        ir_txt = (DATA_DIR / f"progress_atlas_ir.{lang}.js").read_text(encoding="utf-8")
        assert '"fuzz_summary":' not in ir_txt, f"Dead key 'fuzz_summary' reappeared in progress_atlas_ir.{lang}.js"
        assert f'{opp_suffix}":' not in ir_txt, f"Opposite-locale key leaked into progress_atlas_ir.{lang}.js"

        tl_txt = (DATA_DIR / f"progress_atlas_timeline.{lang}.js").read_text(encoding="utf-8")
        assert f'{opp_suffix}":' not in tl_txt, f"Opposite-locale key leaked into progress_atlas_timeline.{lang}.js"
        tl_obj = _extract_assign(tl_txt, "NORMVM_PROGRESS_ATLAS")
        assert len(tl_obj.get("verification_feed", [])) == int(pac_obj["verification_feed_count"])
        assert len(tl_obj.get("timeline_series", [])) > 1

    # Verify forensics_corpus.js strips decade_series and other dead keys
    fc_txt = (DATA_DIR / "forensics_corpus.js").read_text(encoding="utf-8")
    for dead_key in (
        '"decade_series":', '"erbstg_curve":', '"cpi_note":', '"generated_utc":',
        '"last_mod_year":', '"bverfge":', '"karlsruhe_cemetery":',
        '"stealth_inflation":', '"readability_beeswarm":', '"bundestag_prs":',
    ):
        assert dead_key not in fc_txt, f"Dead key {dead_key} reappeared in forensics_corpus.js"
    fc_obj = _extract_assign(fc_txt, "NORMVM_FORENSICS")
    assert all("sonstige" not in row for row in fc_obj["era_scorecard"]), "era_scorecard[].sonstige reappeared"

    # Verify forensics_cliffs.js pruned waterfall_curves dead keys
    fcl_txt = (DATA_DIR / "forensics_cliffs.js").read_text(encoding="utf-8")
    for dead_key in ('"s0_cents":', '"vsop_cents":'):
        assert dead_key not in fcl_txt, f"Dead key {dead_key} reappeared in forensics_cliffs.js"

    # Verify forensics_jenga.js has remapped edges only (no duplicate rows/cols)
    fj_txt = (DATA_DIR / "forensics_jenga.js").read_text(encoding="utf-8")
    assert '"cols":' not in fj_txt, "compact_6153.cols reappeared in forensics_jenga.js"
    assert '"rows":' not in fj_txt, "Duplicate compact_6153.rows reappeared in forensics_jenga.js"
    fj_obj = _extract_assign(fj_txt, "NORMVM_FORENSICS")
    edges = fj_obj["compact_6153"]["edges"]
    assert len(edges) == 6934, f"Expected 6934 remapped edges, got {len(edges)}"
    assert all(0 <= e[0] < 6153 and 0 <= e[1] < 6153 for e in edges), "Out-of-range remapped edge index"

    # Verify forensics_dna.js monsters pruning and hardest_sentence
    fd_txt = (DATA_DIR / "forensics_dna.js").read_text(encoding="utf-8")
    fd_obj = _extract_assign(fd_txt, "NORMVM_FORENSICS")
    assert "hardest_sentence" in fd_obj, "hardest_sentence missing from forensics_dna.js"
    for slug, entry in fd_obj["dna_barcodes"].items():
        assert len(entry.get("monsters", [])) <= 1, f"dna_barcodes[{slug}].monsters not pruned"

    # Verify forensics_defects.js and forensics_contrast.js parse cleanly
    fdef_txt = (DATA_DIR / "forensics_defects.js").read_text(encoding="utf-8")
    _extract_assign(fdef_txt, "NORMVM_FORENSICS")
    _extract_assign(fdef_txt, "NORMVM_DATA")
    fcon_txt = (DATA_DIR / "forensics_contrast.js").read_text(encoding="utf-8")
    assert "contrast" in _extract_assign(fcon_txt, "NORMVM_DATA")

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

            # 2. Initial load + CSP
            print("==> [2/7] Initial 1440x900 load & CSP connect-src 'none' audit")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            reqs: list[tuple[str, int, int, int, str]] = []
            errors: list[str] = []

            def on_resp(r):
                body = r.body() if r.ok else b""
                gz = len(gzip.compress(body, compresslevel=9)) if body else 0
                reqs.append((r.url, r.status, len(body), gz, r.request.resource_type))

            page.on("response", on_resp)
            page.on("console", lambda m: errors.append(f"console.{m.type}: {m.text}") if m.type == "error" else None)
            page.on("pageerror", lambda e: errors.append(f"pageerror: {e}"))

            page.goto(f"{base_url}/index.html", wait_until="networkidle")
            page.wait_for_timeout(400)

            init_reqs = list(reqs)
            init_total = sum(b for _, _, b, _, _ in init_reqs)
            print(f"  Initial requests: {len(init_reqs)}, total = {init_total:,} B ({init_total / 1024:.2f} KB)")
            for url, st, b, gz, rtype in init_reqs:
                print(f"    [{st}] {b:10,d} B raw / {gz:8,d} B gzip  ({rtype}) {url}")

            assert len(init_reqs) <= MAX_INITIAL_REQUESTS, f"Expected <= {MAX_INITIAL_REQUESTS} initial requests, got {len(init_reqs)}"
            assert init_total <= MAX_INITIAL_BYTES, f"Initial transfer {init_total} B exceeds {MAX_INITIAL_BYTES} B"
            for url, _, _, _, rtype in init_reqs:
                assert rtype not in ("fetch", "xhr"), f"Forbidden {rtype} request: {url}"
                for chunk in ALL_LAZY_CHUNKS:
                    assert chunk not in url, f"Lazy chunk {chunk} loaded prematurely on initial load"
            assert not errors, f"Initial load errors: {errors}"

            # 3. Article I scroll transfer budget + drawer/IR lazy-loading + EN/DE toggle
            print("==> [3/7] Article I transfer budget, timeline drawer, IR draft & EN/DE toggle audit")
            init_len = len(reqs)
            for sec_id in ("progress", "progressAtlasStage", "leaderboardStage", "progressLedgerStage"):
                page.evaluate(f"document.getElementById('{sec_id}')?.scrollIntoView()")
                page.wait_for_timeout(350)

            art1_reqs = reqs[init_len:]
            art1_raw = sum(b for _, _, b, _, _ in art1_reqs)
            art1_gz = sum(gz for _, _, _, gz, _ in art1_reqs)
            print(f"  Article I scroll requests: {len(art1_reqs)}, {art1_raw:,} B raw ({art1_raw/1024:.2f} KB) | {art1_gz:,} B gzip ({art1_gz/1024:.2f} KB)")
            for url, st, b, gz, rtype in art1_reqs:
                print(f"    [{st}] {b:10,d} B raw / {gz:8,d} B gzip  ({rtype}) {url}")

            assert art1_raw <= MAX_ARTICLE1_RAW_BYTES, f"Article I raw transfer {art1_raw} B exceeds {MAX_ARTICLE1_RAW_BYTES} B"
            assert art1_gz <= MAX_ARTICLE1_GZIP_BYTES, f"Article I gzip transfer {art1_gz} B exceeds {MAX_ARTICLE1_GZIP_BYTES} B"
            forbidden_in_art1 = (
                "forensics_defects.js", "forensics_cliffs.js", "forensics_corpus.js",
                "forensics_jenga.js", "forensics_dna.js", "forensics_contrast.js",
                "progress_atlas_ir.", "progress_atlas_timeline.", ".de.js",
            )
            for url, _, _, _, rtype in art1_reqs:
                assert rtype not in ("fetch", "xhr"), f"Forbidden {rtype} request in Article I: {url}"
                for bad in forbidden_in_art1:
                    assert bad not in url, f"Unexpected chunk {bad} loaded during Article I scroll: {url}"

            # 3a. Expand timeline drawer on demand
            pre_tl = len(reqs)
            page.locator("#timelineToggleSummary").click()
            page.wait_for_timeout(500)
            tl_reqs = [u for u, *_ in reqs[pre_tl:]]
            assert sum(1 for u in tl_reqs if u.endswith("/progress_atlas_timeline.en.js")) == 1, (
                f"Expected progress_atlas_timeline.en.js to load once on drawer expand, got {tl_reqs}"
            )
            tl_rows = page.locator(".timeline-list .timeline-row").count()
            has_spark = page.locator(".timeline-spark-svg").count()
            print(f"  Timeline drawer expanded: sparklines={has_spark}, visible_rows={tl_rows}")
            assert has_spark == 1 and tl_rows > 0, "Timeline drawer did not render sparkline and events"

            # 3b. Inspect a quarantined IR draft on demand
            pre_ir = len(reqs)
            ir_slug = page.evaluate("""() => {
              const cat = window.NORMVM_PROGRESS_ATLAS?.statutes_catalog || [];
              const hit = cat.find((r) => r[6] === 3);
              if (hit) window.NORMVM_PROGRESS_EXPLORER?.focusStatute(hit[0]);
              return hit ? hit[0] : null;
            }""")
            page.wait_for_timeout(500)
            ir_reqs = [u for u, *_ in reqs[pre_ir:]]
            assert ir_slug, "No IR-draft statute found in catalog"
            assert sum(1 for u in ir_reqs if u.endswith("/progress_atlas_ir.en.js")) == 1, (
                f"Expected progress_atlas_ir.en.js to load once on IR draft focus, got {ir_reqs}"
            )
            insp_txt = page.text_content("#zoomInspector") or ""
            print(f"  IR draft inspected ({ir_slug}): len={len(insp_txt)}")
            assert "QUARANTINED IR DRAFT" in insp_txt and "XML " in insp_txt, (
                f"IR draft inspector missing quarantine banner/XML hash: {insp_txt[:200]}"
            )
            assert "undefined" not in insp_txt.lower(), f"Undefined string in EN inspector: {insp_txt}"

            # 3c. In-place EN -> DE -> EN language toggle
            pre_de = len(reqs)
            page.locator('[data-set-lang="de"]').first.click()
            page.wait_for_timeout(600)
            de_toggle_reqs = [u for u, *_ in reqs[pre_de:]]
            print(f"  DE toggle loaded: {[u.split('/')[-1] for u in de_toggle_reqs]}")
            for expected_de in (
                "progress_atlas_core.de.js",
                "forensics_progress.de.js",
                "progress_atlas_ir.de.js",
                "progress_atlas_timeline.de.js",
            ):
                assert any(u.endswith("/" + expected_de) for u in de_toggle_reqs), (
                    f"DE toggle did not load {expected_de}: {de_toggle_reqs}"
                )
            assert page.evaluate("document.documentElement.lang") == "de", "Document lang did not switch to de"
            de_insp_txt = page.text_content("#zoomInspector") or ""
            assert "QUARANTÄNE" in de_insp_txt and "undefined" not in de_insp_txt.lower(), (
                f"DE inspector did not rerender cleanly: {de_insp_txt[:200]}"
            )

            # Toggle back to EN — must reuse cached snapshots with 0 new network requests
            pre_en_back = len(reqs)
            page.locator('[data-set-lang="en"]').first.click()
            page.wait_for_timeout(400)
            en_back_reqs = [u for u, *_ in reqs[pre_en_back:]]
            assert len(en_back_reqs) == 0, f"EN toggle back should reuse cached chunks, got {en_back_reqs}"
            assert page.evaluate("document.documentElement.lang") == "en", "Document lang did not switch back to en"
            assert "QUARANTINED IR DRAFT" in (page.text_content("#zoomInspector") or "")
            assert not errors, f"Article I / drawer / toggle errors: {errors}"
            page.close()

            # 4. Full-page scroll hydration (#progress -> #architecture)
            print("==> [4/7] Full-page scroll hydration audit (#progress -> #architecture)")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            full_reqs: list[tuple[str, str]] = []
            full_errs: list[str] = []
            page.on("response", lambda r: full_reqs.append((r.url, r.request.resource_type)))
            page.on("console", lambda m: full_errs.append(f"console.{m.type}: {m.text}") if m.type == "error" else None)
            page.on("pageerror", lambda e: full_errs.append(f"pageerror: {e}"))
            page.goto(f"{base_url}/index.html", wait_until="networkidle")
            page.wait_for_timeout(300)

            for sec_id in ("progress", "leaderboardStage", "progressLedgerStage", "defects", "cliffs", "dilemmas", "corpus", "architecture"):
                page.evaluate(f"document.getElementById('{sec_id}')?.scrollIntoView()")
                page.wait_for_timeout(350)
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView()")
            page.wait_for_timeout(350)
            page.evaluate("document.getElementById('corpPanelRead')?.scrollIntoView()")
            page.wait_for_timeout(450)

            expected_scroll_chunks = (
                "progress_atlas_core.en.js",
                "forensics_progress.en.js",
                "leaderboard.js",
                "forensics_defects.js",
                "forensics_cliffs.js",
                "forensics_corpus.js",
                "forensics_jenga.js",
                "forensics_dna.js",
                "forensics_contrast.js",
            )
            chunk_counts: dict[str, int] = {}
            for url, rtype in full_reqs:
                assert rtype not in ("fetch", "xhr"), f"Forbidden {rtype} request during scroll: {url}"
                for chunk in expected_scroll_chunks:
                    if url.endswith("/" + chunk):
                        chunk_counts[chunk] = chunk_counts.get(chunk, 0) + 1
            print(f"  Chunk load counts: {chunk_counts}")
            for chunk in expected_scroll_chunks:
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
            assert not full_errs, f"Scroll hydration errors: {full_errs}"
            page.close()

            # 5. "/" global search before scrolling (uses unified catalog without Jenga edges)
            print("==> [5/7] Global '/' search before scrolling")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            s_reqs: list[str] = []
            s_errs: list[str] = []
            page.on("response", lambda r: s_reqs.append(r.url))
            page.on("console", lambda m: s_errs.append(m.text) if m.type == "error" else None)
            page.on("pageerror", lambda e: s_errs.append(str(e)))
            page.goto(f"{base_url}/index.html", wait_until="networkidle")
            page.wait_for_timeout(200)
            assert not any("progress_atlas_core.en.js" in u for u in s_reqs), "progress_atlas_core.en.js loaded before pressing '/'"
            page.keyboard.press("/")
            page.wait_for_timeout(500)
            assert any("progress_atlas_core.en.js" in u for u in s_reqs), "Pressing '/' did not load progress_atlas_core.en.js"
            assert not any("forensics_jenga.js" in u for u in s_reqs), "Pressing '/' should not load forensics_jenga.js"
            page.fill("#progressSearch", "BGB")
            page.wait_for_timeout(200)
            note = page.text_content("#progressCountNote") or ""
            rows_cnt = page.locator("#progressBody tr").count()
            print(f"  '/' search for 'BGB': rows={rows_cnt}, note={note!r}")
            assert rows_cnt > 0, "Global '/' search returned 0 rows for 'BGB'"
            assert not s_errs, f"Search errors: {s_errs}"
            page.close()

            # 6. Deep links (#repeal=inso, #phrase=Telefax, #def=Unternehmer, #pr=pr_erbstg_13c, #cliff=erbstg)
            print("==> [6/7] #hash deep-link hydration audit")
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

            # 7. Offline file:// and German edition (de/index.html)
            print("==> [7/7] Offline file:// and German edition (de/index.html) audit")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            f_errs: list[str] = []
            page.on("console", lambda m: f_errs.append(m.text) if m.type == "error" else None)
            page.on("pageerror", lambda e: f_errs.append(str(e)))
            page.goto(f"file://{(SITE_DIR / 'index.html').resolve()}", wait_until="load")
            page.wait_for_timeout(300)
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView()")
            has_jenga = False
            for _ in range(15):
                page.wait_for_timeout(200)
                has_jenga = page.evaluate(
                    "Boolean(window.NORMVM_FORENSICS?.compact_6153?.edges?.length && window.NORMVM_PROGRESS_ATLAS?.statutes_catalog?.length)"
                )
                if has_jenga:
                    break
            assert has_jenga, "file:// offline mode failed to lazy-load unified catalog + forensics_jenga.js"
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
            assert not any("forensics_" in u for u, _ in de_reqs), "de/index.html loaded forensics chunk prematurely"
            page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView()")
            de_has_jenga = False
            for _ in range(15):
                page.wait_for_timeout(200)
                de_has_jenga = page.evaluate(
                    "Boolean(window.NORMVM_FORENSICS?.compact_6153?.edges?.length && window.NORMVM_PROGRESS_ATLAS?.statutes_catalog?.length)"
                )
                if de_has_jenga:
                    break
            assert de_has_jenga, "de/index.html failed to load unified catalog + forensics_jenga.js"
            assert not any(".en.js" in u for u, _ in de_reqs), f"de/index.html loaded English chunk: {[u for u, _ in de_reqs if '.en.js' in u]}"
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
