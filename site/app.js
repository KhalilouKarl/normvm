// NormVM Lean Editorial Bootstrap Controller
// Strictly air-gapped: dynamic <script> loading only, zero network egress.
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
    statutes: "data/statutes_6153.js",
    atlas: "data/progress_atlas.js",
    progress_ui: "progress_explorer.js",
    leaderboard: "data/leaderboard.js",
    share: "share_engine.js",
    evaluators: "evaluators.js",
    i18n: "i18n_prose.js",
    sec_progress: "section_progress.js",
    sec_defects: "section_defects.js",
    sec_cliffs: "section_cliffs.js",
    sec_dilemmas: "section_dilemmas.js",
    sec_corpus: "section_corpus.js",
    sec_architecture: "section_architecture.js",
  };
  const chunkPromises = {};
  const loadedChunks = {};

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
  // Core Formatters & CSS Variable Cache
  // =========================================================================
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

    const getTotals = () => F.totals || D.totals_summary || {};
    const getProgSum = () => F.progress_ledger?.summary || D.progress_summary || {};
    const getAtlas = () => window.NORMVM_PROGRESS_ATLAS || null;
    const getDataUrl = (file) => (typeof DATA_BASE !== "undefined" ? DATA_BASE : "data/") + file;

    const initialDocLang = (document.documentElement.lang || "en").toLowerCase().startsWith("de") ? "de" : "en";
    let currentLang = initialDocLang;
    try {
      const savedL = localStorage.getItem("normvm_lang");
      if (document.documentElement.getAttribute("data-lock-lang") !== "1" && (savedL === "en" || savedL === "de")) {
        if (!document.documentElement.getAttribute("data-default-lang")) currentLang = savedL;
      }
    } catch (_) {}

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

    // Theme & Resize Handling (Default Warm Paper, Toggle Charcoal Dark)
    const themeBtn = document.getElementById("themeToggleBtn");
    const prefersReduced = () => Boolean(window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches);
    const hydrated = {};
    const hydratedActs = new Set();
    let drawTapestryFn = null;
    let drawJengaFn = null;
    let updateGgPlayBtn = null;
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

    function cancelPendingResizeRedraw() {
      if (resizeRafId) {
        cancelAnimationFrame(resizeRafId);
        resizeRafId = 0;
      }
    }

    function redrawDynamicCanvases() {
      cancelPendingResizeRedraw();
      if (!F) return;
      const tapEl = drawTapestryFn && (hydrated.ledgerTapestry || hydratedActs.has("progress"))
        ? document.getElementById("tapestryCanvas")
        : null;
      const jengaEl = drawJengaFn && (hydrated.jenga || hydratedActs.has("corpus"))
        ? document.getElementById("jengaCanvas")
        : null;
      // Batch layout reads before canvas writes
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

    // Shared Live Metrics & Corpus Indices
    const metrics = {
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

    const indices = {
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
    (D.statutes || []).forEach((s) => { indices.titleLookup[s.slug] = s.title || s.jurabk; });

    let coreIndicesSynced = false;
    let atlasIndicesSynced = false;
    let graphIndicesSynced = false;
    const hooks = {
      onMetaUpdated: [],
      onGraphUpdated: [],
    };

    function syncVerifiedStatutes() {
      const atlasNow = getAtlas();
      const atlasVerifiedRows = (atlasNow?.domains || []).flatMap((d) =>
        (d.verified_statutes || []).map((x) => ({
          ...x,
          abstained_norms: x.abstained_norms ?? Math.max(0, Number(x.active_norms || 0) - Number(x.formalizable_norms || 0)),
        }))
      );
      indices.allVerifiedStatutes = atlasVerifiedRows.length
        ? atlasVerifiedRows
        : (F.progress_ledger?.verified_statutes || []);
      indices.verifiedSlugSet.clear();
      indices.verifiedBySlug = {};
      indices.allVerifiedStatutes.forEach((x) => {
        indices.verifiedSlugSet.add(x.slug);
        indices.verifiedBySlug[x.slug] = x;
        indices.titleLookup[x.slug] = x.title || x.jurabk;
      });
    }

    function refreshSummaryCounters() {
      const atlasNow = getAtlas();
      metrics.pyr = atlasNow?.pyramid || {};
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
      const sharedRows = Array.isArray(window.NORMVM_STATUTES_6153)
        ? window.NORMVM_STATUTES_6153
        : (F?.compact_6153?.rows || []);
      const hasStatutes = Boolean(sharedRows.length);
      if (
        (!hasAtlas || atlasIndicesSynced) &&
        (!hasCore || coreIndicesSynced) &&
        (!hasStatutes || graphIndicesSynced)
      ) {
        return;
      }
      const metaUpdated = (hasAtlas && !atlasIndicesSynced) || (hasCore && !coreIndicesSynced);
      if (hasAtlas) atlasIndicesSynced = true;
      if (hasCore) coreIndicesSynced = true;

      if (metaUpdated) {
        syncVerifiedStatutes();
        indices.openPriorityBySlug = new Map((F?.progress_ledger?.open_priority_statutes || []).map((x) => [x.slug, x]));
        (D.statutes || []).forEach((s) => { indices.titleLookup[s.slug] = s.title || s.jurabk; });
        indices.allVerifiedStatutes.forEach((s) => { indices.titleLookup[s.slug] = s.title || s.jurabk; });
        (F?.progress_ledger?.open_priority_statutes || []).forEach((s) => { indices.titleLookup[s.slug] = s.title || s.jurabk; });
        indices.verifiedSearchIdx = indices.allVerifiedStatutes.map((x) => ({
          item: x,
          key: `${x.jurabk}\0${x.slug}\0${x.proved_sections_list}\0${x.scope_de || ""}\0${x.scope_en || ""}`.toLowerCase(),
        }));
        indices.openPrioritySearchIdx = (F?.progress_ledger?.open_priority_statutes || []).map((x) => ({
          item: x,
          key: `${x.jurabk}\0${x.slug}\0${x.title || ""}`.toLowerCase(),
        }));
        indices.allEuRows = (atlasNow?.pyramid?.level_0_eu?.instruments?.length
          ? atlasNow.pyramid.level_0_eu.instruments
          : (F?.progress_ledger?.eu_tracked || []));
        indices.euTrackedSearchIdx = indices.allEuRows.map((x) => ({
          item: x,
          key: `${x.short_title}\0${x.title}\0${x.citation}`.toLowerCase(),
        }));
        hooks.onMetaUpdated.forEach((fn) => fn());
      }

      if (hasStatutes && !graphIndicesSynced) {
        graphIndicesSynced = true;
        indices.fullStatRows = sharedRows.map((r) => {
          const slug = r[0];
          const jurabk = r[1];
          return {
            slug, jurabk, active_norms: r[2], depth: r[3], year: r[4],
            in_deg: r[5], words: r[6], wstf: r[7],
            slugLower: String(slug || "").toLowerCase(),
            jurabkLower: String(jurabk || "").toLowerCase(),
            titleLower: String(indices.titleLookup[slug] || "").toLowerCase(),
          };
        });
        indices.statIdxBySlug.clear();
        indices.statIdxByJurabkLower.clear();
        indices.fullStatRows.forEach((r, idx) => {
          if (!indices.statIdxBySlug.has(r.slugLower)) indices.statIdxBySlug.set(r.slugLower, idx);
          if (!indices.statIdxByJurabkLower.has(r.jurabkLower)) indices.statIdxByJurabkLower.set(r.jurabkLower, idx);
        });
        hooks.onGraphUpdated.forEach((fn) => fn());
      } else if (indices.fullStatRows.length && metaUpdated) {
        indices.fullStatRows.forEach((r) => {
          r.titleLower = String(indices.titleLookup[r.slug] || "").toLowerCase();
        });
      }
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

    function ensureProgressAtlas() {
      return loadChunks(["atlas", "statutes"]).then((data) => {
        refreshSummaryCounters();
        ensureCorpusIndexes();
        return data;
      });
    }

    function ensureForensics() {
      return loadChunks(["core", "statutes", "graph"]).then((data) => {
        refreshSummaryCounters();
        ensureCorpusIndexes();
        return data;
      });
    }

    function ensureAllData() {
      return loadChunks(["atlas", "statutes", "core", "graph", "dna"]).then((data) => {
        refreshSummaryCounters();
        ensureCorpusIndexes();
        return data;
      });
    }
    window.NORMVM_LOADERS = { ensureProgressAtlas, ensureForensics, ensureAllData, getDataUrl };

    const ctx = {
      D, F, getTotals, getProgSum, getAtlas, getDataUrl,
      loadChunk, loadChunks, isDe, fmtInt, fmtPct, fmtEurLoc, fmtEurWhole, fmtMio, fmtBpsLoc, fmtYmd, esc,
      getCssVar, debounce, prefersReduced, renderSimplePager,
      metrics, indices, hydrated, hydratedActs, hooks,
      refreshSummaryCounters, ensureCorpusIndexes,
      setDrawTapestry: (fn) => { drawTapestryFn = fn; },
      setDrawJenga: (fn) => { drawJengaFn = fn; },
      setUpdateGgPlayBtn: (fn) => { updateGgPlayBtn = fn; },
    };
    window.NORMVM_CTX = ctx;

    // Lazy Section Registry
    const sections = {};
    function ensureSection(name) {
      if (sections[name]) return Promise.resolve(sections[name]);
      return loadChunk("sec_" + name).then(() => {
        if (!sections[name] && window.NORMVM_SECTION_FACTORIES && typeof window.NORMVM_SECTION_FACTORIES[name] === "function") {
          sections[name] = window.NORMVM_SECTION_FACTORIES[name](ctx);
        }
        return sections[name];
      });
    }

    // Lazy Locale Bundle (loaded only when switching language in place or mismatched saved lang)
    let i18nBundle = null;
    function ensureI18nBundle() {
      if (i18nBundle) return Promise.resolve(i18nBundle);
      return loadChunk("i18n").then(() => {
        if (!i18nBundle && typeof window.NORMVM_CREATE_I18N === "function") {
          i18nBundle = window.NORMVM_CREATE_I18N(ctx);
        }
        return i18nBundle;
      });
    }

    function applyDynamicCounters() {
      refreshSummaryCounters();
      const A = getAtlas();
      const { vStat, totStat, oStat, provTot, thmTot, euVer, euTot, euOpen } = metrics;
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

      const jengaSearchEl = document.getElementById("jengaSearch");
      if (jengaSearchEl) {
        jengaSearchEl.placeholder = isDe()
          ? "§ oder Gesetz (z. B. § 281, BGB)…"
          : "Find § or law (e.g. § 281, BGB)…";
      }
      const ggPlayEl = document.getElementById("ggPlayBtn");
      if (ggPlayEl && typeof updateGgPlayBtn === "function") updateGgPlayBtn();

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

    function applyStaticTranslations() {
      refreshSummaryCounters();
      document.documentElement.lang = currentLang;
      if (i18nBundle) {
        const dict = i18nBundle.I18N[currentLang];
        const hDict = i18nBundle.HTML_PROSE[currentLang];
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
        const progSearchEl = document.getElementById("progressSearch");
        if (progSearchEl && dict.prog_search_ph) progSearchEl.placeholder = dict.prog_search_ph;
        const defSearchEl = document.getElementById("defectSearch");
        if (defSearchEl && dict.def_search_ph) defSearchEl.placeholder = dict.def_search_ph;
      }
      applyDynamicCounters();
    }

    // =========================================================================
    // Hero Onboarding Copy & Universal Interactive Chart Lightbox
    // =========================================================================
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
          btn.textContent = isDe() ? "Zeile kopieren" : "Copy Instruction";
        }, 1400);
      });
    }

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
    // Lazy Section Hydrators
    // =========================================================================
    function hydrateProgressAtlas() {
      if (hydrated.progressAtlas) return Promise.resolve();
      return Promise.all([loadChunks(["atlas", "statutes", "core", "progress_ui"]), ensureSection("progress")]).then(([, sec]) => {
        if (hydrated.progressAtlas || !sec) return;
        hydrated.progressAtlas = true;
        hydratedActs.add("progress");
        refreshSummaryCounters();
        ensureCorpusIndexes();
        applyStaticTranslations();
        sec.renderProgressStackedSvg();
        sec.renderDualProgressCard();
        requestAnimationFrame(() => window.NORMVM_PROGRESS_EXPLORER?.mount(getAtlas()));
        sec.renderProgressAtlas();
        sec.renderStartHereQueue();
        initFigureLightboxes(document.getElementById("progress"));
      });
    }
    function hydrateLeaderboard() {
      if (hydrated.leaderboard) return Promise.resolve();
      return Promise.all([loadChunk("leaderboard"), ensureSection("progress")]).then(([, sec]) => {
        if (hydrated.leaderboard || !sec) return;
        hydrated.leaderboard = true;
        hydratedActs.add("progress");
        sec.renderLeaderboard();
      });
    }
    function hydrateLedgerAndTapestry() {
      if (hydrated.ledgerTapestry) return Promise.resolve();
      return Promise.all([loadChunks(["core", "statutes"]), ensureSection("progress")]).then(([, sec]) => {
        if (hydrated.ledgerTapestry || !sec) return;
        hydrated.ledgerTapestry = true;
        hydratedActs.add("progress");
        ensureCorpusIndexes();
        const tapW = sec.getTapCanvasWidth();
        sec.renderProgressLedger();
        sec.drawTapestry(tapW);
        initFigureLightboxes(document.getElementById("progress"));
      });
    }
    function hydrateDefects() {
      if (hydrated.defects) return Promise.resolve();
      return Promise.all([loadChunk("core"), ensureSection("defects")]).then(([, sec]) => {
        if (hydrated.defects || !sec) return;
        hydrated.defects = true;
        hydratedActs.add("defects");
        ensureCorpusIndexes();
        sec.renderDefectSummarySvg();
        sec.renderDefectExplorer();
        initFigureLightboxes(document.getElementById("defects"));
      });
    }
    function hydrateCliffs() {
      if (hydrated.cliffs) return Promise.resolve();
      return Promise.all([loadChunks(["core", "evaluators"]), ensureSection("cliffs")]).then(([, sec]) => {
        if (hydrated.cliffs || !sec) return;
        hydrated.cliffs = true;
        hydratedActs.add("cliffs");
        ensureCorpusIndexes();
        sec.renderCliffSection();
        initFigureLightboxes(document.getElementById("cliffs"));
      });
    }
    function hydrateDilemmas() {
      if (hydrated.dilemmas) return Promise.resolve();
      return Promise.all([loadChunk("evaluators"), ensureSection("dilemmas")]).then(([, sec]) => {
        if (hydrated.dilemmas || !sec) return;
        hydrated.dilemmas = true;
        hydratedActs.add("dilemmas");
        sec.renderLab1();
        sec.renderLab2();
        initFigureLightboxes(document.getElementById("dilemmas"));
      });
    }
    function hydrateCorpusCore() {
      if (hydrated.corpusCore) return Promise.resolve();
      return Promise.all([loadChunk("core"), ensureSection("corpus")]).then(([, sec]) => {
        if (hydrated.corpusCore || !sec) return;
        hydrated.corpusCore = true;
        hydratedActs.add("corpus");
        ensureCorpusIndexes();
        sec.ensureGgMilestones();
        sec.renderEraChart();
        sec.renderGgRing();
        sec.renderDefsPanel();
        sec.renderStatesPanel();
        sec.renderVocabPanel();
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateJenga() {
      if (hydrated.jenga) return Promise.resolve();
      return Promise.all([loadChunks(["core", "statutes", "graph"]), ensureSection("corpus")]).then(([, sec]) => {
        if (hydrated.jenga || !sec) return;
        hydrated.jenga = true;
        hydratedActs.add("corpus");
        ensureCorpusIndexes();
        const jengaW = sec.getJengaCanvasWidth();
        sec.renderJengaActive(false, jengaW);
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateDna() {
      if (hydrated.dna) return Promise.resolve();
      return Promise.all([loadChunks(["core", "dna"]), ensureSection("corpus")]).then(([, sec]) => {
        if (hydrated.dna || !sec) return;
        hydrated.dna = true;
        hydratedActs.add("corpus");
        ensureCorpusIndexes();
        sec.renderReadabilityLollipop();
        sec.renderDnaStrips();
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateContrast() {
      if (hydrated.contrast) return Promise.resolve();
      return Promise.all([loadChunk("core"), ensureSection("architecture")]).then(([, sec]) => {
        if (hydrated.contrast || !sec) return;
        hydrated.contrast = true;
        hydratedActs.add("architecture");
        ensureCorpusIndexes();
        sec.renderArchitecturalContrast();
        initFigureLightboxes(document.getElementById("architecture"));
      });
    }

    function renderAll() {
      sections.progress?.cancelPending?.();
      sections.defects?.cancelPending?.();
      sections.corpus?.cancelPending?.();
      applyStaticTranslations();
      bindLightboxGlobals();
      if (hydrated.dilemmas && sections.dilemmas) {
        sections.dilemmas.renderLab1();
        sections.dilemmas.renderLab2();
      }
      if (hydrated.progressAtlas && sections.progress) {
        sections.progress.renderProgressStackedSvg();
        sections.progress.renderDualProgressCard();
        window.NORMVM_PROGRESS_EXPLORER?.refresh?.(getAtlas());
        sections.progress.renderProgressAtlas();
        sections.progress.renderStartHereQueue();
      }
      if (hydrated.leaderboard && sections.progress) sections.progress.renderLeaderboard();
      if (hydrated.ledgerTapestry && sections.progress) {
        sections.progress.renderProgressLedger();
        sections.progress.drawTapestry();
      }
      if (hydrated.defects && sections.defects) {
        sections.defects.renderDefectSummarySvg();
        sections.defects.renderDefectExplorer();
      }
      if (hydrated.cliffs && sections.cliffs) {
        sections.cliffs.renderCliffSection();
      }
      if (hydrated.corpusCore && sections.corpus) {
        sections.corpus.ensureGgMilestones();
        sections.corpus.renderEraChart();
        sections.corpus.renderGgRing();
        sections.corpus.renderDefsPanel();
        sections.corpus.renderStatesPanel();
        sections.corpus.renderVocabPanel();
      }
      if (hydrated.jenga && sections.corpus) {
        sections.corpus.renderJengaActive(false);
      }
      if (hydrated.dna && sections.corpus) {
        sections.corpus.renderReadabilityLollipop();
        sections.corpus.renderDnaStrips();
      }
      if (hydrated.contrast && sections.architecture) {
        sections.architecture.renderArchitecturalContrast();
      }
      hydratedActs.forEach((id) => {
        const el = document.getElementById(id);
        if (el) initFigureLightboxes(el);
      });
    }

    // In-place language switcher loads lazy i18n_prose.js on demand
    document.querySelectorAll("[data-set-lang]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const nextL = btn.getAttribute("data-set-lang");
        if (nextL === currentLang) return;
        currentLang = nextL;
        try { localStorage.setItem("normvm_lang", currentLang); } catch (_) {}
        ensureI18nBundle().then(() => {
          renderAll();
          renderLiveTicker();
        });
      });
    });

    // Lazy Hash Handlers for share_engine.js deep links
    window.NORMVM_HASH_HANDLERS.defect = (tab) => {
      Promise.all([loadChunk("core"), ensureSection("defects")]).then(([, sec]) => {
        ensureCorpusIndexes();
        sec?.handleDefectHash(tab);
      });
    };
    window.NORMVM_HASH_HANDLERS.cliff = (mode) => {
      Promise.all([loadChunks(["core", "evaluators"]), ensureSection("cliffs")]).then(([, sec]) => {
        ensureCorpusIndexes();
        sec?.handleCliffHash(mode);
      });
    };
    window.NORMVM_HASH_HANDLERS.inso = () => {
      hydrateDilemmas().then(() => sections.dilemmas?.handleInsoHash());
    };
    window.NORMVM_HASH_HANDLERS.trap = () => {
      hydrateDilemmas().then(() => sections.dilemmas?.handleInsoHash());
    };
    window.NORMVM_HASH_HANDLERS.repeal = (slug) => {
      Promise.all([loadChunks(["core", "statutes", "graph"]), ensureSection("corpus")]).then(([, sec]) => {
        ensureCorpusIndexes();
        sec?.handleRepealHash(slug);
      });
    };
    window.NORMVM_HASH_HANDLERS.phrase = (term) => {
      Promise.all([loadChunk("core"), ensureSection("corpus")]).then(([, sec]) => {
        ensureCorpusIndexes();
        sec?.handlePhraseHash(term);
      });
    };
    window.NORMVM_HASH_HANDLERS.def = (term) => {
      Promise.all([loadChunk("core"), ensureSection("corpus")]).then(([, sec]) => {
        ensureCorpusIndexes();
        sec?.handleDefHash(term);
      });
    };
    window.NORMVM_HASH_HANDLERS.pr = (prId) => {
      if (/erbstg/i.test(String(prId))) {
        Promise.all([loadChunks(["core", "evaluators"]), ensureSection("cliffs")]).then(([, sec]) => {
          ensureCorpusIndexes();
          sec?.openErbstgPr();
        });
      } else {
        Promise.all([loadChunk("core"), ensureSection("defects")]).then(([, sec]) => {
          ensureCorpusIndexes();
          sec?.handleDefectHash("all");
        });
      }
    };
    window.NORMVM_HASH_HANDLERS.progress = (tab) => {
      Promise.all([loadChunks(["atlas", "statutes", "core", "progress_ui"]), ensureSection("progress")]).then(([, sec]) => {
        ensureCorpusIndexes();
        sec?.handleProgressHash(tab);
        hydrateProgressAtlas();
        hydrateLedgerAndTapestry();
        document.getElementById("progress")?.scrollIntoView({ behavior: "smooth" });
      });
    };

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
      return asyncFn ? Promise.resolve(asyncFn()) : Promise.resolve();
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
      if (hydrated.progressAtlas && sections.progress) {
        sections.progress.renderDualProgressCard();
        sections.progress.renderStartHereQueue();
      }
      if (hydrated.leaderboard && sections.progress) sections.progress.renderLeaderboard();
      if (hydrated.contrast && sections.architecture) sections.architecture.renderArchitecturalContrast();
      hydratedActs.forEach((id) => {
        const el = document.getElementById(id);
        if (el) initFigureLightboxes(el);
      });
    }
    window.NORMVM_RENDER_V4 = renderV4Components;
    window.NORMVM_REDRAW_CHARTS = redrawDynamicCanvases;
    window.NORMVM_ENSURE_ACT_HYDRATED = ensureActHydrated;
    window.NORMVM_HYDRATE_ALL_ACTS = hydrateAllActs;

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

    // Global "/" search shortcut loads statutes_6153.js + section_progress.js and focuses the 6,153-statute search
    document.addEventListener("keydown", (e) => {
      if (e.key !== "/" || e.ctrlKey || e.metaKey || e.altKey) return;
      const tag = (document.activeElement?.tagName || "").toLowerCase();
      if (tag === "input" || tag === "textarea" || tag === "select") return;
      e.preventDefault();
      Promise.all([loadChunks(["core", "statutes"]), ensureSection("progress")]).then(([, sec]) => {
        sec?.openAllSearch();
      });
    });

    // Ensure chunks load if user focuses search inputs directly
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
      const ctxKey = btn.getAttribute("data-share-ctx") || "hero";
      loadChunks(["share", "core"]).then(() => {
        const sh = window.NORMVM_SHARE;
        if (!sh) return;
        if (action === "card") sh.openShareModal(ctxKey, "landscape", btn);
        else if (action === "story") sh.openShareModal(ctxKey, "story", btn);
        else if (action === "brief") sh.triggerBrief(ctxKey);
      });
    });
    window.addEventListener("hashchange", dispatchShareHash);

    // =========================================================================
    // Live Verification Ticker & Manual Gated Refresh (Zero Automatic Polling)
    // =========================================================================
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
      const prevSyncUtc = String(D.atlas_synced_utc || "");
      return reloadScriptTagSafe("showcase_data.js").then(() => {
        if (window.NORMVM_DATA && window.NORMVM_DATA !== D) Object.assign(D, window.NORMVM_DATA);
        const nextSyncUtc = String(D.atlas_synced_utc || "");
        if (nextSyncUtc === prevSyncUtc) {
          return;
        }
        const followups = [];
        if (hydrated.progressAtlas || window.NORMVM_PROGRESS_ATLAS) {
          followups.push(reloadScriptTagSafe("progress_atlas.js"));
        }
        return Promise.all(followups).then(() => {
          if (F?.progress_ledger?.summary && D.progress_summary) {
            Object.assign(F.progress_ledger.summary, D.progress_summary);
          }
          refreshSummaryCounters();
          renderAll();
        });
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

    renderLiveTicker();
    bindHeroJoinCopy();
    bindLightboxGlobals();
    if (currentLang !== initialDocLang) {
      ensureI18nBundle().then(() => {
        renderAll();
        renderLiveTicker();
      });
    } else {
      applyDynamicCounters();
    }
    dispatchShareHash();
    hydratePlainHashTarget();
    window.addEventListener("resize", scheduleResizeRedraw);
  });
})();
