// NormVM Slim Above-the-Fold Bootstrap, Core Registry & Lazy Chunk Loader
(function () {
  "use strict";

  const APP_BASE = (() => {
    const cs = document.currentScript && document.currentScript.getAttribute("src");
    if (cs) return cs.replace(/[^/]*$/, "");
    return (window.location.pathname || "").includes("/de/") ? "../" : "";
  })();
  const DATA_BASE = APP_BASE + "data/";

  const CHUNK_FILES = {
    core: "data/forensics_core.js",
    graph: "data/forensics_graph.js",
    dna: "data/forensics_dna.js",
    atlas: "data/progress_atlas.js",
    progress_ui: "progress_explorer.js",
    leaderboard: "data/leaderboard.js",
    share: "share_engine.js",
    bigint: "bigint_evaluators.js",
    i18n_en: "i18n_en.js",
    i18n_de: "i18n_de.js",
    ctrl_progress: "ctrl_progress.js",
    ctrl_defects: "ctrl_defects.js",
    ctrl_cliffs: "ctrl_cliffs.js",
    ctrl_dilemmas: "ctrl_dilemmas.js",
    ctrl_corpus: "ctrl_corpus.js",
    ctrl_architecture: "ctrl_architecture.js",
  };
  const chunkPromises = {};
  const loadedChunks = {};

  if (window.NORMVM_I18N_BUILDERS?.en) loadedChunks.i18n_en = true;
  if (window.NORMVM_I18N_BUILDERS?.de) loadedChunks.i18n_de = true;

  function loadChunk(name) {
    if (loadedChunks[name]) return Promise.resolve();
    if (chunkPromises[name]) return chunkPromises[name];
    const file = CHUNK_FILES[name];
    if (!file) return Promise.resolve();
    chunkPromises[name] = new Promise((resolve, reject) => {
      const s = document.createElement("script");
      s.src = APP_BASE + file;
      s.async = true;
      s.onload = () => {
        loadedChunks[name] = true;
        resolve();
      };
      s.onerror = () => {
        delete chunkPromises[name];
        reject(new Error("Failed to load chunk: " + file));
      };
      document.head.appendChild(s);
    });
    return chunkPromises[name];
  }

  function loadChunks(names) {
    return Promise.all(names.map(loadChunk));
  }

  window.NORMVM_ENSURE_CHUNK = loadChunk;
  window.NORMVM_ENSURE_CHUNKS = loadChunks;

  // =========================================================================
  // Exact Formatters & DOM Helpers
  // =========================================================================
  function fmtEurCents(c) {
    const v = BigInt(c);
    const neg = v < 0n;
    const abs = neg ? -v : v;
    const eur = abs / 100n;
    const cts = abs % 100n;
    const sEur = eur.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    return (neg ? "-" : "") + "€" + sEur + "." + cts.toString().padStart(2, "0");
  }
  function fmtEurInt(c) {
    const v = BigInt(c);
    const eur = v / 100n;
    return "€" + eur.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
  }
  function fmtBpsPct(bps) {
    const v = BigInt(bps);
    const whole = v / 100n;
    const frac = (v < 0n ? -v : v) % 100n;
    return whole.toString() + "." + frac.toString().padStart(2, "0") + "%";
  }
  function fmtYmd(ymd) {
    const s = String(ymd).padStart(8, "0");
    return s === "00000000" ? "—" : `${s.slice(0, 4)}-${s.slice(4, 6)}-${s.slice(6, 8)}`;
  }
  function esc(s) {
    return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
  }
  let cssVarCache = Object.create(null);
  function invalidateCssVarCache() {
    cssVarCache = Object.create(null);
  }
  function getCssVar(name) {
    if (Object.prototype.hasOwnProperty.call(cssVarCache, name)) return cssVarCache[name];
    const val = getComputedStyle(document.documentElement).getPropertyValue(name).trim();
    cssVarCache[name] = val;
    return val;
  }

  // =========================================================================
  // DOM Hydration (Browser Only)
  // =========================================================================
  document.addEventListener("DOMContentLoaded", () => {
    window.NORMVM_DATA = window.NORMVM_DATA || {};
    window.NORMVM_FORENSICS = window.NORMVM_FORENSICS || {};
    const D = window.NORMVM_DATA;
    const F = window.NORMVM_FORENSICS;
    window.NORMVM_STATE = window.NORMVM_STATE || {};
    window.NORMVM_HASH_HANDLERS = window.NORMVM_HASH_HANDLERS || {};

    if (window.NORMVM_I18N_BUILDERS?.en) loadedChunks.i18n_en = true;
    if (window.NORMVM_I18N_BUILDERS?.de) loadedChunks.i18n_de = true;

    const getTotals = () => F.totals || D.totals_summary || {};
    const getProgSum = () => F.progress_ledger?.summary || D.progress_summary || {};
    const getAtlas = () => window.NORMVM_PROGRESS_ATLAS || null;
    const getDataUrl = (file) => (typeof DATA_BASE !== "undefined" ? DATA_BASE : "data/") + file;

    function ensureProgressAtlas() {
      return loadChunk("atlas").then((data) => {
        refreshSummaryCounters();
        return data;
      });
    }

    function ensureForensics() {
      return loadChunks(["core", "graph"]).then((data) => {
        refreshSummaryCounters();
        syncCoreIndices();
        syncGraphIndices();
        return data;
      });
    }

    function ensureAllData() {
      return loadChunks(["atlas", "core", "graph", "dna"]).then((data) => {
        refreshSummaryCounters();
        syncCoreIndices();
        syncGraphIndices();
        return data;
      });
    }
    window.NORMVM_LOADERS = { ensureProgressAtlas, ensureForensics, ensureAllData, getDataUrl };

    const initialDocLang = (document.documentElement.lang || "en").toLowerCase().startsWith("de") ? "de" : "en";
    let currentLang = initialDocLang;
    try {
      const savedL = localStorage.getItem("normvm_lang");
      if (document.documentElement.getAttribute("data-lock-lang") !== "1" && (savedL === "en" || savedL === "de")) {
        if (!document.documentElement.getAttribute("data-default-lang")) currentLang = savedL;
      }
    } catch (_) {}

    const getLang = () => currentLang;
    const isDe = () => currentLang === "de";
    const fmtInt = (n) => Number(n).toLocaleString(isDe() ? "de-DE" : "en-US");
    const fmtPct = (v, d = 2) => {
      const s = Number(v).toLocaleString(isDe() ? "de-DE" : "en-US", { minimumFractionDigits: d, maximumFractionDigits: d });
      return isDe() ? `${s}\u00A0%` : `${s}%`;
    };
    const fmtEurLoc = (cents) => {
      const n = BigInt(cents);
      const neg = n < 0n;
      const abs = neg ? -n : n;
      const eur = abs / 100n;
      const rem = Number(abs % 100n);
      const whole = eur.toLocaleString(isDe() ? "de-DE" : "en-US");
      const frac = String(rem).padStart(2, "0");
      if (isDe()) return `${neg ? "−" : ""}${whole},${frac} €`;
      return `${neg ? "−" : ""}€${whole}.${frac}`;
    };
    const fmtEurWhole = (eur) => {
      const n = Number(eur);
      const neg = n < 0;
      const absStr = Math.abs(n).toLocaleString(isDe() ? "de-DE" : "en-US");
      return isDe() ? `${neg ? "−" : ""}${absStr} €` : `${neg ? "−" : ""}€${absStr}`;
    };
    const fmtMio = (m) => (isDe() ? `${Number(m).toLocaleString("de-DE")} Mio. €` : `€${Number(m)}M`);
    const fmtBpsLoc = (bps) => fmtPct(Number(bps) / 100, 2);

    const dynDef = () => getTotals().total_defect_ledger_count ?? 990;
    const dynDang = () => getTotals().dangling_total ?? 519;
    const dynDm = () => getTotals().dm_residues_total ?? 365;
    const dynZomb = () => getTotals().expired_sunsets ?? 57;
    const dynGhost = () => getTotals().verified_pure_ghost_count ?? 40;
    const dynCyc = () => getTotals().definitional_cycles_total ?? 1;
    const dynVer = () => getAtlas()?.pyramid?.level_1_bund?.statutes_verified ?? getProgSum().verified_statutes ?? 32;
    const dynOpen = () => (getTotals().statutes ?? 6153) - dynVer();
    const dynSecs = () => getAtlas()?.pyramid?.level_1_bund?.norms_proved ?? getProgSum().proved_sections_total ?? 182;
    const dynGg = () => F?.grundgesetz_ring || {};

    // Theme Handling (Default Warm Paper, Toggle Charcoal Dark)
    const themeBtn = document.getElementById("themeToggleBtn");
    const prefersReduced = () => Boolean(window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches);
    const hydratedActs = new Set();
    const hydrated = {};
    const controllers = {};
    let drawTapestryFn = null, drawJengaFn = null, updateGgPlayBtnFn = null;
    let resizeRafId = 0;

    function debounce(fn, waitMs) {
      let timerId = 0;
      const wrapped = (...args) => {
        if (timerId) clearTimeout(timerId);
        timerId = setTimeout(() => {
          timerId = 0;
          fn(...args);
        }, waitMs);
      };
      wrapped.cancel = () => {
        if (timerId) {
          clearTimeout(timerId);
          timerId = 0;
        }
      };
      return wrapped;
    }

    function renderSimplePager(container, curPage, totalPages, onPage) {
      if (!container) return;
      if (totalPages <= 1) { container.innerHTML = ""; return; }
      container.innerHTML = `
        <span>${isDe() ? "Seite" : "Page"} ${curPage + 1} / ${totalPages}</span>
        <div class="btn-group">
          <button type="button" class="ed-btn" data-pager="prev" ${curPage === 0 ? "disabled" : ""}>← ${isDe() ? "Zurück" : "Prev"}</button>
          <button type="button" class="ed-btn" data-pager="next" ${curPage + 1 >= totalPages ? "disabled" : ""}>${isDe() ? "Weiter" : "Next"} →</button>
        </div>`;
      container.querySelector('[data-pager="prev"]')?.addEventListener("click", () => { if (curPage > 0) onPage(curPage - 1); });
      container.querySelector('[data-pager="next"]')?.addEventListener("click", () => { if (curPage + 1 < totalPages) onPage(curPage + 1); });
    }

    function cancelPendingResizeRedraw() {
      if (resizeRafId) {
        cancelAnimationFrame(resizeRafId);
        resizeRafId = 0;
      }
    }

    function redrawDynamicCanvases() {
      if (!F) return;
      cancelPendingResizeRedraw();
      const tapEl = hydratedActs.has("progress") && drawTapestryFn ? document.getElementById("tapestryCanvas") : null;
      const jengaEl = hydratedActs.has("corpus") && drawJengaFn ? document.getElementById("jengaCanvas") : null;
      const tapW = tapEl ? tapEl.getBoundingClientRect().width : 0;
      const jengaW = jengaEl ? jengaEl.getBoundingClientRect().width : 0;
      if (tapEl) drawTapestryFn(tapW);
      if (jengaEl) drawJengaFn(jengaW);
      window.NORMVM_PROGRESS_EXPLORER?.redraw?.();
    }

    function scheduleResizeRedraw() {
      if (resizeRafId) return;
      resizeRafId = requestAnimationFrame(() => {
        resizeRafId = 0;
        redrawDynamicCanvases();
      });
    }

    function updateThemeBtnLabel() {
      if (!themeBtn) return;
      const isDark = document.documentElement.getAttribute("data-theme") === "dark";
      const full = isDark ? (isDe() ? "Warmes Papier" : "Warm Paper") : (isDe() ? "Anthrazit" : "Charcoal Dark");
      const short = isDark ? (isDe() ? "Papier" : "Paper") : (isDe() ? "Dunkel" : "Dark");
      const dEl = themeBtn.querySelector(".theme-label-desktop");
      const mEl = themeBtn.querySelector(".theme-label-mobile");
      if (dEl && mEl) {
        dEl.textContent = full;
        mEl.textContent = short;
      } else {
        themeBtn.textContent = full;
      }
      window.NORMVM_A11Y?.setPressed(themeBtn, isDark);
    }

    function applyTheme(t) {
      if (t === "dark") document.documentElement.setAttribute("data-theme", "dark");
      else document.documentElement.removeAttribute("data-theme");
      invalidateCssVarCache();
      updateThemeBtnLabel();
      try { localStorage.setItem("normvm_theme", t); } catch (_) {}
      redrawDynamicCanvases();
    }

    let savedTheme = "light";
    try { savedTheme = localStorage.getItem("normvm_theme") || "light"; } catch (_) {}
    if (savedTheme === "dark") document.documentElement.setAttribute("data-theme", "dark");
    invalidateCssVarCache();
    updateThemeBtnLabel();
    themeBtn?.addEventListener("click", () => {
      const curDark = document.documentElement.getAttribute("data-theme") === "dark";
      const next = curDark ? "light" : "dark";
      applyTheme(next);
      window.NORMVM_A11Y?.announcePolite(
        next === "dark"
          ? (isDe() ? "Farbschema: Anthrazit aktiviert." : "Theme switched to Charcoal Dark.")
          : (isDe() ? "Farbschema: Warmes Papier aktiviert." : "Theme switched to Warm Paper."),
        0
      );
    });

    // Modal About (standalone)
    const aboutModal = document.getElementById("aboutModal");
    document.querySelectorAll("[data-open-about]").forEach((el) => {
      el.addEventListener("click", (e) => {
        if (!aboutModal) return;
        e.preventDefault();
        if (window.NORMVM_DIALOG) window.NORMVM_DIALOG.open(aboutModal, { opener: el });
        else if (typeof aboutModal.showModal === "function" && !aboutModal.open) aboutModal.showModal();
        else aboutModal.setAttribute("open", "");
      });
    });
    document.getElementById("aboutCloseBtn")?.addEventListener("click", () => {
      if (!aboutModal) return;
      if (window.NORMVM_DIALOG) window.NORMVM_DIALOG.close(aboutModal);
      else if (typeof aboutModal.close === "function" && aboutModal.open) aboutModal.close();
      else aboutModal.removeAttribute("open");
    });

    if (!D || !D.corpus) return;

    // Shared Live Metrics & Corpus Index Stores
    const metrics = {
      A: getAtlas(),
      pyr: {},
      bPyr: {},
      euPyr: {},
      lPyr: {},
      progSum: {},
      ft: {},
      vStat: Number(D.verified_core_count ?? 33),
      totStat: 6153,
      oStat: 6120,
      provTot: 187,
      formTot: 72792,
      formOpen: 72605,
      thmTot: Number(D.lean?.public_statements || 597),
      euList: [],
      euVer: 6,
      euTot: 6,
      euOpen: 0,
    };

    const corpus = {
      allVerifiedStatutes: [],
      verifiedSlugSet: new Set(),
      verifiedBySlug: {},
      openPriorityBySlug: new Map(),
      fullStatRows: [],
      titleLookup: {},
      statIdxBySlug: new Map(),
      statIdxByJurabkLower: new Map(),
      verifiedSearchIdx: [],
      openPrioritySearchIdx: [],
      allEuRows: [],
      euTrackedSearchIdx: [],
    };
    (D.statutes || []).forEach((s) => { corpus.titleLookup[s.slug] = s.title || s.jurabk; });

    let coreIndicesSynced = false;
    let atlasIndicesSynced = false;
    let graphIndicesSynced = false;

    function syncVerifiedStatutes() {
      const A = getAtlas();
      metrics.A = A;
      const atlasVerifiedRows = (A?.domains || []).flatMap((d) =>
        (d.verified_statutes || []).map((x) => ({
          ...x,
          abstained_norms: x.abstained_norms ?? Math.max(0, Number(x.active_norms || 0) - Number(x.formalizable_norms || 0)),
        }))
      );
      corpus.allVerifiedStatutes = atlasVerifiedRows.length
        ? atlasVerifiedRows
        : (F.progress_ledger?.verified_statutes || []);
      corpus.verifiedSlugSet.clear();
      corpus.verifiedBySlug = {};
      corpus.allVerifiedStatutes.forEach((x) => {
        corpus.verifiedSlugSet.add(x.slug);
        corpus.verifiedBySlug[x.slug] = x;
        corpus.titleLookup[x.slug] = x.title || x.jurabk;
      });
    }

    function refreshSummaryCounters() {
      const A = getAtlas();
      metrics.A = A;
      metrics.pyr = A?.pyramid || {};
      metrics.bPyr = metrics.pyr.level_1_bund || {};
      metrics.euPyr = metrics.pyr.level_0_eu || {};
      metrics.lPyr = metrics.pyr.level_2_laender || {};
      metrics.progSum = getProgSum();
      metrics.ft = getTotals();
      metrics.vStat = Number(metrics.bPyr.statutes_verified ?? metrics.progSum.verified_statutes ?? D.verified_core_count ?? 33);
      metrics.totStat = Number(metrics.bPyr.statutes_total ?? metrics.ft.statutes ?? 6153);
      metrics.oStat = Number(metrics.bPyr.statutes_open ?? metrics.progSum.open_statutes ?? Math.max(0, metrics.totStat - metrics.vStat));
      metrics.provTot = Number(metrics.bPyr.norms_proved ?? metrics.progSum.proved_sections_total ?? 187);
      metrics.formTot = Number(metrics.bPyr.norms_formalizable_total ?? metrics.progSum.formalizable_norms ?? 72792);
      metrics.formOpen = Number(metrics.bPyr.norms_formalizable_open ?? metrics.progSum.formalizable_norms_open ?? Math.max(0, metrics.formTot - metrics.provTot));
      metrics.thmTot = Number(D.lean?.public_statements || metrics.bPyr.lean_public_theorems || metrics.progSum.lean_public_theorems || 597);
      metrics.euList = F.progress_ledger?.eu_tracked || [];
      metrics.euTot = Number(metrics.euPyr.total ?? (metrics.euList.length || 6));
      metrics.euVer = Number(metrics.euPyr.verified ?? (metrics.euList.length ? metrics.euList.filter((x) => x.status === "verified").length : (metrics.progSum.eu_tracked_open != null ? Math.max(0, metrics.euTot - Number(metrics.progSum.eu_tracked_open)) : 6)));
      metrics.euOpen = Number(metrics.euPyr.open ?? Math.max(0, metrics.euTot - metrics.euVer));
      syncVerifiedStatutes();
    }
    refreshSummaryCounters();

    function ensureCorpusIndexes() {
      const atlasNow = getAtlas();
      const hasAtlas = Boolean(atlasNow?.domains?.length);
      const hasCore = Boolean(F?.progress_ledger);
      const hasGraph = Boolean(F?.compact_6153?.rows?.length);
      if (
        (!hasAtlas || atlasIndicesSynced) &&
        (!hasCore || coreIndicesSynced) &&
        (!hasGraph || graphIndicesSynced)
      ) {
        return;
      }
      const metaUpdated = (hasAtlas && !atlasIndicesSynced) || (hasCore && !coreIndicesSynced);
      if (hasAtlas) atlasIndicesSynced = true;
      if (hasCore) coreIndicesSynced = true;

      if (metaUpdated) {
        metrics.A = atlasNow;
        syncVerifiedStatutes();
        corpus.openPriorityBySlug = new Map((F?.progress_ledger?.open_priority_statutes || []).map((x) => [x.slug, x]));
        (D.statutes || []).forEach((s) => { corpus.titleLookup[s.slug] = s.title || s.jurabk; });
        corpus.allVerifiedStatutes.forEach((s) => { corpus.titleLookup[s.slug] = s.title || s.jurabk; });
        (F?.progress_ledger?.open_priority_statutes || []).forEach((s) => { corpus.titleLookup[s.slug] = s.title || s.jurabk; });
        corpus.verifiedSearchIdx = corpus.allVerifiedStatutes.map((x) => ({
          item: x,
          key: `${x.jurabk}\0${x.slug}\0${x.proved_sections_list}\0${x.scope_de || ""}\0${x.scope_en || ""}`.toLowerCase(),
        }));
        corpus.openPrioritySearchIdx = (F?.progress_ledger?.open_priority_statutes || []).map((x) => ({
          item: x,
          key: `${x.jurabk}\0${x.slug}\0${x.title || ""}`.toLowerCase(),
        }));
        corpus.allEuRows = (atlasNow?.pyramid?.level_0_eu?.instruments?.length
          ? atlasNow.pyramid.level_0_eu.instruments
          : (F?.progress_ledger?.eu_tracked || []));
        corpus.euTrackedSearchIdx = corpus.allEuRows.map((x) => ({
          item: x,
          key: `${x.short_title}\0${x.title}\0${x.citation}`.toLowerCase(),
        }));
        controllers.defects?.ensureDefSearchIndexes?.();
      }

      if (hasGraph && !graphIndicesSynced) {
        graphIndicesSynced = true;
        corpus.fullStatRows = (F.compact_6153.rows || []).map((r) => {
          const slug = r[0];
          const jurabk = r[1];
          return {
            slug, jurabk, active_norms: r[2], depth: r[3], year: r[4],
            in_deg: r[5], words: r[6], wstf: r[7],
            slugLower: String(slug || "").toLowerCase(),
            jurabkLower: String(jurabk || "").toLowerCase(),
            titleLower: String(corpus.titleLookup[slug] || "").toLowerCase(),
          };
        });
        corpus.statIdxBySlug.clear();
        corpus.statIdxByJurabkLower.clear();
        corpus.fullStatRows.forEach((r, idx) => {
          if (!corpus.statIdxBySlug.has(r.slugLower)) corpus.statIdxBySlug.set(r.slugLower, idx);
          if (!corpus.statIdxByJurabkLower.has(r.jurabkLower)) corpus.statIdxByJurabkLower.set(r.jurabkLower, idx);
        });
        controllers.progress?.syncTapestryBuckets?.();
        controllers.corpus?.syncJengaIndices?.();
      } else if (corpus.fullStatRows.length && metaUpdated) {
        corpus.fullStatRows.forEach((r) => {
          r.titleLower = String(corpus.titleLookup[r.slug] || "").toLowerCase();
        });
      }
    }
    const syncCoreIndices = ensureCorpusIndexes;
    const syncGraphIndices = ensureCorpusIndexes;

    // Lazy Locale Registry (i18n_en.js / i18n_de.js)
    const localeCache = {};
    const i18nCtx = {
      dynDef, dynDang, dynDm, dynZomb, dynGhost, dynCyc, dynVer, dynOpen, dynSecs, dynGg,
      getTotals,
      getMetrics: () => metrics,
      D,
      fmtPct,
    };

    function hasLocale(lang) {
      return Boolean(localeCache[lang] || window.NORMVM_I18N_BUILDERS?.[lang]);
    }

    function ensureLocale(lang) {
      if (hasLocale(lang)) return Promise.resolve();
      return loadChunk(lang === "de" ? "i18n_de" : "i18n_en");
    }

    function getLocale(lang) {
      if (localeCache[lang]) return localeCache[lang];
      const builder = window.NORMVM_I18N_BUILDERS?.[lang];
      if (typeof builder === "function") {
        localeCache[lang] = builder(i18nCtx);
        return localeCache[lang];
      }
      if (lang !== initialDocLang && window.NORMVM_I18N_BUILDERS?.[initialDocLang]) {
        return getLocale(initialDocLang);
      }
      return { dict: {}, html: {} };
    }

    function applyStaticTranslations() {
      refreshSummaryCounters();
      const { dict, html: hDict } = getLocale(currentLang);
      const { vStat, totStat, oStat, provTot, thmTot, euVer, euTot, euOpen, A } = metrics;
      document.documentElement.lang = currentLang;
      document.title = isDe()
        ? "NormVM — Formale Verifikation und Strukturanalyse des deutschen Bundesrechts"
        : "NormVM — Formal Verification & Structural Audit of German Federal Law";

      document.querySelectorAll("[data-i18n]").forEach((el) => {
        const k = el.getAttribute("data-i18n");
        if (dict[k]) el.textContent = dict[k];
      });
      document.querySelectorAll("[data-i18n-html]").forEach((el) => {
        const k = el.getAttribute("data-i18n-html");
        if (hDict[k]) el.innerHTML = hDict[k]();
      });
      const heroVerEl = document.getElementById("heroVerifiedStatutes");
      if (heroVerEl) {
        heroVerEl.innerHTML = `${fmtInt(vStat)}<span class="mute" style="font-size:1.05rem;font-weight:400"> / ${fmtInt(totStat)}</span>`;
      }
      const led2 = document.querySelector('[data-i18n="led2_lbl"]');
      if (led2) {
        led2.textContent = isDe()
          ? `Gesetze mit Lean-4-Beweisen (${provTot} Normen, ${thmTot} Theoreme)`
          : `Statutes with Lean 4 proofs (${provTot} provisions, ${thmTot} theorems)`;
      }
      const led4 = document.querySelector('[data-i18n="led4_lbl"]');
      if (led4) {
        led4.textContent = isDe()
          ? `Strukturell formalisierbar (${fmtPct(D.corpus.abstention_pct, 2)} richterliches Ermessen)`
          : `Estimated formalizable frontier (${fmtPct(D.corpus.abstention_pct, 2)} judicial discretion)`;
      }
      const fig2El = document.getElementById("fig2Title");
      if (fig2El) {
        fig2El.textContent = isDe()
          ? `Geprüfte Kernnormen (${vStat} Gesetze) im Vergleich zum offenen Bestand (${fmtInt(oStat)} Gesetze)`
          : `Verified Core Clauses (${vStat} Statutes) vs. Open Statutory Backlog (${fmtInt(oStat)} Statutes)`;
      }
      const progVerTab = document.getElementById("progTabVerified");
      if (progVerTab) {
        progVerTab.textContent = isDe()
          ? `Verifizierter Kern (${vStat} Gesetze · ${provTot} Normen)`
          : `Verified Core (${vStat} Laws · ${provTot} Provisions)`;
      }
      const progEuTab = document.getElementById("progTabEu");
      if (progEuTab) {
        progEuTab.textContent = isDe()
          ? `EU-Verordnungen (${euVer} geprüft · ${euOpen} offen)`
          : `EU Regulations (${euVer} Verified · ${euOpen} Open)`;
      }
      const tapProgBtn = document.getElementById("tapProgressBtn");
      if (tapProgBtn) {
        tapProgBtn.textContent = isDe()
          ? `Beweisstand (${vStat} Kerngesetze)`
          : `Verification Progress (${vStat} Proved Core)`;
      }
      const joinCmdEl = document.getElementById("heroJoinCmd");
      if (joinCmdEl) {
        const jUrl = isDe() ? "https://khaliloukarl.github.io/normvm/de/join.txt" : "https://khaliloukarl.github.io/normvm/join.txt";
        joinCmdEl.textContent = isDe() ? `Lies ${jUrl} und führe die Schritte aus.` : `Read ${jUrl} and follow it.`;
      }
      const atDom = document.getElementById("atlasTabDomains");
      if (atDom) atDom.textContent = isDe() ? `9 Rechtsgebiete (Bund · ${fmtInt(totStat)})` : `9 Law Domains (Bund · ${fmtInt(totStat)})`;
      const atLa = document.getElementById("atlasTabLaender");
      if (atLa) atLa.textContent = "16 Bundesländer";
      const atEu = document.getElementById("atlasTabEu");
      if (atEu) atEu.textContent = `EU (${euVer}/${euTot})`;
      const atB = document.getElementById("atlasTabBounties");
      const bCnt = Number(A?.bounties?.total ?? 25);
      if (atB) atB.textContent = isDe() ? `Offene Prüfaufgaben (${bCnt})` : `Open Agent Queue (${bCnt})`;
      if (typeof window.NORMVM_RENDER_V4 === "function") window.NORMVM_RENDER_V4();

      const progSearchEl = document.getElementById("progressSearch");
      if (progSearchEl && dict.prog_search_ph) progSearchEl.placeholder = dict.prog_search_ph;
      const defSearchEl = document.getElementById("defectSearch");
      if (defSearchEl && dict.def_search_ph) defSearchEl.placeholder = dict.def_search_ph;
      const jengaSearchEl = document.getElementById("jengaSearch");
      if (jengaSearchEl) {
        jengaSearchEl.placeholder = isDe()
          ? "§ oder Gesetz (z. B. § 281, BGB)…"
          : "Find § or law (e.g. § 281, BGB)…";
      }
      const ggPlayEl = document.getElementById("ggPlayBtn");
      if (ggPlayEl && typeof updateGgPlayBtnFn === "function") updateGgPlayBtnFn();

      const langBtns = document.querySelectorAll("[data-set-lang]");
      let activeLangBtn = null;
      langBtns.forEach((b) => {
        const isAct = b.getAttribute("data-set-lang") === currentLang;
        b.classList.toggle("active", isAct);
        if (isAct) activeLangBtn = b;
      });
      window.NORMVM_A11Y?.setPressedGroup(langBtns, activeLangBtn);
      updateThemeBtnLabel();
      if (typeof window.NORMVM_UPDATE_NAV_LABELS === "function") window.NORMVM_UPDATE_NAV_LABELS();
    }

    // Hero Join-Box Copy
    let heroJoinBound = false;
    function bindHeroJoinCopy() {
      const btn = document.getElementById("heroJoinCopyBtn");
      if (!btn || heroJoinBound) return;
      heroJoinBound = true;
      btn.addEventListener("click", () => {
        const cmd = document.getElementById("heroJoinCmd")?.textContent?.trim() || "";
        if (navigator.clipboard && navigator.clipboard.writeText && cmd) {
          navigator.clipboard.writeText(cmd).catch(() => {});
        }
        btn.textContent = isDe() ? "Kopiert ✓" : "Copied ✓";
        setTimeout(() => {
          const { dict } = getLocale(currentLang);
          btn.textContent = dict.join_copy_btn || (isDe() ? "Zeile kopieren" : "Copy Instruction");
        }, 1400);
      });
    }

    // Universal Interactive Chart Lightbox
    let activeLightboxRestore = null;
    function restoreChartLightboxStage() {
      const lbBody = document.getElementById("chartLightboxBody");
      if (activeLightboxRestore && lbBody) {
        const { stage, anchor } = activeLightboxRestore;
        while (lbBody.firstChild) {
          stage.insertBefore(lbBody.firstChild, anchor);
        }
        anchor.remove();
        activeLightboxRestore = null;
      }
      document.body.style.overflow = "";
      if (typeof window.NORMVM_REDRAW_CHARTS === "function") window.NORMVM_REDRAW_CHARTS();
    }

    function closeChartLightbox() {
      const lb = document.getElementById("chartLightbox");
      const isOpen = lb && (window.NORMVM_DIALOG ? window.NORMVM_DIALOG.isOpen(lb) : Boolean(lb.open));
      if (!lb || !isOpen) {
        restoreChartLightboxStage();
        return;
      }
      if (window.NORMVM_DIALOG) {
        window.NORMVM_DIALOG.close(lb);
      } else if (typeof lb.close === "function" && lb.open) {
        lb.close();
        restoreChartLightboxStage();
      } else {
        lb.removeAttribute("open");
        restoreChartLightboxStage();
      }
    }

    function openChartLightbox(stage, opener) {
      const lb = document.getElementById("chartLightbox");
      const lbTitle = document.getElementById("chartLightboxTitle");
      const lbBody = document.getElementById("chartLightboxBody");
      if (!lb || !lbBody || !stage) return;
      closeChartLightbox();
      const h3Txt = stage.querySelector("h3")?.textContent?.trim() || "Chart";
      if (lbTitle) lbTitle.textContent = h3Txt;
      const anchor = document.createElement("span");
      anchor.className = "lb-placeholder";
      stage.appendChild(anchor);
      while (stage.firstChild && stage.firstChild !== anchor) {
        lbBody.appendChild(stage.firstChild);
      }
      activeLightboxRestore = { stage, anchor };
      document.body.style.overflow = "hidden";
      if (window.NORMVM_DIALOG) {
        window.NORMVM_DIALOG.open(lb, { opener, onClose: restoreChartLightboxStage });
      } else if (typeof lb.showModal === "function") {
        if (!lb.open) lb.showModal();
      } else {
        lb.setAttribute("open", "");
      }
      if (typeof window.NORMVM_REDRAW_CHARTS === "function") {
        requestAnimationFrame(() => window.NORMVM_REDRAW_CHARTS());
      }
    }

    let lightboxGlobalBound = false;
    function bindLightboxGlobals() {
      if (!lightboxGlobalBound) {
        lightboxGlobalBound = true;
        document.getElementById("chartLightboxClose")?.addEventListener("click", closeChartLightbox);
      }
      const closeBtn = document.getElementById("chartLightboxClose");
      if (closeBtn) closeBtn.textContent = isDe() ? "Vollbild schließen (Esc)" : "Close Fullscreen (Esc)";
    }

    function initFigureLightboxes(scopeEl) {
      const root = scopeEl || document;
      root.querySelectorAll("main.editorial .figure-stage, .figure-stage").forEach((stage) => {
        if (scopeEl && !scopeEl.contains(stage)) return;
        if (stage.closest("#leaderboardStage") || stage.closest("#progressLedgerStage")) return;
        let btn = stage.querySelector(".fig-max-btn");
        if (!btn) {
          btn = document.createElement("button");
          btn.type = "button";
          btn.className = "ed-btn fig-max-btn";
          btn.addEventListener("click", () => {
            if (activeLightboxRestore && activeLightboxRestore.stage === stage) closeChartLightbox();
            else openChartLightbox(stage, btn);
          });
          const atlasBar = stage.querySelector(".atlas-header-bar");
          if (atlasBar) {
            atlasBar.appendChild(btn);
          } else {
            const firstLbl = stage.querySelector(":scope > p.fig-label");
            const firstH3 = stage.querySelector(":scope > h3");
            if (firstLbl && firstH3) {
              const row = document.createElement("div");
              row.className = "fig-head-row";
              const titles = document.createElement("div");
              titles.className = "fig-head-titles";
              firstLbl.parentNode.insertBefore(row, firstLbl);
              titles.appendChild(firstLbl);
              titles.appendChild(firstH3);
              row.appendChild(titles);
              row.appendChild(btn);
            } else {
              stage.insertBefore(btn, stage.firstChild);
            }
          }
        }
        const isOpen = activeLightboxRestore && activeLightboxRestore.stage === stage;
        btn.textContent = isOpen
          ? (isDe() ? "✕ Verkleinern" : "✕ Exit Fullscreen")
          : (isDe() ? "⤢ Vollbild" : "⤢ Maximize");
      });
      bindLightboxGlobals();
    }

    // =========================================================================
    // Lazy Stage Hydrators
    // =========================================================================
    function hydrateProgressAtlas() {
      if (hydrated.progressAtlas) return Promise.resolve();
      return loadChunks(["ctrl_progress", "atlas", "core", "progress_ui"]).then(() => {
        if (hydrated.progressAtlas) return;
        hydrated.progressAtlas = true;
        hydratedActs.add("progress");
        refreshSummaryCounters();
        syncCoreIndices();
        applyStaticTranslations();
        controllers.progress?.renderProgressStackedSvg();
        controllers.progress?.renderDualProgressCard();
        requestAnimationFrame(() => window.NORMVM_PROGRESS_EXPLORER?.mount(getAtlas()));
        controllers.progress?.renderProgressAtlas();
        controllers.progress?.renderStartHereQueue();
        initFigureLightboxes(document.getElementById("progress"));
      });
    }
    function hydrateLeaderboard() {
      if (hydrated.leaderboard) return Promise.resolve();
      return loadChunks(["ctrl_progress", "leaderboard"]).then(() => {
        if (hydrated.leaderboard) return;
        hydrated.leaderboard = true;
        hydratedActs.add("progress");
        controllers.progress?.renderLeaderboard();
      });
    }
    function hydrateLedgerAndTapestry() {
      if (hydrated.ledgerTapestry) return Promise.resolve();
      return loadChunks(["ctrl_progress", "core", "graph"]).then(() => {
        if (hydrated.ledgerTapestry) return;
        hydrated.ledgerTapestry = true;
        hydratedActs.add("progress");
        syncCoreIndices();
        syncGraphIndices();
        const tapW = controllers.progress?.getTapCanvasWidth?.() || 0;
        controllers.progress?.renderProgressLedger();
        controllers.progress?.drawTapestry(tapW);
        initFigureLightboxes(document.getElementById("progress"));
      });
    }
    function hydrateDefects() {
      if (hydrated.defects) return Promise.resolve();
      return loadChunks(["ctrl_defects", "core"]).then(() => {
        if (hydrated.defects) return;
        hydrated.defects = true;
        hydratedActs.add("defects");
        syncCoreIndices();
        controllers.defects?.render();
        initFigureLightboxes(document.getElementById("defects"));
      });
    }
    function hydrateCliffs() {
      if (hydrated.cliffs) return Promise.resolve();
      return loadChunks(["bigint", "ctrl_cliffs", "core"]).then(() => {
        if (hydrated.cliffs) return;
        hydrated.cliffs = true;
        hydratedActs.add("cliffs");
        syncCoreIndices();
        controllers.cliffs?.render();
        initFigureLightboxes(document.getElementById("cliffs"));
      });
    }
    function hydrateDilemmas() {
      if (hydrated.dilemmas) return Promise.resolve();
      return loadChunks(["bigint", "ctrl_dilemmas"]).then(() => {
        if (hydrated.dilemmas) return;
        hydrated.dilemmas = true;
        hydratedActs.add("dilemmas");
        controllers.dilemmas?.render();
        initFigureLightboxes(document.getElementById("dilemmas"));
      });
    }
    function hydrateCorpusCore() {
      if (hydrated.corpusCore) return Promise.resolve();
      return loadChunks(["ctrl_corpus", "core"]).then(() => {
        if (hydrated.corpusCore) return;
        hydrated.corpusCore = true;
        hydratedActs.add("corpus");
        syncCoreIndices();
        controllers.corpus?.renderCore();
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateJenga() {
      if (hydrated.jenga) return Promise.resolve();
      return loadChunks(["ctrl_corpus", "core", "graph"]).then(() => {
        if (hydrated.jenga) return;
        hydrated.jenga = true;
        hydratedActs.add("corpus");
        syncCoreIndices();
        syncGraphIndices();
        const jengaW = controllers.corpus?.getJengaCanvasWidth?.() || 0;
        controllers.corpus?.renderJenga(false, jengaW);
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateDna() {
      if (hydrated.dna) return Promise.resolve();
      return loadChunks(["ctrl_corpus", "core", "dna"]).then(() => {
        if (hydrated.dna) return;
        hydrated.dna = true;
        hydratedActs.add("corpus");
        syncCoreIndices();
        controllers.corpus?.renderDna();
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateContrast() {
      if (hydrated.contrast) return Promise.resolve();
      return loadChunks(["ctrl_architecture", "core"]).then(() => {
        if (hydrated.contrast) return;
        hydrated.contrast = true;
        hydratedActs.add("architecture");
        syncCoreIndices();
        controllers.architecture?.render();
        initFigureLightboxes(document.getElementById("architecture"));
      });
    }

    const ACT_IDS = ["progress", "defects", "cliffs", "dilemmas", "corpus", "architecture"];
    const ACT_CHUNK_HYDRATORS = {
      progress: () => Promise.all([hydrateProgressAtlas(), hydrateLeaderboard(), hydrateLedgerAndTapestry()]),
      defects: hydrateDefects,
      cliffs: hydrateCliffs,
      dilemmas: hydrateDilemmas,
      corpus: () => Promise.all([hydrateCorpusCore(), hydrateJenga(), hydrateDna()]),
      architecture: hydrateContrast,
    };

    function hydrateAct(actId) {
      if (!actId) return Promise.resolve();
      const asyncFn = ACT_CHUNK_HYDRATORS[actId];
      if (asyncFn) return Promise.resolve(asyncFn());
      return Promise.resolve();
    }

    function ensureActHydrated(actId) {
      return hydrateAct(actId);
    }

    function hydrateAllActs() {
      return Promise.all(ACT_IDS.map((id) => hydrateAct(id)));
    }

    function findOwningActId(targetId) {
      if (!targetId) return null;
      if (ACT_CHUNK_HYDRATORS[targetId]) return targetId;
      const el = document.getElementById(targetId);
      const art = el ? el.closest("article.chapter[id]") : null;
      return art && ACT_CHUNK_HYDRATORS[art.id] ? art.id : null;
    }

    function renderV4Components() {
      bindHeroJoinCopy();
      bindLightboxGlobals();
      if (hydrated.progressAtlas) {
        controllers.progress?.renderDualProgressCard();
        controllers.progress?.renderStartHereQueue();
      }
      if (hydrated.leaderboard) controllers.progress?.renderLeaderboard();
      if (hydrated.contrast) controllers.architecture?.render();
      hydratedActs.forEach((id) => {
        const el = document.getElementById(id);
        if (el) initFigureLightboxes(el);
      });
    }

    function renderAll() {
      Object.values(controllers).forEach((c) => c.cancelDebounced?.());
      applyStaticTranslations();
      bindLightboxGlobals();
      if (hydrated.dilemmas) controllers.dilemmas?.render();
      if (hydrated.progressAtlas) {
        controllers.progress?.renderProgressStackedSvg();
        controllers.progress?.renderDualProgressCard();
        window.NORMVM_PROGRESS_EXPLORER?.refresh?.(getAtlas());
        controllers.progress?.renderProgressAtlas();
        controllers.progress?.renderStartHereQueue();
      }
      if (hydrated.leaderboard) controllers.progress?.renderLeaderboard();
      if (hydrated.ledgerTapestry) {
        controllers.progress?.renderProgressLedger();
        controllers.progress?.drawTapestry();
      }
      if (hydrated.defects) controllers.defects?.render();
      if (hydrated.cliffs) controllers.cliffs?.render();
      if (hydrated.corpusCore) controllers.corpus?.renderCore();
      if (hydrated.jenga) controllers.corpus?.renderJenga(false);
      if (hydrated.dna) controllers.corpus?.renderDna();
      if (hydrated.contrast) controllers.architecture?.render();
      hydratedActs.forEach((id) => {
        const el = document.getElementById(id);
        if (el) initFigureLightboxes(el);
      });
    }

    // Expose Shared Core Registry for Lazy Controllers
    window.NORMVM_CORE = {
      D,
      F,
      metrics,
      corpus,
      getAtlas,
      getTotals,
      getProgSum,
      getLang,
      isDe,
      fmtEurCents,
      fmtEurInt,
      fmtBpsPct,
      fmtYmd,
      esc,
      getCssVar,
      invalidateCssVarCache,
      fmtInt,
      fmtPct,
      fmtEurLoc,
      fmtEurWhole,
      fmtMio,
      fmtBpsLoc,
      debounce,
      prefersReduced,
      renderSimplePager,
      refreshSummaryCounters,
      syncVerifiedStatutes,
      ensureCorpusIndexes,
      syncCoreIndices,
      syncGraphIndices,
      hydrated,
      hydratedActs,
      loadChunk,
      loadChunks,
      setDrawTapestry: (fn) => { drawTapestryFn = fn; },
      setDrawJenga: (fn) => { drawJengaFn = fn; },
      setUpdateGgPlayBtn: (fn) => { updateGgPlayBtnFn = fn; },
      setHashParam: (k, v) => { window.NORMVM_SHARE?.setHashParam?.(k, v); },
      controllers,
      registerController: (name, api) => { controllers[name] = api; },
      initFigureLightboxes,
      ensureActHydrated,
      hydrateAllActs,
      redrawDynamicCanvases,
    };

    window.NORMVM_RENDER_V4 = renderV4Components;
    window.NORMVM_REDRAW_CHARTS = redrawDynamicCanvases;
    window.NORMVM_ENSURE_ACT_HYDRATED = ensureActHydrated;
    window.NORMVM_HYDRATE_ALL_ACTS = hydrateAllActs;

    // Lightweight Async Hash Handler Stubs
    window.NORMVM_HASH_HANDLERS.defect = (tab) => {
      return loadChunks(["ctrl_defects", "core"]).then(() => {
        syncCoreIndices();
        controllers.defects?.openTab(tab);
        hydrated.defects = true;
        hydratedActs.add("defects");
        initFigureLightboxes(document.getElementById("defects"));
        document.getElementById("defects")?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.cliff = (mode) => {
      return loadChunks(["bigint", "ctrl_cliffs", "core"]).then(() => {
        syncCoreIndices();
        controllers.cliffs?.openMode(mode);
        hydrated.cliffs = true;
        hydratedActs.add("cliffs");
        initFigureLightboxes(document.getElementById("cliffs"));
        document.getElementById("cliffs")?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.repeal = (slug) => {
      return loadChunks(["ctrl_corpus", "core", "graph"]).then(() => {
        syncCoreIndices();
        syncGraphIndices();
        controllers.corpus?.openRepeal(slug);
        hydrated.jenga = true;
        hydratedActs.add("corpus");
        initFigureLightboxes(document.getElementById("corpus"));
      });
    };
    window.NORMVM_HASH_HANDLERS.inso = () => {
      return hydrateDilemmas().then(() => {
        controllers.dilemmas?.openInsolvency();
        document.getElementById("dilemmas")?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.trap = () => {
      return hydrateDilemmas().then(() => {
        controllers.dilemmas?.openInsolvency();
        document.getElementById("dilemmas")?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.phrase = (term) => {
      return loadChunks(["ctrl_corpus", "core"]).then(() => {
        syncCoreIndices();
        controllers.corpus?.openPhrase(term);
        hydratedActs.add("corpus");
        initFigureLightboxes(document.getElementById("corpus"));
      });
    };
    window.NORMVM_HASH_HANDLERS.def = (term) => {
      return loadChunks(["ctrl_corpus", "core"]).then(() => {
        syncCoreIndices();
        controllers.corpus?.openDef(term);
        hydratedActs.add("corpus");
        initFigureLightboxes(document.getElementById("corpus"));
      });
    };
    window.NORMVM_HASH_HANDLERS.pr = (prId) => {
      if (/erbstg/i.test(String(prId))) {
        return loadChunks(["bigint", "ctrl_cliffs", "core"]).then(() => {
          syncCoreIndices();
          controllers.cliffs?.openErbstgCliff();
          hydrated.cliffs = true;
          hydratedActs.add("cliffs");
          initFigureLightboxes(document.getElementById("cliffs"));
          document.getElementById("cliffs")?.scrollIntoView({ behavior: "smooth" });
        });
      }
      return loadChunks(["ctrl_defects", "core"]).then(() => {
        syncCoreIndices();
        controllers.defects?.render();
        hydrated.defects = true;
        hydratedActs.add("defects");
        initFigureLightboxes(document.getElementById("defects"));
        document.getElementById("defects")?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.progress = (tab) => {
      return loadChunks(["ctrl_progress", "atlas", "core", "graph", "progress_ui"]).then(() => {
        syncCoreIndices();
        syncGraphIndices();
        controllers.progress?.setHashTabs(tab);
        return Promise.all([hydrateProgressAtlas(), hydrateLedgerAndTapestry()]).then(() => {
          controllers.progress?.renderProgressAtlas();
          controllers.progress?.renderProgressLedger();
          document.getElementById("progress")?.scrollIntoView({ behavior: "smooth" });
        });
      });
    };

    // Language Toggle (lazy-loads opposite locale file once on demand)
    document.querySelectorAll("[data-set-lang]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const nextL = btn.getAttribute("data-set-lang");
        if (nextL === currentLang) return;
        currentLang = nextL;
        try { localStorage.setItem("normvm_lang", currentLang); } catch (_) {}
        ensureLocale(nextL).then(() => {
          renderAll();
          renderLiveTicker();
        });
      });
    });

    // Prefetch required chunks on nav / TOC link clicks
    const anchorHydrators = {
      "#progress": () => Promise.all([hydrateProgressAtlas(), hydrateLedgerAndTapestry()]),
      "#progressAtlasStage": hydrateProgressAtlas,
      "#leaderboardStage": hydrateLeaderboard,
      "#progressLedgerStage": hydrateLedgerAndTapestry,
      "#defects": hydrateDefects,
      "#cliffs": hydrateCliffs,
      "#dilemmas": hydrateDilemmas,
      "#corpus": () => Promise.all([hydrateCorpusCore(), hydrateJenga(), hydrateDna()]),
      "#architecture": hydrateContrast,
      "#contrastStage": hydrateContrast,
    };

    function hydratePlainHashTarget() {
      const raw = (window.location.hash || "").replace(/^#/, "");
      if (!raw || raw.includes("=")) return Promise.resolve();
      const fn = anchorHydrators["#" + raw];
      if (fn) return Promise.resolve(fn());
      const ownerAct = findOwningActId(raw);
      if (ownerAct && anchorHydrators["#" + ownerAct]) return Promise.resolve(anchorHydrators["#" + ownerAct]());
      if (ownerAct) return Promise.resolve(ensureActHydrated(ownerAct));
      return Promise.resolve();
    }

    document.addEventListener("click", (e) => {
      const a = e.target.closest('a[href^="#"]');
      if (!a) return;
      const href = a.getAttribute("href") || "";
      if (!href || href === "#top" || href.includes("=")) return;
      const fn = anchorHydrators[href];
      if (fn) { fn(); return; }
      const ownerAct = findOwningActId(href.slice(1));
      if (ownerAct && anchorHydrators["#" + ownerAct]) anchorHydrators["#" + ownerAct]();
    });

    window.addEventListener("hashchange", hydratePlainHashTarget);
    window.addEventListener("beforeprint", hydrateAllActs);

    // Wire IntersectionObserver (600px vertical prefetch margin) on below-the-fold stages
    const stageHydrators = [
      [document.querySelector("#progress .figure-stage"), hydrateProgressAtlas],
      [document.getElementById("progressAtlasStage"), hydrateProgressAtlas],
      [document.getElementById("leaderboardStage"), hydrateLeaderboard],
      [document.getElementById("progressLedgerStage"), hydrateLedgerAndTapestry],
      [document.getElementById("tapestryCanvas")?.closest(".figure-stage"), hydrateLedgerAndTapestry],
      [document.getElementById("defects"), hydrateDefects],
      [document.getElementById("cliffs"), hydrateCliffs],
      [document.getElementById("dilemmas"), hydrateDilemmas],
      [document.getElementById("corpus"), hydrateCorpusCore],
      [document.getElementById("jengaCanvas")?.closest(".figure-stage"), hydrateJenga],
      [document.getElementById("corpPanelRead")?.closest(".figure-stage"), hydrateDna],
      [document.getElementById("contrastStage"), hydrateContrast],
    ].filter(([el]) => !!el);

    const deferredColdTargets = new Set();
    let userScrolled = window.scrollY > 0;

    if ("IntersectionObserver" in window) {
      const obsMap = new WeakMap();
      const io = new IntersectionObserver((entries) => {
        entries.forEach((entry) => {
          if (!entry.isIntersecting) return;
          if (!userScrolled && window.scrollY === 0 && entry.boundingClientRect.top >= window.innerHeight) {
            deferredColdTargets.add(entry.target);
            io.unobserve(entry.target);
            return;
          }
          const fn = obsMap.get(entry.target);
          io.unobserve(entry.target);
          if (fn) fn();
        });
      }, { rootMargin: "600px 0px" });
      stageHydrators.forEach(([el, fn]) => {
        obsMap.set(el, fn);
        io.observe(el);
      });
      const onFirstScroll = () => {
        if (window.scrollY > 0) {
          userScrolled = true;
          window.removeEventListener("scroll", onFirstScroll);
          deferredColdTargets.forEach((el) => io.observe(el));
          deferredColdTargets.clear();
        }
      };
      window.addEventListener("scroll", onFirstScroll, { passive: true });
    } else {
      stageHydrators.forEach(([, fn]) => fn());
    }

    // Global "/" search shortcut loads Progress ledger controller & forensics_graph.js
    document.addEventListener("keydown", (e) => {
      if (e.key !== "/" || e.ctrlKey || e.metaKey || e.altKey) return;
      const tag = (document.activeElement?.tagName || "").toLowerCase();
      if (tag === "input" || tag === "textarea" || tag === "select") return;
      e.preventDefault();
      loadChunks(["ctrl_progress", "core", "graph"]).then(() => {
        syncCoreIndices();
        syncGraphIndices();
        hydrated.ledgerTapestry = true;
        hydratedActs.add("progress");
        controllers.progress?.openAllTabAndFocus();
      });
    });

    // Ensure graph chunk loads if user focuses search inputs directly
    document.getElementById("progressSearch")?.addEventListener("focus", hydrateLedgerAndTapestry);
    document.getElementById("jengaSearch")?.addEventListener("focus", hydrateJenga);

    // Lazy-load share_engine.js when share buttons are clicked or #key=val hash is present
    function dispatchShareHash() {
      if (!(window.location.hash || "").includes("=")) return Promise.resolve();
      if (window.NORMVM_SHARE?.applyCurrentHash) {
        window.NORMVM_SHARE.applyCurrentHash();
        return Promise.resolve();
      }
      return loadChunk("share").then(() => window.NORMVM_SHARE?.applyCurrentHash?.());
    }
    window.NORMVM_APPLY_HASH = () => {
      if ((window.location.hash || "").includes("=")) return dispatchShareHash();
      return hydratePlainHashTarget();
    };
    document.addEventListener("click", (e) => {
      if (window.NORMVM_SHARE) return;
      const btn = e.target.closest("[data-share-action]");
      if (!btn) return;
      const action = btn.getAttribute("data-share-action");
      const ctx = btn.getAttribute("data-share-ctx") || "hero";
      loadChunks(["share", "core"]).then(() => {
        const sh = window.NORMVM_SHARE;
        if (!sh) return;
        if (action === "card") sh.openShareModal(ctx, "landscape", btn);
        else if (action === "story") sh.openShareModal(ctx, "story", btn);
        else if (action === "brief") sh.triggerBrief(ctx);
      });
    });
    window.addEventListener("hashchange", dispatchShareHash);

    // Live Proof Ticker
    let tickerPaused = false;
    let tickerRefreshing = false;

    function renderLiveTicker() {
      const bar = document.getElementById("liveProofTicker");
      if (!bar) return;
      const pill = document.getElementById("tickerStatusPill");
      const tsEl = document.getElementById("tickerSyncTs");
      const track = document.getElementById("tickerTrack");
      const pauseBtn = document.getElementById("tickerPauseBtn");
      const refreshBtn = document.getElementById("tickerRefreshBtn");
      const coreCount = Number(D.verified_core_count ?? D.progress_summary?.verified_statutes ?? metrics.vStat ?? 33);
      const irCount = Number(D.ir_draft_quarantined_count ?? 64);
      if (pill) {
        const loc = isDe() ? "de-DE" : "en-US";
        pill.textContent = isDe()
          ? `${coreCount.toLocaleString(loc)} Verifizierter Kern · ${irCount.toLocaleString(loc)} Quarantäne-Entwürfe`
          : `${coreCount.toLocaleString(loc)} Verified Core · ${irCount.toLocaleString(loc)} Quarantined Drafts`;
      }
      if (tsEl) {
        const rawTs = String(D.atlas_synced_utc || "").trim();
        const fmtTs = rawTs ? rawTs.replace("T", " ").replace("Z", " UTC") : "live";
        tsEl.textContent = isDe() ? `Stand ${fmtTs}` : `Synced ${fmtTs}`;
      }
      if (pauseBtn) {
        pauseBtn.textContent = tickerPaused
          ? (isDe() ? "Fortsetzen" : "Resume")
          : "Pause";
        pauseBtn.setAttribute("aria-pressed", tickerPaused ? "true" : "false");
      }
      if (refreshBtn) {
        refreshBtn.textContent = tickerRefreshing
          ? (isDe() ? "Lädt…" : "Refreshing…")
          : (isDe() ? "Aktualisieren" : "Refresh");
      }
      bar.classList.toggle("paused", tickerPaused);
      if (!track) return;
      const events = Array.isArray(D.latest_verifications) ? D.latest_verifications : [];
      if (!events.length) {
        track.innerHTML = `<span class="mono mute" style="font-size:0.75rem">${isDe() ? "Keine aktuellen Verifikationsereignisse" : "No recent verification events"}</span>`;
        return;
      }
      const mkChips = (dup) => events.map((ev) => {
        const isCore = ev.kind === "verified_core";
        const note = isDe() ? (ev.note_de || ev.note_en || "") : (ev.note_en || ev.note_de || "");
        const hhmm = String(ev.ts_utc || "").slice(11, 16);
        const dupAttr = dup ? ' tabindex="-1" aria-hidden="true"' : "";
        return `<button type="button" class="ticker-chip ${isCore ? "core" : "ir"}" data-ticker-slug="${esc(ev.slug || "")}" title="${esc(note)}"${dupAttr}><span>${isCore ? "✓" : "◫"}</span><strong>${esc(ev.jurabk || ev.slug || "")}</strong><span>${Number(ev.sections_count || 0)} §§</span>${hhmm ? `<span class="mute">${esc(hhmm)} UTC</span>` : ""}</button>`;
      }).join("");
      const firstPass = mkChips(false);
      track.innerHTML = events.length > 3 ? firstPass + mkChips(true) : firstPass;
    }

    function reloadScriptTagSafe(file) {
      return new Promise((resolve) => {
        const s = document.createElement("script");
        const sep = file.includes("?") ? "&" : "?";
        s.src = getDataUrl(file) + sep + "v=" + Date.now();
        s.async = true;
        const done = () => { try { s.remove(); } catch (_) {} resolve(); };
        s.onload = done;
        s.onerror = done;
        document.head.appendChild(s);
      });
    }

    function refreshLiveProgressData() {
      if (tickerRefreshing) return Promise.resolve();
      tickerRefreshing = true;
      renderLiveTicker();
      const tasks = [reloadScriptTagSafe("showcase_data.js")];
      if (hydrated.progressAtlas || window.NORMVM_PROGRESS_ATLAS) {
        tasks.push(reloadScriptTagSafe("progress_atlas.js"));
      }
      return Promise.all(tasks).then(() => {
        if (window.NORMVM_DATA && window.NORMVM_DATA !== D) Object.assign(D, window.NORMVM_DATA);
        if (F?.progress_ledger?.summary && D.progress_summary) {
          Object.assign(F.progress_ledger.summary, D.progress_summary);
        }
        refreshSummaryCounters();
        renderAll();
      }).finally(() => {
        tickerRefreshing = false;
        renderLiveTicker();
      });
    }

    document.getElementById("tickerTrack")?.addEventListener("click", (e) => {
      const chip = e.target.closest("[data-ticker-slug]");
      const slug = chip?.getAttribute("data-ticker-slug");
      if (!slug) return;
      hydrateProgressAtlas().then(() => {
        window.NORMVM_PROGRESS_EXPLORER?.focusStatute?.(slug);
      });
    });
    document.getElementById("tickerPauseBtn")?.addEventListener("click", () => {
      tickerPaused = !tickerPaused;
      renderLiveTicker();
    });
    document.getElementById("tickerRefreshBtn")?.addEventListener("click", () => {
      refreshLiveProgressData();
    });
    window.setInterval(() => {
      if (!tickerPaused && document.visibilityState === "visible") {
        refreshLiveProgressData();
      }
    }, 60000);

    if (hasLocale(currentLang)) {
      renderLiveTicker();
      renderAll();
    } else {
      ensureLocale(currentLang).then(() => {
        renderLiveTicker();
        renderAll();
      });
    }
    dispatchShareHash();
    hydratePlainHashTarget();
    window.addEventListener("resize", scheduleResizeRedraw);
  });
})();
