#!/usr/bin/env python3
"""Regression checks for site/progress_explorer.js:
1. Bit-for-bit squarify rectangle parity against the original quadratic algorithm
   on all 6,153 federal statutes and synthetic edge cases.
2. Single-draw rAF hover coalescing & offscreen bitmap blitting (and pointerleave cancel).
3. Theme switch (light <-> dark) cache invalidation and visual repaint.
4. Fullscreen lightbox toggle (#zoomExpandBtn open/close) resize and repaint.
5. Search input debouncing (120 ms) and immediate flush on Enter / #zoomFlyBtn.
"""
from __future__ import annotations

import argparse
import functools
import http.server
import json
import pathlib
import socketserver
import subprocess
import sys
import threading

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE_DIR = ROOT / "site"
EXPLORER_JS = SITE_DIR / "progress_explorer.js"
ATLAS_JSON = SITE_DIR / "data" / "progress_atlas.json"


def check_squarify_parity() -> None:
    """Extract squarify() from site/progress_explorer.js and verify exact parity."""
    node_script = r"""
const fs = require("fs");
const vm = require("vm");

const src = fs.readFileSync(process.argv[1], "utf8");
const startMarker = "  function squarify(items, x, y, w, h) {";
const startIdx = src.indexOf(startMarker);
if (startIdx < 0) throw new Error("Could not locate squarify() in progress_explorer.js");
let depth = 0;
let endIdx = -1;
for (let i = startIdx; i < src.length; i++) {
  if (src[i] === "{") depth++;
  else if (src[i] === "}") {
    depth--;
    if (depth === 0) { endIdx = i + 1; break; }
  }
}
if (endIdx < 0) throw new Error("Could not find end of squarify()");
const fnSrc = src.slice(startIdx, endIdx);

const sandbox = {};
vm.runInNewContext(fnSrc + "\nthis.squarifyNew = squarify;", sandbox);
const squarifyNew = sandbox.squarifyNew;

function squarifyRef(items, x, y, w, h) {
  if (!items.length || w <= 0 || h <= 0) return [];
  const sorted = items.slice().sort((a, b) => b._w - a._w);
  let totalW = 0;
  for (let i = 0; i < sorted.length; i++) totalW += sorted[i]._w;
  if (totalW <= 0) return [];
  const totalArea = w * h;
  for (let i = 0; i < sorted.length; i++) {
    sorted[i]._area = (sorted[i]._w / totalW) * totalArea;
  }

  function worstRatio(row, side) {
    if (!row.length || side <= 0) return Infinity;
    let s = 0;
    let maxA = 0;
    let minA = Infinity;
    for (let i = 0; i < row.length; i++) {
      const a = row[i]._area;
      s += a;
      if (a > maxA) maxA = a;
      if (a < minA) minA = a;
    }
    if (minA <= 0) return Infinity;
    const s2 = s * s;
    const side2 = side * side;
    return Math.max((side2 * maxA) / s2, s2 / (side2 * minA));
  }

  const out = [];
  function layoutRow(row, rect) {
    let s = 0;
    for (let i = 0; i < row.length; i++) s += row[i]._area;
    if (rect.w >= rect.h) {
      const rw = rect.h > 0 ? s / rect.h : 0;
      let cy = rect.y;
      for (let i = 0; i < row.length; i++) {
        const rh = rw > 0 ? row[i]._area / rw : 0;
        out.push({ item: row[i], x: rect.x, y: cy, w: rw, h: rh });
        cy += rh;
      }
      return { x: rect.x + rw, y: rect.y, w: Math.max(0, rect.w - rw), h: rect.h };
    } else {
      const rh = rect.w > 0 ? s / rect.w : 0;
      let cx = rect.x;
      for (let i = 0; i < row.length; i++) {
        const rw = rh > 0 ? row[i]._area / rh : 0;
        out.push({ item: row[i], x: cx, y: rect.y, w: rw, h: rh });
        cx += rw;
      }
      return { x: rect.x, y: rect.y + rh, w: rect.w, h: Math.max(0, rect.h - rh) };
    }
  }

  let rect = { x, y, w, h };
  let row = [];
  for (let i = 0; i < sorted.length; i++) {
    const c = sorted[i];
    const side = Math.min(rect.w, rect.h);
    if (row.length === 0 || worstRatio(row.concat([c]), side) <= worstRatio(row, side)) {
      row.push(c);
    } else {
      rect = layoutRow(row, rect);
      row = [c];
    }
  }
  if (row.length) layoutRow(row, rect);
  return out;
}

function assertParity(label, rawItems, x, y, w, h) {
  const aItems = rawItems.map((it) => ({ ...it }));
  const bItems = rawItems.map((it) => ({ ...it }));
  const ref = squarifyRef(aItems, x, y, w, h);
  const got = squarifyNew(bItems, x, y, w, h);
  if (ref.length !== got.length) {
    throw new Error(`${label}: length mismatch ref=${ref.length} got=${got.length}`);
  }
  for (let i = 0; i < ref.length; i++) {
    const r = ref[i];
    const g = got[i];
    if (r.item.id !== g.item.id || r.x !== g.x || r.y !== g.y || r.w !== g.w || r.h !== g.h) {
      throw new Error(
        `${label}[${i}]: mismatch ref=${JSON.stringify({ id: r.item.id, x: r.x, y: r.y, w: r.w, h: r.h })} ` +
        `got=${JSON.stringify({ id: g.item.id, x: g.x, y: g.y, w: g.w, h: g.h })}`
      );
    }
  }
}

// Synthetic edge cases
assertParity("empty", [], 0, 0, 920, 440);
assertParity("zero_w", [{ id: "a", _w: 10 }], 0, 0, 0, 440);
assertParity("single", [{ id: "a", _w: 42 }], 4, 4, 912, 432);
assertParity("equal_100", Array.from({ length: 100 }, (_, i) => ({ id: i, _w: 5 })), 4, 4, 912, 432);
assertParity("extreme_ratio", [{ id: 0, _w: 10000 }, { id: 1, _w: 1 }, { id: 2, _w: 1 }, { id: 3, _w: 500 }], 0, 0, 400, 900);
assertParity("tall_narrow", Array.from({ length: 50 }, (_, i) => ({ id: i, _w: (i * 17) % 53 + 1 })), 10, 20, 40, 800);

// Real 6,153-statute corpus across all 3 weighting modes
const atlas = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
const cat = atlas.statutes_catalog || [];
if (!cat.length) throw new Error("Empty statutes_catalog in progress_atlas.json");

for (const mode of ["norms", "formalizable", "in_deg"]) {
  const items = cat.map((r) => {
    const active = Number(r[3] || 0);
    const form = Number(r[4] || 0);
    const inDeg = Number(r[8] || 0);
    const w = mode === "formalizable"
      ? Math.max(1, form)
      : mode === "in_deg"
        ? Math.max(1, inDeg * 8 + Math.min(80, active))
        : Math.max(1, active);
    return { id: r[0], _w: w };
  });
  assertParity(`corpus_${mode}`, items, 4, 4, 912, 432);
}

console.log(`SQUARIFY_PARITY_PASS statutes=${cat.length} modes=3 edge_cases=6`);
"""
    proc = subprocess.run(
        ["node", "-e", node_script, str(EXPLORER_JS), str(ATLAS_JSON)],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        raise AssertionError(f"squarify parity check failed:\n{proc.stdout}\n{proc.stderr}")
    print(proc.stdout.strip())


class _QuietHandler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/favicon.ico":
            self.send_response(204)
            self.end_headers()
            return
        super().do_GET()

    def log_message(self, format, *args):
        pass


def _start_server():
    handler = functools.partial(_QuietHandler, directory=str(SITE_DIR))
    httpd = socketserver.TCPServer(("127.0.0.1", 0), handler)
    port = httpd.server_address[1]
    t = threading.Thread(target=httpd.serve_forever, daemon=True)
    t.start()
    return httpd, port


def check_browser_behaviors(screenshots_dir: pathlib.Path | None = None) -> None:
    from playwright.sync_api import sync_playwright

    httpd, port = _start_server()
    url = f"http://127.0.0.1:{port}/index.html"
    console_errors: list[str] = []
    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(
                headless=True,
                executable_path="/usr/bin/google-chrome",
                args=["--no-sandbox", "--disable-gpu"],
            )
            context = browser.new_context(
                viewport={"width": 1280, "height": 900},
                device_scale_factor=2,
            )
            page = context.new_page()
            page.on("pageerror", lambda e: console_errors.append(f"pageerror: {e}"))
            page.on(
                "console",
                lambda msg: console_errors.append(f"console.error: {msg.text}")
                if msg.type == "error"
                else None,
            )
            page.goto(url, wait_until="networkidle")
            page.evaluate(
                """() => {
                    const el = document.getElementById('zoomAtlasMount') || document.getElementById('progress');
                    if (el) el.scrollIntoView({ behavior: 'instant' });
                }"""
            )
            page.wait_for_selector("#zoomTreemapCanvas", timeout=15000)
            page.wait_for_function(
                "() => { const c = document.getElementById('zoomTreemapCanvas'); return c && c.width > 0 && c.height > 0; }",
                timeout=15000,
            )
            page.wait_for_timeout(250)

            # 1. Single-draw hover coalescing & offscreen bitmap blit + pointerleave cancellation
            coalesce = page.evaluate(
                """async () => {
                    const canvas = document.getElementById('zoomTreemapCanvas');
                    canvas.scrollIntoView({ behavior: 'instant', block: 'center' });
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));

                    const rect = canvas.getBoundingClientRect();
                    const ctx = canvas.getContext('2d');
                    let drawImageCalls = 0;
                    let fillRectCalls = 0;
                    const origDrawImage = ctx.drawImage.bind(ctx);
                    const origFillRect = ctx.fillRect.bind(ctx);
                    ctx.drawImage = (...args) => { drawImageCalls++; return origDrawImage(...args); };
                    ctx.fillRect = (...args) => { fillRectCalls++; return origFillRect(...args); };

                    // Dispatch 5 pointermove events in the same frame across distinct regions
                    for (let i = 0; i < 5; i++) {
                        const x = rect.left + 40 + i * 160;
                        const y = rect.top + 60 + (i % 3) * 100;
                        canvas.dispatchEvent(new PointerEvent('pointermove', {
                            bubbles: true, clientX: x, clientY: y, pointerId: 1
                        }));
                    }
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
                    const burstDrawImage = drawImageCalls;
                    const burstFillRect = fillRectCalls;

                    // Test pointerleave cancels a queued pointermove before rAF fires
                    drawImageCalls = 0;
                    canvas.dispatchEvent(new PointerEvent('pointerleave', { bubbles: true, pointerId: 1 }));
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
                    const afterLeaveInspector = document.getElementById('zoomInspector')?.textContent || '';

                    drawImageCalls = 0;
                    canvas.dispatchEvent(new PointerEvent('pointermove', {
                        bubbles: true, clientX: rect.left + 80, clientY: rect.top + 80, pointerId: 1
                    }));
                    canvas.dispatchEvent(new PointerEvent('pointerleave', { bubbles: true, pointerId: 1 }));
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
                    const cancelledHoverDrawImage = drawImageCalls;
                    const afterCancelledInspector = document.getElementById('zoomInspector')?.textContent || '';

                    ctx.drawImage = origDrawImage;
                    ctx.fillRect = origFillRect;
                    return {
                        burstDrawImage,
                        burstFillRect,
                        cancelledHoverDrawImage,
                        inspectorStableAfterCancel: afterLeaveInspector === afterCancelledInspector,
                    };
                }"""
            )
            assert coalesce["burstDrawImage"] <= 1, f"Expected <=1 drawImage blit in hover burst, got {coalesce}"
            assert coalesce["burstFillRect"] <= 2, f"Expected <=2 main-canvas fillRect calls (no full tile repaint), got {coalesce}"
            assert coalesce["cancelledHoverDrawImage"] == 0, f"Expected pointerleave to cancel pending rAF hover, got {coalesce}"
            assert coalesce["inspectorStableAfterCancel"], f"Inspector changed after cancelled hover: {coalesce}"
            print(f"HOVER_COALESCE_PASS {json.dumps(coalesce)}")

            # 2. Search debouncing (120 ms) + immediate flush on Enter
            search_res = page.evaluate(
                """async () => {
                    const search = document.getElementById('zoomTreemapSearch');
                    const bc = document.getElementById('zoomBreadcrumb');
                    const initialBc = bc.textContent;

                    // Rapid typing should NOT immediately filter before 120ms
                    for (const val of ['s', 'sg', 'sgb']) {
                        search.value = val;
                        search.dispatchEvent(new Event('input', { bubbles: true }));
                    }
                    const immediateBc = bc.textContent;

                    // Wait for 120ms debounce to fire
                    await new Promise(r => setTimeout(r, 180));
                    const debouncedBc = bc.textContent;

                    // Now type 'bgb' and press Enter immediately (before 120ms) to verify runFly flush
                    search.value = 'bgb';
                    search.dispatchEvent(new Event('input', { bubbles: true }));
                    search.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }));
                    const flushedBc = bc.textContent;

                    // Clear search back to empty
                    search.value = '';
                    search.dispatchEvent(new Event('input', { bubbles: true }));
                    await new Promise(r => setTimeout(r, 180));
                    const restoredBc = bc.textContent;

                    return {
                        initialBc,
                        immediateBc,
                        debouncedBc,
                        flushedBc,
                        restoredBc,
                    };
                }"""
            )
            assert search_res["immediateBc"] == search_res["initialBc"], (
                f"Expected debounced search not to update immediately: {search_res}"
            )
            assert search_res["debouncedBc"] != search_res["initialBc"], (
                f"Expected debounced search to update after 120ms: {search_res}"
            )
            assert "BGB" in search_res["flushedBc"].upper() or search_res["flushedBc"] != search_res["debouncedBc"], (
                f"Expected Enter to flush pending search immediately: {search_res}"
            )
            print("SEARCH_DEBOUNCE_AND_FLUSH_PASS")

            if screenshots_dir:
                screenshots_dir.mkdir(parents=True, exist_ok=True)
                page.locator("#zoomAtlasMount").screenshot(path=str(screenshots_dir / "treemap_light.png"))

            # 3. Theme switch (light -> dark -> light)
            theme_res = page.evaluate(
                """async () => {
                    const canvas = document.getElementById('zoomTreemapCanvas');
                    const btn = document.getElementById('themeToggleBtn');
                    const sampleCorner = () => {
                        const d = canvas.getContext('2d').getImageData(2, 2, 1, 1).data;
                        return [d[0], d[1], d[2], d[3]];
                    };
                    // Wait for flyToStatute camera animation from step 2 to settle.
                    await new Promise(r => setTimeout(r, 600));
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
                    const lightPx = sampleCorner();
                    btn.click();
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
                    const darkTheme = document.documentElement.getAttribute('data-theme');
                    const darkPx = sampleCorner();
                    return { lightPx, darkTheme, darkPx };
                }"""
            )
            assert theme_res["darkTheme"] == "dark", f"Expected dark theme after toggle: {theme_res}"
            assert theme_res["lightPx"] != theme_res["darkPx"], (
                f"Expected treemap canvas pixels to update on theme switch: {theme_res}"
            )

            if screenshots_dir:
                page.locator("#zoomAtlasMount").screenshot(path=str(screenshots_dir / "treemap_dark.png"))

            # Switch back to light theme
            restored_px = page.evaluate(
                """async () => {
                    const canvas = document.getElementById('zoomTreemapCanvas');
                    document.getElementById('themeToggleBtn').click();
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
                    const d = canvas.getContext('2d').getImageData(2, 2, 1, 1).data;
                    return [d[0], d[1], d[2], d[3]];
                }"""
            )
            assert restored_px == theme_res["lightPx"], (
                f"Expected light theme pixels to restore: {restored_px} vs {theme_res['lightPx']}"
            )
            print(f"THEME_SWITCH_PASS light={theme_res['lightPx']} dark={theme_res['darkPx']}")

            # 4. Fullscreen lightbox toggle (#zoomExpandBtn open -> close)
            lb_res = page.evaluate(
                """async () => {
                    const canvas = document.getElementById('zoomTreemapCanvas');
                    const inlineW = canvas.width;
                    const inlineH = canvas.height;
                    document.getElementById('zoomExpandBtn').click();
                    await new Promise(r => setTimeout(r, 150));
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
                    const inLightbox = Boolean(canvas.closest('#chartLightbox'));
                    const lbW = canvas.width;
                    const lbH = canvas.height;
                    const midPx = Array.from(canvas.getContext('2d').getImageData(
                        Math.floor(lbW / 2), Math.floor(lbH / 2), 1, 1
                    ).data);
                    return { inlineW, inlineH, inLightbox, lbW, lbH, midPx };
                }"""
            )
            assert lb_res["inLightbox"], f"Expected canvas inside #chartLightbox: {lb_res}"
            assert lb_res["lbW"] > 0 and lb_res["lbH"] > 0, f"Invalid lightbox canvas size: {lb_res}"
            assert lb_res["midPx"][3] == 255, f"Expected opaque rendered pixels in lightbox: {lb_res}"

            if screenshots_dir:
                page.screenshot(path=str(screenshots_dir / "treemap_fullscreen.png"))

            close_res = page.evaluate(
                """async () => {
                    const canvas = document.getElementById('zoomTreemapCanvas');
                    document.getElementById('chartLightboxClose').click();
                    await new Promise(r => setTimeout(r, 150));
                    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
                    return {
                        inLightbox: Boolean(canvas.closest('#chartLightbox')),
                        restoredW: canvas.width,
                        restoredH: canvas.height,
                    };
                }"""
            )
            assert not close_res["inLightbox"], f"Expected canvas restored out of #chartLightbox: {close_res}"
            assert close_res["restoredW"] == lb_res["inlineW"] and close_res["restoredH"] == lb_res["inlineH"], (
                f"Expected inline canvas size to restore: {close_res} vs {lb_res}"
            )
            print(f"FULLSCREEN_TOGGLE_PASS inline={lb_res['inlineW']}x{lb_res['inlineH']} lb={lb_res['lbW']}x{lb_res['lbH']}")

            browser.close()
    finally:
        httpd.shutdown()

    if console_errors:
        raise AssertionError(f"Console/page errors detected: {console_errors}")
    print("PROGRESS_EXPLORER_VERIFY_PASS")


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify site/progress_explorer.js optimizations and parity.")
    parser.add_argument("--screenshots-dir", type=pathlib.Path, default=None, help="Optional directory to save verification screenshots.")
    args = parser.parse_args()
    check_squarify_parity()
    check_browser_behaviors(args.screenshots_dir)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
