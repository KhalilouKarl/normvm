#!/usr/bin/env python3
"""Headless Python Playwright site quality gate and LOOP_STATE.md ratchet verifier.

Serves `site/` over a local loopback HTTP server and audits all public HTML pages
across desktop (1440x900), mobile (375x812), and narrow reflow (320x568) viewports
in both light and dark color schemes.

Metrics enforced against the monotone ratchet ledger in `LOOP_STATE.md`:
  - desktop_scroll_cls
  - mobile_scroll_cls
  - undersized_mobile_tap_targets
  - console_and_http_errors
  - wcag_contrast_failures
  - clipped_canvas_or_svg
  - horizontal_overflow_pages
  - external_network_requests
"""
from __future__ import annotations

import argparse
from collections import Counter
import functools
import http.server
import json
import math
import pathlib
import re
import socketserver
import sys
import tempfile
import threading
from dataclasses import dataclass
from typing import Any
from urllib.parse import urlparse

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEFAULT_SITE_DIR = ROOT / "site"
DEFAULT_LEDGER = ROOT / "LOOP_STATE.md"
DEFAULT_SCREENSHOT_DIR = ROOT / "site-quality-artifacts"

DEFAULT_PAGES: tuple[str, ...] = (
    "index.html",
    "about.html",
    "de/index.html",
    "de/about.html",
    "explorers/pflichtenkollision_de_explorer.html",
    "explorers/corporate_deal_de_explorer.html",
    "explorers/all_laws_coverage_treemap.html",
    "explorers/sgb2_reform_2026_sidecar.html",
)

VIEWPORTS: tuple[dict[str, Any], ...] = (
    {"name": "desktop", "width": 1440, "height": 900, "is_mobile": False},
    {"name": "mobile", "width": 375, "height": 812, "is_mobile": True},
    {"name": "narrow", "width": 320, "height": 568, "is_mobile": True},
)

COLOR_SCHEMES: tuple[str, ...] = ("light", "dark")

ATLAS_DRAWER_PAGES: frozenset[str] = frozenset({"index.html", "de/index.html"})

REQUIRED_METRICS: tuple[str, ...] = (
    "desktop_scroll_cls",
    "mobile_scroll_cls",
    "undersized_mobile_tap_targets",
    "console_and_http_errors",
    "wcag_contrast_failures",
    "clipped_canvas_or_svg",
    "horizontal_overflow_pages",
    "external_network_requests",
)

FLOAT_METRICS: frozenset[str] = frozenset({"desktop_scroll_cls", "mobile_scroll_cls"})

CLS_INIT_SCRIPT = r"""
(() => {
  window.__normvmClsEntries = [];
  window.__normvmClsTotal = 0;
  try {
    const observer = new PerformanceObserver((list) => {
      for (const entry of list.getEntries()) {
        if (!entry.hadRecentInput) {
          window.__normvmClsTotal += entry.value;
          window.__normvmClsEntries.push({
            value: entry.value,
            startTime: entry.startTime,
          });
        }
      }
    });
    observer.observe({ type: 'layout-shift', buffered: true });
  } catch (_) {}
})();
"""

DOM_AUDIT_JS = r"""
({ isMobile, checkTapTargets }) => {
  const vw = window.innerWidth;
  const vh = window.innerHeight;
  const scrollWidth = document.documentElement.scrollWidth;
  const horizontalOverflow = scrollWidth > vw;

  function cssSelector(el) {
    if (!el || el.nodeType !== 1) return '';
    if (el.id) return `${el.tagName.toLowerCase()}#${el.id}`;
    const cls = typeof el.className === 'string'
      ? el.className.trim().split(/\s+/).filter(Boolean).slice(0, 2).join('.')
      : '';
    return cls ? `${el.tagName.toLowerCase()}.${cls}` : el.tagName.toLowerCase();
  }

  function isElementHidden(el, style) {
    if (!style) style = window.getComputedStyle(el);
    if (style.display === 'none' || style.visibility === 'hidden') return true;
    if (parseFloat(style.opacity || '1') <= 0.01) return true;
    if (el.hasAttribute('hidden') || el.getAttribute('aria-hidden') === 'true') {
      // Allow checking visible decorative SVGs only if not aria-hidden; skip aria-hidden for a11y checks
      return true;
    }
    const r = el.getBoundingClientRect();
    if (r.width <= 0.5 || r.height <= 0.5) return true;
    // Skip visually-hidden / sr-only / off-screen skip-links
    if (r.width <= 2 && r.height <= 2) return true;
    if (style.clip === 'rect(0px, 0px, 0px, 0px)' || style.clipPath === 'inset(50%)') return true;
    if (el.classList && (el.classList.contains('sr-only') || el.classList.contains('skip-link'))) {
      if (r.bottom <= 0 || r.right <= 0 || r.left < -100 || r.top < -100) return true;
    }
    return false;
  }

  function parseRgba(str) {
    if (!str || str === 'none' || str === 'transparent') return null;
    const m = str.match(/rgba?\(\s*([\d.]+)\s*,\s*([\d.]+)\s*,\s*([\d.]+)(?:\s*,\s*([\d.]+))?\s*\)/i);
    if (m) {
      return {
        r: parseFloat(m[1]),
        g: parseFloat(m[2]),
        b: parseFloat(m[3]),
        a: m[4] !== undefined ? parseFloat(m[4]) : 1.0,
      };
    }
    const m2 = str.match(/rgba?\(\s*([\d.]+)\s+([\d.]+)\s+([\d.]+)(?:\s*\/\s*([\d.]+%?))?\s*\)/i);
    if (m2) {
      let a = 1.0;
      if (m2[4] !== undefined) {
        a = m2[4].endsWith('%') ? parseFloat(m2[4]) / 100.0 : parseFloat(m2[4]);
      }
      return { r: parseFloat(m2[1]), g: parseFloat(m2[2]), b: parseFloat(m2[3]), a };
    }
    return null;
  }

  function composite(fg, bg) {
    const a = fg.a + bg.a * (1 - fg.a);
    if (a <= 0) return { r: 255, g: 255, b: 255, a: 1 };
    return {
      r: (fg.r * fg.a + bg.r * bg.a * (1 - fg.a)) / a,
      g: (fg.g * fg.a + bg.g * bg.a * (1 - fg.a)) / a,
      b: (fg.b * fg.a + bg.b * bg.a * (1 - fg.a)) / a,
      a,
    };
  }

  function resolveEffectiveBg(el) {
    const layers = [];
    let cur = el;
    while (cur && cur.nodeType === 1) {
      const st = window.getComputedStyle(cur);
      const bg = parseRgba(st.backgroundColor);
      if (bg && bg.a > 0) {
        layers.push(bg);
        if (bg.a >= 0.999) break;
      }
      cur = cur.parentElement;
    }
    const isDark = document.documentElement.getAttribute('data-theme') === 'dark';
    let acc = isDark ? { r: 18, g: 18, b: 18, a: 1 } : { r: 255, g: 255, b: 255, a: 1 };
    for (let i = layers.length - 1; i >= 0; i--) {
      acc = composite(layers[i], acc);
    }
    return acc;
  }

  function relLuminance(c) {
    const f = (v) => {
      const s = v / 255.0;
      return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
    };
    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
  }

  function contrastRatio(c1, c2) {
    const l1 = relLuminance(c1);
    const l2 = relLuminance(c2);
    const hi = Math.max(l1, l2);
    const lo = Math.min(l1, l2);
    return (hi + 0.05) / (lo + 0.05);
  }

  // 1. Mobile interactive tap target audit (44x44px minimum)
  const undersizedTapTargets = [];
  if (isMobile && checkTapTargets) {
    const interactive = document.querySelectorAll(
      'a[href], button, input:not([type="hidden"]), select, textarea, summary, [role="button"], [role="link"], [role="tab"]'
    );
    for (const el of interactive) {
      const st = window.getComputedStyle(el);
      if (isElementHidden(el, st)) continue;
      const r = el.getBoundingClientRect();
      if (r.width < 44 - 0.5 || r.height < 44 - 0.5) {
        undersizedTapTargets.push({
          selector: cssSelector(el),
          width: Math.round(r.width * 10) / 10,
          height: Math.round(r.height * 10) / 10,
          text: (el.innerText || el.getAttribute('aria-label') || '').trim().slice(0, 40),
        });
      }
    }
  }

  // 2. WCAG AA text & SVG contrast audit
  const contrastFailures = [];
  const allEls = document.querySelectorAll('body *');
  for (const el of allEls) {
    const tag = el.tagName.toLowerCase();
    if (tag === 'script' || tag === 'style' || tag === 'noscript' || tag === 'template') continue;
    if (el.closest('svg')) continue; // SVGs audited separately below
    let hasDirectText = false;
    for (const node of el.childNodes) {
      if (node.nodeType === 3 && node.nodeValue && node.nodeValue.trim().length > 0) {
        hasDirectText = true;
        break;
      }
    }
    if (!hasDirectText) continue;
    const st = window.getComputedStyle(el);
    if (isElementHidden(el, st)) continue;
    const fgRaw = parseRgba(st.color);
    if (!fgRaw || fgRaw.a <= 0.01) continue;
    const bg = resolveEffectiveBg(el);
    const fg = fgRaw.a < 0.999 ? composite(fgRaw, bg) : fgRaw;
    const ratio = contrastRatio(fg, bg);
    const fontSize = parseFloat(st.fontSize || '16');
    const fontWeight = parseInt(st.fontWeight || '400', 10) || 400;
    const isLarge = fontSize >= 24.0 || (fontSize >= 18.66 && fontWeight >= 700);
    const threshold = isLarge ? 3.0 : 4.5;
    if (ratio < threshold - 0.05) {
      contrastFailures.push({
        kind: 'text',
        selector: cssSelector(el),
        ratio: Math.round(ratio * 100) / 100,
        threshold,
        text: (el.innerText || '').trim().slice(0, 40),
      });
    }
  }

  // Audit SVG text and graphic primitives
  const svgs = document.querySelectorAll('svg');
  for (const svg of svgs) {
    const svgStyle = window.getComputedStyle(svg);
    if (svgStyle.display === 'none' || svgStyle.visibility === 'hidden' || parseFloat(svgStyle.opacity || '1') <= 0.01) {
      continue;
    }
    const svgRect = svg.getBoundingClientRect();
    if (svgRect.width <= 1 || svgRect.height <= 1) continue;
    const svgArea = svgRect.width * svgRect.height;
    const baseBg = resolveEffectiveBg(svg);

    // Detect if SVG has a full-bleed background <rect>
    let effectiveSvgBg = baseBg;
    const bgRects = svg.querySelectorAll(':scope > rect');
    for (const br of bgRects) {
      const brRect = br.getBoundingClientRect();
      if (brRect.width * brRect.height >= svgArea * 0.75) {
        const brFill = parseRgba(window.getComputedStyle(br).fill);
        if (brFill && brFill.a > 0.5) {
          effectiveSvgBg = brFill.a < 0.999 ? composite(brFill, baseBg) : brFill;
          break;
        }
      }
    }

    const svgItems = svg.querySelectorAll('text, tspan, path, rect, circle, ellipse, line, polygon, polyline');
    for (const item of svgItems) {
      const itTag = item.tagName.toLowerCase();
      const itStyle = window.getComputedStyle(item);
      if (itStyle.display === 'none' || itStyle.visibility === 'hidden' || parseFloat(itStyle.opacity || '1') <= 0.01) {
        continue;
      }
      const itRect = item.getBoundingClientRect();
      if (itRect.width <= 0.5 && itRect.height <= 0.5) continue;
      // Skip full-bleed background rects
      if (itTag === 'rect' && (itRect.width * itRect.height) >= svgArea * 0.75) continue;

      if (itTag === 'text' || itTag === 'tspan') {
        const txt = (item.textContent || '').trim();
        if (!txt) continue;
        const fill = parseRgba(itStyle.fill);
        if (!fill || fill.a <= 0.01) continue;
        const fg = fill.a < 0.999 ? composite(fill, effectiveSvgBg) : fill;
        const ratio = contrastRatio(fg, effectiveSvgBg);
        const fontSize = parseFloat(itStyle.fontSize || '12');
        const fontWeight = parseInt(itStyle.fontWeight || '400', 10) || 400;
        const threshold = (fontSize >= 24.0 || (fontSize >= 18.66 && fontWeight >= 700)) ? 3.0 : 4.5;
        if (ratio < threshold - 0.05) {
          contrastFailures.push({
            kind: 'svg-text',
            selector: `${cssSelector(svg)} ${cssSelector(item)}`,
            ratio: Math.round(ratio * 100) / 100,
            threshold,
            text: txt.slice(0, 40),
          });
        }
      } else {
        // Graphical primitive: check stroke if present, else fill
        const stroke = parseRgba(itStyle.stroke);
        const strokeWidth = parseFloat(itStyle.strokeWidth || '0');
        const fill = parseRgba(itStyle.fill);
        let paint = null;
        if (stroke && stroke.a > 0.05 && strokeWidth > 0) {
          paint = stroke;
        } else if (fill && fill.a > 0.05) {
          paint = fill;
        }
        if (!paint) continue;
        // Skip hairline/grid lines with very low opacity (e.g. subtle axis gridlines < 0.25)
        if (paint.a < 0.25) continue;
        const fg = paint.a < 0.999 ? composite(paint, effectiveSvgBg) : paint;
        const ratio = contrastRatio(fg, effectiveSvgBg);
        const threshold = 3.0;
        if (ratio < threshold - 0.05) {
          contrastFailures.push({
            kind: 'svg-graphic',
            selector: `${cssSelector(svg)} ${cssSelector(item)}`,
            ratio: Math.round(ratio * 100) / 100,
            threshold,
            text: '',
          });
        }
      }
    }
  }

  // 3. Clipped canvas or SVG detection
  const clippedElements = [];
  const mediaEls = document.querySelectorAll('canvas, svg');
  for (const el of mediaEls) {
    const st = window.getComputedStyle(el);
    if (st.display === 'none' || st.visibility === 'hidden' || parseFloat(st.opacity || '1') <= 0.01) {
      continue;
    }
    if (el.getAttribute('aria-hidden') === 'true') continue;
    const r = el.getBoundingClientRect();
    let reason = null;
    if (el.tagName.toLowerCase() === 'canvas' && (el.width === 0 || el.height === 0 || r.width <= 0 || r.height <= 0)) {
      reason = `zero-size canvas (${el.width}x${el.height}, rect ${Math.round(r.width)}x${Math.round(r.height)})`;
    } else if (r.width <= 0 || r.height <= 0) {
      reason = `zero-size svg (${Math.round(r.width)}x${Math.round(r.height)})`;
    } else if (r.right > vw + 1.5 || r.left < -1.5) {
      reason = `viewport clip (left=${Math.round(r.left)}, right=${Math.round(r.right)}, vw=${vw})`;
    } else {
      let anc = el.parentElement;
      while (anc && anc !== document.documentElement) {
        const ast = window.getComputedStyle(anc);
        const ox = ast.overflowX;
        const oy = ast.overflowY;
        if (ox === 'hidden' || ox === 'clip' || oy === 'hidden' || oy === 'clip') {
          const ar = anc.getBoundingClientRect();
          if (ar.width > 0 && ar.height > 0) {
            const clipX = (ox === 'hidden' || ox === 'clip') && (r.right > ar.right + 2 || r.left < ar.left - 2);
            const clipY = (oy === 'hidden' || oy === 'clip') && (r.bottom > ar.bottom + 2 || r.top < ar.top - 2);
            if (clipX || clipY) {
              reason = `ancestor overflow clip by ${cssSelector(anc)} (el=${Math.round(r.width)}x${Math.round(r.height)}, box=${Math.round(ar.width)}x${Math.round(ar.height)})`;
              break;
            }
          }
        }
        anc = anc.parentElement;
      }
    }
    if (reason) {
      clippedElements.push({
        selector: cssSelector(el),
        reason,
      });
    }
  }

  return {
    vw,
    vh,
    scrollWidth,
    horizontalOverflow,
    undersizedTapTargets,
    contrastFailures,
    clippedElements,
  };
}
"""


@dataclass(frozen=True)
class LedgerEntry:
    metric: str
    ceiling: float
    unit: str
    notes: str


def parse_loop_state(markdown_text: str) -> dict[str, LedgerEntry]:
    """Parse machine-readable metric ceilings from LOOP_STATE.md."""
    entries: dict[str, LedgerEntry] = {}
    in_table = False
    for raw_line in markdown_text.splitlines():
        line = raw_line.strip()
        if not line.startswith("|"):
            if in_table and entries:
                break
            continue
        cells = [c.strip() for c in line.strip("|").split("|")]
        if len(cells) < 3:
            continue
        first = cells[0].strip("`").strip()
        if first.lower() == "metric" or set(first) <= {"-", ":"}:
            in_table = True
            continue
        if not in_table:
            continue
        metric_name = first
        raw_val = cells[1].strip("`").strip()
        try:
            ceiling = float(raw_val)
        except ValueError as exc:
            raise ValueError(f"Invalid numeric ceiling for metric {metric_name!r}: {raw_val!r}") from exc
        if math.isnan(ceiling) or math.isinf(ceiling) or ceiling < 0:
            raise ValueError(f"Ceiling must be finite and >= 0 for {metric_name!r}: {ceiling}")
        unit = cells[2].strip("`").strip()
        notes = cells[3].strip() if len(cells) > 3 else ""
        if metric_name in entries:
            raise ValueError(f"Duplicate metric in LOOP_STATE.md: {metric_name!r}")
        entries[metric_name] = LedgerEntry(
            metric=metric_name,
            ceiling=ceiling,
            unit=unit,
            notes=notes,
        )

    missing = [m for m in REQUIRED_METRICS if m not in entries]
    if missing:
        raise ValueError(f"LOOP_STATE.md missing required metrics: {missing}")
    return entries


def evaluate_ratchet(
    measured: dict[str, float | int],
    ledger: dict[str, LedgerEntry],
) -> tuple[bool, list[str], list[str]]:
    """Compare measured metrics against LOOP_STATE.md ceilings.

    Returns (passed, regressions, improvements).
    """
    regressions: list[str] = []
    improvements: list[str] = []

    for metric in REQUIRED_METRICS:
        if metric not in measured:
            regressions.append(f"{metric}: missing measured value")
            continue
        val = float(measured[metric])
        ceiling = ledger[metric].ceiling
        if metric in FLOAT_METRICS:
            val_cmp = round(val, 5)
            ceil_cmp = round(ceiling, 5)
            if val_cmp > ceil_cmp:
                regressions.append(
                    f"{metric}: measured={val_cmp:.5f} > ceiling={ceil_cmp:.5f} "
                    f"(+{val_cmp - ceil_cmp:.5f} regression)"
                )
            elif val_cmp < ceil_cmp - 1e-4:
                improvements.append(
                    f"{metric}: improved from {ceil_cmp:.5f} to {val_cmp:.5f} "
                    f"-> lower ceiling in LOOP_STATE.md to {val_cmp:.5f}"
                )
        else:
            val_int = int(val)
            ceil_int = int(ceiling)
            if val_int > ceil_int:
                regressions.append(
                    f"{metric}: measured={val_int} > ceiling={ceil_int} "
                    f"(+{val_int - ceil_int} regression)"
                )
            elif val_int < ceil_int:
                improvements.append(
                    f"{metric}: improved from {ceil_int} to {val_int} "
                    f"-> lower ceiling in LOOP_STATE.md to {val_int}"
                )

    return len(regressions) == 0, regressions, improvements


def is_external_request_url(url: str) -> bool:
    """Return True if a request URL targets a non-loopback network host."""
    parsed = urlparse(url)
    scheme = (parsed.scheme or "").lower()
    if scheme in {"data", "blob", "about", "javascript", "file"}:
        return False
    if scheme in {"http", "https", "ws", "wss"}:
        host = (parsed.hostname or "").lower()
        return host not in {"127.0.0.1", "localhost", "::1"}
    return False


class _QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format: str, *args: Any) -> None:  # noqa: A002
        return


class _ThreadingTCPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    allow_reuse_address = True
    daemon_threads = True


def start_local_server(site_dir: pathlib.Path) -> tuple[_ThreadingTCPServer, int]:
    handler = functools.partial(_QuietHandler, directory=str(site_dir))
    server = _ThreadingTCPServer(("127.0.0.1", 0), handler)
    port = int(server.server_address[1])
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    return server, port


def _scroll_and_measure_cls(page: Any) -> tuple[float, float]:
    """Measure initial CLS and scroll-triggered CLS across all page sections."""
    initial_cls = float(page.evaluate("() => window.__normvmClsTotal || 0"))
    page.evaluate(
        """async () => {
          const maxScroll = Math.max(0, document.documentElement.scrollHeight - window.innerHeight);
          if (maxScroll <= 0) return;
          const naturalSteps = Math.ceil(maxScroll / Math.max(250, Math.floor(window.innerHeight * 0.85)));
          const steps = Math.min(14, Math.max(1, naturalSteps));
          for (let i = 1; i <= steps; i++) {
            const y = Math.round((maxScroll * i) / steps);
            window.scrollTo(0, y);
            await new Promise((r) => setTimeout(r, 60));
          }
          await new Promise((r) => setTimeout(r, 120));
        }"""
    )
    scroll_cls = float(page.evaluate("() => window.__normvmClsTotal || 0"))
    return round(initial_cls, 5), round(scroll_cls, 5)


def _apply_theme_before_load(context: Any, theme: str) -> None:
    if theme == "dark":
        context.add_init_script(
            """() => {
              try { localStorage.setItem('normvm_theme', 'dark'); } catch (_) {}
              document.addEventListener('DOMContentLoaded', () => {
                document.documentElement.setAttribute('data-theme', 'dark');
              });
            }"""
        )
    else:
        context.add_init_script(
            """() => {
              try { localStorage.setItem('normvm_theme', 'light'); } catch (_) {}
              document.addEventListener('DOMContentLoaded', () => {
                if (document.documentElement.getAttribute('data-theme') === 'dark') {
                  document.documentElement.setAttribute('data-theme', 'light');
                }
              });
            }"""
        )


def _slugify(page_rel: str, viewport_name: str, theme: str) -> str:
    clean = re.sub(r"[^a-zA-Z0-9]+", "_", page_rel).strip("_")
    return f"{clean}__{viewport_name}__{theme}"


def _contrast_failure_key(cf: dict[str, Any]) -> tuple[Any, ...]:
    return (
        cf.get("kind"),
        cf.get("selector"),
        cf.get("ratio"),
        cf.get("threshold"),
        cf.get("text"),
    )


def _diff_new_contrast_failures(
    baseline_failures: list[dict[str, Any]],
    expanded_failures: list[dict[str, Any]],
) -> list[dict[str, Any]]:
    """Return contrast failures newly revealed after expanding interactive drawers."""
    remaining = Counter(_contrast_failure_key(cf) for cf in baseline_failures)
    added: list[dict[str, Any]] = []
    for cf in expanded_failures:
        key = _contrast_failure_key(cf)
        if remaining[key] > 0:
            remaining[key] -= 1
        else:
            added.append(cf)
    return added


def _audit_expanded_atlas_drawer(page: Any, is_mobile: bool) -> dict[str, Any] | None:
    """Expand the Progress Atlas drawer and run DOM_AUDIT_JS on the revealed DOM."""
    toggle = page.locator('[data-atlas-drill-toggle="open"]')
    if toggle.count() == 0:
        page.evaluate(
            "() => document.getElementById('progressAtlasStage')?.scrollIntoView({ behavior: 'instant' })"
        )
        try:
            toggle.first.wait_for(state="attached", timeout=3000)
        except Exception:
            return None
    if toggle.count() == 0:
        return None
    toggle.first.click()
    try:
        page.locator("button.book-bar-row").first.wait_for(state="attached", timeout=3000)
    except Exception:
        pass
    page.wait_for_timeout(100)
    return page.evaluate(
        DOM_AUDIT_JS,
        {"isMobile": is_mobile, "checkTapTargets": False},
    )


def _capture_screenshots_for_runs(
    site_dir: pathlib.Path,
    runs_to_capture: list[dict[str, Any]],
    screenshot_dir: pathlib.Path,
) -> list[str]:
    """Capture viewport and full-page PNG screenshots for the specified audit runs."""
    if not runs_to_capture:
        return []
    from playwright.sync_api import sync_playwright

    screenshot_dir.mkdir(parents=True, exist_ok=True)
    server, port = start_local_server(site_dir)
    base_url = f"http://127.0.0.1:{port}"
    saved: list[str] = []
    vp_map = {v["name"]: v for v in VIEWPORTS}

    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(headless=True)
            try:
                for run in runs_to_capture:
                    vp = vp_map[run["viewport"]]
                    theme = run["theme"]
                    rel_path = run["page"]
                    context = browser.new_context(
                        viewport={"width": vp["width"], "height": vp["height"]},
                        color_scheme=theme,
                        is_mobile=vp["is_mobile"],
                        has_touch=vp["is_mobile"],
                    )
                    _apply_theme_before_load(context, theme)
                    try:
                        page = context.new_page()
                        page.goto(f"{base_url}/{rel_path}", wait_until="load", timeout=15000)
                        page.wait_for_timeout(200)
                        if theme == "dark":
                            page.evaluate("() => document.documentElement.setAttribute('data-theme', 'dark')")
                        page.wait_for_timeout(80)
                        slug = _slugify(rel_path, vp["name"], theme)
                        vp_shot = screenshot_dir / f"{slug}__viewport.png"
                        fp_shot = screenshot_dir / f"{slug}__fullpage.png"
                        page.screenshot(path=str(vp_shot), full_page=False)
                        page.screenshot(path=str(fp_shot), full_page=True)
                        saved.extend([str(vp_shot), str(fp_shot)])
                        page.close()
                    finally:
                        context.close()
            finally:
                browser.close()
    finally:
        server.shutdown()
        server.server_close()
    return saved


def audit_site(
    site_dir: pathlib.Path,
    pages: list[str],
    screenshot_dir: pathlib.Path | None = None,
    save_screenshots_always: bool = False,
) -> dict[str, Any]:
    """Run full Playwright audit across pages, viewports, and light/dark themes."""
    from playwright.sync_api import sync_playwright

    server, port = start_local_server(site_dir)
    base_url = f"http://127.0.0.1:{port}"
    run_details: list[dict[str, Any]] = []

    desktop_max_cls = 0.0
    mobile_max_cls = 0.0
    total_undersized_taps = 0
    total_console_http_errors = 0
    total_contrast_failures = 0
    total_clipped_elements = 0
    total_horizontal_overflow = 0
    total_external_requests = 0

    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(headless=True)
            try:
                for vp in VIEWPORTS:
                    for theme in COLOR_SCHEMES:
                        context = browser.new_context(
                            viewport={"width": vp["width"], "height": vp["height"]},
                            color_scheme=theme,
                            is_mobile=vp["is_mobile"],
                            has_touch=vp["is_mobile"],
                        )
                        _apply_theme_before_load(context, theme)
                        context.add_init_script(CLS_INIT_SCRIPT)
                        try:
                            for rel_path in pages:
                                url = f"{base_url}/{rel_path}"
                                page = context.new_page()
                                console_errors: list[str] = []
                                http_errors: list[str] = []
                                external_requests: list[str] = []

                                def on_console(msg: Any) -> None:
                                    if msg.type == "error":
                                        console_errors.append(msg.text)

                                def on_pageerror(err: Any) -> None:
                                    console_errors.append(f"pageerror: {err}")

                                def on_request(req: Any) -> None:
                                    if is_external_request_url(req.url):
                                        external_requests.append(req.url)

                                def on_response(resp: Any) -> None:
                                    if resp.status >= 400:
                                        http_errors.append(f"{resp.status} {resp.url}")

                                page.on("console", on_console)
                                page.on("pageerror", on_pageerror)
                                page.on("request", on_request)
                                page.on("response", on_response)

                                page.goto(url, wait_until="load", timeout=15000)
                                page.wait_for_timeout(450 if rel_path.startswith("explorers/") else 200)

                                # Ensure dark/light theme attribute is applied even if page script overwrote it
                                if theme == "dark":
                                    page.evaluate("() => document.documentElement.setAttribute('data-theme', 'dark')")
                                else:
                                    page.evaluate(
                                        """() => {
                                          if (document.documentElement.getAttribute('data-theme') === 'dark') {
                                            document.documentElement.setAttribute('data-theme', 'light');
                                          }
                                        }"""
                                    )
                                page.wait_for_timeout(60)

                                initial_cls, scroll_cls = _scroll_and_measure_cls(page)

                                # Scroll back to top before DOM measurements and screenshots
                                page.evaluate("() => window.scrollTo(0, 0)")
                                page.wait_for_timeout(40)

                                dom = page.evaluate(
                                    DOM_AUDIT_JS,
                                    {"isMobile": vp["is_mobile"], "checkTapTargets": vp["is_mobile"]},
                                )

                                if vp["is_mobile"]:
                                    mobile_max_cls = max(mobile_max_cls, scroll_cls)
                                else:
                                    desktop_max_cls = max(desktop_max_cls, scroll_cls)

                                screenshots: list[str] = []
                                if screenshot_dir is not None and save_screenshots_always:
                                    screenshot_dir.mkdir(parents=True, exist_ok=True)
                                    slug = _slugify(rel_path, vp["name"], theme)
                                    vp_shot = screenshot_dir / f"{slug}__viewport.png"
                                    fp_shot = screenshot_dir / f"{slug}__fullpage.png"
                                    page.screenshot(path=str(vp_shot), full_page=False)
                                    page.screenshot(path=str(fp_shot), full_page=True)
                                    screenshots = [str(vp_shot), str(fp_shot)]

                                contrast_failures = list(dom["contrastFailures"])
                                if rel_path in ATLAS_DRAWER_PAGES:
                                    expanded_dom = _audit_expanded_atlas_drawer(page, vp["is_mobile"])
                                    if expanded_dom is not None:
                                        contrast_failures.extend(
                                            _diff_new_contrast_failures(
                                                dom["contrastFailures"],
                                                expanded_dom["contrastFailures"],
                                            )
                                        )

                                tap_count = len(dom["undersizedTapTargets"])
                                err_count = len(console_errors) + len(http_errors)
                                contrast_count = len(contrast_failures)
                                clip_count = len(dom["clippedElements"])
                                overflow_flag = 1 if dom["horizontalOverflow"] else 0
                                ext_count = len(external_requests)

                                total_undersized_taps += tap_count
                                total_console_http_errors += err_count
                                total_contrast_failures += contrast_count
                                total_clipped_elements += clip_count
                                total_horizontal_overflow += overflow_flag
                                total_external_requests += ext_count

                                run_details.append(
                                    {
                                        "page": rel_path,
                                        "viewport": vp["name"],
                                        "width": vp["width"],
                                        "height": vp["height"],
                                        "theme": theme,
                                        "initial_cls": initial_cls,
                                        "scroll_cls": scroll_cls,
                                        "scroll_width": dom["scrollWidth"],
                                        "horizontal_overflow": dom["horizontalOverflow"],
                                        "undersized_tap_targets": dom["undersizedTapTargets"],
                                        "console_errors": console_errors,
                                        "http_errors": http_errors,
                                        "external_requests": external_requests,
                                        "contrast_failures": contrast_failures,
                                        "clipped_elements": dom["clippedElements"],
                                        "screenshots": screenshots,
                                    }
                                )
                                page.close()
                        finally:
                            context.close()
            finally:
                browser.close()
    finally:
        server.shutdown()
        server.server_close()

    summary = {
        "desktop_scroll_cls": round(desktop_max_cls, 5),
        "mobile_scroll_cls": round(mobile_max_cls, 5),
        "undersized_mobile_tap_targets": total_undersized_taps,
        "console_and_http_errors": total_console_http_errors,
        "wcag_contrast_failures": total_contrast_failures,
        "clipped_canvas_or_svg": total_clipped_elements,
        "horizontal_overflow_pages": total_horizontal_overflow,
        "external_network_requests": total_external_requests,
    }
    return {
        "pages_audited": len(pages),
        "matrix_runs": len(run_details),
        "summary": summary,
        "runs": run_details,
    }


def _print_diagnostics(report: dict[str, Any]) -> None:
    """Print concise failing selectors and error details for triage."""
    for run in report["runs"]:
        label = f"{run['page']} [{run['viewport']}/{run['theme']}]"
        if run["horizontal_overflow"]:
            print(
                f"  OVERFLOW {label}: scrollWidth={run['scroll_width']} > viewport={run['width']}",
                file=sys.stderr,
            )
        for req in run["external_requests"]:
            print(f"  EXTERNAL_NET {label}: {req}", file=sys.stderr)
        for err in run["console_errors"]:
            print(f"  CONSOLE_ERR {label}: {err}", file=sys.stderr)
        for herr in run["http_errors"]:
            print(f"  HTTP_ERR {label}: {herr}", file=sys.stderr)
        for clip in run["clipped_elements"][:5]:
            print(f"  CLIPPED {label}: {clip['selector']} ({clip['reason']})", file=sys.stderr)
        for tap in run["undersized_tap_targets"][:5]:
            print(
                f"  SMALL_TAP {label}: {tap['selector']} ({tap['width']}x{tap['height']}px < 44x44px)",
                file=sys.stderr,
            )
        for cf in run["contrast_failures"][:5]:
            print(
                f"  CONTRAST {label}: {cf['kind']} {cf['selector']} ratio={cf['ratio']} < {cf['threshold']}",
                file=sys.stderr,
            )


def run_self_test() -> int:
    """Deterministic unit tests for LOOP_STATE.md parsing, ratchet regression, and improvements."""
    sample_md = """# NormVM Visual Quality Ratchet Ledger (`LOOP_STATE.md`)

| metric | ceiling | unit | notes |
| --- | --- | --- | --- |
| `desktop_scroll_cls` | `0.73000` | cls | max desktop scroll CLS |
| `mobile_scroll_cls` | `1.81000` | cls | max mobile scroll CLS |
| `undersized_mobile_tap_targets` | `48` | count | <44x44px targets |
| `console_and_http_errors` | `2` | count | console + 4xx/5xx |
| `wcag_contrast_failures` | `10` | count | AA contrast failures |
| `clipped_canvas_or_svg` | `2` | count | clipped graphics |
| `horizontal_overflow_pages` | `0` | count | strict zero |
| `external_network_requests` | `0` | count | strict air-gap |
"""
    ledger = parse_loop_state(sample_md)
    assert len(ledger) == len(REQUIRED_METRICS), f"unexpected ledger size: {len(ledger)}"
    assert abs(ledger["desktop_scroll_cls"].ceiling - 0.73) < 1e-9
    assert ledger["undersized_mobile_tap_targets"].ceiling == 48.0

    # 1. Exact ceiling match -> PASS, no regressions, no improvements
    baseline = {
        "desktop_scroll_cls": 0.73,
        "mobile_scroll_cls": 1.81,
        "undersized_mobile_tap_targets": 48,
        "console_and_http_errors": 2,
        "wcag_contrast_failures": 10,
        "clipped_canvas_or_svg": 2,
        "horizontal_overflow_pages": 0,
        "external_network_requests": 0,
    }
    ok, regs, imps = evaluate_ratchet(baseline, ledger)
    assert ok and not regs and not imps, f"Case 1 failed: ok={ok} regs={regs} imps={imps}"

    # 2. Regression above ceiling -> FAIL
    regressed = dict(baseline)
    regressed["mobile_scroll_cls"] = 1.95
    regressed["undersized_mobile_tap_targets"] = 49
    regressed["external_network_requests"] = 1
    ok2, regs2, _ = evaluate_ratchet(regressed, ledger)
    assert not ok2 and len(regs2) == 3, f"Case 2 failed: ok={ok2} regs={regs2}"

    # 3. Metric improvement below ceiling -> PASS + improvement prompts
    improved = dict(baseline)
    improved["desktop_scroll_cls"] = 0.05
    improved["undersized_mobile_tap_targets"] = 24
    ok3, regs3, imps3 = evaluate_ratchet(improved, ledger)
    assert ok3 and not regs3 and len(imps3) == 2, f"Case 3 failed: ok={ok3} regs={regs3} imps={imps3}"
    assert any("LOOP_STATE.md" in msg for msg in imps3)

    # 4. Malformed ledger missing required metrics -> ValueError
    try:
        parse_loop_state("| metric | ceiling | unit |\n| --- | --- | --- |\n| desktop_scroll_cls | 0.1 | cls |\n")
        raise AssertionError("Expected ValueError for incomplete ledger")
    except ValueError:
        pass

    # 5. Negative ceiling -> ValueError
    try:
        parse_loop_state(sample_md.replace("`0.73000`", "`-0.1`"))
        raise AssertionError("Expected ValueError for negative ceiling")
    except ValueError:
        pass

    # 6. External URL detector
    assert not is_external_request_url("http://127.0.0.1:8123/index.html")
    assert not is_external_request_url("http://localhost:8000/style.css")
    assert not is_external_request_url("data:image/svg+xml;base64,abc")
    assert not is_external_request_url("blob:http://127.0.0.1:8123/1234")
    assert is_external_request_url("https://cdn.example.com/font.woff2")
    assert is_external_request_url("http://fonts.googleapis.com/css")

    # 7. Expanded-drawer contrast diff avoids double-counting baseline failures
    base_cf = [{"kind": "text", "selector": "span", "ratio": 3.1, "threshold": 4.5, "text": "Base"}]
    drawer_cf = {"kind": "text", "selector": "strong", "ratio": 1.01, "threshold": 4.5, "text": "BGB"}
    diff_cf = _diff_new_contrast_failures(base_cf, [*base_cf, drawer_cf, drawer_cf])
    assert diff_cf == [drawer_cf, drawer_cf], f"Case 7 failed: {diff_cf}"
    assert _diff_new_contrast_failures(base_cf, list(base_cf)) == []

    print("SITE_QUALITY_SELF_TEST_PASS cases=7")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Run Python Playwright site quality gate against LOOP_STATE.md ratchet ceilings."
    )
    parser.add_argument("--self-test", action="store_true", help="Run deterministic unit tests and exit")
    parser.add_argument("--site-dir", type=pathlib.Path, default=DEFAULT_SITE_DIR, help="Path to site directory")
    parser.add_argument("--ledger", type=pathlib.Path, default=DEFAULT_LEDGER, help="Path to LOOP_STATE.md")
    parser.add_argument(
        "--pages",
        nargs="+",
        default=None,
        help="Optional relative HTML page paths under --site-dir (defaults to all 8 public site pages)",
    )
    parser.add_argument(
        "--screenshot-dir",
        type=pathlib.Path,
        default=None,
        help="Directory to write viewport & full-page PNG screenshots on failure",
    )
    parser.add_argument(
        "--save-screenshots-always",
        action="store_true",
        help="Capture screenshots for every run (not just failures)",
    )
    parser.add_argument("--json", type=pathlib.Path, default=None, help="Optional JSON report output path")
    parser.add_argument(
        "--no-ledger",
        action="store_true",
        help="Audit and print metrics without checking LOOP_STATE.md (for initial baseline seeding)",
    )
    args = parser.parse_args(argv)

    if args.self_test:
        return run_self_test()

    site_dir = args.site_dir.resolve()
    if not site_dir.is_dir():
        print(f"SITE_QUALITY_ERROR: site directory not found: {site_dir}", file=sys.stderr)
        return 2

    pages = list(args.pages) if args.pages else list(DEFAULT_PAGES)
    missing_pages = [p for p in pages if not (site_dir / p).is_file()]
    if missing_pages:
        print(f"SITE_QUALITY_ERROR: missing audited pages under {site_dir}: {missing_pages}", file=sys.stderr)
        return 2

    ledger: dict[str, LedgerEntry] | None = None
    if not args.no_ledger:
        ledger_path = args.ledger.resolve()
        if not ledger_path.is_file():
            print(f"SITE_QUALITY_ERROR: ratchet ledger not found: {ledger_path}", file=sys.stderr)
            return 2
        try:
            ledger = parse_loop_state(ledger_path.read_text(encoding="utf-8"))
        except ValueError as exc:
            print(f"SITE_QUALITY_ERROR: invalid LOOP_STATE.md: {exc}", file=sys.stderr)
            return 2

    # When checking against a ledger, capture screenshots into a staging dir if requested on failure
    use_temp_shots = False
    shot_dir = args.screenshot_dir
    if shot_dir is None and not args.no_ledger:
        shot_dir = pathlib.Path(tempfile.mkdtemp(prefix="normvm-site-quality-"))
        use_temp_shots = True

    report = audit_site(
        site_dir=site_dir,
        pages=pages,
        screenshot_dir=shot_dir,
        save_screenshots_always=args.save_screenshots_always,
    )
    summary = report["summary"]

    if args.json is not None:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        args.json.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    metrics_str = " ".join(
        f"{k}={summary[k]:.5f}" if k in FLOAT_METRICS else f"{k}={summary[k]}"
        for k in REQUIRED_METRICS
    )

    if args.no_ledger or ledger is None:
        print(f"SITE_QUALITY_BASELINE pages={report['pages_audited']} runs={report['matrix_runs']} {metrics_str}")
        return 0

    passed, regressions, improvements = evaluate_ratchet(summary, ledger)

    if improvements:
        for msg in improvements:
            print(f"SITE_QUALITY_IMPROVEMENT: {msg}")

    if not passed:
        print("SITE_QUALITY_GATE_FAIL: ratchet ceiling exceeded:", file=sys.stderr)
        for reg in regressions:
            print(f"  REGRESSION: {reg}", file=sys.stderr)
        _print_diagnostics(report)
        if shot_dir is not None and not args.save_screenshots_always:
            failing_runs = [
                r
                for r in report["runs"]
                if r["horizontal_overflow"]
                or r["external_requests"]
                or r["console_errors"]
                or r["http_errors"]
                or r["clipped_elements"]
                or r["undersized_tap_targets"]
                or r["contrast_failures"]
                or r["scroll_cls"] > 0
            ]
            if not failing_runs:
                failing_runs = report["runs"][:6]
            saved_shots = _capture_screenshots_for_runs(site_dir, failing_runs[:12], shot_dir)
            print(f"  SCREENSHOTS: captured {len(saved_shots)} PNGs in {shot_dir}", file=sys.stderr)
        elif shot_dir is not None and shot_dir.exists():
            print(f"  SCREENSHOTS: {shot_dir}", file=sys.stderr)
        return 1

    # Clean up temporary screenshot directory on pass when user did not explicitly request one
    if use_temp_shots and shot_dir is not None and shot_dir.exists():
        import shutil

        shutil.rmtree(shot_dir, ignore_errors=True)

    print(
        f"SITE_QUALITY_GATE_PASS pages={report['pages_audited']} runs={report['matrix_runs']} {metrics_str}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
