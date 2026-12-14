// Lazy-loaded Interactive 1x-16x Smooth-Zoom Rechtsgebiet & 6,153-Law Explorer + Chronological Proof Timeline
// Strictly air-gapped: ZERO fetch(), ZERO XMLHttpRequest, zero external network requests.
(function () {
  "use strict";

  const STATUS_META = {
    5: { key: "col", en: "Collision / Cliff Proved", de: "Kollision / Klippe bewiesen" },
    4: { key: "ver", en: "Verified Core (Lean 4 + Rust)", de: "Verifizierter Kern (Lean 4 + Rust)" },
    3: { key: "ir", en: "Quarantined IR Draft (Pending BPF Audit)", de: "Quarantäne-IR-Entwurf (Audit offen)" },
    2: { key: "bty", en: "Open Agent Bounty", de: "Offene Prüfaufgabe" },
    1: { key: "opn", en: "Formalizable Open", de: "Formalisierbar offen" },
    0: { key: "abs", en: "Judicial Balancing (Abstained)", de: "Richterliche Abwägung (Verzicht)" },
  };

  function isDe() {
    return (document.documentElement.lang || "").toLowerCase().startsWith("de");
  }

  function esc(s) {
    return String(s ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function fmtInt(n) {
    return Number(n || 0).toLocaleString(isDe() ? "de-DE" : "en-US");
  }

  let cssColorCache = { theme: null, colors: null };

  function readCssColors() {
    const theme = document.documentElement.getAttribute("data-theme") || "light";
    if (cssColorCache.colors && cssColorCache.theme === theme) {
      return cssColorCache.colors;
    }
    const cs = getComputedStyle(document.documentElement);
    const get = (v, fb) => (cs.getPropertyValue(v) || "").trim() || fb;
    const isDark = theme === "dark";
    const colors = {
      isDark,
      bg: get("--bg", isDark ? "#151412" : "#FAF8F3"),
      bgElev: get("--bg-elev", isDark ? "#1E1C19" : "#F2EFE7"),
      bgInset: get("--bg-inset", isDark ? "#292622" : "#EAE5DA"),
      ink: get("--ink", isDark ? "#F2EDE4" : "#1C1917"),
      ink2: get("--ink-2", isDark ? "#D4CDC2" : "#44403C"),
      mute: get("--mute", isDark ? "#ACA497" : "#6B655E"),
      rule: get("--rule", isDark ? "#34302B" : "#DDD7CB"),
      ruleStrong: get("--rule-strong", isDark ? "#4D473F" : "#C2BAAC"),
      verified: get("--verified", isDark ? "#6BC094" : "#245D44"),
      defect: get("--defect", isDark ? "#E57D76" : "#9B2C2C"),
      open: get("--open", isDark ? "#84B2DF" : "#365577"),
      caution: get("--caution", isDark ? "#DEB05F" : "#7C5210"),
      abstain: get("--abstain", isDark ? "#7D776E" : "#9C968C"),
      focus: get("--focus-ring", isDark ? "#7CC4FF" : "#0B4F8A"),
    };
    cssColorCache.theme = theme;
    cssColorCache.colors = colors;
    return colors;
  }

  // Squarified treemap layout (returns rects for each weighted item inside [x, y, w, h])
  function squarify(items, x, y, w, h) {
    if (!items.length || w <= 0 || h <= 0) return [];
    const sorted = items.slice().sort((a, b) => b._w - a._w);
    let totalW = 0;
    for (let i = 0; i < sorted.length; i++) totalW += sorted[i]._w;
    if (totalW <= 0) return [];
    const totalArea = w * h;
    for (let i = 0; i < sorted.length; i++) {
      sorted[i]._area = (sorted[i]._w / totalW) * totalArea;
    }

    function worstRatioStats(s, minA, maxA, side) {
      if (side <= 0 || minA <= 0) return Infinity;
      const s2 = s * s;
      const side2 = side * side;
      return Math.max((side2 * maxA) / s2, s2 / (side2 * minA));
    }

    const out = [];
    function layoutRow(row, s, rect) {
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
    let rowSum = 0;
    let rowMin = Infinity;
    let rowMax = 0;
    for (let i = 0; i < sorted.length; i++) {
      const c = sorted[i];
      const a = c._area;
      const side = Math.min(rect.w, rect.h);
      if (row.length === 0) {
        row.push(c);
        rowSum = a;
        rowMin = a;
        rowMax = a > 0 ? a : 0;
      } else {
        const nextSum = rowSum + a;
        const nextMin = a < rowMin ? a : rowMin;
        const nextMax = a > rowMax ? a : rowMax;
        if (worstRatioStats(nextSum, nextMin, nextMax, side) <= worstRatioStats(rowSum, rowMin, rowMax, side)) {
          row.push(c);
          rowSum = nextSum;
          rowMin = nextMin;
          rowMax = nextMax;
        } else {
          rect = layoutRow(row, rowSum, rect);
          row = [c];
          rowSum = a;
          rowMin = a;
          rowMax = a > 0 ? a : 0;
        }
      }
    }
    if (row.length) layoutRow(row, rowSum, rect);
    return out;
  }

  const WORLD_W = 920;
  const WORLD_H = 440;

  let mounted = false;
  let atlasRef = null;
  let state = {
    domFilter: null, // null = all 9 domains, or 0..8
    statusFilter: "all", // all | ver_all | col | ver | ir | bty | opn | abs
    sizeMode: "norms", // norms | formalizable | in_deg
    searchQuery: "",
    selectedSlug: "sgb_2",
    hoveredSlug: null,
    lawPage: 0,
    timelineOpen: false,
    timelineFilter: "all", // all | verified_core | ir_draft_quarantined
    timelineOrder: "desc",
    cam: { zoom: 1, panX: 0, panY: 0 },
    targetCam: { zoom: 1, panX: 0, panY: 0 },
  };

  let layoutCache = {
    key: "",
    domainRects: [],
    statuteRects: [],
    rectBySlug: new Map(),
    filteredRows: [],
  };

  let lookup = {
    catalogObjects: [],
    bySlug: new Map(),
    verifiedBySlug: new Map(),
    irBySlug: new Map(),
    bountyBySlug: new Map(),
    feedBySlug: new Map(),
    refTag: "",
  };

  let animRaf = 0;
  let hatchPattern = null;
  let hatchKey = "";
  let searchDebounceTimer = 0;
  const SEARCH_DEBOUNCE_MS = 120;

  let treemapBitmapCache = {
    canvas: null,
    ctx: null,
    key: "",
  };

  let canvasSizeCache = {
    canvas: null,
    cssW: 0,
    dirty: true,
    isLight: false,
  };
  let canvasResizeObserver = null;

  function invalidateRenderCaches() {
    cssColorCache.theme = null;
    cssColorCache.colors = null;
    hatchPattern = null;
    hatchKey = "";
    treemapBitmapCache.key = "";
    canvasSizeCache.dirty = true;
  }

  function observeTreemapCanvas(canvas) {
    if (canvasResizeObserver) {
      canvasResizeObserver.disconnect();
      canvasResizeObserver = null;
    }
    canvasSizeCache.canvas = canvas || null;
    canvasSizeCache.cssW = 0;
    canvasSizeCache.dirty = true;
    canvasSizeCache.isLight = Boolean(canvas && canvas.closest("#chartLightbox"));
    if (!canvas || typeof ResizeObserver !== "function") return;
    canvasResizeObserver = new ResizeObserver((entries) => {
      for (let i = 0; i < entries.length; i++) {
        const entry = entries[i];
        const borderW = entry.borderBoxSize && entry.borderBoxSize[0] ? entry.borderBoxSize[0].inlineSize : 0;
        const w = Math.round(borderW || entry.contentRect.width || 0);
        if (w <= 0) continue;
        const isLight = Boolean(canvas.closest("#chartLightbox"));
        if (w !== canvasSizeCache.cssW || isLight !== canvasSizeCache.isLight || canvasSizeCache.dirty) {
          canvasSizeCache.canvas = canvas;
          canvasSizeCache.cssW = w;
          canvasSizeCache.isLight = isLight;
          canvasSizeCache.dirty = false;
          drawTreemap();
        }
      }
    });
    canvasResizeObserver.observe(canvas);
  }

  let irChunkLoading = false;
  let timelineChunkLoading = false;

  function ensureIrChunk() {
    if (irChunkLoading || typeof window.NORMVM_ENSURE_LOCALE_CHUNK !== "function") return;
    irChunkLoading = true;
    const reqLang = isDe() ? "de" : "en";
    window.NORMVM_ENSURE_LOCALE_CHUNK("atlas_ir", reqLang).then(() => {
      irChunkLoading = false;
      atlasRef = window.NORMVM_PROGRESS_ATLAS || atlasRef;
      ensureLookups(atlasRef);
      renderInspector();
    }).catch(() => {
      irChunkLoading = false;
    });
  }

  function ensureTimelineChunk() {
    if (timelineChunkLoading || typeof window.NORMVM_ENSURE_LOCALE_CHUNK !== "function") return;
    timelineChunkLoading = true;
    const reqLang = isDe() ? "de" : "en";
    window.NORMVM_ENSURE_LOCALE_CHUNK("atlas_timeline", reqLang).then(() => {
      timelineChunkLoading = false;
      atlasRef = window.NORMVM_PROGRESS_ATLAS || atlasRef;
      ensureLookups(atlasRef);
      renderTimeline();
    }).catch(() => {
      timelineChunkLoading = false;
    });
  }

  function ensureLookups(atlas) {
    if (!atlas) return;
    const langTag = isDe() ? "de" : "en";
    const tag = `${langTag}:${atlas.generated_utc || ""}:${(atlas.statutes_catalog || []).length}:${(atlas.ir_draft_statutes || []).length}:${(atlas.verification_feed || []).length}`;
    if (lookup.refTag === tag) return;
    lookup.refTag = tag;
    lookup.verifiedBySlug.clear();
    lookup.irBySlug.clear();
    lookup.bountyBySlug.clear();
    lookup.feedBySlug.clear();
    lookup.bySlug.clear();

    const doms = atlas.domains || [];
    doms.forEach((d) => {
      (d.verified_statutes || []).forEach((v) => lookup.verifiedBySlug.set(v.slug, v));
      (d.bounties || []).forEach((b) => {
        const slug = String(b.bounty_id || "").split("_")[0] === b.law_slug ? b.law_slug : (b.target_dir || "").split("/")[1];
        if (b.law_slug) lookup.bountyBySlug.set(b.law_slug, b);
        else if (slug) lookup.bountyBySlug.set(slug, b);
      });
    });
    (atlas.bounties?.items || []).forEach((b) => {
      if (b.law_slug) lookup.bountyBySlug.set(b.law_slug, b);
    });
    (atlas.ir_draft_statutes || []).forEach((ir) => lookup.irBySlug.set(ir.slug, ir));
    (atlas.verification_feed || []).forEach((ev) => {
      if (!lookup.feedBySlug.has(ev.slug)) lookup.feedBySlug.set(ev.slug, ev);
    });

    const cat = atlas.statutes_catalog || [];
    lookup.catalogObjects = cat.map((r) => {
      const obj = {
        slug: r[0],
        jurabk: r[1],
        domIdx: r[2],
        active: Number(r[3] || 0),
        form: Number(r[4] || 0),
        proved: Number(r[5] || 0),
        st: Number(r[6] || 0),
        yr: Number(r[7] || 0),
        inDeg: Number(r[8] || 0),
        searchKey: `${r[0]}\0${r[1]}`.toLowerCase(),
      };
      lookup.bySlug.set(obj.slug, obj);
      return obj;
    });
  }

  function matchesStatus(st, flt) {
    if (flt === "all") return true;
    if (flt === "ver_all") return st === 4 || st === 5;
    if (flt === "col") return st === 5;
    if (flt === "ver") return st === 4;
    if (flt === "ir") return st === 3;
    if (flt === "bty") return st === 2;
    if (flt === "opn") return st === 1 || st === 2;
    if (flt === "abs") return st === 0;
    return true;
  }

  function computeWeight(item, mode) {
    if (mode === "formalizable") return Math.max(1, item.form);
    if (mode === "in_deg") return Math.max(1, item.inDeg * 8 + Math.min(80, item.active));
    return Math.max(1, item.active);
  }

  function computeLayout(atlas) {
    ensureLookups(atlas);
    const q = (state.searchQuery || "").trim().toLowerCase();
    const key = `${lookup.refTag}|${state.domFilter}|${state.statusFilter}|${state.sizeMode}|${q}`;
    if (layoutCache.key === key) return layoutCache;

    const filtered = [];
    for (let i = 0; i < lookup.catalogObjects.length; i++) {
      const it = lookup.catalogObjects[i];
      if (state.domFilter !== null && it.domIdx !== state.domFilter) continue;
      if (!matchesStatus(it.st, state.statusFilter)) continue;
      if (q && !it.searchKey.includes(q)) continue;
      it._w = computeWeight(it, state.sizeMode);
      filtered.push(it);
    }

    const doms = atlas.domains || [];
    const domainRects = [];
    const statuteRects = [];
    const rectBySlug = new Map();

    if (state.domFilter !== null) {
      const dMeta = doms[state.domFilter];
      const box = {
        domIdx: state.domFilter,
        domain: dMeta,
        x: 4,
        y: 4,
        w: WORLD_W - 8,
        h: WORLD_H - 8,
        count: filtered.length,
      };
      domainRects.push(box);
      const children = squarify(filtered, box.x + 3, box.y + 22, Math.max(1, box.w - 6), Math.max(1, box.h - 25));
      for (let j = 0; j < children.length; j++) {
        const ch = children[j];
        statuteRects.push(ch);
        rectBySlug.set(ch.item.slug, ch);
      }
    } else {
      const byDom = Array.from({ length: doms.length }, () => []);
      for (let i = 0; i < filtered.length; i++) {
        const it = filtered[i];
        if (byDom[it.domIdx]) byDom[it.domIdx].push(it);
      }
      const domNodes = [];
      for (let d = 0; d < doms.length; d++) {
        const arr = byDom[d];
        if (!arr.length) continue;
        let wSum = 0;
        for (let k = 0; k < arr.length; k++) wSum += arr[k]._w;
        domNodes.push({ domIdx: d, domain: doms[d], items: arr, _w: Math.max(10, wSum) });
      }
      const dLaid = squarify(domNodes, 4, 4, WORLD_W - 8, WORLD_H - 8);
      for (let i = 0; i < dLaid.length; i++) {
        const dl = dLaid[i];
        const padTop = dl.h > 42 && dl.w > 70 ? 18 : 6;
        const box = {
          domIdx: dl.item.domIdx,
          domain: dl.item.domain,
          x: dl.x + 1.5,
          y: dl.y + 1.5,
          w: Math.max(1, dl.w - 3),
          h: Math.max(1, dl.h - 3),
          padTop,
          count: dl.item.items.length,
        };
        domainRects.push(box);
        const children = squarify(
          dl.item.items,
          box.x + 2,
          box.y + padTop,
          Math.max(1, box.w - 4),
          Math.max(1, box.h - padTop - 2)
        );
        for (let j = 0; j < children.length; j++) {
          const ch = children[j];
          statuteRects.push(ch);
          rectBySlug.set(ch.item.slug, ch);
        }
      }
    }

    filtered.sort((a, b) => (b.st - a.st) || (b.proved - a.proved) || (b.active - a.active));
    layoutCache = { key, domainRects, statuteRects, rectBySlug, filteredRows: filtered };
    return layoutCache;
  }

  function clampCamera(cam) {
    const z = Math.max(1, Math.min(16, cam.zoom || 1));
    const maxPanX = Math.max(0, WORLD_W - WORLD_W / z);
    const maxPanY = Math.max(0, WORLD_H - WORLD_H / z);
    return {
      zoom: z,
      panX: Math.max(0, Math.min(maxPanX, cam.panX || 0)),
      panY: Math.max(0, Math.min(maxPanY, cam.panY || 0)),
    };
  }

  function setTargetCam(next, immediate) {
    state.targetCam = clampCamera(next);
    if (immediate) {
      state.cam = { ...state.targetCam };
      drawTreemap();
      syncZoomControls();
      return;
    }
    syncZoomControls();
    startCameraLoop();
  }

  function startCameraLoop() {
    if (animRaf) return;
    const reduced = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduced) {
      state.cam = { ...state.targetCam };
      drawTreemap();
      syncZoomControls();
      return;
    }
    function tick() {
      const dz = state.targetCam.zoom - state.cam.zoom;
      const dx = state.targetCam.panX - state.cam.panX;
      const dy = state.targetCam.panY - state.cam.panY;
      if (Math.abs(dz) < 0.008 && Math.abs(dx) < 0.25 && Math.abs(dy) < 0.25) {
        state.cam = { ...state.targetCam };
        animRaf = 0;
        drawTreemap();
        syncZoomControls();
        return;
      }
      state.cam.zoom += dz * 0.24;
      state.cam.panX += dx * 0.24;
      state.cam.panY += dy * 0.24;
      drawTreemap();
      syncZoomControls();
      animRaf = requestAnimationFrame(tick);
    }
    animRaf = requestAnimationFrame(tick);
  }

  function announce(msg, debounceMs) {
    if (!msg) return;
    window.NORMVM_A11Y?.announcePolite?.(msg, debounceMs);
  }

  function restoreFocusIn(container, selector, fallbackSelector) {
    if (!container) return;
    const target = (selector && container.querySelector(selector)) ||
      (fallbackSelector && (container.querySelector(fallbackSelector) || document.querySelector(fallbackSelector)));
    if (target && !target.disabled && typeof target.focus === "function") {
      try {
        target.focus({ preventScroll: true });
      } catch (_) {
        target.focus();
      }
    }
  }

  function zoomAroundPoint(newZoom, worldX, worldY, immediate) {
    const z = Math.max(1, Math.min(16, newZoom));
    const fracX = (worldX - state.targetCam.panX) / (WORLD_W / state.targetCam.zoom);
    const fracY = (worldY - state.targetCam.panY) / (WORLD_H / state.targetCam.zoom);
    const panX = worldX - fracX * (WORLD_W / z);
    const panY = worldY - fracY * (WORLD_H / z);
    setTargetCam({ zoom: z, panX, panY }, immediate);
  }

  function panByFraction(dxFrac, dyFrac, immediate) {
    const z = state.targetCam.zoom;
    if (z <= 1.01) return false;
    const viewW = WORLD_W / z;
    const viewH = WORLD_H / z;
    const next = clampCamera({
      zoom: z,
      panX: state.targetCam.panX + viewW * dxFrac,
      panY: state.targetCam.panY + viewH * dyFrac,
    });
    const moved = Math.abs(next.panX - state.targetCam.panX) > 0.05 || Math.abs(next.panY - state.targetCam.panY) > 0.05;
    setTargetCam(next, Boolean(immediate));
    return moved;
  }

  function ensureSelectedVisible() {
    if (!atlasRef || state.targetCam.zoom <= 1.01) return false;
    const layout = computeLayout(atlasRef);
    const rect = layout.rectBySlug.get(state.selectedSlug);
    if (!rect) return false;
    const z = state.targetCam.zoom;
    const viewW = WORLD_W / z;
    const viewH = WORLD_H / z;
    const vx0 = state.targetCam.panX;
    const vy0 = state.targetCam.panY;
    const vx1 = vx0 + viewW;
    const vy1 = vy0 + viewH;
    const cx = rect.x + rect.w * 0.5;
    const cy = rect.y + rect.h * 0.5;
    if (cx >= vx0 && cx <= vx1 && cy >= vy0 && cy <= vy1) return false;
    setTargetCam({ zoom: z, panX: cx - viewW * 0.5, panY: cy - viewH * 0.5 }, false);
    return true;
  }

  function updateCanvasFallback() {
    const canvas = document.getElementById("zoomTreemapCanvas");
    if (!canvas || !atlasRef) return;
    const layout = computeLayout(atlasRef);
    const count = layout.filteredRows.length;
    const selObj = lookup.bySlug.get(state.selectedSlug) || layout.filteredRows[0];
    const zStr = state.targetCam.zoom.toFixed(1);
    if (selObj) {
      const stInfo = STATUS_META[selObj.st] || STATUS_META[1];
      const stLbl = isDe() ? stInfo.de : stInfo.en;
      canvas.textContent = isDe()
        ? `${fmtInt(count)} Gesetze bei ${zStr.replace(".", ",")}× Zoom. Ausgewählt: ${selObj.jurabk} (${stLbl}, ${fmtInt(selObj.active)} aktive Normen, ${fmtInt(selObj.proved)} bewiesen).`
        : `Showing ${fmtInt(count)} statutes at ${zStr}× zoom. Selected: ${selObj.jurabk} (${stLbl}, ${fmtInt(selObj.active)} active norms, ${fmtInt(selObj.proved)} proved).`;
    } else {
      canvas.textContent = isDe()
        ? `0 Gesetze im aktuellen Filter bei ${zStr.replace(".", ",")}× Zoom.`
        : `Showing 0 statutes for the active filter at ${zStr}× zoom.`;
    }
  }

  function flyToRect(r, desiredZoom) {
    if (!r) return;
    const z = Math.max(1, Math.min(16, desiredZoom || Math.min(14, Math.max(2.6, Math.min((WORLD_W * 0.55) / Math.max(2, r.w), (WORLD_H * 0.55) / Math.max(2, r.h))))));
    const cx = r.x + r.w * 0.5;
    const cy = r.y + r.h * 0.5;
    setTargetCam({ zoom: z, panX: cx - (WORLD_W / z) * 0.5, panY: cy - (WORLD_H / z) * 0.5 }, false);
  }

  function flyToStatute(slug, immediateScroll) {
    if (!atlasRef || !slug) return false;
    ensureLookups(atlasRef);
    const item = lookup.bySlug.get(slug);
    if (!item) return false;
    if (state.statusFilter !== "all" && !matchesStatus(item.st, state.statusFilter)) {
      state.statusFilter = "all";
    }
    if (state.domFilter !== null && state.domFilter !== item.domIdx) {
      state.domFilter = null;
    }
    state.selectedSlug = slug;
    const layout = computeLayout(atlasRef);
    const rect = layout.rectBySlug.get(slug);
    if (rect) {
      const z = Math.max(3.5, Math.min(14, Math.min((WORLD_W * 0.28) / Math.max(2, rect.w), (WORLD_H * 0.28) / Math.max(2, rect.h))));
      flyToRect(rect, z);
    }
    renderToolbar();
    renderInspector();
    renderLawTable();
    if (immediateScroll) {
      document.getElementById("zoomAtlasMount")?.scrollIntoView({ behavior: "smooth", block: "nearest" });
    }
    return true;
  }

  function getHatchPattern(ctx, colors) {
    const key = `${colors.caution}|${colors.bgElev}`;
    if (hatchPattern && hatchKey === key) return hatchPattern;
    const pc = document.createElement("canvas");
    pc.width = 8;
    pc.height = 8;
    const pctx = pc.getContext("2d");
    pctx.fillStyle = colors.isDark ? "rgba(222, 176, 95, 0.30)" : "rgba(180, 83, 9, 0.24)";
    pctx.fillRect(0, 0, 8, 8);
    pctx.strokeStyle = colors.caution;
    pctx.lineWidth = 1.25;
    pctx.beginPath();
    pctx.moveTo(-2, 8);
    pctx.lineTo(8, -2);
    pctx.moveTo(0, 10);
    pctx.lineTo(10, 0);
    pctx.stroke();
    hatchPattern = ctx.createPattern(pc, "repeat");
    hatchKey = key;
    return hatchPattern;
  }

  function fillForStatus(st, ctx, colors) {
    if (st === 5) return colors.defect;
    if (st === 4) return colors.verified;
    if (st === 3) return getHatchPattern(ctx, colors) || colors.caution;
    if (st === 2) return colors.open;
    if (st === 1) return colors.isDark ? "#2d435a" : "#9db6cf";
    return colors.isDark ? "#2d2a26" : "#d8d1c4";
  }

  function drawTreemap() {
    const canvas = document.getElementById("zoomTreemapCanvas");
    if (!canvas || !atlasRef) return;
    const isLight = Boolean(canvas.closest("#chartLightbox"));
    if (
      canvasSizeCache.dirty ||
      canvasSizeCache.canvas !== canvas ||
      canvasSizeCache.cssW <= 0 ||
      canvasSizeCache.isLight !== isLight
    ) {
      const rectCss = canvas.getBoundingClientRect();
      canvasSizeCache.canvas = canvas;
      canvasSizeCache.cssW = rectCss.width > 0 ? Math.round(rectCss.width) : 0;
      canvasSizeCache.dirty = false;
      canvasSizeCache.isLight = isLight;
    }
    const cssW = Math.max(300, canvasSizeCache.cssW || 900);
    const cssH = isLight ? Math.max(460, Math.round(cssW * 0.48)) : Math.max(320, Math.round(Math.min(470, cssW * 0.48)));
    if (canvas.style.height !== cssH + "px") canvas.style.height = cssH + "px";

    const dpr = Math.min(2, window.devicePixelRatio || 1);
    const pw = Math.round(cssW * dpr);
    const ph = Math.round(cssH * dpr);
    if (canvas.width !== pw || canvas.height !== ph) {
      canvas.width = pw;
      canvas.height = ph;
    }

    const ctx = canvas.getContext("2d");
    const colors = readCssColors();
    const layout = computeLayout(atlasRef);
    const cam = state.cam;
    const scaleX = (cssW / WORLD_W) * cam.zoom;
    const scaleY = (cssH / WORLD_H) * cam.zoom;

    // Viewport world bounds
    const vx0 = cam.panX;
    const vy0 = cam.panY;
    const vx1 = cam.panX + WORLD_W / cam.zoom;
    const vy1 = cam.panY + WORLD_H / cam.zoom;

    const theme = document.documentElement.getAttribute("data-theme") || "light";
    const de = isDe();
    const bitmapKey = `${layout.key}|${cam.zoom}|${cam.panX}|${cam.panY}|${pw}x${ph}|${dpr}|${theme}|${de ? 1 : 0}`;

    if (!treemapBitmapCache.canvas || treemapBitmapCache.key !== bitmapKey) {
      if (!treemapBitmapCache.canvas) {
        treemapBitmapCache.canvas = document.createElement("canvas");
        treemapBitmapCache.ctx = treemapBitmapCache.canvas.getContext("2d");
      }
      const offCanvas = treemapBitmapCache.canvas;
      const offCtx = treemapBitmapCache.ctx;
      if (offCanvas.width !== pw || offCanvas.height !== ph) {
        offCanvas.width = pw;
        offCanvas.height = ph;
      }

      offCtx.save();
      offCtx.scale(dpr, dpr);
      offCtx.fillStyle = colors.bgInset;
      offCtx.fillRect(0, 0, cssW, cssH);

      // 1. Domain containers background
      for (let i = 0; i < layout.domainRects.length; i++) {
        const dr = layout.domainRects[i];
        if (dr.x + dr.w < vx0 || dr.x > vx1 || dr.y + dr.h < vy0 || dr.y > vy1) continue;
        const sx = (dr.x - vx0) * scaleX;
        const sy = (dr.y - vy0) * scaleY;
        const sw = dr.w * scaleX;
        const sh = dr.h * scaleY;
        offCtx.fillStyle = colors.bg;
        offCtx.fillRect(sx, sy, sw, sh);
        offCtx.strokeStyle = colors.ruleStrong;
        offCtx.lineWidth = 1;
        offCtx.strokeRect(sx + 0.5, sy + 0.5, Math.max(0, sw - 1), Math.max(0, sh - 1));
      }

      // 2. Individual federal statute tiles (base layer without hover/selection overlays)
      const sRects = layout.statuteRects;
      for (let i = 0; i < sRects.length; i++) {
        const r = sRects[i];
        if (r.x + r.w < vx0 || r.x > vx1 || r.y + r.h < vy0 || r.y > vy1) continue;
        const sx = (r.x - vx0) * scaleX;
        const sy = (r.y - vy0) * scaleY;
        const sw = r.w * scaleX;
        const sh = r.h * scaleY;
        if (sw < 0.7 || sh < 0.7) continue;

        const it = r.item;
        if (it.st <= 1 && cam.zoom < 2 && (sw * sh) < 1.5) continue;
        offCtx.fillStyle = fillForStatus(it.st, offCtx, colors);
        offCtx.fillRect(sx, sy, sw, sh);

        if (sw > 3.5 && sh > 3.5) {
          offCtx.strokeStyle = colors.bg;
          offCtx.lineWidth = Math.min(1, sw * 0.12);
          offCtx.strokeRect(sx + 0.25, sy + 0.25, sw - 0.5, sh - 0.5);
        }

        if (sw >= 42 && sh >= 18) {
          const darkText = it.st <= 1 || it.st === 3;
          offCtx.fillStyle = darkText ? colors.ink : "#FAF8F3";
          const fs = sw >= 100 && sh >= 34 ? 11.5 : 10;
          offCtx.font = `600 ${fs}px system-ui, -apple-system, sans-serif`;
          offCtx.textBaseline = "top";
          const maxCh = Math.max(3, Math.floor((sw - 8) / (fs * 0.58)));
          const lbl = it.jurabk.length > maxCh ? it.jurabk.slice(0, maxCh - 1) + "…" : it.jurabk;
          offCtx.fillText(lbl, sx + 4, sy + 3);
          if (sw >= 78 && sh >= 32) {
            offCtx.font = `500 9.2px ui-monospace, Menlo, monospace`;
            offCtx.fillStyle = darkText ? colors.ink2 : "rgba(250, 248, 243, 0.88)";
            const sub = it.proved > 0
              ? `${it.proved}/${fmtInt(it.active)} §§`
              : `${fmtInt(it.active)} §§`;
            offCtx.fillText(sub, sx + 4, sy + 16);
          }
        }
      }

      // 3. Domain titles drawn last so headers always stay legible
      for (let i = 0; i < layout.domainRects.length; i++) {
        const dr = layout.domainRects[i];
        if (dr.x + dr.w < vx0 || dr.x > vx1 || dr.y + dr.h < vy0 || dr.y > vy1) continue;
        const sx = (dr.x - vx0) * scaleX;
        const sy = (dr.y - vy0) * scaleY;
        const sw = dr.w * scaleX;
        const sh = dr.h * scaleY;
        if (sw < 68 || sh < 26) continue;
        const d = dr.domain;
        const title = de ? d.short_de : d.short_en;
        const hdrH = Math.min(18, Math.max(14, (dr.padTop || 18) * cam.zoom * 0.55));
        offCtx.fillStyle = colors.isDark ? "rgba(30,28,25,0.92)" : "rgba(242,239,231,0.92)";
        offCtx.fillRect(sx + 1, sy + 1, Math.max(0, sw - 2), hdrH);
        offCtx.fillStyle = colors.ink;
        offCtx.font = "700 10.5px system-ui, -apple-system, sans-serif";
        offCtx.textBaseline = "middle";
        const label = sw > 170
          ? `${title} (${fmtInt(dr.count)} · ${d.statutes_verified}★)`
          : title;
        const maxChars = Math.max(5, Math.floor((sw - 10) / 6.1));
        const cut = label.length > maxChars ? label.slice(0, maxChars - 1) + "…" : label;
        offCtx.fillText(cut, sx + 5, sy + 1 + hdrH * 0.5);
      }

      offCtx.restore();
      treemapBitmapCache.key = bitmapKey;
    }

    // Blit cached base treemap bitmap in a single drawImage call
    ctx.drawImage(treemapBitmapCache.canvas, 0, 0);

    // Draw only hovered and selected highlight overlays via O(1) rectBySlug lookup
    const drawOverlay = (slug, isSel) => {
      if (!slug) return;
      const r = layout.rectBySlug.get(slug);
      if (!r) return;
      if (r.x + r.w < vx0 || r.x > vx1 || r.y + r.h < vy0 || r.y > vy1) return;
      const sx = (r.x - vx0) * scaleX;
      const sy = (r.y - vy0) * scaleY;
      const sw = r.w * scaleX;
      const sh = r.h * scaleY;
      if (sw < 0.7 || sh < 0.7) return;

      const it = r.item;
      if (it.st <= 1 && cam.zoom < 2 && (sw * sh) < 1.5) {
        ctx.fillStyle = fillForStatus(it.st, ctx, colors);
        ctx.fillRect(sx, sy, sw, sh);
      }
      ctx.strokeStyle = isSel ? colors.focus : colors.ink;
      ctx.lineWidth = isSel ? 2.4 : 1.5;
      ctx.strokeRect(sx + 1, sy + 1, Math.max(0, sw - 2), Math.max(0, sh - 2));
    };

    if (state.hoveredSlug || state.selectedSlug) {
      ctx.save();
      ctx.scale(dpr, dpr);
      if (state.hoveredSlug && state.hoveredSlug !== state.selectedSlug) {
        drawOverlay(state.hoveredSlug, false);
      }
      if (state.selectedSlug) {
        drawOverlay(state.selectedSlug, true);
      }
      ctx.restore();
    }
    updateCanvasFallback();
  }

  function screenToWorld(clientX, clientY) {
    const canvas = document.getElementById("zoomTreemapCanvas");
    if (!canvas) return { wx: 0, wy: 0 };
    const r = canvas.getBoundingClientRect();
    const rx = Math.max(0, Math.min(r.width, clientX - r.left));
    const ry = Math.max(0, Math.min(r.height, clientY - r.top));
    const wx = state.cam.panX + (rx / Math.max(1, r.width)) * (WORLD_W / state.cam.zoom);
    const wy = state.cam.panY + (ry / Math.max(1, r.height)) * (WORLD_H / state.cam.zoom);
    return { wx, wy, ry, r };
  }

  function hitTestWorld(wx, wy) {
    const layout = computeLayout(atlasRef);
    const sr = layout.statuteRects;
    for (let i = sr.length - 1; i >= 0; i--) {
      const t = sr[i];
      if (wx >= t.x && wx <= t.x + t.w && wy >= t.y && wy <= t.y + t.h) {
        return { kind: "statute", rect: t, item: t.item };
      }
    }
    const dr = layout.domainRects;
    for (let i = dr.length - 1; i >= 0; i--) {
      const d = dr[i];
      if (wx >= d.x && wx <= d.x + d.w && wy >= d.y && wy <= d.y + d.h) {
        return { kind: "domain", rect: d, domainIdx: d.domIdx };
      }
    }
    return null;
  }

  function formatZoomText(rawVal) {
    const z = Number(rawVal) / 100;
    return `${(Number.isFinite(z) ? z : 1).toFixed(1)}×`;
  }

  function syncZoomControls() {
    const rng = document.getElementById("zoomRangeInput");
    const lbl = document.getElementById("zoomLevelPill");
    const zVal = state.targetCam.zoom;
    if (rng) {
      rng.value = String(Math.round(zVal * 100));
      rng.setAttribute("aria-valuetext", `${zVal.toFixed(1)}×`);
    }
    if (lbl) lbl.textContent = `${zVal.toFixed(1)}×`;

    const leftBtn = document.getElementById("zoomPanLeftBtn");
    const upBtn = document.getElementById("zoomPanUpBtn");
    const downBtn = document.getElementById("zoomPanDownBtn");
    const rightBtn = document.getElementById("zoomPanRightBtn");
    if (leftBtn && upBtn && downBtn && rightBtn) {
      const canPan = zVal > 1.01;
      const maxPanX = Math.max(0, WORLD_W - WORLD_W / zVal);
      const maxPanY = Math.max(0, WORLD_H - WORLD_H / zVal);
      const activeEl = document.activeElement;
      const panButtons = [leftBtn, upBtn, downBtn, rightBtn];
      const activeWasPan = panButtons.includes(activeEl);

      leftBtn.disabled = !canPan || state.targetCam.panX <= 0.5;
      rightBtn.disabled = !canPan || state.targetCam.panX >= maxPanX - 0.5;
      upBtn.disabled = !canPan || state.targetCam.panY <= 0.5;
      downBtn.disabled = !canPan || state.targetCam.panY >= maxPanY - 0.5;

      if (activeWasPan && activeEl.disabled) {
        const nextBtn = panButtons.find((b) => !b.disabled) || document.getElementById("zoomFitBtn");
        if (nextBtn && !nextBtn.disabled) {
          try {
            nextBtn.focus({ preventScroll: true });
          } catch (_) {
            nextBtn.focus();
          }
        }
      }
    }
    updateCanvasFallback();
  }

  function explorerUiLabels() {
    if (isDe()) {
      return {
        zoomOutAria: "Verkleinern",
        zoomRangeAria: "Zoomstufe",
        zoomInAria: "Vergrößern",
        zoomFitText: "Einpassen 1×",
        zoomExpandText: "⤢ Vollbild",
        zoomCollapseText: "✕ Verkleinern",
        domainAria: "Rechtsgebiet",
        sizeAria: "Flächengewichtung",
        searchPlaceholder: "Gesetz anfliegen (SGB II, BEEG, BGB)…",
        searchAria: "Gesetz in der Treemap suchen",
        flyBtnText: "Anfliegen",
        canvasAria: "Interaktive Treemap aller 6.153 Bundesgesetze mit stufenlosem Zoom (+/- zum Zoomen, Pfeiltasten zur Navigation)",
        lawToggleText: "Alle 6.153 Gesetze als Tabelle anzeigen",
      };
    }
    return {
      zoomOutAria: "Zoom out",
      zoomRangeAria: "Zoom level",
      zoomInAria: "Zoom in",
      zoomFitText: "Fit 1×",
      zoomExpandText: "⤢ Fullscreen",
      zoomCollapseText: "✕ Exit Fullscreen",
      domainAria: "Law domain",
      sizeAria: "Tile size weight",
      searchPlaceholder: "Fly to statute (SGB II, BEEG, BGB)…",
      searchAria: "Search statute in treemap",
      flyBtnText: "Fly to",
      canvasAria: "6,153 Federal Laws Interactive Smooth-Zoom Treemap (Press +/- to zoom, Arrow keys to browse)",
      lawToggleText: "Show filtered 6,153-law table",
    };
  }

  function renderToolbar() {
    const bc = document.getElementById("zoomBreadcrumb");
    const pills = document.getElementById("zoomFilterPills");
    const sizeSel = document.getElementById("zoomSizeSelect");
    const domSel = document.getElementById("zoomDomainSelect");
    const searchEl = document.getElementById("zoomTreemapSearch");
    const maxBtn = document.getElementById("zoomExpandBtn");
    const zoomOutBtn = document.getElementById("zoomOutBtn");
    const zoomRangeInput = document.getElementById("zoomRangeInput");
    const zoomInBtn = document.getElementById("zoomInBtn");
    const zoomFitBtn = document.getElementById("zoomFitBtn");
    const zoomFlyBtn = document.getElementById("zoomFlyBtn");
    const zoomCanvas = document.getElementById("zoomTreemapCanvas");
    const zoomLawToggleBtn = document.getElementById("zoomLawToggleBtn");
    if (!atlasRef) return;
    const ui = explorerUiLabels();
    const doms = atlasRef.domains || [];
    const bund = atlasRef.pyramid?.level_1_bund || {};
    const layout = computeLayout(atlasRef);

    if (bc) {
      const activeCrumb = bc.contains(document.activeElement)
        ? document.activeElement.getAttribute?.("data-zoom-crumb")
        : null;
      const allLbl = isDe() ? `Alle ${fmtInt(bund.statutes_total || 6153)} Bundesgesetze` : `All ${fmtInt(bund.statutes_total || 6153)} Federal Laws`;
      const parts = [`<button type="button" class="crumb-btn" data-zoom-crumb="root">${esc(allLbl)}</button>`];
      if (state.domFilter !== null && doms[state.domFilter]) {
        const dn = isDe() ? doms[state.domFilter].de : doms[state.domFilter].en;
        parts.push(`<span class="mute">/</span><button type="button" class="crumb-btn" data-zoom-crumb="dom">${esc(dn)}</button>`);
      }
      const selObj = lookup.bySlug.get(state.selectedSlug);
      if (selObj) {
        parts.push(`<span class="mute">/</span><span class="mono" style="font-weight:600">${esc(selObj.jurabk)}</span>`);
      }
      parts.push(`<span class="mono mute" style="margin-left:auto;font-size:0.75rem">${fmtInt(layout.filteredRows.length)} ${isDe() ? "Gesetze" : "statutes"}</span>`);
      bc.innerHTML = parts.join(" ");
      bc.querySelectorAll("[data-zoom-crumb]").forEach((btn) => {
        btn.addEventListener("click", () => {
          const k = btn.getAttribute("data-zoom-crumb");
          if (k === "root") {
            state.domFilter = null;
            state.lawPage = 0;
            setTargetCam({ zoom: 1, panX: 0, panY: 0 }, false);
            renderToolbar();
            renderLawTable();
            const cnt = computeLayout(atlasRef).filteredRows.length;
            announce(
              isDe()
                ? `Alle Rechtsgebiete angezeigt, ${fmtInt(cnt)} Gesetze, Zoom zurückgesetzt auf 1,0×.`
                : `Showing all 9 law domains, ${fmtInt(cnt)} statutes, zoom reset to 1.0×.`,
              0
            );
          } else {
            state.lawPage = 0;
            setTargetCam({ zoom: 1, panX: 0, panY: 0 }, false);
            announce(isDe() ? "Zoom auf 1,0× zurückgesetzt." : "Zoom reset to 1.0×.", 0);
          }
        });
      });
      if (activeCrumb) {
        restoreFocusIn(bc, `[data-zoom-crumb="${activeCrumb}"]`, `[data-zoom-crumb="root"]`);
      }
    }

    const outBtn = document.getElementById("zoomOutBtn");
    const rngInput = document.getElementById("zoomRangeInput");
    const inBtn = document.getElementById("zoomInBtn");
    const fitBtn = document.getElementById("zoomFitBtn");
    const panGroup = document.getElementById("zoomPanGroup");
    const panLeft = document.getElementById("zoomPanLeftBtn");
    const panUp = document.getElementById("zoomPanUpBtn");
    const panDown = document.getElementById("zoomPanDownBtn");
    const panRight = document.getElementById("zoomPanRightBtn");
    const searchLbl = document.getElementById("zoomTreemapSearchLabel");
    const flyBtn = document.getElementById("zoomFlyBtn");
    const canvasEl = document.getElementById("zoomTreemapCanvas");
    const hintEl = document.getElementById("zoomCanvasHint");
    const inspEl = document.getElementById("zoomInspector");

    if (outBtn) outBtn.setAttribute("aria-label", isDe() ? "Verkleinern" : "Zoom out");
    if (rngInput) rngInput.setAttribute("aria-label", isDe() ? "Zoomstufe" : "Zoom level");
    if (inBtn) inBtn.setAttribute("aria-label", isDe() ? "Vergrößern" : "Zoom in");
    if (fitBtn) fitBtn.textContent = isDe() ? "1× einpassen" : "Fit 1×";
    if (panGroup) panGroup.setAttribute("aria-label", isDe() ? "Verschiebesteuerung" : "Pan controls");
    if (panLeft) panLeft.setAttribute("aria-label", isDe() ? "Nach links verschieben" : "Pan left");
    if (panUp) panUp.setAttribute("aria-label", isDe() ? "Nach oben verschieben" : "Pan up");
    if (panDown) panDown.setAttribute("aria-label", isDe() ? "Nach unten verschieben" : "Pan down");
    if (panRight) panRight.setAttribute("aria-label", isDe() ? "Nach rechts verschieben" : "Pan right");
    if (searchLbl) searchLbl.textContent = isDe() ? "Gesetz" : "Statute";
    if (flyBtn) flyBtn.textContent = isDe() ? "Anfliegen" : "Fly to";
    if (canvasEl) {
      canvasEl.setAttribute("aria-label", isDe() ? "Interaktive Zoom-Treemap aller 6.153 Bundesgesetze" : "6,153 Federal Laws Interactive Smooth-Zoom Treemap");
      canvasEl.setAttribute("aria-roledescription", isDe() ? "interaktive Treemap" : "interactive treemap");
    }
    if (hintEl) {
      hintEl.textContent = isDe()
        ? "Mit + und - zoomen, Pfeiltasten zum Durchsuchen der Gesetze, Umschalt + Pfeiltasten oder WASD zum Verschieben bei Zoom, 0 zum Zurücksetzen."
        : "Use + and - to zoom, arrow keys to browse statutes, Shift + arrows or WASD to pan when zoomed, 0 to reset.";
    }
    if (inspEl) {
      inspEl.setAttribute("aria-label", isDe() ? "Details zum ausgewählten Gesetz" : "Selected statute details");
    }

    if (zoomOutBtn) zoomOutBtn.setAttribute("aria-label", ui.zoomOutAria);
    if (zoomRangeInput) zoomRangeInput.setAttribute("aria-label", ui.zoomRangeAria);
    if (zoomInBtn) zoomInBtn.setAttribute("aria-label", ui.zoomInAria);
    if (zoomFitBtn) zoomFitBtn.textContent = ui.zoomFitText;
    if (zoomFlyBtn) zoomFlyBtn.textContent = ui.flyBtnText;
    if (zoomCanvas) zoomCanvas.setAttribute("aria-label", ui.canvasAria);
    if (zoomLawToggleBtn) zoomLawToggleBtn.textContent = ui.lawToggleText;

    if (domSel) {
      domSel.setAttribute("aria-label", ui.domainAria);
      domSel.innerHTML = [
        `<option value="">${isDe() ? "Alle 9 Rechtsgebiete" : "All 9 Law Domains"}</option>`,
        ...doms.map((d, idx) => `<option value="${idx}" ${state.domFilter === idx ? "selected" : ""}>${esc(isDe() ? d.short_de : d.short_en)} (${d.statutes_verified}/${d.statutes_total})</option>`),
      ].join("");
    }

    if (sizeSel) {
      sizeSel.setAttribute("aria-label", ui.sizeAria);
      const opts = isDe()
        ? [["norms", "Fläche: Aktive Normen"], ["formalizable", "Fläche: Formalisierbar"], ["in_deg", "Fläche: Zitationen"]]
        : [["norms", "Area: Active Norms"], ["formalizable", "Area: Formalizable"], ["in_deg", "Area: Citations"]];
      sizeSel.innerHTML = opts.map(([v, l]) => `<option value="${v}" ${state.sizeMode === v ? "selected" : ""}>${esc(l)}</option>`).join("");
    }

    if (searchEl) {
      searchEl.placeholder = ui.searchPlaceholder;
      searchEl.setAttribute("aria-label", ui.searchAria);
      if (!searchDebounceTimer && searchEl.value !== state.searchQuery) searchEl.value = state.searchQuery;
    }

    if (maxBtn) {
      const inLb = Boolean(document.getElementById("chartLightbox")?.contains(maxBtn));
      maxBtn.textContent = inLb ? ui.zoomCollapseText : ui.zoomExpandText;
    }

    if (pills) {
      const activePill = pills.contains(document.activeElement)
        ? document.activeElement.getAttribute?.("data-zflt")
        : null;
      const irCnt = bund.ir_draft_quarantined_count ?? (atlasRef.ir_draft_statutes || []).length ?? 0;
      const vCnt = bund.statutes_verified ?? 33;
      const defs = isDe()
        ? [
            ["all", "Alle 6.153"],
            ["ver_all", `Verifizierter Kern (${vCnt})`],
            ["col", "Kollisionen"],
            ["ir", `Quarantäne-Entwürfe (${irCnt})`],
            ["bty", "Prüfaufgaben (25)"],
            ["opn", "Formalisierbar offen"],
          ]
        : [
            ["all", "All 6,153"],
            ["ver_all", `Verified Core (${vCnt})`],
            ["col", "Collisions"],
            ["ir", `Quarantined Drafts (${irCnt})`],
            ["bty", "Open Bounties (25)"],
            ["opn", "Formalizable Open"],
          ];
      pills.innerHTML = defs.map(([k, lbl]) => {
        const act = state.statusFilter === k;
        return `<button type="button" class="ed-btn zoom-flt-btn ${act ? "primary" : ""}" data-zflt="${k}" aria-pressed="${act ? "true" : "false"}">${esc(lbl)}</button>`;
      }).join("");
      pills.querySelectorAll("[data-zflt]").forEach((btn) => {
        btn.addEventListener("click", () => {
          state.statusFilter = btn.getAttribute("data-zflt");
          state.lawPage = 0;
          drawTreemap();
          renderToolbar();
          renderInspector();
          renderLawTable();
          const cnt = computeLayout(atlasRef).filteredRows.length;
          announce(
            isDe()
              ? `Filter ${btn.textContent.trim()}: ${fmtInt(cnt)} Gesetze.`
              : `Filter ${btn.textContent.trim()}: ${fmtInt(cnt)} statutes.`,
            0
          );
        });
      });
      if (activePill) {
        restoreFocusIn(pills, `[data-zflt="${activePill}"]`, `[data-zflt="all"]`);
      }
    }
    syncZoomControls();
  }

  function renderInspector() {
    const box = document.getElementById("zoomInspector");
    if (!box || !atlasRef) return;
    ensureLookups(atlasRef);
    const slug = state.hoveredSlug || state.selectedSlug;
    const item = lookup.bySlug.get(slug) || computeLayout(atlasRef).filteredRows[0];
    if (!item) {
      box.innerHTML = `<p class="mute">${isDe() ? "Kein Gesetz passt zum aktuellen Filter." : "No statute matches the active filter."}</p>`;
      return;
    }

    const doms = atlasRef.domains || [];
    const dom = doms[item.domIdx] || {};
    const domName = isDe() ? (dom.de || "") : (dom.en || "");
    const ver = lookup.verifiedBySlug.get(item.slug);
    const ir = lookup.irBySlug.get(item.slug);
    const bty = lookup.bountyBySlug.get(item.slug);
    const stInfo = STATUS_META[item.st] || STATUS_META[1];
    const stLabel = isDe() ? stInfo.de : stInfo.en;
    const cls = item.st === 5 ? "defect" : item.st === 4 ? "verified" : item.st === 3 ? "caution" : "";

    let detailHtml = "";
    if (ver) {
      detailHtml = `
        <div class="mono" style="font-size:0.78rem;margin:6px 0"><strong>${esc(ver.proved_sections_list)}</strong> · <code>${esc(ver.lean_module)}</code>${ver.ts_utc ? ` · ${esc(ver.ts_utc)}` : ""}</div>
        <p style="font-size:0.86rem;margin:4px 0">${esc(isDe() ? ver.scope_de : ver.scope_en)}</p>`;
    } else if (ir) {
      detailHtml = `
        <div class="mono" style="font-size:0.76rem;color:var(--caution);margin:6px 0">
          ⚠ ${isDe() ? "QUARANTÄNE — NICHT ALS VERIFIZIERTER KERN GEZÄHLT (Texttreue-/BPF-Prüfung ausstehend)" : "QUARANTINED IR DRAFT — EXCLUDED FROM VERIFIED CORE (Pending BPF Faithfulness Audit)"}
        </div>
        <div class="mono" style="font-size:0.76rem;margin:4px 0">${esc(ir.proved_sections_list)} · <code>${esc(ir.lean_module)}</code> · XML ${esc((ir.source_xml_sha256 || "").slice(0, 12))}… · ${esc(ir.ts_utc)} (${esc(ir.worker)})</div>
        <p style="font-size:0.85rem;margin:4px 0">${esc(isDe() ? ir.scope_de : ir.scope_en)}</p>`;
    } else if (item.st === 3) {
      ensureIrChunk();
      detailHtml = `
        <div class="mono" style="font-size:0.76rem;color:var(--caution);margin:6px 0">
          ⚠ ${isDe() ? "QUARANTÄNE — NICHT ALS VERIFIZIERTER KERN GEZÄHLT (Texttreue-/BPF-Prüfung ausstehend)" : "QUARANTINED IR DRAFT — EXCLUDED FROM VERIFIED CORE (Pending BPF Faithfulness Audit)"}
        </div>
        <p class="mute" style="font-size:0.84rem;margin:4px 0">${isDe() ? "Quarantäne-Details werden geladen…" : "Loading quarantined draft metadata…"}</p>`;
    } else if (bty) {
      const prompt = (isDe() ? bty.agent_prompt_3line_de : bty.agent_prompt_3line) || "";
      detailHtml = `
        <p style="font-size:0.85rem;margin:6px 0">${esc(isDe() ? (bty.sinneinheit_de || bty.sinneinheit) : bty.sinneinheit)}</p>
        <div class="mono mute" style="font-size:0.75rem">${esc(bty.target_dir)} · SHA256 ${esc((bty.xml_sha256 || "").slice(0, 12))}…</div>
        ${prompt ? `<div class="agent-prompt-box" style="margin-top:8px"><div style="display:flex;justify-content:space-between;align-items:center;gap:8px"><strong style="font-size:0.78rem">${esc(bty.jurabk)}</strong><button type="button" class="ed-btn" id="zoomCopyPromptBtn">${isDe() ? "Auftrag kopieren" : "Copy Agent Prompt"}</button></div><pre class="agent-prompt-pre">${esc(prompt.replace(/`/g, ""))}</pre></div>` : ""}`;
    } else {
      detailHtml = `<p class="mute" style="font-size:0.84rem;margin:6px 0">${
        isDe()
          ? `Vorkompilierte XML-Struktur: ${fmtInt(item.form)} formalisierbare Normen von ${fmtInt(item.active)} aktiven Normen (noch ohne Lean-4-Beweis).`
          : `Pre-compiled XML structure: ${fmtInt(item.form)} formalizable norms out of ${fmtInt(item.active)} active norms (open for Lean 4 formalization).`
      }</p>`;
    }

    const domFocusBtn = state.domFilter === null
      ? `<button type="button" class="ed-btn" id="zoomFocusDomainBtn">${isDe() ? "Rechtsgebiet isolieren" : "Isolate Domain"}</button>`
      : `<button type="button" class="ed-btn" id="zoomAllDomainsBtn">${isDe() ? "Alle Rechtsgebiete" : "All 9 Domains"}</button>`;

    const activeInspId = box.contains(document.activeElement) ? document.activeElement.id : null;
    box.className = `inset-note zoom-inspector ${cls}`;
    box.innerHTML = `
      <div class="zoom-insp-head">
        <div>
          <strong class="serif" style="font-size:1.06rem">${esc(ver?.title || ir?.title || item.jurabk)}</strong>
          <span class="mono mute" style="font-size:0.78rem;margin-left:6px">${esc(item.slug)}</span>
        </div>
        <div class="btn-group">
          <span class="verdict-pill ${item.st >= 4 ? "emerald" : item.st === 3 ? "amber" : "open"}">${esc(stLabel)}</span>
          ${domFocusBtn}
        </div>
      </div>
      <div class="mono mute" style="font-size:0.75rem;margin-top:4px">
        ${esc(domName)} · ${fmtInt(item.active)} ${isDe() ? "Normen" : "active norms"} · ${fmtInt(item.form)} ${isDe() ? "formalisierbar" : "formalizable"} · ${fmtInt(item.proved)} ${isDe() ? "bewiesen" : "proved"} · ${fmtInt(item.inDeg)} ${isDe() ? "eingehende Zitate" : "in-citations"}${item.yr ? ` · ${item.yr}` : ""}
      </div>
      ${detailHtml}`;

    box.querySelector("#zoomFocusDomainBtn")?.addEventListener("click", () => {
      state.domFilter = item.domIdx;
      state.lawPage = 0;
      setTargetCam({ zoom: 1, panX: 0, panY: 0 }, false);
      renderToolbar();
      renderInspector();
      renderLawTable();
      const cnt = computeLayout(atlasRef).filteredRows.length;
      announce(
        isDe()
          ? `Rechtsgebiet ${domName} isoliert: ${fmtInt(cnt)} Gesetze.`
          : `Isolated domain ${domName}: ${fmtInt(cnt)} statutes.`,
        0
      );
    });
    box.querySelector("#zoomAllDomainsBtn")?.addEventListener("click", () => {
      state.domFilter = null;
      state.lawPage = 0;
      setTargetCam({ zoom: 1, panX: 0, panY: 0 }, false);
      renderToolbar();
      renderInspector();
      renderLawTable();
      const cnt = computeLayout(atlasRef).filteredRows.length;
      announce(
        isDe()
          ? `Alle 9 Rechtsgebiete angezeigt: ${fmtInt(cnt)} Gesetze.`
          : `Showing all 9 domains: ${fmtInt(cnt)} statutes.`,
        0
      );
    });
    box.querySelector("#zoomCopyPromptBtn")?.addEventListener("click", (e) => {
      const pre = box.querySelector(".agent-prompt-pre")?.textContent || "";
      if (navigator.clipboard && navigator.clipboard.writeText && pre) {
        navigator.clipboard.writeText(pre).catch(() => {});
      }
      const btn = e.currentTarget;
      const old = btn.textContent;
      btn.textContent = isDe() ? "Kopiert ✓" : "Copied ✓";
      announce(isDe() ? "Auftrag in die Zwischenablage kopiert." : "Agent prompt copied to clipboard.", 0);
      setTimeout(() => { btn.textContent = old; }, 1400);
    });
    if (activeInspId === "zoomFocusDomainBtn") {
      restoreFocusIn(box, "#zoomAllDomainsBtn", "#zoomFocusDomainBtn");
    } else if (activeInspId === "zoomAllDomainsBtn") {
      restoreFocusIn(box, "#zoomFocusDomainBtn", "#zoomAllDomainsBtn");
    } else if (activeInspId === "zoomCopyPromptBtn") {
      restoreFocusIn(box, "#zoomCopyPromptBtn", null);
    }
  }

  function renderLawTable() {
    const wrap = document.getElementById("zoomLawList");
    if (!wrap || !atlasRef) return;
    const details = document.getElementById("zoomLawDetails");
    if (details && !details.open) return;
    const layout = computeLayout(atlasRef);
    const rows = layout.filteredRows;
    const PAGE = 10;
    const pages = Math.max(1, Math.ceil(rows.length / PAGE));
    if (state.lawPage >= pages) state.lawPage = pages - 1;
    const slice = rows.slice(state.lawPage * PAGE, (state.lawPage + 1) * PAGE);
    const doms = atlasRef.domains || [];

    const hdr = isDe()
      ? `<tr><th>Gesetz</th><th>Rechtsgebiet</th><th class="num">Normen</th><th class="num">Bewiesen</th><th>Status</th></tr>`
      : `<tr><th>Statute</th><th>Domain</th><th class="num">Norms</th><th class="num">Proved</th><th>Status</th></tr>`;

    const body = slice.map((r) => {
      const dom = doms[r.domIdx];
      const dLbl = dom ? (isDe() ? dom.short_de : dom.short_en) : "";
      const stLbl = isDe() ? STATUS_META[r.st].de : STATUS_META[r.st].en;
      const pillCls = r.st >= 4 ? "emerald" : r.st === 3 ? "amber" : "open";
      const isSel = r.slug === state.selectedSlug;
      return `<tr class="${isSel ? "row-selected" : ""}">
        <td><button type="button" class="table-row-btn" data-fly-slug="${esc(r.slug)}"><strong>${esc(r.jurabk)}</strong> <span class="mono mute" style="font-size:0.72rem">${esc(r.slug)}</span></button></td>
        <td style="font-size:0.8rem">${esc(dLbl)}</td>
        <td class="num mono">${fmtInt(r.active)}</td>
        <td class="num mono">${fmtInt(r.proved)}</td>
        <td><span class="verdict-pill ${pillCls}">${esc(stLbl)}</span></td>
      </tr>`;
    }).join("") || `<tr><td colspan="5" class="mute">${isDe() ? "Keine Treffer." : "No matching statutes."}</td></tr>`;

    let activeLawSel = null;
    let activeLawFallback = null;
    if (wrap.contains(document.activeElement)) {
      const ae = document.activeElement;
      if (ae.id === "zoomPrevPage") {
        activeLawSel = "#zoomPrevPage";
        activeLawFallback = "#zoomNextPage";
      } else if (ae.id === "zoomNextPage") {
        activeLawSel = "#zoomNextPage";
        activeLawFallback = "#zoomPrevPage";
      } else if (ae.hasAttribute?.("data-fly-slug")) {
        activeLawSel = `[data-fly-slug="${CSS.escape ? CSS.escape(ae.getAttribute("data-fly-slug")) : ae.getAttribute("data-fly-slug")}"]`;
        activeLawFallback = "#zoomLawToggleBtn";
      }
    }

    wrap.innerHTML = `
      <div class="table-wrap" tabindex="0" role="region" aria-label="${isDe() ? "Gefilterte Bundesgesetze" : "Filtered federal statutes"}">
        <table class="archival"><thead>${hdr}</thead><tbody>${body}</tbody></table>
      </div>
      <div class="pager-bar">
        <span class="mono mute" style="font-size:0.75rem">${isDe() ? `Seite ${state.lawPage + 1} von ${pages} (${fmtInt(rows.length)} Gesetze)` : `Page ${state.lawPage + 1} of ${pages} (${fmtInt(rows.length)} laws)`}</span>
        <div class="btn-group">
          <button type="button" class="ed-btn" id="zoomPrevPage" aria-label="${isDe() ? "Vorherige Seite" : "Previous page"}" ${state.lawPage === 0 ? "disabled" : ""}>←</button>
          <button type="button" class="ed-btn" id="zoomNextPage" aria-label="${isDe() ? "Nächste Seite" : "Next page"}" ${state.lawPage >= pages - 1 ? "disabled" : ""}>→</button>
        </div>
      </div>`;

    wrap.querySelectorAll("[data-fly-slug]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const slug = btn.getAttribute("data-fly-slug");
        if (flyToStatute(slug, false)) {
          const it = lookup.bySlug.get(slug);
          if (it) {
            announce(isDe() ? `${it.jurabk} ausgewählt.` : `Selected ${it.jurabk}.`, 0);
          }
        }
      });
    });
    wrap.querySelector("#zoomPrevPage")?.addEventListener("click", () => {
      if (state.lawPage > 0) {
        state.lawPage--;
        renderLawTable();
        announce(
          isDe() ? `Seite ${state.lawPage + 1} von ${pages}.` : `Page ${state.lawPage + 1} of ${pages}.`,
          0
        );
      }
    });
    wrap.querySelector("#zoomNextPage")?.addEventListener("click", () => {
      if (state.lawPage < pages - 1) {
        state.lawPage++;
        renderLawTable();
        announce(
          isDe() ? `Seite ${state.lawPage + 1} von ${pages}.` : `Page ${state.lawPage + 1} of ${pages}.`,
          0
        );
      }
    });

    if (activeLawSel) {
      const primary = wrap.querySelector(activeLawSel);
      if (primary && !primary.disabled) {
        restoreFocusIn(wrap, activeLawSel, null);
      } else {
        const sibling = activeLawFallback ? wrap.querySelector(activeLawFallback) : null;
        if (sibling && !sibling.disabled) {
          restoreFocusIn(wrap, activeLawFallback, null);
        } else {
          restoreFocusIn(document, "#zoomLawToggleBtn", null);
        }
      }
    }
  }

  function renderTimeline() {
    const mount = document.getElementById("proofTimelineMount");
    if (!mount || !atlasRef) return;
    const bund = atlasRef.pyramid?.level_1_bund || {};
    const vCnt = bund.statutes_verified ?? 33;
    const nCnt = bund.norms_proved ?? 187;
    const irCnt = bund.ir_draft_quarantined_count ?? (atlasRef.ir_draft_statutes || []).length ?? 0;
    const feed = atlasRef.verification_feed || [];
    const series = atlasRef.timeline_series || [];
    const totalEvents = feed.length || Number(atlasRef.verification_feed_count || 0);

    const filteredFeed = feed.filter((ev) => state.timelineFilter === "all" || ev.kind === state.timelineFilter);
    const orderedFeed = state.timelineOrder === "asc" ? filteredFeed.slice().reverse() : filteredFeed;

    let sparkHtml = "";
    if (series.length > 1) {
      const W = 680, H = 96, padL = 8, padR = 8, padT = 10, padB = 14;
      const maxCore = Math.max(1, ...series.map((s) => Number(s.verified_core || 0)));
      const maxIr = Math.max(1, ...series.map((s) => Number(s.ir_drafts || 0)));
      const ptsCore = series.map((pt, i) => {
        const px = padL + (i / Math.max(1, series.length - 1)) * (W - padL - padR);
        const py = H - padB - (Number(pt.verified_core || 0) / maxCore) * (H - padT - padB);
        return `${px.toFixed(1)},${py.toFixed(1)}`;
      }).join(" ");
      const ptsIr = series.map((pt, i) => {
        const px = padL + (i / Math.max(1, series.length - 1)) * (W - padL - padR);
        const py = H - padB - (Number(pt.ir_drafts || 0) / maxIr) * (H - padT - padB);
        return `${px.toFixed(1)},${py.toFixed(1)}`;
      }).join(" ");
      const tStart = (series[0]?.ts_utc || "").slice(0, 16).replace("T", " ");
      const tEnd = (series[series.length - 1]?.ts_utc || "").slice(0, 16).replace("T", " ");
      sparkHtml = `
        <svg class="chart timeline-spark-svg" viewBox="0 0 ${W} ${H}" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="${isDe() ? "Kumulativer Beweisverlauf" : "Cumulative verification timeline"}">
          <line x1="${padL}" y1="${H - padB}" x2="${W - padR}" y2="${H - padB}" stroke="var(--rule)" stroke-width="1"/>
          <polyline fill="none" stroke="var(--caution)" stroke-width="1.8" stroke-dasharray="4 3" points="${ptsIr}"/>
          <polyline fill="none" stroke="var(--verified)" stroke-width="2.4" points="${ptsCore}"/>
          <text x="${padL}" y="${H - 2}" fill="var(--mute)" font-size="9.5" font-family="var(--mono)">${esc(tStart)} UTC</text>
          <text x="${W - padR}" y="${H - 2}" text-anchor="end" fill="var(--mute)" font-size="9.5" font-family="var(--mono)">${esc(tEnd)} UTC</text>
        </svg>`;
    }

    const headText = isDe()
      ? `Chronologisches Beweisprotokoll (${vCnt} Verifizierter Kern · ${nCnt} Normen + ${irCnt} Quarantäne-Entwürfe)`
      : `Chronological Verification Log (${vCnt} Verified Core · ${nCnt} Norms + ${irCnt} Quarantined Drafts)`;

    let activeTlSel = null;
    if (mount.contains(document.activeElement)) {
      const ae = document.activeElement;
      if (ae.id === "timelineToggleSummary") activeTlSel = "#timelineToggleSummary";
      else if (ae.id === "timelineOrderBtn") activeTlSel = "#timelineOrderBtn";
      else if (ae.hasAttribute?.("data-tl-flt")) activeTlSel = `[data-tl-flt="${ae.getAttribute("data-tl-flt")}"]`;
      else if (ae.hasAttribute?.("data-tl-fly")) activeTlSel = `[data-tl-fly="${CSS.escape ? CSS.escape(ae.getAttribute("data-tl-fly")) : ae.getAttribute("data-tl-fly")}"]`;
    }

    mount.innerHTML = `
      <details class="timeline-details" ${state.timelineOpen ? "open" : ""}>
        <summary class="start-here-summary" id="timelineToggleSummary">
          <span class="start-here-summary-left">
            <span class="start-here-chevron" aria-hidden="true">▸</span>
            <strong class="serif" style="font-size:0.98rem">${esc(headText)}</strong>
          </span>
          <span class="mono mute" style="font-size:0.74rem">${isDe() ? `${totalEvents} Einträge · aufklappen` : `${totalEvents} events · expand`}</span>
        </summary>
        <div class="timeline-drawer-body">
          ${state.timelineOpen && !feed.length ? `<p class="mute mono" style="font-size:0.8rem;margin:8px 0">${isDe() ? "Beweisprotokoll wird geladen…" : "Loading chronological verification log…"}</p>` : `
          ${sparkHtml}
          <div class="controls-bar" style="margin:8px 0">
            <div class="btn-group">
              <button type="button" class="ed-btn ${state.timelineFilter === "all" ? "primary" : ""}" data-tl-flt="all" aria-pressed="${state.timelineFilter === "all" ? "true" : "false"}">${isDe() ? "Alle" : "All"} (${totalEvents})</button>
              <button type="button" class="ed-btn ${state.timelineFilter === "verified_core" ? "primary" : ""}" data-tl-flt="verified_core" aria-pressed="${state.timelineFilter === "verified_core" ? "true" : "false"}">${isDe() ? "Verifizierter Kern" : "Verified Core"} (${vCnt})</button>
              <button type="button" class="ed-btn ${state.timelineFilter === "ir_draft_quarantined" ? "primary" : ""}" data-tl-flt="ir_draft_quarantined" aria-pressed="${state.timelineFilter === "ir_draft_quarantined" ? "true" : "false"}">${isDe() ? "Quarantäne-Entwürfe" : "Quarantined Drafts"} (${irCnt})</button>
            </div>
            <button type="button" class="ed-btn" id="timelineOrderBtn">${state.timelineOrder === "desc" ? (isDe() ? "Neueste zuerst ↓" : "Newest first ↓") : (isDe() ? "Älteste zuerst ↑" : "Oldest first ↑")}</button>
          </div>
          <div class="timeline-list">
            ${orderedFeed.slice(0, 40).map((ev) => {
              const isCore = ev.kind === "verified_core";
              return `<button type="button" class="timeline-row" data-tl-fly="${esc(ev.slug)}">
                <span class="mono mute timeline-ts">${esc((ev.ts_utc || "").replace("T", " ").replace("Z", ""))} UTC</span>
                <span class="verdict-pill ${isCore ? "emerald" : "amber"}">${isCore ? (isDe() ? "Kern" : "Core") : (isDe() ? "IR-Entwurf" : "IR Draft")}</span>
                <strong>${esc(ev.jurabk)}</strong>
                <span class="mute" style="font-size:0.8rem">${esc(isDe() ? ev.note_de : ev.note_en)}</span>
              </button>`;
            }).join("")}
          </div>`}
        </div>
      </details>`;

    mount.querySelector("details.timeline-details")?.addEventListener("toggle", (e) => {
      state.timelineOpen = Boolean(e.currentTarget.open);
      if (state.timelineOpen && !(atlasRef?.verification_feed || []).length) {
        renderTimeline();
        ensureTimelineChunk();
      }
    });
    mount.querySelectorAll("[data-tl-flt]").forEach((btn) => {
      btn.addEventListener("click", () => {
        state.timelineFilter = btn.getAttribute("data-tl-flt");
        const nextCount = feed.filter((ev) => state.timelineFilter === "all" || ev.kind === state.timelineFilter).length;
        renderTimeline();
        announce(
          isDe()
            ? `Beweisprotokoll gefiltert (${btn.textContent.trim()}): ${fmtInt(nextCount)} Einträge.`
            : `Verification log filtered (${btn.textContent.trim()}): ${fmtInt(nextCount)} events.`,
          0
        );
      });
    });
    mount.querySelector("#timelineOrderBtn")?.addEventListener("click", () => {
      state.timelineOrder = state.timelineOrder === "desc" ? "asc" : "desc";
      renderTimeline();
      announce(
        state.timelineOrder === "desc"
          ? (isDe() ? "Beweisprotokoll: Neueste zuerst." : "Verification log sorted newest first.")
          : (isDe() ? "Beweisprotokoll: Älteste zuerst." : "Verification log sorted oldest first."),
        0
      );
    });
    mount.querySelectorAll("[data-tl-fly]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const slug = btn.getAttribute("data-tl-fly");
        if (flyToStatute(slug, true)) {
          const it = lookup.bySlug.get(slug);
          if (it) announce(isDe() ? `${it.jurabk} ausgewählt.` : `Selected ${it.jurabk}.`, 0);
        }
      });
    });
    if (activeTlSel) {
      restoreFocusIn(mount, activeTlSel, "#timelineToggleSummary");
    }
  }

  function wireCanvasInteractions(canvas) {
    if (!canvas || canvas._zoomBound) return;
    canvas._zoomBound = true;
    let dragState = null;
    let hoverRaf = 0;
    let pendingMove = null;

    function cancelPendingMove() {
      if (hoverRaf) {
        cancelAnimationFrame(hoverRaf);
        hoverRaf = 0;
      }
      pendingMove = null;
    }

    function flushPointerMove() {
      hoverRaf = 0;
      const move = pendingMove;
      pendingMove = null;
      if (!move) return;
      const { wx, wy, r } = screenToWorld(move.clientX, move.clientY);
      if (dragState) {
        const dxPx = move.clientX - dragState.x0;
        const dyPx = move.clientY - dragState.y0;
        if (Math.abs(dxPx) > 4 || Math.abs(dyPx) > 4) dragState.moved = true;
        if (dragState.moved && state.cam.zoom > 1.01) {
          const dw = (dxPx / Math.max(1, r.width)) * (WORLD_W / state.cam.zoom);
          const dh = (dyPx / Math.max(1, r.height)) * (WORLD_H / state.cam.zoom);
          setTargetCam({ zoom: state.cam.zoom, panX: dragState.panX0 - dw, panY: dragState.panY0 - dh }, true);
        }
        return;
      }
      const hit = hitTestWorld(wx, wy);
      const nextHov = hit && hit.kind === "statute" ? hit.item.slug : null;
      if (nextHov !== state.hoveredSlug) {
        state.hoveredSlug = nextHov;
        drawTreemap();
        renderInspector();
      }
    }

    canvas.addEventListener("pointerdown", (e) => {
      dragState = {
        x0: e.clientX,
        y0: e.clientY,
        panX0: state.cam.panX,
        panY0: state.cam.panY,
        moved: false,
      };
      canvas.setPointerCapture?.(e.pointerId);
    });
    canvas.addEventListener("pointermove", (e) => {
      pendingMove = { clientX: e.clientX, clientY: e.clientY };
      if (dragState && !dragState.moved && (Math.abs(e.clientX - dragState.x0) > 4 || Math.abs(e.clientY - dragState.y0) > 4)) {
        dragState.moved = true;
      }
      if (!hoverRaf) {
        hoverRaf = requestAnimationFrame(flushPointerMove);
      }
    });
    canvas.addEventListener("pointerup", (e) => {
      cancelPendingMove();
      const wasMoved = Boolean(
        dragState &&
        (dragState.moved || Math.abs(e.clientX - dragState.x0) > 4 || Math.abs(e.clientY - dragState.y0) > 4)
      );
      dragState = null;
      if (wasMoved) return;
      const { wx, wy } = screenToWorld(e.clientX, e.clientY);
      const hit = hitTestWorld(wx, wy);
      if (hit && hit.kind === "statute") {
        state.selectedSlug = hit.item.slug;
        renderToolbar();
        renderInspector();
        renderLawTable();
        drawTreemap();
      }
    });
    canvas.addEventListener("pointerleave", () => {
      cancelPendingMove();
      dragState = null;
      if (state.hoveredSlug) {
        state.hoveredSlug = null;
        drawTreemap();
        renderInspector();
      }
    });
    canvas.addEventListener("dblclick", (e) => {
      e.preventDefault();
      const { wx, wy } = screenToWorld(e.clientX, e.clientY);
      const hit = hitTestWorld(wx, wy);
      if (hit && hit.kind === "statute") {
        state.selectedSlug = hit.item.slug;
      }
      zoomAroundPoint(Math.min(16, state.targetCam.zoom * 2.2), wx, wy, false);
      renderToolbar();
      renderInspector();
    });
    canvas.addEventListener("wheel", (e) => {
      // Allow smooth wheel zoom when zoomed in or Ctrl/Meta pressed; don't hijack normal page scrolling at 1x!
      if (!e.ctrlKey && !e.metaKey && state.targetCam.zoom <= 1.02) return;
      e.preventDefault();
      const { wx, wy } = screenToWorld(e.clientX, e.clientY);
      const factor = e.deltaY < 0 ? 1.25 : 0.8;
      zoomAroundPoint(state.targetCam.zoom * factor, wx, wy, false);
    }, { passive: false });
    canvas.addEventListener("keydown", (e) => {
      const keyLower = (e.key || "").toLowerCase();
      const noMods = !e.ctrlKey && !e.metaKey && !e.altKey;
      if (e.key === "+" || e.key === "=") {
        e.preventDefault();
        zoomAroundPoint(state.targetCam.zoom * 1.4, state.cam.panX + (WORLD_W / state.cam.zoom) * 0.5, state.cam.panY + (WORLD_H / state.cam.zoom) * 0.5, false);
        announce(isDe() ? `Zoom ${state.targetCam.zoom.toFixed(1).replace(".", ",")}×.` : `Zoom ${state.targetCam.zoom.toFixed(1)}×.`, 150);
      } else if (e.key === "-" || e.key === "_") {
        e.preventDefault();
        zoomAroundPoint(state.targetCam.zoom / 1.4, state.cam.panX + (WORLD_W / state.cam.zoom) * 0.5, state.cam.panY + (WORLD_H / state.cam.zoom) * 0.5, false);
        announce(isDe() ? `Zoom ${state.targetCam.zoom.toFixed(1).replace(".", ",")}×.` : `Zoom ${state.targetCam.zoom.toFixed(1)}×.`, 150);
      } else if (e.key === "0" || e.key === "Escape") {
        setTargetCam({ zoom: 1, panX: 0, panY: 0 }, false);
        announce(isDe() ? "Zoom auf 1,0× zurückgesetzt." : "Zoom reset to 1.0×.", 0);
      } else if (
        noMods && (
          (e.shiftKey && (e.key === "ArrowLeft" || e.key === "ArrowRight" || e.key === "ArrowUp" || e.key === "ArrowDown")) ||
          keyLower === "a" || keyLower === "d" || keyLower === "w" || keyLower === "s"
        )
      ) {
        e.preventDefault();
        let dx = 0, dy = 0, dirEn = "", dirDe = "";
        if (e.key === "ArrowLeft" || keyLower === "a") { dx = -0.25; dirEn = "left"; dirDe = "links"; }
        else if (e.key === "ArrowRight" || keyLower === "d") { dx = 0.25; dirEn = "right"; dirDe = "rechts"; }
        else if (e.key === "ArrowUp" || keyLower === "w") { dy = -0.25; dirEn = "up"; dirDe = "oben"; }
        else if (e.key === "ArrowDown" || keyLower === "s") { dy = 0.25; dirEn = "down"; dirDe = "unten"; }
        if (state.targetCam.zoom <= 1.01) {
          announce(isDe() ? "Erst hineinzoomen, um die Ansicht zu verschieben." : "Zoom in first to pan the treemap.", 0);
        } else {
          const moved = panByFraction(dx, dy, false);
          announce(
            moved
              ? (isDe() ? `Nach ${dirDe} verschoben bei ${state.targetCam.zoom.toFixed(1).replace(".", ",")}× Zoom.` : `Panned ${dirEn} at ${state.targetCam.zoom.toFixed(1)}× zoom.`)
              : (isDe() ? `Rand (${dirDe}) erreicht.` : `Reached ${dirEn} edge.`),
            120
          );
        }
      } else if (e.key === "ArrowRight" || e.key === "ArrowLeft" || e.key === "ArrowUp" || e.key === "ArrowDown") {
        const rows = computeLayout(atlasRef).filteredRows;
        if (!rows.length) return;
        e.preventDefault();
        const curIdx = Math.max(0, rows.findIndex((x) => x.slug === state.selectedSlug));
        const step = (e.key === "ArrowRight" || e.key === "ArrowDown") ? 1 : -1;
        const nextIdx = (curIdx + step + rows.length) % rows.length;
        const nextItem = rows[nextIdx];
        state.selectedSlug = nextItem.slug;
        ensureSelectedVisible();
        drawTreemap();
        renderInspector();
        renderToolbar();
        const stInfo = STATUS_META[nextItem.st] || STATUS_META[1];
        const stLbl = isDe() ? stInfo.de : stInfo.en;
        announce(
          isDe()
            ? `${nextItem.jurabk}: ${stLbl}, ${fmtInt(nextItem.active)} Normen, ${fmtInt(nextItem.proved)} bewiesen.`
            : `${nextItem.jurabk}: ${stLbl}, ${fmtInt(nextItem.active)} active norms, ${fmtInt(nextItem.proved)} proved.`,
          120
        );
      }
    });
  }

  function buildMountDom(mountEl) {
    const ui = explorerUiLabels();
    mountEl.innerHTML = `
      <div class="zoom-explorer-shell">
        <div class="zoom-topbar">
          <div class="zoom-breadcrumb" id="zoomBreadcrumb"></div>
          <div class="zoom-controls-group">
            <button type="button" class="ed-btn zoom-step-btn" id="zoomOutBtn" aria-label="${esc(ui.zoomOutAria)}">−</button>
            <input type="range" id="zoomRangeInput" min="100" max="1600" step="25" value="100" aria-label="${esc(ui.zoomRangeAria)}">
            <button type="button" class="ed-btn zoom-step-btn" id="zoomInBtn" aria-label="${esc(ui.zoomInAria)}">+</button>
            <span class="mono pill-mini" id="zoomLevelPill">1.0×</span>
            <button type="button" class="ed-btn" id="zoomFitBtn">${esc(ui.zoomFitText)}</button>
            <button type="button" class="ed-btn" id="zoomExpandBtn">${esc(ui.zoomExpandText)}</button>
            <div class="zoom-pan-group" id="zoomPanGroup" role="group" aria-label="${isDe() ? "Verschiebesteuerung" : "Pan controls"}">
              <button type="button" class="ed-btn zoom-pan-btn" id="zoomPanLeftBtn" aria-label="${isDe() ? "Nach links verschieben" : "Pan left"}" disabled>←</button>
              <button type="button" class="ed-btn zoom-pan-btn" id="zoomPanUpBtn" aria-label="${isDe() ? "Nach oben verschieben" : "Pan up"}" disabled>↑</button>
              <button type="button" class="ed-btn zoom-pan-btn" id="zoomPanDownBtn" aria-label="${isDe() ? "Nach unten verschieben" : "Pan down"}" disabled>↓</button>
              <button type="button" class="ed-btn zoom-pan-btn" id="zoomPanRightBtn" aria-label="${isDe() ? "Nach rechts verschieben" : "Pan right"}" disabled>→</button>
            </div>
          </div>
        </div>
        <div class="zoom-filter-row">
          <div class="btn-group" id="zoomFilterPills"></div>
          <div class="zoom-search-wrap">
            <select id="zoomDomainSelect" class="ctrl-select" aria-label="${esc(ui.domainAria)}"></select>
            <select id="zoomSizeSelect" class="ctrl-select" aria-label="${esc(ui.sizeAria)}"></select>
            <label for="zoomTreemapSearch" class="search-field-label" id="zoomTreemapSearchLabel">${isDe() ? "Gesetz" : "Statute"}</label>
            <input type="search" id="zoomTreemapSearch" class="search-input zoom-search-inp" placeholder="${esc(ui.searchPlaceholder)}" aria-label="${esc(ui.searchAria)}">
            <button type="button" class="ed-btn primary" id="zoomFlyBtn">${esc(ui.flyBtnText)}</button>
          </div>
        </div>
        <div class="zoom-canvas-wrap">
          <canvas id="zoomTreemapCanvas" class="data-canvas zoom-canvas" tabindex="0" role="group" aria-roledescription="${isDe() ? "interaktive Treemap" : "interactive treemap"}" aria-label="${esc(ui.canvasAria)}" aria-describedby="zoomCanvasHint"></canvas>
        </div>
        <p id="zoomCanvasHint" class="zoom-canvas-hint">${isDe() ? "Mit + und - zoomen, Pfeiltasten zum Durchsuchen der Gesetze, Umschalt + Pfeiltasten oder WASD zum Verschieben bei Zoom, 0 zum Zurücksetzen." : "Use + and - to zoom, arrow keys to browse statutes, Shift + arrows or WASD to pan when zoomed, 0 to reset."}</p>
        <div id="zoomInspector" class="inset-note zoom-inspector" role="region" aria-label="${isDe() ? "Details zum ausgewählten Gesetz" : "Selected statute details"}"></div>
        <details class="zoom-law-details" id="zoomLawDetails" style="margin-top:8px">
          <summary class="ed-btn" id="zoomLawToggleBtn">${esc(ui.lawToggleText)}</summary>
          <div id="zoomLawList" class="zoom-law-list"></div>
        </details>
      </div>`;

    const canvasEl = document.getElementById("zoomTreemapCanvas");
    wireCanvasInteractions(canvasEl);
    observeTreemapCanvas(canvasEl);
    document.getElementById("zoomLawDetails")?.addEventListener("toggle", (e) => {
      if (e.currentTarget.open) renderLawTable();
    });

    document.getElementById("zoomInBtn")?.addEventListener("click", () => {
      zoomAroundPoint(state.targetCam.zoom * 1.6, state.cam.panX + (WORLD_W / state.cam.zoom) * 0.5, state.cam.panY + (WORLD_H / state.cam.zoom) * 0.5, false);
      announce(isDe() ? `Zoom ${state.targetCam.zoom.toFixed(1).replace(".", ",")}×.` : `Zoom ${state.targetCam.zoom.toFixed(1)}×.`, 100);
    });
    document.getElementById("zoomOutBtn")?.addEventListener("click", () => {
      zoomAroundPoint(state.targetCam.zoom / 1.6, state.cam.panX + (WORLD_W / state.cam.zoom) * 0.5, state.cam.panY + (WORLD_H / state.cam.zoom) * 0.5, false);
      announce(isDe() ? `Zoom ${state.targetCam.zoom.toFixed(1).replace(".", ",")}×.` : `Zoom ${state.targetCam.zoom.toFixed(1)}×.`, 100);
    });
    document.getElementById("zoomFitBtn")?.addEventListener("click", () => {
      setTargetCam({ zoom: 1, panX: 0, panY: 0 }, false);
      announce(isDe() ? "Zoom auf 1,0× zurückgesetzt." : "Zoom reset to 1.0×.", 0);
    });
    const zoomRangeEl = document.getElementById("zoomRangeInput");
    window.NORMVM_A11Y?.syncSliderValueText(zoomRangeEl, formatZoomText);
    zoomRangeEl?.addEventListener("input", (e) => {
      const z = Number(e.target.value) / 100;
      zoomAroundPoint(z, state.cam.panX + (WORLD_W / state.cam.zoom) * 0.5, state.cam.panY + (WORLD_H / state.cam.zoom) * 0.5, true);
      announce(isDe() ? `Zoom ${state.targetCam.zoom.toFixed(1).replace(".", ",")}×.` : `Zoom ${state.targetCam.zoom.toFixed(1)}×.`, 250);
    });
    const bindPanBtn = (id, dx, dy, dirEn, dirDe) => {
      document.getElementById(id)?.addEventListener("click", () => {
        const moved = panByFraction(dx, dy, false);
        announce(
          moved
            ? (isDe() ? `Nach ${dirDe} verschoben bei ${state.targetCam.zoom.toFixed(1).replace(".", ",")}× Zoom.` : `Panned ${dirEn} at ${state.targetCam.zoom.toFixed(1)}× zoom.`)
            : (isDe() ? `Rand (${dirDe}) erreicht.` : `Reached ${dirEn} edge.`),
          100
        );
      });
    };
    bindPanBtn("zoomPanLeftBtn", -0.25, 0, "left", "links");
    bindPanBtn("zoomPanUpBtn", 0, -0.25, "up", "oben");
    bindPanBtn("zoomPanDownBtn", 0, 0.25, "down", "unten");
    bindPanBtn("zoomPanRightBtn", 0.25, 0, "right", "rechts");

    document.getElementById("zoomExpandBtn")?.addEventListener("click", (e) => {
      const stage = e.currentTarget.closest(".figure-stage");
      const stageMaxBtn = stage?.querySelector(".fig-max-btn");
      if (stageMaxBtn) stageMaxBtn.click();
      else if (document.getElementById("chartLightboxClose")) document.getElementById("chartLightboxClose").click();
      setTimeout(() => { drawTreemap(); renderToolbar(); }, 40);
    });
    document.getElementById("zoomDomainSelect")?.addEventListener("change", (e) => {
      const v = e.target.value;
      state.domFilter = v === "" ? null : Number(v);
      state.lawPage = 0;
      setTargetCam({ zoom: 1, panX: 0, panY: 0 }, false);
      renderToolbar();
      renderInspector();
      renderLawTable();
      const cnt = computeLayout(atlasRef).filteredRows.length;
      const domLbl = state.domFilter === null
        ? (isDe() ? "Alle 9 Rechtsgebiete" : "All 9 Law Domains")
        : (isDe() ? (atlasRef.domains?.[state.domFilter]?.short_de || "") : (atlasRef.domains?.[state.domFilter]?.short_en || ""));
      announce(
        isDe() ? `${domLbl}: ${fmtInt(cnt)} Gesetze.` : `${domLbl}: ${fmtInt(cnt)} statutes.`,
        0
      );
    });
    document.getElementById("zoomSizeSelect")?.addEventListener("change", (e) => {
      state.sizeMode = e.target.value;
      layoutCache.key = "";
      drawTreemap();
      const optLbl = e.target.selectedOptions?.[0]?.textContent || state.sizeMode;
      announce(isDe() ? `Kachelgröße: ${optLbl}.` : `Tile size: ${optLbl}.`, 0);
    });
    const searchEl = document.getElementById("zoomTreemapSearch");
    if (searchDebounceTimer) {
      clearTimeout(searchDebounceTimer);
      searchDebounceTimer = 0;
    }
    const applySearchQuery = () => {
      searchDebounceTimer = 0;
      if (!searchEl) return;
      state.searchQuery = searchEl.value;
      state.lawPage = 0;
      drawTreemap();
      renderToolbar();
      renderLawTable();
      const cnt = computeLayout(atlasRef).filteredRows.length;
      announce(
        isDe()
          ? `${fmtInt(cnt)} passende Gesetze.`
          : `${fmtInt(cnt)} matching statutes.`,
        350
      );
    };
    const flushPendingSearch = () => {
      if (searchDebounceTimer) {
        clearTimeout(searchDebounceTimer);
        searchDebounceTimer = 0;
      }
      if (searchEl && state.searchQuery !== searchEl.value) {
        state.searchQuery = searchEl.value;
        state.lawPage = 0;
        return true;
      }
      return false;
    };
    searchEl?.addEventListener("input", () => {
      if (searchDebounceTimer) clearTimeout(searchDebounceTimer);
      searchDebounceTimer = setTimeout(applySearchQuery, SEARCH_DEBOUNCE_MS);
    });
    const runFly = () => {
      const changed = flushPendingSearch();
      const layout = computeLayout(atlasRef);
      if (layout.filteredRows.length) {
        const target = layout.filteredRows[0];
        flyToStatute(target.slug, false);
        announce(
          isDe()
            ? `Zu ${target.jurabk} gezoomt.`
            : `Flew to ${target.jurabk}.`,
          0
        );
      } else {
        if (changed) {
          drawTreemap();
          renderToolbar();
          renderLawTable();
        }
        announce(isDe() ? "Kein passendes Gesetz gefunden." : "No matching statute found.", 0);
      }
    };
    searchEl?.addEventListener("keydown", (e) => {
      if (e.key === "Enter") { e.preventDefault(); runFly(); }
    });
    document.getElementById("zoomFlyBtn")?.addEventListener("click", runFly);
  }

  function mount(atlas) {
    atlasRef = atlas || window.NORMVM_PROGRESS_ATLAS;
    const mountEl = document.getElementById("zoomAtlasMount");
    if (!mountEl || !atlasRef) return;
    if (!mounted || !document.getElementById("zoomTreemapCanvas")) {
      mounted = true;
      buildMountDom(mountEl);
    }
    ensureLookups(atlasRef);
    computeLayout(atlasRef);
    renderToolbar();
    drawTreemap();
    renderInspector();
    renderLawTable();
    renderTimeline();
  }

  function refresh(atlas) {
    atlasRef = atlas || window.NORMVM_PROGRESS_ATLAS;
    if (!atlasRef) return;
    invalidateRenderCaches();
    layoutCache.key = "";
    mount(atlasRef);
  }

  function redraw() {
    invalidateRenderCaches();
    drawTreemap();
  }

  window.NORMVM_PROGRESS_EXPLORER = {
    mount,
    refresh,
    redraw,
    flyToStatute,
    focusStatute: (slug) => {
      if (!mounted || !document.getElementById("zoomTreemapCanvas")) {
        mount(window.NORMVM_PROGRESS_ATLAS);
      }
      return flyToStatute(slug, true);
    },
  };
})();
