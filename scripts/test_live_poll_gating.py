#!/usr/bin/env python3
"""Regression & benchmark test for version-gated live progress polling in site/app.js."""
from __future__ import annotations

import http.server
import json
import pathlib
import re
import socketserver
import threading
import urllib.parse
from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE_DIR = ROOT / "site"
DATA_DIR = SITE_DIR / "data"


def start_server():
    csp = "default-src 'self' 'unsafe-inline' data: blob:; connect-src 'none';"

    class Handler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=str(SITE_DIR), **kwargs)

        def end_headers(self):
            self.send_header("Content-Security-Policy", csp)
            self.send_header("Cache-Control", "no-store")
            super().end_headers()

        def log_message(self, format, *args):
            pass

    httpd = socketserver.TCPServer(("127.0.0.1", 0), Handler)
    port = httpd.server_address[1]
    t = threading.Thread(target=httpd.serve_forever, daemon=True)
    t.start()
    return httpd, port


def audit_static_guards() -> None:
    print("==> [1/4] Static guards on site/app.js")
    src = (SITE_DIR / "app.js").read_text(encoding="utf-8")
    assert not re.search(r"\bfetch\s*\(", src), "site/app.js uses forbidden fetch()"
    assert "XMLHttpRequest" not in src, "site/app.js uses forbidden XMLHttpRequest"

    m = re.search(r"function\s+refreshLiveProgressData\s*\([^)]*\)\s*\{(?P<body>[\s\S]*?)\n\s{4}\}", src)
    assert m, "Could not locate refreshLiveProgressData in site/app.js"
    body = m.group("body")
    assert "renderAll(" not in body, "refreshLiveProgressData must not invoke renderAll()"
    assert "renderLiveProgressUpdate(" in body, "refreshLiveProgressData must invoke renderLiveProgressUpdate()"
    print("  STATIC_GUARDS_PASS")


def hydrate_all_sections(page) -> None:
    for sec_id in ("progress", "leaderboardStage", "progressLedgerStage", "defects", "cliffs", "dilemmas", "corpus", "architecture"):
        page.evaluate(f"document.getElementById('{sec_id}')?.scrollIntoView()")
        page.wait_for_timeout(250)
    page.evaluate("document.getElementById('jengaCanvas')?.scrollIntoView()")
    page.wait_for_timeout(250)
    page.evaluate("document.getElementById('corpPanelRead')?.scrollIntoView()")
    page.wait_for_timeout(350)
    page.evaluate("window.scrollTo(0, 0)")
    page.wait_for_timeout(250)


def run_browser_tests() -> None:
    httpd, port = start_server()
    base_url = f"http://127.0.0.1:{port}"
    showcase_raw_bytes = (DATA_DIR / "showcase_data.js").stat().st_size

    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(headless=True)

            # [2/4] 3 unchanged poll ticks benchmark + regression test
            print("==> [2/4] Unchanged poll ticks (3 ticks) bandwidth, Long Tasks, frame gap & mutation audit")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            errors: list[str] = []
            page.on("console", lambda m: errors.append(f"console.{m.type}: {m.text}") if m.type == "error" else None)
            page.on("pageerror", lambda e: errors.append(f"pageerror: {e}"))

            page.goto(f"{base_url}/index.html", wait_until="networkidle")
            hydrate_all_sections(page)
            assert page.evaluate("Boolean(window.NORMVM_PROGRESS_ATLAS)"), "progress_atlas.js should be hydrated"

            # Install Long Task observer, rAF frame-gap tracker, and static-section MutationObserver
            page.evaluate("""() => {
              window.__bench = {
                longTasks: [],
                maxFrameGap: 0,
                staticMutations: 0,
                tickerTrackMutations: 0,
                explorerRefreshes: 0,
              };
              const origRefresh = window.NORMVM_PROGRESS_EXPLORER?.refresh;
              if (origRefresh) {
                window.NORMVM_PROGRESS_EXPLORER.refresh = function(...args) {
                  window.__bench.explorerRefreshes += 1;
                  return origRefresh.apply(this, args);
                };
              }
              try {
                const po = new PerformanceObserver((list) => {
                  for (const entry of list.getEntries()) {
                    if (entry.duration > 50) window.__bench.longTasks.push(entry.duration);
                  }
                });
                po.observe({ type: 'longtask', buffered: false });
              } catch (_) {}

              let lastTs = performance.now();
              window.__bench.trackingFrames = true;
              function frameLoop(now) {
                if (!window.__bench.trackingFrames) return;
                const gap = now - lastTs;
                if (gap > window.__bench.maxFrameGap) window.__bench.maxFrameGap = gap;
                lastTs = now;
                requestAnimationFrame(frameLoop);
              }
              requestAnimationFrame(frameLoop);

              const staticObs = new MutationObserver((records) => {
                window.__bench.staticMutations += records.length;
              });
              for (const id of ['defects', 'cliffs', 'dilemmas', 'corpus', 'architecture']) {
                const el = document.getElementById(id);
                if (el) staticObs.observe(el, { childList: true, subtree: true, characterData: true });
              }
              const trackEl = document.getElementById('tickerTrack');
              if (trackEl) {
                new MutationObserver((records) => {
                  window.__bench.tickerTrackMutations += records.length;
                }).observe(trackEl, { childList: true, subtree: true });
              }
            }""")

            tick_resps: list[tuple[str, int]] = []

            def on_resp(r):
                tick_resps.append((r.url, len(r.body()) if r.ok else 0))

            page.on("response", on_resp)
            page.wait_for_timeout(100)
            # Reset frame gap after initial settle
            page.evaluate("window.__bench.maxFrameGap = 0; window.__bench.longTasks = [];")

            for tick in range(3):
                tick_resps.clear()
                page.click("#tickerRefreshBtn")
                page.wait_for_function(
                    "() => document.getElementById('tickerRefreshBtn')?.textContent?.trim() === 'Refresh'"
                )
                page.wait_for_timeout(120)
                sd_reqs = [(u, b) for u, b in tick_resps if "showcase_data.js" in u]
                pa_reqs = [(u, b) for u, b in tick_resps if "progress_atlas_" in u]
                total_bytes = sum(b for _, b in tick_resps)
                print(
                    f"  Tick {tick + 1}: showcase_data={len(sd_reqs)}, progress_atlas={len(pa_reqs)}, "
                    f"bytes={total_bytes:,} B"
                )
                assert len(sd_reqs) == 1, f"Expected 1 showcase_data.js request on tick {tick + 1}, got {len(sd_reqs)}"
                assert len(pa_reqs) == 0, f"Unchanged tick {tick + 1} must NOT request progress_atlas chunk"
                assert total_bytes == showcase_raw_bytes, (
                    f"Expected {showcase_raw_bytes} B on unchanged tick {tick + 1}, got {total_bytes} B"
                )

            bench = page.evaluate("() => { window.__bench.trackingFrames = false; return window.__bench; }")
            print(
                f"  Unchanged 3-tick metrics: longTasks={len(bench['longTasks'])}, "
                f"maxFrameGap={bench['maxFrameGap']:.1f} ms, "
                f"staticMutations={bench['staticMutations']}, "
                f"tickerTrackMutations={bench['tickerTrackMutations']}, "
                f"explorerRefreshes={bench['explorerRefreshes']}"
            )
            assert len(bench["longTasks"]) == 0, f"Expected 0 Long Tasks > 50 ms, got {bench['longTasks']}"
            assert bench["maxFrameGap"] < 34.0, f"Expected max frame gap < 34 ms, got {bench['maxFrameGap']:.1f} ms"
            assert bench["staticMutations"] == 0, f"Static sections mutated on unchanged tick: {bench['staticMutations']}"
            assert bench["tickerTrackMutations"] == 0, (
                f"tickerTrack mutated on unchanged tick: {bench['tickerTrackMutations']}"
            )
            assert bench["explorerRefreshes"] == 0, "NORMVM_PROGRESS_EXPLORER.refresh called on unchanged tick"
            assert not errors, f"Console/page errors on unchanged ticks: {errors}"

            # [3/4] Changed poll tick: versioned progress_atlas.js + targeted refresh + search index rebuild
            print("==> [3/4] Changed poll tick: versioned progress_atlas.js?v=<utc> & targeted refresh")
            new_utc = "2026-12-13T18:45:00Z"
            orig_sd_txt = (DATA_DIR / "showcase_data.js").read_text(encoding="utf-8")
            m_sd = re.search(r"window\.NORMVM_DATA=Object\.assign\(window\.NORMVM_DATA\|\|\{\},(\{.*\})\);", orig_sd_txt, re.S)
            assert m_sd, "Could not parse showcase_data.js"
            sd_obj = json.loads(m_sd.group(1))
            new_core_count = int(sd_obj["verified_core_count"]) + 1
            sd_obj["atlas_synced_utc"] = new_utc
            sd_obj["verified_core_count"] = new_core_count
            sd_obj["progress_summary"]["verified_statutes"] = new_core_count
            sd_obj["progress_summary"]["open_statutes"] = int(sd_obj["progress_summary"]["total_statutes"]) - new_core_count
            sd_obj["latest_verifications"].insert(0, {
                "ts_utc": new_utc,
                "slug": "teststatg",
                "jurabk": "TestStatG",
                "domain_id": "civil_commercial",
                "sections_count": 3,
                "kind": "verified_core",
                "note_en": "Regression test live snapshot",
                "note_de": "Regressionstest Live-Snapshot",
            })
            mutated_sd = (
                "window.NORMVM_DATA=Object.assign(window.NORMVM_DATA||{},"
                + json.dumps(sd_obj, separators=(",", ":"))
                + ");\n"
            )

            orig_pa_txt = (DATA_DIR / "progress_atlas_core.en.js").read_text(encoding="utf-8")
            m_pa = re.search(
                r"window\.NORMVM_PROGRESS_ATLAS=Object\.assign\(window\.NORMVM_PROGRESS_ATLAS\|\|\{\},(\{.*\})\);",
                orig_pa_txt,
                re.S,
            )
            assert m_pa, "Could not parse progress_atlas_core.en.js"
            pa_obj = json.loads(m_pa.group(1))
            pa_obj["generated_utc"] = new_utc
            pa_obj["pyramid"]["level_1_bund"]["statutes_verified"] = new_core_count
            pa_obj["pyramid"]["level_1_bund"]["statutes_open"] = int(pa_obj["pyramid"]["level_1_bund"]["statutes_total"]) - new_core_count
            pa_obj["domains"][0]["verified_statutes"].append({
                "slug": "teststatg",
                "jurabk": "TestStatG",
                "title": "Test Statute for Live Poll Gating",
                "active_norms": 10,
                "formalizable_norms": 8,
                "proved_sections": 3,
                "proved_sections_list": "§§ 1–3",
                "lean_theorems": 5,
                "scope_en": "Regression test statute",
            })
            mutated_pa = (
                "window.NORMVM_PROGRESS_ATLAS=Object.assign(window.NORMVM_PROGRESS_ATLAS||{},"
                + json.dumps(pa_obj, separators=(",", ":"))
                + ");\n"
            )

            changed_urls: list[str] = []

            def route_showcase(route):
                changed_urls.append(route.request.url)
                route.fulfill(status=200, content_type="application/javascript; charset=utf-8", body=mutated_sd)

            def route_atlas(route):
                changed_urls.append(route.request.url)
                route.fulfill(status=200, content_type="application/javascript; charset=utf-8", body=mutated_pa)

            page.route("**/data/showcase_data.js*", route_showcase)
            page.route("**/data/progress_atlas_core.en.js*", route_atlas)

            page.evaluate("window.__bench.staticMutations = 0; window.__bench.explorerRefreshes = 0;")
            page.click("#tickerRefreshBtn")
            page.wait_for_function(
                "() => document.getElementById('tickerRefreshBtn')?.textContent?.trim() === 'Refresh'"
            )
            page.wait_for_timeout(300)

            pa_urls = [u for u in changed_urls if "progress_atlas_core.en.js" in u]
            assert len(pa_urls) == 1, f"Expected 1 progress_atlas_core.en.js request on changed tick, got {pa_urls}"
            parsed_pa = urllib.parse.urlparse(pa_urls[0])
            qs = urllib.parse.parse_qs(parsed_pa.query)
            assert qs.get("v") == [new_utc], f"Expected ?v={new_utc}, got {pa_urls[0]}"
            assert f"progress_atlas_core.en.js?v={new_utc}" in pa_urls[0], (
                f"Expected deterministic version URL progress_atlas_core.en.js?v={new_utc}, got {pa_urls[0]}"
            )

            hero_text = page.text_content("#heroVerifiedStatutes") or ""
            pill_text = page.text_content("#tickerStatusPill") or ""
            bench_after = page.evaluate("() => window.__bench")
            print(
                f"  Changed tick: atlas_url={pa_urls[0]}, hero={hero_text.strip()!r}, "
                f"pill={pill_text.strip()!r}, explorerRefreshes={bench_after['explorerRefreshes']}, "
                f"staticMutations={bench_after['staticMutations']}"
            )
            assert str(new_core_count) in hero_text, f"Hero counter did not update to {new_core_count}: {hero_text!r}"
            assert f"{new_core_count} Verified Core" in pill_text, f"Ticker pill did not update: {pill_text!r}"
            assert bench_after["explorerRefreshes"] >= 1, "NORMVM_PROGRESS_EXPLORER.refresh was not invoked"
            assert bench_after["staticMutations"] == 0, (
                f"Static sections mutated on changed tick: {bench_after['staticMutations']}"
            )

            # Verify verifiedSearchIdx was rebuilt by searching for newly added TestStatG
            page.click("#progTabVerified")
            page.fill("#progressSearch", "TestStatG")
            page.wait_for_timeout(250)
            body_text = page.text_content("#progressBody") or ""
            assert "TestStatG" in body_text, f"verifiedSearchIdx did not rebuild for TestStatG: {body_text!r}"
            print("  verifiedSearchIdx rebuild verified (found TestStatG in #progressBody)")

            # Next tick with same mutated payload must NOT reload progress_atlas.js again
            changed_urls.clear()
            page.click("#tickerRefreshBtn")
            page.wait_for_function(
                "() => document.getElementById('tickerRefreshBtn')?.textContent?.trim() === 'Refresh'"
            )
            page.wait_for_timeout(150)
            assert not any("progress_atlas_" in u for u in changed_urls), (
                f"Subsequent unchanged tick unexpectedly reloaded progress_atlas chunk: {changed_urls}"
            )
            assert not errors, f"Console/page errors on changed tick: {errors}"
            page.close()

            # [4/4] German edition unchanged tick check
            print("==> [4/4] German edition (/de/index.html) unchanged poll gating")
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            de_errs: list[str] = []
            de_urls: list[str] = []
            page.on("console", lambda m: de_errs.append(m.text) if m.type == "error" else None)
            page.on("pageerror", lambda e: de_errs.append(str(e)))
            page.goto(f"{base_url}/de/index.html", wait_until="networkidle")
            page.evaluate("document.getElementById('progress')?.scrollIntoView()")
            page.wait_for_timeout(400)
            page.on("response", lambda r: de_urls.append(r.url))
            page.click("#tickerRefreshBtn")
            page.wait_for_function(
                "() => document.getElementById('tickerRefreshBtn')?.textContent?.trim() === 'Aktualisieren'"
            )
            page.wait_for_timeout(150)
            assert any("showcase_data.js" in u for u in de_urls), "de/index.html did not probe showcase_data.js"
            assert not any("progress_atlas_" in u for u in de_urls), "de/index.html reloaded progress_atlas chunk on unchanged tick"
            assert not de_errs, f"de/index.html errors: {de_errs}"
            page.close()

            browser.close()
    finally:
        httpd.shutdown()


def main() -> int:
    audit_static_guards()
    run_browser_tests()
    print("\nLIVE_POLL_GATING_TEST_PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
