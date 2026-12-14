# NormVM Visual & Accessibility Ratchet Ledger (`LOOP_STATE.md`)

> **Research artifact — no legal or tax advice** (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB; *Forschungsartefakt, keine Rechts- oder Steuerberatung*).

This ledger enforces a **monotone quality ratchet** on `site/` via `scripts/verify_site_quality.py` (Python 3.12 + headless Playwright Chromium, zero Node.js/CDN dependencies).

- **Blocking rule:** Any pull request or push whose measured metric exceeds its recorded `ceiling` below fails CI (`site-browser-gate` in `.github/workflows/ci.yml`) and blocks GitHub Pages deployment (`.github/workflows/pages.yml`).
- **Ratchet rule:** Whenever a change improves a metric below its ceiling, `scripts/verify_site_quality.py` reports `SITE_QUALITY_IMPROVEMENT` and prompts the contributor to lower the ceiling in this file so future commits cannot reintroduce the defect.
- **Audit matrix:** 8 public HTML pages (`index.html`, `about.html`, `de/index.html`, `de/about.html`, and all 4 pages under `site/explorers/`) × 3 viewports (`1440x900` desktop, `375x812` mobile, `320x568` narrow reflow) × 2 color schemes (`light`, `dark`) = 48 rendered browser runs over a local loopback HTTP server.

## High-Water Metric Ceilings

| metric | ceiling | unit | notes |
| --- | --- | --- | --- |
| `desktop_scroll_cls` | `0.15500` | cls | Max scroll-triggered Cumulative Layout Shift across `1440x900` desktop runs (light & dark) |
| `mobile_scroll_cls` | `0.00500` | cls | Max scroll-triggered Cumulative Layout Shift across `375x812` & `320x568` mobile runs |
| `undersized_mobile_tap_targets` | `1230` | count | Cumulative visible interactive elements `< 44x44px` across mobile/narrow runs |
| `console_and_http_errors` | `0` | count | Strict zero: browser `console.error`, uncaught `pageerror`, and local HTTP 4xx/5xx responses |
| `wcag_contrast_failures` | `1325` | count | Cumulative visible text & SVG elements failing WCAG AA contrast (`4.5:1` text / `3.0:1` large & SVG graphics) |
| `clipped_canvas_or_svg` | `12` | count | Cumulative visible `<canvas>` or `<svg>` elements clipped by viewport/overflow or collapsed to `0x0` |
| `horizontal_overflow_pages` | `0` | count | Strict zero: rendered runs with `document.documentElement.scrollWidth > window.innerWidth` |
| `external_network_requests` | `0` | count | Strict zero: non-loopback HTTP(S)/WS requests (runtime parity with CSP `connect-src 'none'`) |

## Local Usage

```bash
python3 scripts/verify_site_quality.py --self-test
python3 scripts/verify_site_quality.py
```
