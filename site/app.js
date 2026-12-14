// NormVM Exact BigInt Evaluators (Zero Floats) + Acts I-VI Editorial Scrollytelling Controller
(function () {
  "use strict";

  const APP_BASE = (() => {
    const cs = document.currentScript && document.currentScript.getAttribute("src");
    if (cs) return cs.replace(/[^/]*$/, "");
    return (window.location.pathname || "").includes("/de/") ? "../" : "";
  })();
  const DATA_BASE = APP_BASE + "data/";

  const CHUNK_FILES = {
    progress_en: "data/forensics_progress.en.js",
    progress_de: "data/forensics_progress.de.js",
    defects: "data/forensics_defects.js",
    cliffs: "data/forensics_cliffs.js",
    corpus: "data/forensics_corpus.js",
    jenga: "data/forensics_jenga.js",
    dna: "data/forensics_dna.js",
    contrast: "data/forensics_contrast.js",
    atlas_core_en: "data/progress_atlas_core.en.js",
    atlas_core_de: "data/progress_atlas_core.de.js",
    atlas_ir_en: "data/progress_atlas_ir.en.js",
    atlas_ir_de: "data/progress_atlas_ir.de.js",
    atlas_timeline_en: "data/progress_atlas_timeline.en.js",
    atlas_timeline_de: "data/progress_atlas_timeline.de.js",
    progress_ui: "progress_explorer.js",
    leaderboard: "data/leaderboard.js",
    share: "share_engine.js",
  };
  const LOCALE_CHUNK_SPECS = {
    atlas_core: {
      target: () => (window.NORMVM_PROGRESS_ATLAS = window.NORMVM_PROGRESS_ATLAS || {}),
      keys: [
        "schema_version",
        "generated_utc",
        "corpus_pin",
        "pyramid",
        "domains",
        "seeded_clusters",
        "bounties",
        "statutes_catalog",
        "verification_feed_count",
      ],
    },
    atlas_ir: {
      target: () => (window.NORMVM_PROGRESS_ATLAS = window.NORMVM_PROGRESS_ATLAS || {}),
      keys: ["ir_draft_statutes"],
    },
    atlas_timeline: {
      target: () => (window.NORMVM_PROGRESS_ATLAS = window.NORMVM_PROGRESS_ATLAS || {}),
      keys: ["verification_feed", "timeline_series"],
    },
    progress: {
      target: () => (window.NORMVM_FORENSICS = window.NORMVM_FORENSICS || {}),
      keys: ["totals", "progress_ledger"],
    },
  };
  const chunkPromises = {};
  const loadedChunks = {};
  const localeSnapshots = {};
  const loadedLocaleBases = new Set();
  const activeLocaleByBase = {};
  let desiredLocale = (document.documentElement.lang || "en").toLowerCase().startsWith("de") ? "de" : "en";

  function parseLocaleChunkName(name) {
    const m = /^(atlas_core|atlas_ir|atlas_timeline|progress)_(en|de)$/.exec(String(name || ""));
    return m ? { base: m[1], lang: m[2] } : null;
  }

  function snapshotLocaleChunk(base, lang) {
    const spec = LOCALE_CHUNK_SPECS[base];
    if (!spec) return;
    const target = spec.target();
    const snap = {};
    spec.keys.forEach((k) => {
      if (Object.prototype.hasOwnProperty.call(target, k)) snap[k] = target[k];
    });
    localeSnapshots[`${base}_${lang}`] = snap;
    loadedLocaleBases.add(base);
    activeLocaleByBase[base] = lang;
  }

  function restoreLocaleChunk(base, lang) {
    const spec = LOCALE_CHUNK_SPECS[base];
    const snap = localeSnapshots[`${base}_${lang}`];
    if (!spec || !snap) return false;
    Object.assign(spec.target(), snap);
    activeLocaleByBase[base] = lang;
    return true;
  }

  function localeChunkName(base, lang) {
    const l = (lang || desiredLocale) === "de" ? "de" : "en";
    return `${base}_${l}`;
  }

  function loadChunk(name) {
    const locInfo = parseLocaleChunkName(name);
    if (loadedChunks[name]) {
      if (locInfo && activeLocaleByBase[locInfo.base] !== locInfo.lang) {
        restoreLocaleChunk(locInfo.base, locInfo.lang);
      }
      return Promise.resolve();
    }
    if (chunkPromises[name]) return chunkPromises[name];
    const file = CHUNK_FILES[name];
    if (!file) return Promise.resolve();
    chunkPromises[name] = new Promise((resolve, reject) => {
      const s = document.createElement("script");
      s.src = APP_BASE + file;
      s.async = true;
      s.onload = () => {
        loadedChunks[name] = true;
        if (locInfo) {
          snapshotLocaleChunk(locInfo.base, locInfo.lang);
          if (desiredLocale !== locInfo.lang && localeSnapshots[`${locInfo.base}_${desiredLocale}`]) {
            restoreLocaleChunk(locInfo.base, desiredLocale);
          }
        }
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
  window.NORMVM_ENSURE_LOCALE_CHUNK = (base, lang) => loadChunk(localeChunkName(base, lang));

  const B = (v) => BigInt(v);
  const maxB = (a, b) => (a > b ? a : b);
  const minB = (a, b) => (a < b ? a : b);
  const clampB = (x, lo, hi) => minB(hi, maxB(lo, x));
  const ediv = (a, b) => {
    if (b <= 0n) return 0n;
    return a >= 0n ? a / b : -((-a + b - 1n) / b);
  };
  const emod = (a, b) => {
    const r = a % b;
    return r >= 0n ? r : r + b;
  };
  const nonnegDiv = (val, d) => (val <= 0n || d <= 0n ? 0n : ediv(val, d));
  const testBit = (mask, bit) => ((BigInt(mask) >> BigInt(bit)) & 1n) === 1n;

  function isLeapYear(y) {
    return (emod(y, 4n) === 0n && emod(y, 100n) !== 0n) || emod(y, 400n) === 0n;
  }
  function daysInMonth(y, m) {
    if (m === 1n || m === 3n || m === 5n || m === 7n || m === 8n || m === 10n || m === 12n) return 31n;
    if (m === 4n || m === 6n || m === 9n || m === 11n) return 30n;
    if (m === 2n) return isLeapYear(y) ? 29n : 28n;
    return 30n;
  }
  function daysFromCivil(y, m, d) {
    const yp = m <= 2n ? y - 1n : y;
    const era = ediv(yp, 400n);
    const yoe = yp - era * 400n;
    const mAdj = m + (m > 2n ? -3n : 9n);
    const doy = ediv(153n * mAdj + 2n, 5n) + d - 1n;
    const doe = yoe * 365n + ediv(yoe, 4n) - ediv(yoe, 100n) + doy;
    return era * 146097n + doe - 719468n;
  }
  function civilFromDays(z) {
    const zp = z + 719468n;
    const era = ediv(zp, 146097n);
    const doe = zp - era * 146097n;
    const yoe = ediv(doe - ediv(doe, 1460n) + ediv(doe, 36524n) - ediv(doe, 146096n), 365n);
    const y = yoe + era * 400n;
    const doy = doe - (365n * yoe + ediv(yoe, 4n) - ediv(yoe, 100n));
    const mp = ediv(5n * doy + 2n, 153n);
    const d = doy - ediv(153n * mp + 2n, 5n) + 1n;
    const m = mp + (mp < 10n ? 3n : -9n);
    const yFinal = y + (m <= 2n ? 1n : 0n);
    return { year: yFinal, month: m, day: d };
  }
  function addDays(dt, delta) {
    return civilFromDays(daysFromCivil(dt.year, dt.month, dt.day) + delta);
  }
  function addMonthsClamped(dt, months) {
    const totalM = dt.year * 12n + (dt.month - 1n) + maxB(0n, months);
    const ty = ediv(totalM, 12n);
    const tm = emod(totalM, 12n) + 1n;
    const td = minB(dt.day, daysInMonth(ty, tm));
    return { year: ty, month: tm, day: td };
  }
  function weekdaySun0(dt) {
    return emod(daysFromCivil(dt.year, dt.month, dt.day) + 4n, 7n);
  }
  function isWorkdayAt(dt, hmask, offset) {
    const cand = addDays(dt, B(offset));
    const wd = weekdaySun0(cand);
    const isHol = offset < 8 ? (((BigInt(hmask) >> BigInt(offset)) & 1n) === 1n) : false;
    return wd !== 0n && wd !== 6n && !isHol;
  }
  function bgb193Shift(dt, hmask) {
    for (let off = 0; off <= 9; off++) {
      if (isWorkdayAt(dt, hmask, off)) return addDays(dt, B(off));
    }
    return addDays(dt, 10n);
  }
  function toYmdInt(dt) {
    return dt.year * 10000n + dt.month * 100n + dt.day;
  }
  function normDate(y, m, d) {
    const yy = clampB(B(y), 1900n, 2400n);
    const mm = clampB(B(m), 1n, 12n);
    const dd = clampB(B(d), 1n, daysInMonth(yy, mm));
    return { year: yy, month: mm, day: dd };
  }
  function normEp(x) {
    const v = B(x);
    return v >= 0n && v <= 3n ? v : 0n;
  }
  function burdenOk(ep, mode) {
    if (ep === 3n) return true;
    if (ep === 1n || ep === 2n) return mode === 0n;
    return false;
  }

  // =========================================================================
  // Lab 1: evalDirectorInsolvency2026 + synthesizeSurvivalPlanC1 (Exact BigInt)
  // =========================================================================
  function evalOneCornerC1(p, mask) {
    const c0 = testBit(mask, 0);
    const c1 = testBit(mask, 1);
    const c2 = testBit(mask, 2);
    const c3 = testBit(mask, 3);
    const c4 = testBit(mask, 4);
    const effective_limit = p.base_limit_days + (c1 ? p.bgb193_shift_days : 0n);
    const deadline_past = p.insolvency_occurred && (p.days_elapsed > effective_limit);
    const deadline_expired = p.insolvency_occurred && !p.petition_filed &&
      ((p.days_elapsed > effective_limit) || (c2 && !p.restructuring_plan_certified && (p.days_elapsed > 0n)));
    const timely_window = p.insolvency_occurred && !deadline_past && !deadline_expired;
    const sorgfalt_s2 = timely_window && p.sorgfalt_ok && (!c2 || p.restructuring_plan_certified || p.petition_filed);
    const pay_sv_obligation = (p.sv_due > 0n) && (c3 || !p.sv_due_date_contested) && !p.disc_ok;
    const sv_privileged = p.pre_saninsfog_regime
      ? ((p.petition_filed && p.provisional_admin_consent) || (p.enable_layer_b && sorgfalt_s2))
      : ((p.petition_filed && p.provisional_admin_consent) || (p.enable_layer_b && c0 && timely_window && (p.petition_filed || sorgfalt_s2)));
    const pay_sv_forbidden = p.insolvency_occurred && (p.sv_due > 0n) && !sv_privileged;
    let pay_tax_exempt_15b8 = false;
    if (!p.pre_saninsfog_regime) {
      const s1_tax = timely_window;
      const s2_tax = p.petition_filed && p.provisional_admin_appointed;
      pay_tax_exempt_15b8 = p.insolvency_occurred && (p.tax_due > 0n) && p.insolvency_opened_or_non_fault_rejection && (s1_tax || s2_tax);
    }
    const pay_sv_double_bind = pay_sv_obligation && pay_sv_forbidden;
    const tax_exposure = p.insolvency_occurred && (p.tax_due > 0n) && !pay_tax_exempt_15b8;
    let upstream_liable = false;
    if (!c4) {
      upstream_liable = (p.up_pay > 0n) && !p.up_cons_ok && p.illiquid_17 && !sorgfalt_s2;
    } else if (!c2) {
      upstream_liable = (p.up_pay > 0n) && !p.up_cons_ok && (p.illiquid_17 || (p.gmbhg_30_stammkapital_breach && !sorgfalt_s2));
    } else {
      upstream_liable = (p.up_pay > 0n) && !p.up_cons_ok && (p.illiquid_17 || p.gmbhg_30_stammkapital_breach || p.insolvency_occurred);
    }
    const safe = !pay_sv_double_bind && !tax_exposure && !upstream_liable;
    return { safe, doubleBind: pay_sv_double_bind, taxShield: pay_tax_exempt_15b8, upstreamLiable: upstream_liable };
  }

  function buildCornerParamsC1(inp) {
    const due = maxB(0n, B(inp.due_obligations_cents));
    const liq = maxB(0n, B(inp.liquid_assets_3w_cents));
    const liq_days = maxB(0n, B(inp.liquidity_gap_duration_days));
    const assets = maxB(0n, B(inp.assets_cents));
    const liab = maxB(0n, B(inp.liabilities_cents));
    const sub19_2 = maxB(0n, B(inp.subordinated_loans_19_2_cents));
    const share_cap = maxB(1n, B(inp.share_capital_cents));
    const equity = B(inp.equity_cents);
    const up_pay = maxB(0n, B(inp.upstream_payment_cents));
    const sv_due = maxB(0n, B(inp.sv_contribution_due_cents));
    const tax_due = maxB(0n, B(inp.tax_claim_due_cents));
    const trig_date = normDate(inp.trigger_year, inp.trigger_month, inp.trigger_day);
    const days_elapsed = maxB(0n, B(inp.days_since_insolvency));
    const hmask = clampB(B(inp.holiday_mask), 0n, 255n);
    const as_of = maxB(0n, B(inp.as_of_ymd));
    const ep_mode = B(inp.epistemic_mode) === 1n ? 1n : 0n;
    const eff_sorgfalt_ep = normEp(inp.sorgfalt_epistemic);
    const eff_disc_ep = inp.self_disclosure_266a6_filed ? normEp(inp.disclosure_266a6_epistemic) : 0n;
    const eff_up_ep = inp.upstream_adequate_consideration ? normEp(inp.upstream_consideration_epistemic) : 0n;
    const eff_defer_ep = normEp(inp.creditor_deferral_epistemic);
    const gap_cents = maxB(0n, due - liq);
    const gap_ge_10pct = (due > 0n) && (gap_cents * 10n >= due);
    const illiquid_17 = gap_ge_10pct && (liq_days > 21n) && !burdenOk(eff_defer_ep, ep_mode);
    const net_liab = maxB(0n, liab - sub19_2);
    const over_indebted_19 = (assets < net_liab) && !Boolean(inp.fortfuehrungsprognose_positive);
    const insolvency_occurred = illiquid_17 || over_indebted_19;
    const stammkapital_margin_cents = equity - up_pay - share_cap;
    const gmbhg_30_stammkapital_breach = (up_pay > 0n) && (stammkapital_margin_cents < 0n);
    const base_limit_days = !insolvency_occurred ? 0n : (illiquid_17 ? 21n : 42n);
    const raw_date = addDays(trig_date, base_limit_days);
    const shifted_date = !insolvency_occurred ? raw_date : bgb193Shift(raw_date, hmask);
    const bgb193_shift_days = daysFromCivil(shifted_date.year, shifted_date.month, shifted_date.day) -
      daysFromCivil(raw_date.year, raw_date.month, raw_date.day);
    const pre_saninsfog_regime = as_of < 20210101n;
    const sorgfalt_ok = Boolean(inp.restructuring_measures_viable) && burdenOk(eff_sorgfalt_ep, ep_mode);
    const disc_ok = Boolean(inp.self_disclosure_266a6_filed) && burdenOk(eff_disc_ep, ep_mode);
    const up_cons_ok = Boolean(inp.upstream_adequate_consideration) && burdenOk(eff_up_ep, ep_mode);
    return {
      due, liq, gap_cents, gap_ge_10pct, illiquid_17, over_indebted_19, insolvency_occurred,
      share_cap, equity, stammkapital_margin_cents, gmbhg_30_stammkapital_breach,
      base_limit_days, raw_date, shifted_date, bgb193_shift_days, days_elapsed,
      pre_saninsfog_regime, sorgfalt_ok, disc_ok, up_cons_ok,
      petition_filed: Boolean(inp.petition_filed),
      restructuring_plan_certified: Boolean(inp.restructuring_plan_certified),
      sv_due, sv_due_date_contested: Boolean(inp.sv_due_date_contested),
      provisional_admin_consent: Boolean(inp.provisional_admin_consent),
      provisional_admin_appointed: Boolean(inp.provisional_admin_appointed),
      enable_layer_b: Boolean(inp.enable_layer_b),
      tax_due,
      insolvency_opened_or_non_fault_rejection: Boolean(inp.insolvency_opened_or_non_fault_rejection),
      up_pay,
    };
  }

  function evalDirectorInsolvency2026(inp) {
    const p = buildCornerParamsC1(inp);
    const minSafeLiq = p.due <= 0n ? 0n : p.due - ediv(p.due - 1n, 10n);
    const liquidity_margin_cents = p.due <= 0n ? maxB(0n, p.liq) : maxB(0n, p.liq) - minSafeLiq;
    const liquidity_gap_bps = p.due === 0n ? 0n : ediv(p.gap_cents * 10000n, p.due);
    const hgb_268_3_uncovered_deficit = p.equity < 0n;
    const gmbhg_49_3_half_capital_loss = (p.equity * 2n) < p.share_cap;
    const half_capital_margin_cents = (p.equity * 2n) - p.share_cap;
    const filing_margin_days_strict = !p.insolvency_occurred ? 0n : p.base_limit_days - p.days_elapsed;
    const filing_margin_days_shifted = !p.insolvency_occurred ? 0n : (p.base_limit_days + p.bgb193_shift_days) - p.days_elapsed;
    const corners = [];
    let safe_corners_sv_count = 0n, double_bind_corners_count = 0n, tax_shield_corners_count = 0n, upstream_liable_corners_count = 0n;
    for (let m = 0; m < 32; m++) {
      const r = evalOneCornerC1(p, m);
      corners.push(r);
      if (r.safe) safe_corners_sv_count++;
      if (r.doubleBind) double_bind_corners_count++;
      if (r.taxShield) tax_shield_corners_count++;
      if (r.upstreamLiable) upstream_liable_corners_count++;
    }
    return {
      liquidity_gap_cents: p.gap_cents,
      liquidity_gap_bps,
      gap_ge_10pct: p.gap_ge_10pct,
      liquidity_margin_cents,
      illiquid_17: p.illiquid_17,
      over_indebted_19: p.over_indebted_19,
      insolvency_occurred: p.insolvency_occurred,
      hgb_268_3_uncovered_deficit,
      gmbhg_49_3_half_capital_loss,
      gmbhg_30_stammkapital_breach: p.gmbhg_30_stammkapital_breach,
      stammkapital_margin_cents: p.stammkapital_margin_cents,
      half_capital_margin_cents,
      base_limit_days: p.base_limit_days,
      raw_deadline_ymd: toYmdInt(p.raw_date),
      shifted_deadline_ymd: toYmdInt(p.shifted_date),
      bgb193_shift_days: p.bgb193_shift_days,
      filing_margin_days_strict,
      filing_margin_days_shifted,
      pre_saninsfog_regime: p.pre_saninsfog_regime,
      ctd_266a6_active: (p.sv_due > 0n) && p.disc_ok,
      safe_corners_sv_count,
      double_bind_corners_count,
      tax_shield_corners_count,
      upstream_liable_corners_count,
      universally_safe_all_32_corners: safe_corners_sv_count === 32n,
      sv_double_bind_strict: double_bind_corners_count === 32n,
      sv_double_bind_possible: double_bind_corners_count > 0n,
      corners,
    };
  }

  function patchInputC1(inp, m) {
    const out = Object.assign({}, inp);
    if (m & 1) out.petition_filed = true;
    if (m & 2) { out.provisional_admin_appointed = true; out.provisional_admin_consent = true; }
    if (m & 4) { out.self_disclosure_266a6_filed = true; out.disclosure_266a6_epistemic = 3; }
    if (m & 8) out.upstream_payment_cents = 0;
    if (m & 16) {
      out.restructuring_measures_viable = true;
      out.restructuring_plan_certified = true;
      out.sorgfalt_epistemic = 3;
    }
    return out;
  }
  function maskCostC1(m) {
    let c = 0n;
    if (m & 1) c += 500000n;
    if (m & 2) c += 300000n;
    if (m & 4) c += 100000n;
    if (m & 8) c += 50000n;
    if (m & 16) c += 1500000n;
    return c;
  }
  function synthesizeSurvivalPlanC1(inp) {
    const base = evalDirectorInsolvency2026(inp);
    let best = null;
    for (let m = 0; m < 32; m++) {
      if ((m & 2) && !(m & 1) && !inp.petition_filed) continue;
      const ev = evalDirectorInsolvency2026(patchInputC1(inp, m));
      if (ev.safe_corners_sv_count === 32n) {
        const cost = maskCostC1(m);
        if (!best || cost < best.cost || (cost === best.cost && m < best.mask)) {
          best = { mask: m, cost, ev };
        }
      }
    }
    if (best) {
      return {
        found: true,
        action_mask: B(best.mask),
        total_cost_cents: best.cost,
        safe_corners_before: base.safe_corners_sv_count,
        safe_corners_after: best.ev.safe_corners_sv_count,
        double_bind_corners_after: best.ev.double_bind_corners_count,
        universally_safe_after: true,
      };
    }
    return {
      found: false,
      action_mask: 0n,
      total_cost_cents: 0n,
      safe_corners_before: base.safe_corners_sv_count,
      safe_corners_after: base.safe_corners_sv_count,
      double_bind_corners_after: base.double_bind_corners_count,
      universally_safe_after: base.safe_corners_sv_count === 32n,
    };
  }

  // =========================================================================
  // Lab 2: evalCorporateDeal2026 + synthesizeClauseRewriteC2 (Exact BigInt)
  // =========================================================================
  function normRepKind(rk) { const v = B(rk); return (v >= 0n && v <= 3n) ? v : 0n; }
  function normUmwgKind(u) { const v = B(u); return (v >= 0n && v <= 3n) ? v : 0n; }
  function computePrescriptionBase(inp) {
    const aroseDate = normDate(inp.claim_arose_year, inp.claim_arose_month, inp.claim_arose_day);
    const knowDate = normDate(inp.knowledge_year, inp.knowledge_month, inp.knowledge_day);
    const restartedDate = normDate(inp.restarted_year, inp.restarted_month, inp.restarted_day);
    if (inp.restarted_neubeginn_212) {
      return [addMonthsClamped(restartedDate, 36n), restartedDate];
    }
    const maxY = maxB(aroseDate.year, knowDate.year);
    const reg3yDate = { year: maxY + 3n, month: 12n, day: 31n };
    const max10yDate = addMonthsClamped(aroseDate, 120n);
    const dReg = daysFromCivil(reg3yDate.year, reg3yDate.month, reg3yDate.day);
    const dMax = daysFromCivil(max10yDate.year, max10yDate.month, max10yDate.day);
    return [dReg <= dMax ? reg3yDate : max10yDate, aroseDate];
  }
  function computePrescriptionExpiry(inp) {
    const [baseDate, tolAnchor] = computePrescriptionBase(inp);
    const tolStart = maxB(0n, B(inp.tolling_start_days));
    const tolNeg203 = maxB(0n, B(inp.tolling_days_negotiation_203));
    const tolLit204 = maxB(0n, B(inp.litigation_tolling_days_204));
    const negEndDate = normDate(inp.neg_end_year, inp.neg_end_month, inp.neg_end_day);
    const tolStartDate = addDays(tolAnchor, tolStart);
    const validTollingStart = daysFromCivil(tolStartDate.year, tolStartDate.month, tolStartDate.day) <=
      daysFromCivil(baseDate.year, baseDate.month, baseDate.day);
    if (validTollingStart && (tolNeg203 > 0n || tolLit204 > 0n)) {
      const tolledDate = addDays(baseDate, tolNeg203 + tolLit204);
      if (tolNeg203 > 0n) {
        const ablaufDate = addMonthsClamped(negEndDate, 3n);
        const ablaufActive = daysFromCivil(ablaufDate.year, ablaufDate.month, ablaufDate.day) >
          daysFromCivil(tolledDate.year, tolledDate.month, tolledDate.day);
        return [baseDate, ablaufActive ? ablaufDate : tolledDate, ablaufActive, validTollingStart];
      }
      return [baseDate, tolledDate, false, validTollingStart];
    }
    return [baseDate, baseDate, false, validTollingStart];
  }

  function evalOneCornerC2(p, mask) {
    const c0 = testBit(mask, 0);
    const c1 = testBit(mask, 1);
    const c2 = testBit(mask, 2);
    const c3 = testBit(mask, 3);
    const c4 = testBit(mask, 4);
    const corner_evidenz = p.enable_layer_b && p.internal_duty_forbidden &&
      ((p.bad_faith_ep === 3n) || (!c0 && ((p.bad_faith_ep === 2n) || (p.bad_faith_ep === 1n && p.ep_mode === 0n))));
    const corner_power_valid = p.has_base_authority && !p.prokura_49_2_real_estate_blocked &&
      !p.bgb_181_blocked && !p.einheits_kg_170_blocked && !corner_evidenz;
    let corner_side_letter_void = false;
    if (p.side_letter_defect_15_4_139) {
      corner_side_letter_void = (p.share_transfer_deal && p.notarial_deed_present && p.enable_layer_b) ? c4 : true;
    }
    const corner_form_or_umwg_void = p.form_defect_15_3 || p.umwg_notarial_failed ||
      p.umwg_supermajority_failed || p.umwg_sonderrechte_failed || corner_side_letter_void;
    const corner_deal_valid = corner_power_valid && !corner_form_or_umwg_void;
    const corner_internal_violation = p.internal_duty_forbidden;
    const corner_spaltung_liable = (p.umwg === 2n || p.umwg === 3n) &&
      ((p.anlagegesellschaft_asset_split && (p.operates_business_only_transferor || !c3)) || p.pension_obligation_claim);
    const corner_umwg_14_barred = c1 ? p.umwg_14_time_barred : p.umwg_14_barred_raw;
    const corner_prescr_barred = (p.enable_layer_b && c2) ? p.prescr_barred_strict_203 : p.prescription_time_barred;
    const corner_time_barred = corner_prescr_barred || corner_umwg_14_barred;
    const safe = corner_deal_valid && !corner_internal_violation && !corner_spaltung_liable && !corner_time_barred;
    return { safe, powerValid: corner_power_valid, dealValid: corner_deal_valid, spaltungLiable: corner_spaltung_liable };
  }

  function evalCorporateDeal2026(inp) {
    const txVal = maxB(0n, B(inp.transaction_value_cents));
    const apprThresh = maxB(0n, B(inp.approval_threshold_cents));
    const rk = normRepKind(inp.rep_kind);
    const badFaithEp = normEp(inp.counterparty_bad_faith_epistemic);
    const umwg = normUmwgKind(inp.umwg_kind);
    const yesBps = clampB(B(inp.vote_yes_bps), 0n, 10000n);
    const confBps = clampB(B(inp.conflicted_shares_bps), 0n, 10000n);
    const spaltUnitCents = maxB(0n, B(inp.spaltung_operating_unit_cents));
    const aroseDate = normDate(inp.claim_arose_year, inp.claim_arose_month, inp.claim_arose_day);
    const negEndDate = normDate(inp.neg_end_year, inp.neg_end_month, inp.neg_end_day);
    const actionDate = normDate(inp.action_year, inp.action_month, inp.action_day);
    const tolNeg203 = maxB(0n, B(inp.tolling_days_negotiation_203));
    const tolLit204 = maxB(0n, B(inp.litigation_tolling_days_204));
    const hmask = clampB(B(inp.holiday_mask), 0n, 255n);
    const asOf = maxB(0n, B(inp.as_of_ymd));
    const epMode = B(inp.epistemic_mode) === 1n ? 1n : 0n;
    const pre_mopeg_regime = asOf < 20240101n;

    const has_base_authority = (rk === 0n) || (rk === 1n && Boolean(inp.joint_co_signer_present)) ||
      (rk === 2n) || (rk === 3n && Boolean(inp.joint_co_signer_present));
    const prokura_49_2_real_estate_blocked = (rk === 2n || rk === 3n) && Boolean(inp.is_real_estate_deal);
    const bgb_181_blocked = Boolean(inp.self_dealing_181_present) && !Boolean(inp.self_dealing_181_exempted);
    const einheits_kg_170_blocked = Boolean(inp.einheits_kg_mode) && Boolean(inp.kommanditist_voted_approval) && pre_mopeg_regime;
    const internal_duty_forbidden = (txVal > apprThresh) && !Boolean(inp.has_internal_approval);
    const evidenz_abuse_strict = Boolean(inp.enable_layer_b) && internal_duty_forbidden && (badFaithEp === 3n);
    const external_power_valid = has_base_authority && !prokura_49_2_real_estate_blocked &&
      !bgb_181_blocked && !einheits_kg_170_blocked && !evidenz_abuse_strict;
    const valid_yet_forbidden_trap = external_power_valid && internal_duty_forbidden;

    const form_defect_15_3 = Boolean(inp.share_transfer_deal) && !Boolean(inp.notarial_deed_present);
    const side_letter_defect_15_4_139 = (Boolean(inp.share_transfer_deal) || umwg > 0n) && Boolean(inp.informal_earnout_side_letter);
    const effectiveYes = maxB(0n, yesBps - confBps);
    const effective_vote_denominator_bps = maxB(0n, 10000n - confBps);
    const effective_vote_bps = effective_vote_denominator_bps === 0n ? 0n : ediv(effectiveYes * 10000n, effective_vote_denominator_bps);
    const umwg_supermajority_failed = (umwg > 0n) && (effective_vote_bps < 7500n);
    const umwg_sonderrechte_failed = (umwg > 0n) && Boolean(inp.sonderrechte_impaired) && !Boolean(inp.sonderrechte_consented);
    const umwg_notarial_failed = (umwg > 0n) && !Boolean(inp.notarial_deed_present);
    const anlagegesellschaft_134_triggered = (umwg === 2n || umwg === 3n) && Boolean(inp.anlagegesellschaft_asset_split) && Boolean(inp.operates_business_only_transferor);
    const umwg_liability_years = (umwg !== 2n && umwg !== 3n) ? 0n : (inp.pension_obligation_claim ? 10n : 5n);
    const spaltung_liability_exposure_cents = (anlagegesellschaft_134_triggered || ((umwg === 2n || umwg === 3n) && Boolean(inp.pension_obligation_claim))) ? spaltUnitCents : 0n;
    const deal_valid_strict = external_power_valid && !form_defect_15_3 && !side_letter_defect_15_4_139 &&
      !umwg_notarial_failed && !umwg_supermajority_failed && !umwg_sonderrechte_failed;

    const [baseDate, expDate, ablaufhemmung_203_s2_active, validTollingStart] = computePrescriptionExpiry(inp);
    const actionDays = daysFromCivil(actionDate.year, actionDate.month, actionDate.day);
    const prescription_margin_days = daysFromCivil(expDate.year, expDate.month, expDate.day) - actionDays;
    const prescription_time_barred = prescription_margin_days < 0n;

    let expStrict203 = expDate;
    if (validTollingStart && tolNeg203 > 0n) {
      const tolledStrict = addDays(baseDate, minB(tolNeg203, 30n) + tolLit204);
      const ablaufStrict = addMonthsClamped(negEndDate, 3n);
      expStrict203 = daysFromCivil(ablaufStrict.year, ablaufStrict.month, ablaufStrict.day) >=
        daysFromCivil(tolledStrict.year, tolledStrict.month, tolledStrict.day) ? ablaufStrict : tolledStrict;
    }
    const prescr_barred_strict_203 = (daysFromCivil(expStrict203.year, expStrict203.month, expStrict203.day) - actionDays) < 0n;

    const umwg14Raw = addMonthsClamped(aroseDate, 1n);
    const umwg14Shifted = bgb193Shift(umwg14Raw, hmask);
    const umwg_14_raw_deadline_ymd = umwg > 0n ? toYmdInt(umwg14Raw) : 0n;
    const umwg_14_shifted_deadline_ymd = umwg > 0n ? toYmdInt(umwg14Shifted) : 0n;
    const umwg_14_bgb193_shift_days = umwg > 0n
      ? (daysFromCivil(umwg14Shifted.year, umwg14Shifted.month, umwg14Shifted.day) - daysFromCivil(umwg14Raw.year, umwg14Raw.month, umwg14Raw.day))
      : 0n;
    const umwg_14_margin_days = umwg > 0n ? (daysFromCivil(umwg14Shifted.year, umwg14Shifted.month, umwg14Shifted.day) - actionDays) : 0n;
    const umwg_14_time_barred = (umwg > 0n) && (umwg_14_margin_days < 0n);
    const umwg_14_barred_raw = (umwg > 0n) && ((daysFromCivil(umwg14Raw.year, umwg14Raw.month, umwg14Raw.day) - actionDays) < 0n);

    const p = {
      enable_layer_b: Boolean(inp.enable_layer_b),
      internal_duty_forbidden,
      bad_faith_ep: badFaithEp,
      ep_mode: epMode,
      has_base_authority,
      prokura_49_2_real_estate_blocked,
      bgb_181_blocked,
      einheits_kg_170_blocked,
      side_letter_defect_15_4_139,
      share_transfer_deal: Boolean(inp.share_transfer_deal),
      notarial_deed_present: Boolean(inp.notarial_deed_present),
      form_defect_15_3,
      umwg_notarial_failed,
      umwg_supermajority_failed,
      umwg_sonderrechte_failed,
      umwg,
      anlagegesellschaft_asset_split: Boolean(inp.anlagegesellschaft_asset_split),
      operates_business_only_transferor: Boolean(inp.operates_business_only_transferor),
      pension_obligation_claim: Boolean(inp.pension_obligation_claim),
      umwg_14_time_barred,
      umwg_14_barred_raw,
      prescr_barred_strict_203,
      prescription_time_barred,
    };

    const corners = [];
    let safe_corners_count = 0n, power_valid_corners_count = 0n, deal_valid_corners_count = 0n, spaltung_liable_corners_count = 0n;
    for (let m = 0; m < 32; m++) {
      const r = evalOneCornerC2(p, m);
      corners.push(r);
      if (r.safe) safe_corners_count++;
      if (r.powerValid) power_valid_corners_count++;
      if (r.dealValid) deal_valid_corners_count++;
      if (r.spaltungLiable) spaltung_liable_corners_count++;
    }
    return {
      has_base_authority, prokura_49_2_real_estate_blocked, bgb_181_blocked, einheits_kg_170_blocked,
      evidenz_abuse_strict, external_power_valid, internal_duty_forbidden, valid_yet_forbidden_trap,
      form_defect_15_3, side_letter_defect_15_4_139, effective_vote_bps, effective_vote_denominator_bps,
      umwg_supermajority_failed, umwg_sonderrechte_failed, umwg_notarial_failed,
      anlagegesellschaft_134_triggered, umwg_liability_years, spaltung_liability_exposure_cents,
      deal_valid_strict, pre_mopeg_regime,
      prescription_base_expiry_ymd: toYmdInt(baseDate),
      prescription_expiry_ymd: toYmdInt(expDate),
      prescription_margin_days, prescription_time_barred, ablaufhemmung_203_s2_active,
      umwg_14_raw_deadline_ymd, umwg_14_shifted_deadline_ymd, umwg_14_bgb193_shift_days,
      umwg_14_margin_days, umwg_14_time_barred,
      safe_corners_count, power_valid_corners_count, deal_valid_corners_count, spaltung_liable_corners_count,
      universally_safe_all_32_corners: safe_corners_count === 32n,
      corners,
    };
  }

  function patchInputC2(inp, m) {
    const out = Object.assign({}, inp);
    if (m & 1) out.notarial_deed_present = true;
    if (m & 2) {
      out.has_internal_approval = true;
      out.joint_co_signer_present = true;
      out.vote_yes_bps = 10000;
      out.sonderrechte_consented = true;
    }
    if (m & 4) out.informal_earnout_side_letter = false;
    if (m & 8) {
      out.self_dealing_181_exempted = true;
      out.pension_obligation_claim = false;
    }
    if (m & 16) {
      out.anlagegesellschaft_asset_split = false;
      out.operates_business_only_transferor = false;
    }
    return out;
  }
  function maskCostC2(m) {
    let c = 0n;
    if (m & 1) c += 400000n;
    if (m & 2) c += 250000n;
    if (m & 4) c += 150000n;
    if (m & 8) c += 600000n;
    if (m & 16) c += 900000n;
    return c;
  }
  function popcount5(m) {
    let p = 0n;
    for (let i = 0; i < 5; i++) if ((m >> i) & 1) p++;
    return p;
  }
  function synthesizeClauseRewriteC2(inp) {
    const base = evalCorporateDeal2026(inp);
    let best = null;
    for (let m = 0; m < 32; m++) {
      const ev = evalCorporateDeal2026(patchInputC2(inp, m));
      if (ev.safe_corners_count === 32n) {
        const cost = maskCostC2(m);
        const pop = popcount5(m);
        if (!best || cost < best.cost || (cost === best.cost && (pop < best.pop || (pop === best.pop && m < best.mask)))) {
          best = { mask: m, cost, pop, ev };
        }
      }
    }
    if (best) {
      return {
        found: true,
        action_mask: B(best.mask),
        total_cost_cents: best.cost,
        safe_corners_before: base.safe_corners_count,
        safe_corners_after: best.ev.safe_corners_count,
        invalid_or_liable_corners_after: 32n - best.ev.safe_corners_count,
        universally_safe_after: true,
      };
    }
    return {
      found: false,
      action_mask: 0n,
      total_cost_cents: 0n,
      safe_corners_before: base.safe_corners_count,
      safe_corners_after: base.safe_corners_count,
      invalid_or_liable_corners_after: 32n - base.safe_corners_count,
      universally_safe_after: base.safe_corners_count === 32n,
    };
  }

  // =========================================================================
  // Lab 3: evalErbStG2026 (Exact BigInt matching Lean ErbStG2026.lean)
  // =========================================================================
  function erbstgRoundDown100(x) {
    return x <= 0n ? 0n : ediv(x, 10000n) * 10000n;
  }
  function tarifBracket(net, stkl) {
    let r0, r1, r2, r3, r4, r5, r6;
    if (stkl <= 1n) [r0, r1, r2, r3, r4, r5, r6] = [7n, 11n, 15n, 19n, 23n, 27n, 30n];
    else if (stkl === 2n) [r0, r1, r2, r3, r4, r5, r6] = [15n, 20n, 25n, 30n, 35n, 40n, 43n];
    else [r0, r1, r2, r3, r4, r5, r6] = [30n, 30n, 30n, 30n, 50n, 50n, 50n];
    if (net <= 7500000n) return [r0, 0n, 0n, 0n];
    if (net <= 30000000n) return [r1, 7500000n, r0, 1n];
    if (net <= 60000000n) return [r2, 30000000n, r1, 1n];
    if (net <= 600000000n) return [r3, 60000000n, r2, 1n];
    if (net <= 1300000000n) return [r4, 600000000n, r3, 1n];
    if (net <= 2600000000n) return [r5, 1300000000n, r4, 1n];
    return [r6, 2600000000n, r5, 1n];
  }
  function erbstgTarifTax(net, stkl) {
    if (net <= 0n) return 0n;
    const [rate, bPrev, rPrev, hasPrev] = tarifBracket(net, stkl);
    const tRaw = nonnegDiv(net * rate, 100n);
    if (hasPrev === 0n) return tRaw;
    const tPrev = nonnegDiv(bPrev * rPrev, 100n);
    const capPct = rate <= 30n ? 50n : 75n;
    const tCapped = tPrev + nonnegDiv((net - bPrev) * capPct, 100n);
    return minB(tRaw, tCapped);
  }
  function erbstgPersonalExemption(stkl, kind) {
    if (stkl >= 2n) return 2000000n;
    if (kind === 0n) return 50000000n;
    if (kind === 1n) return 40000000n;
    if (kind === 2n) return 20000000n;
    if (kind === 3n) return 10000000n;
    return 2000000n;
  }
  function sec14Tariff(currEnrich, priorTotal, priorActualTax, exemption, tariffStkl) {
    const standaloneTaxable = erbstgRoundDown100(maxB(0n, currEnrich - exemption));
    const taxStandalone = erbstgTarifTax(standaloneTaxable, tariffStkl);
    if (priorTotal <= 0n) return [standaloneTaxable, taxStandalone];
    const combinedTaxable = erbstgRoundDown100(maxB(0n, currEnrich + priorTotal - exemption));
    const priorTaxable = erbstgRoundDown100(maxB(0n, priorTotal - exemption));
    const deductPrior = maxB(erbstgTarifTax(priorTaxable, tariffStkl), maxB(0n, priorActualTax));
    const taxAgg = maxB(0n, erbstgTarifTax(combinedTaxable, tariffStkl) - deductPrior);
    const cap50 = nonnegDiv(currEnrich * 50n, 100n);
    return [combinedTaxable, minB(maxB(taxAgg, taxStandalone), cap50)];
  }
  function evalErbStGBiz(inp, hzOk, vwOk) {
    const gw = maxB(0n, B(inp.gemeiner_wert_cents || 0));
    const vwOld = maxB(0n, B(inp.vw_1_to_4_non_young_cents || 0));
    const jVw = maxB(0n, B(inp.junges_vw_cents || 0));
    const jFm = maxB(0n, B(inp.junge_fm_cents || 0));
    const fmOld = maxB(0n, B(inp.finanzmittel_non_young_cents || 0));
    const av = maxB(0n, B(inp.altersvorsorge_cents || 0));
    const avS = maxB(0n, B(inp.altersvorsorge_schulden_cents || 0));
    const fmBase = fmOld + maxB(0n, av - minB(av, avS));
    const sch = maxB(0n, B(inp.schulden_cents || 0));
    const sch3 = maxB(0n, B(inp.schulden_3y_avg_cents || 0));
    const capSchulden = sch3 > 0n ? minB(sch, sch3) : sch;
    const netFm90 = (B(inp.ninety_pct_mode || 0) === 1n && hzOk) ? maxB(0n, fmBase - capSchulden) : fmBase;
    const num90 = vwOld + jVw + netFm90 + jFm;
    const fails90 = gw <= 0n ? true : (num90 * 100n >= gw * 90n);
    let beg = 0n, harmfulVw = 0n, option20Ok = false;
    if (gw <= 0n) {
      beg = 0n; harmfulVw = 0n; option20Ok = false;
    } else if (fails90) {
      beg = 0n; harmfulVw = gw; option20Ok = false;
    } else {
      const fmAfterDebt = maxB(0n, fmBase - capSchulden);
      const remSchulden = maxB(0n, capSchulden - fmBase);
      const fmAllowance = hzOk ? nonnegDiv(gw * 15n, 100n) : 0n;
      const excessFm = maxB(0n, fmAfterDebt - fmAllowance);
      const vwFor20 = vwOld + excessFm + jVw + jFm;
      option20Ok = vwFor20 * 100n <= gw * 20n;
      const vwOldGross = vwOld + excessFm;
      const denom6 = gw + remSchulden;
      const propDebt = (denom6 > 0n && remSchulden > 0n && vwOldGross > 0n) ? nonnegDiv(vwOldGross * remSchulden, denom6) : 0n;
      const netOldVw = maxB(0n, vwOldGross - propDebt);
      const netYoungVw = jVw + jFm;
      const netVwTotal = netOldVw + netYoungVw;
      const unschaedlichCap = nonnegDiv(maxB(0n, gw - netVwTotal) * 10n, 100n);
      const unschaedlichVw = minB(netOldVw, unschaedlichCap);
      harmfulVw = minB(gw, maxB(0n, netVwTotal - unschaedlichVw));
      beg = maxB(0n, gw - harmfulVw);
    }
    const effVorwegBps = (vwOk && beg > 0n) ? maxB(0n, minB(3000n, B(inp.vorweg_pct_bps || 0))) : 0n;
    const begAfterVorweg = beg - nonnegDiv(beg * effVorwegBps, 10000n);
    return { beg, begAfterVorweg, harmfulVw, fails90, option20Ok };
  }
  function evalErbStGCorner(inp, hzOk, vwOk) {
    const biz = evalErbStGBiz(inp, hzOk, vwOk);
    const gw = maxB(0n, B(inp.gemeiner_wert_cents || 0));
    const priorBeg = maxB(0n, B(inp.prior_10y_beg_cents || 0));
    const priorTotal = maxB(0n, B(inp.prior_10y_total_cents || 0));
    const priorTax = maxB(0n, B(inp.prior_10y_actual_tax_cents || 0));
    const nonBiz = maxB(0n, B(inp.non_business_net_cents || 0));
    const existingNonBeg = maxB(0n, B(inp.acquirer_existing_non_beg_cents || 0));
    const stkl = maxB(1n, minB(3n, B(inp.steuerklasse || 1)));
    const exemption = erbstgPersonalExemption(stkl, B(inp.personal_exemption_kind ?? 1));
    const totalBeg10y = biz.begAfterVorweg + priorBeg;
    const effectiveOption = Boolean(inp.optionsverschonung) && biz.option20Ok && !biz.fails90;
    const baseRateBps = effectiveOption ? 10000n : 8500n;
    const scen = B(inp.reform_scenario || 0);

    if (scen === 1n) {
      const rem5m = maxB(0n, 500000000n - priorBeg);
      const exemptBiz = minB(biz.beg, rem5m);
      const excessBiz = biz.beg - exemptBiz;
      const verschBps = biz.beg > 0n ? nonnegDiv(exemptBiz * 10000n, biz.beg) : 0n;
      const nonBizTotal = biz.harmfulVw + nonBiz;
      const taxableNonBiz = erbstgRoundDown100(maxB(0n, nonBizTotal - exemption));
      const unusedEx = maxB(0n, exemption - nonBizTotal);
      const taxableExcessBiz = erbstgRoundDown100(maxB(0n, excessBiz - unusedEx));
      const taxableErwerb = taxableNonBiz + taxableExcessBiz;
      const tarifTax = erbstgTarifTax(taxableNonBiz, stkl) + nonnegDiv(taxableExcessBiz * 30n, 100n);
      return {
        beg: biz.beg, begAfterVorweg: biz.begAfterVorweg, harmfulVw: biz.harmfulVw,
        verschonungBps: verschBps, abzug: 0n, taxableBeg: excessBiz, taxableErwerb,
        tarifTax, ent19a: 0n, erlass28a: 0n, finalTax: tarifTax,
        fails90: biz.fails90, option20Ok: biz.option20Ok,
      };
    }
    if (scen === 2n) {
      const totalCurr = gw + nonBiz;
      const taxableErwerb = erbstgRoundDown100(maxB(0n, totalCurr + priorTotal - exemption) - maxB(0n, priorTotal - exemption));
      const tarifTax = nonnegDiv(taxableErwerb * 10n, 100n);
      return {
        beg: biz.beg, begAfterVorweg: biz.begAfterVorweg, harmfulVw: biz.harmfulVw,
        verschonungBps: 0n, abzug: 0n, taxableBeg: biz.beg, taxableErwerb,
        tarifTax, ent19a: 0n, erlass28a: 0n, finalTax: tarifTax,
        fails90: biz.fails90, option20Ok: biz.option20Ok,
      };
    }
    if (scen === 3n) {
      const eligibleSlice = minB(biz.begAfterVorweg, maxB(0n, 2600000000n - priorBeg));
      const exemptAbs1 = nonnegDiv(eligibleSlice * baseRateBps, 10000n);
      const verschBps = biz.begAfterVorweg > 0n ? nonnegDiv(exemptAbs1 * 10000n, biz.begAfterVorweg) : 0n;
      let abzug = 0n;
      if (biz.begAfterVorweg > 0n && totalBeg10y <= 2600000000n) {
        const afterAbs1 = biz.begAfterVorweg - exemptAbs1;
        abzug = afterAbs1 <= 15000000n ? afterAbs1 : maxB(0n, 15000000n - nonnegDiv((afterAbs1 - 15000000n) * 50n, 100n));
      }
      const taxableBeg = maxB(0n, biz.begAfterVorweg - exemptAbs1 - abzug);
      const currEnrich = taxableBeg + biz.harmfulVw + nonBiz;
      const [taxableErwerb, tarifTax] = sec14Tariff(currEnrich, priorTotal, priorTax, exemption, stkl);
      let ent19a = 0n;
      if (stkl >= 2n && taxableBeg > 0n && currEnrich > 0n) {
        const [, taxStkl1] = sec14Tariff(currEnrich, priorTotal, priorTax, exemption, 1n);
        ent19a = maxB(0n, nonnegDiv(tarifTax * taxableBeg, currEnrich) - nonnegDiv(taxStkl1 * taxableBeg, currEnrich));
      }
      const finalTax = maxB(0n, tarifTax - ent19a);
      return {
        beg: biz.beg, begAfterVorweg: biz.begAfterVorweg, harmfulVw: biz.harmfulVw,
        verschonungBps: verschBps, abzug, taxableBeg, taxableErwerb,
        tarifTax, ent19a, erlass28a: 0n, finalTax,
        fails90: biz.fails90, option20Ok: biz.option20Ok,
      };
    }
    const active28a = totalBeg10y > 2600000000n && Boolean(inp.use_28a_erlass) && biz.begAfterVorweg > 0n;
    let verschBps = 0n, abzug = 0n, exemptAbs1 = 0n;
    if (biz.begAfterVorweg <= 0n || active28a) {
      verschBps = 0n; abzug = 0n; exemptAbs1 = 0n;
    } else if (totalBeg10y <= 2600000000n) {
      const ex1 = nonnegDiv(biz.begAfterVorweg * baseRateBps, 10000n);
      const after1 = biz.begAfterVorweg - ex1;
      abzug = after1 <= 15000000n ? after1 : maxB(0n, 15000000n - nonnegDiv((after1 - 15000000n) * 50n, 100n));
      verschBps = baseRateBps; exemptAbs1 = ex1;
    } else {
      const steps = nonnegDiv(totalBeg10y - 2600000000n, 75000000n);
      verschBps = (effectiveOption && totalBeg10y >= 9000000000n) ? 0n : maxB(0n, baseRateBps - steps * 100n);
      exemptAbs1 = nonnegDiv(biz.begAfterVorweg * verschBps, 10000n);
    }
    const taxableBeg = maxB(0n, biz.begAfterVorweg - exemptAbs1 - abzug);
    const currEnrich = taxableBeg + biz.harmfulVw + nonBiz;
    const [taxableErwerb, tarifTax] = sec14Tariff(currEnrich, priorTotal, priorTax, exemption, stkl);
    let ent19a = 0n;
    if (stkl >= 2n && taxableBeg > 0n && currEnrich > 0n) {
      const [, taxStkl1] = sec14Tariff(currEnrich, priorTotal, priorTax, exemption, 1n);
      ent19a = maxB(0n, nonnegDiv(tarifTax * taxableBeg, currEnrich) - nonnegDiv(taxStkl1 * taxableBeg, currEnrich));
    }
    const taxAfter19a = maxB(0n, tarifTax - ent19a);
    let erlass28a = 0n;
    if (active28a && currEnrich > 0n) {
      const taxOnBeg = nonnegDiv(taxAfter19a * taxableBeg, currEnrich);
      const avail50 = nonnegDiv((biz.harmfulVw + nonBiz + existingNonBeg) * 50n, 100n);
      erlass28a = taxOnBeg - minB(taxOnBeg, avail50);
    }
    const finalTax = maxB(0n, taxAfter19a - erlass28a);
    return {
      beg: biz.beg, begAfterVorweg: biz.begAfterVorweg, harmfulVw: biz.harmfulVw,
      verschonungBps: verschBps, abzug, taxableBeg, taxableErwerb,
      tarifTax, ent19a, erlass28a, finalTax,
      fails90: biz.fails90, option20Ok: biz.option20Ok,
    };
  }
  function evalErbStG2026(inp) {
    const hzK = B(inp.hauptzweck_kleene || 0);
    const vwK = B(inp.vorweg_practice_kleene || 0);
    const hzVals = hzK === 0n ? [true] : (hzK === 2n ? [false] : [false, true]);
    const vwVals = vwK === 0n ? [true] : (vwK === 2n ? [false] : [false, true]);
    const corners = [];
    for (const h of hzVals) for (const v of vwVals) corners.push(evalErbStGCorner(inp, h, v));
    const prim = evalErbStGCorner(inp, hzK !== 2n, vwK !== 2n);
    let taxLo = prim.finalTax, taxHi = prim.finalTax, begLo = prim.beg, begHi = prim.beg;
    for (const c of corners) {
      if (c.finalTax < taxLo) taxLo = c.finalTax;
      if (c.finalTax > taxHi) taxHi = c.finalTax;
      if (c.beg < begLo) begLo = c.beg;
      if (c.beg > begHi) begHi = c.beg;
    }
    const gw = maxB(0n, B(inp.gemeiner_wert_cents || 0));
    const nonBiz = maxB(0n, B(inp.non_business_net_cents || 0));
    const stkl = maxB(1n, minB(3n, B(inp.steuerklasse || 1)));
    const exemption = erbstgPersonalExemption(stkl, B(inp.personal_exemption_kind ?? 1));
    const [, privBench] = sec14Tariff(gw + nonBiz, maxB(0n, B(inp.prior_10y_total_cents || 0)), maxB(0n, B(inp.prior_10y_actual_tax_cents || 0)), exemption, stkl);
    const delta = privBench - prim.finalTax;
    return {
      beguenstigtes_vermoegen_cents: prim.beg,
      beg_after_vorweg_cents: prim.begAfterVorweg,
      harmful_vw_cents: prim.harmfulVw,
      verschonung_bps: prim.verschonungBps,
      abzugsbetrag_cents: prim.abzug,
      taxable_beg_cents: prim.taxableBeg,
      taxable_erwerb_cents: prim.taxableErwerb,
      tarif_tax_cents: prim.tarifTax,
      entlastung_19a_cents: prim.ent19a,
      erlass_28a_cents: prim.erlass28a,
      final_tax_cents: prim.finalTax,
      tax_low_cents: taxLo,
      tax_high_cents: taxHi,
      effective_tax_rate_bps: nonnegDiv(prim.finalTax * 10000n, gw + nonBiz),
      private_benchmark_tax_cents: privBench,
      tax_privilege_delta_cents: delta,
      fails_90_test: prim.fails90,
      option_20_ok: prim.option20Ok,
      penumbra_active: (taxLo !== taxHi) || (begLo !== begHi),
      art3_gg_privilege_witness: delta > 0n,
    };
  }

  window.NORMVM_ENGINES = {
    evalDirectorInsolvency2026,
    synthesizeSurvivalPlanC1,
    evalCorporateDeal2026,
    synthesizeClauseRewriteC2,
    evalErbStG2026,
  };

  // =========================================================================
  // Exact Formatters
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
    const Share = window.NORMVM_SHARE || {};
    window.NORMVM_STATE = window.NORMVM_STATE || {};
    window.NORMVM_HASH_HANDLERS = window.NORMVM_HASH_HANDLERS || {};

    const getTotals = () => F.totals || D.totals_summary || {};
    const getProgSum = () => F.progress_ledger?.summary || D.progress_summary || {};
    const getAtlas = () => window.NORMVM_PROGRESS_ATLAS || null;
    const getDataUrl = (file) => (typeof DATA_BASE !== "undefined" ? DATA_BASE : "data/") + file;

    function ensureProgressAtlas() {
      return loadChunk(localeChunkName("atlas_core", currentLang)).then((data) => {
        refreshSummaryCounters();
        return data;
      });
    }

    function ensureForensics() {
      return loadChunks([localeChunkName("atlas_core", currentLang), localeChunkName("progress", currentLang)]).then((data) => {
        refreshSummaryCounters();
        syncCoreIndices();
        return data;
      });
    }

    function ensureAllData() {
      return loadChunks([
        localeChunkName("atlas_core", currentLang),
        localeChunkName("progress", currentLang),
        "defects",
        "cliffs",
        "corpus",
        "jenga",
        "dna",
        "contrast",
      ]).then((data) => {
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
    desiredLocale = currentLang;

    const fmtLocN = (n) => Number(n || 0).toLocaleString(currentLang === "de" ? "de-DE" : "en-US");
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

    const I18N = {
      en: {
        skip_main: "Skip to main content",
        brand_sub: "Federal Law Audit",
        nav_prog: "Progress", nav_def: "Defects", nav_cliff: "Cliffs", nav_dil: "Dilemmas", nav_corp: "Corpus", nav_arch: "Architecture", nav_meth: "Methods", nav_about: "About",
        hero_kicker: "EMPIRICAL LEGAL METRICS & FORMAL VERIFICATION · PINNED XML CORPUS",
        hero_h1: "How Much of German Federal Law Can Be Formally Verified?",
        get idx_1() { return "Formalization Progress: Verified vs. Open Law"; },
        get idx_2() { return `Complete Ledger of ${dynDef().toLocaleString("en-US")} Defects, Relics & Collisions`; },
        idx_3: 'Step Discontinuities: <span class="nowrap">−€99.64</span> and <span class="nowrap">+€4,050,030</span> on <span class="nowrap">+€1</span>',
        idx_4: "Normative Collisions & Burden of Proof in Court",
        idx_5: "Seven Decades of Statutes, Decrees & § Dependencies",
        idx_6: "Architectural Contrast, Methods & EUPL-1.2 Verification",
        join_kicker: "Agent onboarding",
        join_copy_btn: "Copy Instruction",
        join_lb_link: "Leaderboard",
        lb_lbl: "CONTRIBUTOR LEDGER · VERIFIED WORK ONLY",
        lb_title: "Verified-Work Leaderboard (Zero Points for Empty PR Volume)",
        lb_sub: "Computed strictly from merged clusters, machine-checked Lean 4 theorems, cross-code bridges, and seat mirror checks under EUPL-1.2 (code) + CC-BY-4.0 (data) + DCO.",
        contrast_lbl: "ARCHITECTURAL CONTRAST · SIX FALSIFIABLE AXES",
        contrast_title: "What Makes NormVM Architecturally Different",
        contrast_lead: "Text-oriented statutory markup, deterministic tax-transfer calculators, and heuristic LLM wrappers each address real layers of computational law—yet NormVM’s whole-corpus audit of 6,153 German federal statutes (102,333 active norms) shows why reliable compliance engineering must unite structural XML provenance, checked integer arithmetic, defeasible deontic and institutional logic, procedural burden of proof, and principled judicial-discretion abstention under one machine-checked roof.",
        meth_sub_kicker: "LOCAL REPRODUCIBILITY · ZERO NETWORK",
        fig6_open_lbl: "REPRODUCIBILITY, EUPL-1.2 / CC-BY-4.0 GOVERNANCE & STANDALONE EXPLORERS",
        lic_1_k: "EUPL-1.2 Code & Attribution",
        lic_1_d: "All Lean 4 proofs, integer Rust evaluators, and CLI tools ship under EUPL-1.2 (openCode.de public-sector standard with mandatory attribution and SaaS reciprocity); datasets & essays ship under CC-BY-4.0.",
        lic_2_k: "Attestation & Provenance",
        lic_2_d: "Open certificate envelopes under schemas/ with cryptographic provenance and attribution notices in NOTICE + CITATION.cff for independent verification.",
        lic_3_k: "Developer Certificate",
        lic_3_d: "Contributions follow CONTRIBUTING.md via git commit -s under EUPL-1.2 (code) and CC-BY-4.0 (data) using public-domain official XML texts (§ 5 UrhG).",
        art1_kicker: "ARTICLE I · SCOPE & TRANSPARENCY",
        art1_h2: "Formalization Progress: What Is Actually Proved and What Remains Open",
        fig1_lbl: "FIGURE 1 · 3-LEVEL PROGRESS & OPEN QUEUE ATLAS",
        fig1_title: "Machine-Checked Core vs. Formalizable Frontier Across EU, Bund & 16 Länder",
        fig1_sub: "Live totals sync automatically from lean/NormVM/, clusters/*/*, and bounties/. Inspect Layer 1 vs. Layer 2 coverage above and explore all 9 domains, Book chapters, 16 states, EU acts & top open tasks below.",
        fig1_src: "Source: QuantLaw/gesetze-im-internet XML snapshot (commit 72ad895b8df3), pre-compiler v2 counts, and lean/NormVM/ + clusters/ theorems.",
        fig2_lbl: "FIGURE 2 · STATUTE-BY-STATUTE PROGRESS LEDGER",
        get fig2_title() { return `Verified Core Clauses (${dynVer()} Statutes) vs. Open Statutory Backlog (${dynOpen().toLocaleString("en-US")} Statutes)`; },
        fig2_sub: "Switch tabs to audit every verified federal provision, inspect the highest-impact open codes ranked by citation centrality, or search any of the 6,153 federal laws.",
        prog_tab_open: "High-Priority Open (Top 40)", prog_tab_all: "Search All 6,153 Statutes", prog_tab_eu: "EU Regulations Tracked",
        prog_search_lbl: "Filter statutes",
        prog_search_ph: "Search statute, title, or slug (ZPO, BGB, AI Act)…",
        prog_detail_init: "Select any row above to inspect its verified clause scope, open norm count, and XML provenance.",
        fig3_lbl: "FIGURE 3 · NATIONAL CORPUS TAPESTRY",
        fig3_title: "All 6,153 Federal Statutes Grouped by Enactment Decade (1871–2026)",
        fig3_sub: "Toggle between verified statutes vs. structural formalizability. Hover any vertical thread—or focus the canvas and use Arrow / PageUp / PageDown keys—to inspect the underlying federal law.",
        get tap_progress() { return `Verification Progress (${dynVer()} Proved Core)`; },
        tap_v2: "Structural Estimate (71.13% Frontier)", tap_v1: "Arithmetic Only (10.19% Ceiling)",
        art2_kicker: "ARTICLE II · COMPLETE EMPIRICAL AUDIT",
        get art2_h2() { return `Every Bug, Contradiction, and Statutory Relic Found (${dynDef().toLocaleString("en-US")} Entries)`; },
        fig4_lbl: "FIGURE 4 · AUDIT TAXONOMY BY VERIFICATION KIND",
        get fig4_title() { return `Distribution of All ${dynDef().toLocaleString("en-US")} Cataloged Findings Across Six Categories`; },
        fig4_sub: "Click or press Enter on any bar below (Arrow keys to navigate) to open its full searchable ledger in Figure 5.",
        get fig5_lbl() { return `FIGURE 5 · COMPLETE DEFECT & ANOMALY EXPLORER (${dynDef()}/${dynDef()})`; },
        fig5_title: "Inspect Every Broken Reference, Active D-Mark Clause, Expired Sunset & Proved Trap",
        get fig5_sub() { return `All ${dynDang().toLocaleString("en-US")} broken internal pointers, all ${dynDm().toLocaleString("en-US")} active DM clauses, ${dynZomb()} past-date rules, and ${dynGhost()} unreferenced acts are loaded in full—never capped at a top-10 sample.`; },
        def_tab_traps: "Proved Collisions & Cliffs (8)",
        get def_tab_dang() { return `Broken Citations (${dynDang()})`; },
        get def_tab_dm() { return `Active D-Mark Clauses (${dynDm()})`; },
        get def_tab_zomb() { return `Expired Sunsets (${dynZomb()})`; },
        get def_tab_ghost() { return `Ghost Statutes (${dynGhost()})`; },
        get def_tab_cyc() { return `Definitional Loops (${dynCyc()})`; },
        def_search_lbl: "Filter findings",
        def_search_ph: "Filter statute, §, or amount…",
        def_distinct: "Compact view (max 2 entries per statute on empty search)",
        def_detail_init: "Select any entry above to view the verbatim German statutory passage, SHA-256 hash prefix, and citation summary.",
        art3_kicker: "ARTICLE III · MARGINAL DISCONTINUITIES",
        art3_h2: "When One Extra Euro Costs €99.64 in Benefits—or €4,050,030 in Tax",
        fig6_lbl: "FIGURE 6 · EXACT-INTEGER STEP DISCONTINUITIES",
        fig6_title: "Three Formally Verified Statutory Cliffs (+€1 Family Welfare, +€1 Inheritance Tax, & Equity Hurdles)",
        fig6_sub: "Select a model below and test the +€1 boundary transition directly.",
        cliff_a: "A. Family Welfare (−€99.64)", cliff_b: "B. Inheritance Tax (+€4,050,030)", cliff_c: "C. VC Waterfall (−€2.20M)",
        cliff_pre: "Reset Pre-Cliff", cliff_plus1: "Nudge +€1 Across Cliff",
        art4_kicker: "ARTICLE IV · DEONTIC CONFLICTS & PROOF BURDENS",
        art4_h2: "When Two Statutes Simultaneously Command and Forbid the Same Payment",
        fig7_lbl: "FIGURE 7 · 32-WORLD INTERACTIVE COLLISION & SYNTHESIS LAB",
        fig7_title: "Corporate Insolvency Double Bind & Corporate M&A Power-Duty Traps",
        fig7_sub: "Switch between corporate insolvency (InsO × StGB × AO) and corporate M&A (GmbHG × UmwG × HGB × BGB) to test actions, state holidays, and safe cures.",
        dil_a: "A. Corporate Insolvency Dilemma (InsO § 15b × StGB § 266a)", dil_b: "B. Corporate M&A & Agency Traps (GmbHG § 37 × § 47(4) × UmwG)",
        l1_pay: "Pay Social Security", l1_withhold: "Withhold Payment", l1_safe: "Snap to Safe Minimum Action",
        l1_days_lbl: "Days Since Illiquidity", l1_liq_lbl: "Liquid Cash (vs. €100,000 due)",
        l1_state_lbl: "State Holiday Rules (BGB § 193)", l1_reg_lbl: "Legislative Regime", l1_ep_lbl: "Proof Burden Rule",
        l1_filed: "Filing Submitted (§ 15a InsO)", l1_disc: "§ 266a(6) Self-Disclosure", l1_admin: "Provisional Admin Consent (§ 15b(2) S. 3)",
        l2_p1: "Preset: § 37 Valid-Yet-Forbidden", l2_p2: "Preset: § 47(4) Stimmverbot", l2_safe: "Synthesize Minimum Deal Cure",
        l2_yes_lbl: "Yes-Votes Cast", l2_conf_lbl: "Conflicted Shares (§ 47(4))",
        jenga_mode_para: "Paragraph-by-Paragraph (§ Inside Law)",
        jenga_mode_laws: "All 6,153 Federal Laws",
        get fig9_title() {
          const g = dynGg();
          return `Grundgesetz Ring: ${g.untouched_count ?? 103} Unchanged 1949 Articles in Post-${String(g.xml_baseline_date || "1976-12-14").slice(0, 4)} XML (${g.inserted_post_1949_count ?? 54} Inserted Post-1949)`;
        },
        get fig9_sub() {
          const g = dynGg();
          return `Distinguishes 1949 original articles (${g.original_1949_active_count ?? 144} active, ${g.repealed_original_count ?? 1} repealed Art. 49) from ${g.inserted_post_1949_count ?? 54} post-1949 inserted articles against XML revision history since ${g.xml_baseline_date || "1976-12-14"}. Art. 1 and Art. 20 sit inside Art. 79 Abs. 3 GG.`;
        },
        fig10_lbl: "FIGURE 10 · STATUTORY CITATION JENGA (304,929 CITATIONS)",
        fig10_title: "Pull One Paragraph (§) Inside a Code — Or One Statute Across All 6,153 Federal Laws",
        fig10_sub: "Default view decomposes 10 flagship federal statutes §-by-§ into a 36-stone tower showing 1st-order shear and 2nd-order cascade inside the code. Toggle to view the full 6,153-law tower.",
        l2_rep_lbl: "Authority Kind", l2_umwg_lbl: "Transformation Kind", l2_mopeg_lbl: "MoPeG Regime",
        l2_app: "Internal Approval Present", l2_deed: "Notarial Deed (§ 15(3) GmbHG)", l2_side: "Informal Earn-Out Side Letter", l2_re: "Real Estate (§ 49(2) HGB)", l2_ekg: "Einheits-KG Mode",
        corners_lbl: "32 Doctrinal & Evidentiary Corners", share_proof_lbl: "Export proof card:", share_lbl: "Export chart card:", cliff_brief_btn: "Print Brief",
        art5_kicker: "ARTICLE V · LONG-RUN LEGISLATIVE STRUCTURE",
        art5_h2: "Seven Decades of Federal Lawmaking: Decrees, Dependencies & Readability",
        fig8_lbl: "FIGURE 8 · ENACTMENT ERAS & DECREE SHARE",
        fig8_title: "Surviving 2026 Federal Law by Government Era (Gesetz vs. Rechtsverordnung)",
        fig8_sub: "Click or press Enter on any horizontal bar (Arrow keys to navigate) to inspect the five largest surviving laws enacted during that era.",
        era_t1: "Statute Count (6,153)", era_t2: "Active Norms (102,333)", era_t3: "Word Count (20.5M)",
        fig9_lbl: "FIGURE 9 · CONSTITUTIONAL STABILITY (1949–2026)",
        gg_yr_lbl: "Year:",
        jenga_search_lbl: "Search § or statute",
        jenga_reset: "Rebuild Tower",
        fig11_lbl: "FIGURE 11 · READABILITY, DEFINITIONS & FEDERAL DIVERGENCE",
        fig11_title: "Why Older Codes Read Like Prose While Modern Tax Law Clusters Near 13+ Grade Complexity",
        fig11_sub: "Ranked Wiener Sachtextformel (WSTF) scores across eight core German codes, code complexity bars, conflicting statutory definitions, and 16-state variation.",
        corp_t_read: "Readability Ranking (WSTF)", corp_t_dna: "Norm Complexity DNA", corp_t_defs: "Conflicting Definitions", corp_t_states: "16 Bundesländer", corp_t_vocab: "Historical Terms (Telefax vs. AI)",
        st_hol: "2026 Feiertagsgesetze (BGB § 193)", st_grest: "2026 Real-Estate Transfer Tax (GrESt)",
        vocab_search_lbl: "Filter terms",
        art6_kicker: "ARTICLE VI · ARCHITECTURE, METHODS & OPEN VERIFICATION",
        art6_h2: "Why Controlled Bitemporal Verification Differs From Clause-Translation Pipelines",
        export_card_lbl: "Export archival summary card:", brief_btn: "2-Page Print Brief (PDF)",
        print_brief_btn: "Print Brief",
        rdg_title: "Mandatory Legal Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):",
        exp1_desc: "Offline WebAssembly evaluator for InsO § 15b, StGB § 266a, and 32-world cure synthesis.",
        exp2_desc: "Offline WebAssembly evaluator for corporate representation powers, UmwG § 125/134, and BGB § 199.",
        exp3_title: "All-Laws Coverage Treemap →",
        exp3_desc: "Interactive atlas across EU tracked laws, 6,153 federal statutes, and 16 Bundesländer.",
        exp4_desc: "Offline Kleene evaluator for § 10 SGB II × § 15 BEEG parental-leave collision & § 35a VwVfG cure.",
        l1_ep_opt_strict: "Non Liquet (ZPO · Strict Burden)",
        l1_ep_opt_advisory: "Advisory Mode",
        jenga_search_ph: "Find § or law (e.g. § 281, BGB)…",
        phrase_search_ph: "Search indexed terms (Telefax, Telegramm, KI, Fräulein)…",
        aria_nav_primary: "Primary",
        aria_lang_switch: "Language",
        aria_hero_ledger: "Verification Ledger Summary",
        aria_live_ticker: "Live Verification Ticker",
        aria_join_box: "Automated Agent Onboarding",
        aria_chapter_index: "Contents",
        aria_dual_progress: "Dual-Layer Progress Summary",
        aria_progress_svg: "Three-Level Formalization Progress",
        aria_lb_table: "Verified-Work Leaderboard table",
        aria_prog_table: "Statute-by-statute progress ledger table",
        aria_tapestry_canvas: "6,153-Statute National Tapestry",
        aria_defect_svg: "Summary of All 990 Findings",
        aria_defect_table: "Defect and anomaly ledger table",
        aria_cliff_svg: "Exact Step Discontinuity Chart",
        aria_dilemma_svg: "Insolvency Double-Bind Decision Diagram",
        aria_era_svg: "Surviving Federal Laws by Chancellor Era",
        aria_gg_svg: "Grundgesetz Amendment Ring",
        aria_jenga_canvas: "Interactive Paragraph and Statute Dependency Jenga Tower",
        aria_readability_svg: "Ranked Wiener Sachtextformel Scores",
        aria_phrase_svg: "Phrase Occurrence by Enactment Decade",
        aria_contrast_table: "Architectural contrast table",
        aria_repro_code: "Local reproducibility verification commands",
        share_modal_aria: "Export Archival Summary Card",
        share_modal_title: "Export Summary Card",
        modal_close: "Close",
        share_fmt_landscape: "Article Card (1200×630)",
        share_fmt_story: "Portrait Card (1080×1920)",
        share_open_brief: "2-Page Print Brief",
        share_preview_alt: "Exported editorial summary card",
        share_copy_url: "Copy Link",
        share_download_png: "Download PNG ↓",
        about_modal_aria: "About NormVM",
        about_modal_title: "NormVM — Open Statutory Verification (EUPL-1.2 & CC-BY-4.0)",
        about_modal_body: "NormVM narrows its claims to machine-checkable structures—deadlines, tax cliffs, agency powers, insolvency obligations, and civil burden-of-proof rules—while keeping 28.87% of norms explicitly tagged out of scope. Code ships under EUPL-1.2 (EU/German public-sector standard with mandatory attribution and SaaS reciprocity) and datasets/showcase ship under CC-BY-4.0 + DCO.",
        lightbox_title: "Chart View",
        lightbox_close: "Close Fullscreen (Esc)",
      },
      de: {
        skip_main: "Zum Hauptinhalt springen",
        brand_sub: "Bundesrechtsanalyse",
        nav_prog: "Fortschritt", nav_def: "Befunde", nav_cliff: "Schwellen", nav_dil: "Kollisionen", nav_corp: "Korpus", nav_arch: "Architektur", nav_meth: "Methodik", nav_about: "Über",
        hero_kicker: "EMPIRISCHE RECHTSANALYSE & FORMALE VERIFIKATION · HASH-VERANKERTER XML-BESTAND",
        hero_h1: "Wie viel vom deutschen Bundesrecht lässt sich formal verifizieren?",
        idx_1: "Stand der Formalisierung: Bewiesener Kern vs. Offener Bestand",
        get idx_2() { return `Vollständiges Register aller ${dynDef().toLocaleString("de-DE")} Befunde und Altlasten`; },
        idx_3: 'Belastungssprünge: <span class="nowrap">−99,64\u00A0€</span> netto und <span class="nowrap">+4.050.030\u00A0€</span> Steuer bei <span class="nowrap">+1\u00A0€</span>',
        idx_4: "Pflichtenkollisionen & Darlegungs- und Beweislast im Prozess",
        idx_5: "Sieben Jahrzehnte Bundesrecht, Zitationsnetz & Lesbarkeit",
        idx_6: "Architekturvergleich, Methodik & offene Prüfung (EUPL-1.2)",
        join_kicker: "KI-Agent-Einstieg",
        join_copy_btn: "Zeile kopieren",
        join_lb_link: "Rangliste",
        lb_lbl: "RANGLISTE · VERIFIZIERTE BEITRÄGE",
        lb_title: "Wertung ausschließlich nach verifizierten Artefakten",
        lb_sub: "Berechnet aus gemergten Clustern, geprüften Normblöcken und öffentlichen Lean-4-Theoremen unter EUPL-1.2 (Code) + CC-BY-4.0 (Daten) + DCO.",
        contrast_lbl: "ARCHITEKTURVERGLEICH · SECHS PRÜFBARE ACHSEN",
        contrast_title: "Was NormVM architektonisch unterscheidet",
        contrast_lead: "Text- und verweisorientierte Gesetzesformalisierungen, deterministische Tarif- und Fristenrechner sowie heuristische Sprachmodelle leisten jeweils wertvolle Vorarbeit für eigene Teilbereiche. Die empirische Vermessung aller 6.153 deutschen Bundesgesetze (102.333 aktive Normen) zeigt jedoch, warum belastbare Normprüfung alle Ebenen verbinden muss: kryptographisch verankerte Textprovenienz, gleitkommafreie Ganzzahlarithmetik, durchbrechbare deontische Regel-Ausnahme-Logik, objektive Beweislast und die methodisch gebotene Ausklammerung richterlicher Abwägung.",
        meth_sub_kicker: "LOKALE PRÜFUNG & REPRODUZIERBARKEIT",
        art1_kicker: "TEIL I · REICHWEITE & EHRLICHE BILANZ",
        art1_h2: "Stand der Formalisierung: Was maschinell bewiesen ist — und was offen bleibt",
        fig1_lbl: "ABBILDUNG 1 · FORTSCHRITTSATLAS & OFFENE AUFGABEN",
        fig1_title: "Geprüfter Beweiskern vs. Formalisierungshorizont über EU, Bund & Länder",
        fig1_sub: "Die Kennzahlen synchronisieren sich direkt aus lean/NormVM/, clusters/*/* und bounties/. Oben der zweischichtige Gesamtausbau, darunter 9 Rechtsgebiete, 16 Bundesländer, EU-Verordnungen und offene Prüfaufgaben.",
        fig1_src: "Quelle: QuantLaw/gesetze-im-internet XML-Stand (Commit 72ad895b8df3), Rechtsbereichs-Vorkompilierung, sowie lean/NormVM/ und clusters/.",
        fig2_lbl: "ABBILDUNG 2 · FORTSCHRITTSREGISTER NACH EINZELGESETZEN",
        get fig2_title() { return `Geprüfter Kern (${dynVer()} Gesetze) im Verhältnis zum offenen Bestand (${dynOpen().toLocaleString("de-DE")} Gesetze)`; },
        fig2_sub: "Prüfen Sie bewiesene Vorschriften im Wortlaut, sichten Sie priorisierte offene Kodifikationen nach Zitationszentralität oder durchsuchen Sie alle 6.153 Rechtsakte.",
        prog_tab_open: "Priorisierte offene Gesetze (Top 40)", prog_tab_all: "Alle 6.153 Gesetze durchsuchen", prog_tab_eu: "EU-Verordnungen",
        prog_search_lbl: "Gesetze filtern",
        prog_search_ph: "Gesetz oder Kurztitel suchen (ZPO, BGB, AI Act)…",
        prog_detail_init: "Wählen Sie eine Zeile, um geprüften Normumfang, offene Vorschriften und Prüfsummen einzusehen.",
        fig3_lbl: "ABBILDUNG 3 · KORPUS-GESAMTBILD",
        fig3_title: "Alle 6.153 Bundesgesetze nach Ausfertigungsjahrzehnt (1871–2026)",
        fig3_sub: "Wechseln Sie zwischen aktuellem Beweisstand und strukturellem Formalisierungspotenzial. Mauszeiger oder Tastaturfokus (Pfeiltasten / Bild↑ / Bild↓) öffnen den jeweiligen Rechtsakt.",
        get tap_progress() { return `Beweisstand (${dynVer()} Kerngesetze)`; },
        tap_v2: "Strukturhorizont (71,13\u00A0%)", tap_v1: "Nur Arithmetik (10,19\u00A0%)",
        art2_kicker: "TEIL II · SYSTEMATISCHE BESTANDSBEREINIGUNG",
        get art2_h2() { return `Alle ${dynDef().toLocaleString("de-DE")} dokumentierten Verweisfehler, Altlasten und Kollisionen`; },
        get fig4_lbl() { return `ABBILDUNG 4 · SYSTEMATIK ALLER ${dynDef().toLocaleString("de-DE")} BEFUNDE`; },
        fig4_title: "Verteilung aller dokumentierten Normfehler, Altlasten und Kollisionen",
        fig4_sub: "Klicken Sie auf einen Balken oder drücken Sie Enter (Pfeiltasten zur Navigation), um das zugehörige Vollregister in Abbildung 5 zu öffnen.",
        get fig5_lbl() { return `ABBILDUNG 5 · VOLLSTÄNDIGES DEFEKTREGISTER (${dynDef()} VON ${dynDef()})`; },
        get fig5_title() { return `Alle ${dynDang()} Verweisfehler, ${dynDm()} D-Mark-Reste, ${dynZomb()} Fristabläufe & 8 bewiesene Fallen`; },
        get fig5_sub() { return `Sämtliche ${dynDang()} defekten Verweise, ${dynDm()} DM-Beträge, ${dynZomb()} Stichtagsklauseln und ${dynGhost()} unreferenzierten Rechtsakte sind vollständig hinterlegt.`; },
        def_tab_traps: "Bewiesene Kollisionen (8)",
        get def_tab_dang() { return `Defekte Verweise (${dynDang()})`; },
        get def_tab_dm() { return `Aktive D-Mark-Klauseln (${dynDm()})`; },
        get def_tab_zomb() { return `Abgelaufene Stichtage (${dynZomb()})`; },
        get def_tab_ghost() { return `Isolierte Gesetze (${dynGhost()})`; },
        get def_tab_cyc() { return `Zirkelschlüsse (${dynCyc()})`; },
        def_search_lbl: "Befunde filtern",
        def_search_ph: "Gesetz, § oder Betrag filtern…",
        def_distinct: "Kompaktansicht (max. 2 Treffer je Gesetz ohne Suchbegriff)",
        def_detail_init: "Wählen Sie einen Eintrag aus, um wörtlichen Normtext und SHA-256-Prüfsumme einzublenden.",
        art3_kicker: "TEIL III · GRENZBELASTUNGS-SPRÜNGE",
        art3_h2: "Wenn ein einzelner Euro 99,64\u00A0€ Nettoeinkommen kostet — oder 4.050.030\u00A0€ Erbschaftsteuer auslöst",
        fig6_lbl: "ABBILDUNG 6 · GANZZAHLEXAKTE SCHWELLENWERTE",
        fig6_title: "Drei formal bewiesene Kipppunkte (Familientransfer, Erbschaftsteuer, Beteiligungserlöse)",
        fig6_sub: "Wählen Sie ein Modell und prüfen Sie den unmittelbaren +1-€-Übergang an der Bemessungsgrenze.",
        cliff_a: "A. Familientransfer (−99,64\u00A0€)", cliff_b: "B. Erbschaftsteuer (+4.050.030\u00A0€)", cliff_c: "C. Beteiligungswasserfall (−2,20\u00A0Mio.\u00A0€)",
        cliff_pre: "Vor die Grenze setzen", cliff_plus1: "+1\u00A0€ über die Grenze",
        art4_kicker: "TEIL IV · PFLICHTENKOLLISIONEN & BEWEISLAST",
        art4_h2: "Wenn zwei Bundesgesetze dieselbe Zahlung gleichzeitig gebieten und verbieten",
        fig7_lbl: "ABBILDUNG 7 · 32-KONSTELLATIONEN-KOLLISIONSRECHNER",
        fig7_title: "Pflichtenkollision des Geschäftsführers & gesellschaftsrechtliche Vertretungsmacht",
        fig7_sub: "Wechseln Sie zwischen Insolvenzhaftung (§ 15b InsO × § 266a StGB × § 69 AO) und M&A-/Vertretungsrecht (§ 37 GmbHG × § 47 Abs. 4 GmbHG × UmwG).",
        dil_a: "A. Insolvenz-Pflichtenkollision (§ 15b InsO × § 266a StGB)", dil_b: "B. Gesellschaftsrecht & Umwandlung (§§ 37, 47 Abs. 4 GmbHG × UmwG)",
        l1_pay: "Sozialabgaben abführen", l1_withhold: "Zahlung zurückhalten", l1_safe: "Sicherheitsminimum berechnen",
        l1_days_lbl: "Tage seit Zahlungsunfähigkeit", l1_liq_lbl: "Liquide Mittel (ggü. 100.000\u00A0€ fällig)",
        l1_state_lbl: "Landesfeiertagsrecht (§ 193 BGB)", l1_reg_lbl: "Gesetzesstand", l1_ep_lbl: "Beweislast-Regel",
        l1_filed: "Insolvenzantrag gestellt (§ 15a InsO)", l1_disc: "Selbstanzeige (§ 266a Abs. 6 StGB)", l1_admin: "Zustimmung vorl. Verwalter (§ 15b Abs. 2 S. 3 InsO)",
        l2_p1: "Beispiel: § 37 GmbHG Außen-/Innenverhältnis", l2_p2: "Beispiel: § 47 Abs. 4 GmbHG Stimmverbot", l2_safe: "Minimale Absicherung berechnen",
        l2_yes_lbl: "Ja-Stimmen", l2_conf_lbl: "Stimmverbot (§ 47 Abs. 4 GmbHG)",
        l2_rep_lbl: "Vertretungsmacht", l2_umwg_lbl: "Umwandlung (UmwG)", l2_mopeg_lbl: "MoPeG-Stichtag",
        l2_app: "Gesellschafterbeschluss liegt vor", l2_deed: "Notarielle Beurkundung (§ 15 Abs. 3 GmbHG)", l2_side: "Unbeurkundete Nebenabrede (Side-Letter)", l2_re: "Grundstücksgeschäft (§ 49 Abs. 2 HGB)", l2_ekg: "Einheits-KG",
        corners_lbl: "32 Auslegungs- und Beweislast-Konstellationen", share_proof_lbl: "Nachweiskarte exportieren:", share_lbl: "Grafik exportieren:", cliff_brief_btn: "Druckbericht",
        art5_kicker: "TEIL V · HISTORISCHE STRUKTUR DES BUNDESRECHTS",
        art5_h2: "Sieben Jahrzehnte Gesetzgebung: Verordnungsanteil, Zitationsnetz & Verständlichkeit",
        fig8_lbl: "ABBILDUNG 8 · BUNDESREGIERUNGEN IM ZEITVERGLEICH",
        fig8_title: "Geltender Normbestand 2026 nach Wahlperioden (Parlamentsgesetz vs. Rechtsverordnung)",
        fig8_sub: "Klicken Sie auf eine Ära oder drücken Sie Enter (Pfeiltasten zur Navigation), um die fünf umfangreichsten fortgeltenden Rechtsakte jener Legislatur anzuzeigen.",
        era_t1: "Gesetzesanzahl (6.153)", era_t2: "Aktive Normen (102.333)", era_t3: "Wortumfang (20,5 Mio.)",
        fig9_lbl: "ABBILDUNG 9 · VERFASSUNGSSTABILITÄT SEIT 1949",
        get fig9_title() {
          const g = dynGg();
          return `Änderungsring des Grundgesetzes: ${g.untouched_count ?? 103} seit dem XML-Stand ${String(g.xml_baseline_date || "1976-12-14").slice(0, 4)} unveränderte Artikel (${g.inserted_post_1949_count ?? 54} später eingefügt)`;
        },
        get fig9_sub() {
          const g = dynGg();
          return `Trennt die Ursprungsartikel von 1949 (${g.original_1949_active_count ?? 144} geltend, Art. 49 aufgehoben) von ${g.inserted_post_1949_count ?? 54} später eingefügten Artikeln entlang der XML-Änderungen ab ${g.xml_baseline_date || "1976-12-14"}. Art. 1 und Art. 20 unterstehen Art. 79 Abs. 3 GG.`;
        },
        gg_yr_lbl: "Jahr:",
        jenga_mode_para: "Paragraphen-Weise (§ im Kodex)",
        jenga_mode_laws: "Alle 6.153 Bundesgesetze",
        fig10_lbl: "ABBILDUNG 10 · PARAGRAPHEN- UND GESETZES-JENGA (304.929 VERWEISE)",
        fig10_title: "Einen einzelnen Paragraphen (§) ziehen — oder ein ganzes Bundesgesetz",
        fig10_sub: "Die Standardansicht zerlegt zehn Leitkodifikationen (BGB, StGB, EStG, AO, InsO, GmbHG, SGB II, VwVfG, ZPO, GG) in 36 Paragraphen-Steine und macht direkte wie mittelbare Zitationskaskaden sichtbar.",
        jenga_search_lbl: "§ oder Gesetz suchen",
        jenga_reset: "Turm aufbauen",
        fig11_lbl: "ABBILDUNG 11 · VERSTÄNDLICHKEIT, LEGALDEFINITIONEN & FÖDERALISMUS",
        fig11_title: "Warum das BGB von 1900 verständlicher bleibt als modernes Steuerrecht",
        fig11_sub: "Rangliste der Wiener Sachtextformel (WSTF) über acht Kernkodifikationen, Komplexitätsstreifen, widersprüchliche Legaldefinitionen und Landesabweichungen.",
        corp_t_read: "Lesbarkeits-Rangliste (WSTF)", corp_t_dna: "Normkomplexität", corp_t_defs: "Widersprüchliche Definitionen", corp_t_states: "16 Bundesländer", corp_t_vocab: "Historisches Vokabular",
        st_hol: "Landesfeiertagsgesetze 2026 (§ 193 BGB)", st_grest: "Grunderwerbsteuer 2026",
        vocab_search_lbl: "Begriffe filtern",
        art6_kicker: "TEIL VI · ARCHITEKTUR, METHODIK & EUPL-1.2",
        art6_h2: "Warum kontrollierte bitemporale Verifikation sich von einfacher Klauselübersetzung unterscheidet",
        fig6_open_lbl: "REPRODUZIERBARKEIT, EUPL-1.2-/CC-BY-4.0-LIZENZ & EINZELRECHNER",
        lic_1_k: "EUPL-1.2 & Namensnennung", lic_1_d: "Sämtliche Lean-4-Beweise, Rust-Module und CLI-Werkzeuge stehen unter EUPL-1.2 (openCode.de-Standard mit Pflichtnennung und SaaS-Reziprozität); Datensätze unter CC-BY-4.0.",
        lic_2_k: "Nachweisformat & Herkunft", lic_2_d: "Offene Nachweisumschläge unter schemas/ mit kryptografischer Herkunftskennung sowie Pflichtangaben in NOTICE und CITATION.cff.",
        lic_3_k: "Beiträge ohne CLA-Hürde", lic_3_d: "Beiträge erfolgen nach CONTRIBUTING.md mit git commit -s unter EUPL-1.2 (Code) und CC-BY-4.0 (Daten) auf Grundlage gemeinfreier Amtserlasse (§ 5 UrhG).",
        export_card_lbl: "Zusammenfassung exportieren:", brief_btn: "2-Seiten-Druckbericht (PDF)",
        print_brief_btn: "Druckbericht",
        rdg_title: "Pflichthinweis (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):",
        exp1_desc: "Offline-WebAssembly-Rechner zu § 15b InsO, § 266a StGB und 32-Konstellationen-Prüfung.",
        exp2_desc: "Offline-WebAssembly-Rechner zu Vertretungsmacht, §§ 125, 134 UmwG und Verjährung (§ 199 BGB).",
        exp3_title: "Gesamt-Treemap aller Rechtsakte →",
        exp3_desc: "Interaktive Kachelkarte zu EU-Recht, 6.153 Bundesgesetzen und 16 Landesrechten.",
        exp4_desc: "Offline-Prüfrechner zur Kollision § 10 SGB II × § 15 BEEG Elternzeit & § 35a VwVfG-Heilung.",
        l1_ep_opt_strict: "Non Liquet (ZPO · Strenge Beweislast)",
        l1_ep_opt_advisory: "Hinweismodus",
        jenga_search_ph: "§ oder Gesetz (z. B. § 281, BGB)…",
        phrase_search_ph: "Begriff filtern (Telefax, Telegramm, KI, Fräulein)…",
        aria_nav_primary: "Hauptnavigation",
        aria_lang_switch: "Sprache",
        aria_hero_ledger: "Übersicht des Verifikationsregisters",
        aria_live_ticker: "Live-Beweis-Ticker",
        aria_join_box: "Einstieg für KI-Agenten",
        aria_chapter_index: "Inhaltsverzeichnis",
        aria_dual_progress: "Zweischichtige Fortschrittsübersicht",
        aria_progress_svg: "Dreistufiger Formalisierungsfortschritt",
        aria_lb_table: "Rangliste verifizierter Beiträge",
        aria_prog_table: "Fortschrittstabelle nach Einzelgesetzen",
        aria_tapestry_canvas: "Gesamtbild aller 6.153 Bundesgesetze",
        aria_defect_svg: "Übersicht aller 990 Befunde",
        aria_defect_table: "Tabelle aller dokumentierten Befunde und Anomalien",
        aria_cliff_svg: "Diagramm der exakten Schwellenwertsprünge",
        aria_dilemma_svg: "Entscheidungsdiagramm zur Insolvenz-Pflichtenkollision",
        aria_era_svg: "Fortgeltende Bundesgesetze nach Kanzler-Ära",
        aria_gg_svg: "Änderungsring des Grundgesetzes",
        aria_jenga_canvas: "Interaktiver Paragraphen- und Gesetzes-Jenga-Turm",
        aria_readability_svg: "Rangliste der Wiener-Sachtextformel-Werte",
        aria_phrase_svg: "Begriffshäufigkeit nach Ausfertigungsjahrzehnt",
        aria_contrast_table: "Architekturvergleichstabelle",
        aria_repro_code: "Befehle zur lokalen Reproduzierbarkeit",
        share_modal_aria: "Übersichtskarte exportieren",
        share_modal_title: "Karte exportieren",
        modal_close: "Schließen",
        share_fmt_landscape: "Beitrag (1200×630)",
        share_fmt_story: "Hochformat (1080×1920)",
        share_open_brief: "2-Seiten-Druckbericht",
        share_preview_alt: "Exportierte Übersichtskarte",
        share_copy_url: "Link kopieren",
        share_download_png: "PNG laden ↓",
        about_modal_aria: "Über NormVM",
        about_modal_title: "NormVM — Offene Gesetzesverifikation (EUPL-1.2 & CC-BY-4.0)",
        about_modal_body: "NormVM beschränkt sich bewusst auf formal fassbare Strukturen — Fristen, Tarifsprünge, Vertretungsmacht, Insolvenzpflichten und Beweislast — und markiert 28,87\u00A0% der Normen ausdrücklich als nicht formalisierbar. Quellcode steht unter EUPL-1.2 (EU-/Verwaltungsstandard mit Pflichtnennung und SaaS-Reziprozität), Datensätze und Beiträge unter CC-BY-4.0 + DCO.",
        lightbox_title: "Diagrammansicht",
        lightbox_close: "Vollbild schließen (Esc)",
      },
    };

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

    // Theme Handling (Default Warm Paper, Toggle Charcoal Dark)
    const themeBtn = document.getElementById("themeToggleBtn");
    const prefersReduced = () => Boolean(window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches);
    const hydratedActs = new Set();
    let drawTapestryFn = null, drawJengaFn = null, updateGgPlayBtn = null;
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

    function isNarrowChart(el) {
      let w = 0;
      if (el) {
        w = el.getBoundingClientRect().width;
        if (!w && el.parentElement) w = el.parentElement.getBoundingClientRect().width;
        if (!w) {
          const stage = el.closest(".figure-stage, #chartLightboxBody, main");
          if (stage) w = stage.getBoundingClientRect().width;
        }
      }
      return (w > 0 ? w : window.innerWidth) < 640;
    }

    function wrapSvgLines(text, maxChars) {
      const words = String(text || "").split(/\s+/).filter(Boolean);
      const lines = [];
      let cur = "";
      for (let i = 0; i < words.length; i++) {
        const w = words[i];
        if (!cur) {
          cur = w;
        } else if (cur.length + 1 + w.length <= maxChars) {
          cur += " " + w;
        } else {
          lines.push(cur);
          cur = w;
        }
      }
      if (cur) lines.push(cur);
      return lines.length ? lines : [""];
    }

    function scheduleResizeRedraw() {
      if (resizeRafId) return;
      resizeRafId = requestAnimationFrame(() => {
        resizeRafId = 0;
        redrawDynamicCanvases();
      });
    }

    function redrawDynamicCanvases() {
      cancelPendingResizeRedraw();
      if (F) {
        const tapEl = (hydrated.ledgerTapestry || hydratedActs.has("progress")) && drawTapestryFn ? document.getElementById("tapestryCanvas") : null;
        const jengaEl = (hydrated.jenga || hydratedActs.has("corpus")) && drawJengaFn ? document.getElementById("jengaCanvas") : null;
        // Separate layout reads from DOM/canvas writes
        const tapW = tapEl ? tapEl.getBoundingClientRect().width : 0;
        const jengaW = jengaEl ? jengaEl.getBoundingClientRect().width : 0;
        if (tapEl) drawTapestryFn(tapW);
        if (jengaEl) drawJengaFn(jengaW);
        window.NORMVM_PROGRESS_EXPLORER?.redraw?.();
      }
      if (hydrated.progressAtlas) renderProgressStackedSvg();
      if (hydrated.defects && F) renderDefectSummarySvg();
      if (hydrated.cliffs && (cliffTab === "erbstg" || F)) renderCliffSection();
      if (hydrated.dilemmas) renderLab1();
      if (hydrated.corpusCore && F) {
        renderEraChart();
        renderGgRing();
        renderVocabPanel();
      }
      if (hydrated.dna && F) renderReadabilityLollipop();
    }

    function updateThemeBtnLabel() {
      if (!themeBtn) return;
      const isDark = document.documentElement.getAttribute("data-theme") === "dark";
      window.NORMVM_A11Y?.syncThemeToggle?.(themeBtn, isDark, isDe());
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

    let A = getAtlas();
    let pyr = {};
    let bPyr = {};
    let euPyr = {};
    let lPyr = {};
    let progSum = {};
    let ft = {};
    let vStat = Number(D.verified_core_count ?? 33);
    let totStat = 6153;
    let oStat = 6120;
    let provTot = 187;
    let formTot = 72792;
    let formOpen = 72605;
    let thmTot = Number(D.lean?.public_statements || 597);
    let euList = [];
    let euVer = 6;
    let euTot = 6;
    let euOpen = 0;

    let coreIndicesSynced = false;
    let atlasIndicesSynced = false;
    let graphIndicesSynced = false;
    let allVerifiedStatutes = [];
    const verifiedSlugSet = new Set();
    let verifiedBySlug = {};
    let openPriorityBySlug = new Map();
    let fullStatRows = [];
    let titleLookup = {};
    const statIdxBySlug = new Map();
    const statIdxByJurabkLower = new Map();
    let verifiedSearchIdx = [];
    let openPrioritySearchIdx = [];
    let allEuRows = [];
    let euTrackedSearchIdx = [];
    (D.statutes || []).forEach((s) => { titleLookup[s.slug] = s.title || s.jurabk; });

    function syncVerifiedStatutes() {
      A = getAtlas();
      const atlasVerifiedRows = (A?.domains || []).flatMap((d) =>
        (d.verified_statutes || []).map((x) => ({
          ...x,
          abstained_norms: x.abstained_norms ?? Math.max(0, Number(x.active_norms || 0) - Number(x.formalizable_norms || 0)),
        }))
      );
      allVerifiedStatutes = atlasVerifiedRows.length
        ? atlasVerifiedRows
        : (F.progress_ledger?.verified_statutes || []);
      verifiedSlugSet.clear();
      verifiedBySlug = {};
      allVerifiedStatutes.forEach((x) => {
        verifiedSlugSet.add(x.slug);
        verifiedBySlug[x.slug] = x;
        titleLookup[x.slug] = x.title || x.jurabk;
      });
    }

    function refreshSummaryCounters() {
      A = getAtlas();
      pyr = A?.pyramid || {};
      bPyr = pyr.level_1_bund || {};
      euPyr = pyr.level_0_eu || {};
      lPyr = pyr.level_2_laender || {};
      progSum = getProgSum();
      ft = getTotals();
      vStat = Number(bPyr.statutes_verified ?? progSum.verified_statutes ?? D.verified_core_count ?? 33);
      totStat = Number(bPyr.statutes_total ?? ft.statutes ?? 6153);
      oStat = Number(bPyr.statutes_open ?? progSum.open_statutes ?? Math.max(0, totStat - vStat));
      provTot = Number(bPyr.norms_proved ?? progSum.proved_sections_total ?? 187);
      formTot = Number(bPyr.norms_formalizable_total ?? progSum.formalizable_norms ?? 72792);
      formOpen = Number(bPyr.norms_formalizable_open ?? progSum.formalizable_norms_open ?? Math.max(0, formTot - provTot));
      thmTot = Number(D.lean?.public_statements || bPyr.lean_public_theorems || progSum.lean_public_theorems || 597);
      euList = F.progress_ledger?.eu_tracked || [];
      euTot = Number(euPyr.total ?? (euList.length || 6));
      euVer = Number(euPyr.verified ?? (euList.length ? euList.filter((x) => x.status === "verified").length : (progSum.eu_tracked_open != null ? Math.max(0, euTot - Number(progSum.eu_tracked_open)) : 6)));
      euOpen = Number(euPyr.open ?? Math.max(0, euTot - euVer));
      if (typeof syncVerifiedStatutes === "function") syncVerifiedStatutes();
    }
    const syncDatasetMetrics = refreshSummaryCounters;
    refreshSummaryCounters();

    const HTML_PROSE = {
      en: {
        idx_3: () => I18N.en.idx_3,
        hero_lede: () => { const ft = getTotals(); return `Germany’s active federal statute book comprises <strong>${totStat.toLocaleString("en-US")} statutes</strong>, <strong>${(ft.active_norms || 102333).toLocaleString("en-US")} active norms</strong>, and <strong>${(ft.total_words || 20515364).toLocaleString("en-US")} words</strong>. We audited every file in the repository and formally mechanized <strong>${vStat} core statutes</strong> (${provTot} specific provisions, ${thmTot} Lean 4 theorems) alongside <strong>${euVer}/${euTot} EU acts</strong> and all 16 state holiday acts—while leaving the remaining <strong>${oStat.toLocaleString("en-US")} statutes</strong> transparently open and deliberately abstaining on ${D.corpus.abstention_pct}% of norms reserved for judicial discretion.`; },
        art1_p1: () => { const ft = getTotals(); return `Structural analysis of the federal corpus spans all <strong>${totStat.toLocaleString("en-US")} XML documents</strong> and <strong>${(ft.active_norms || 102333).toLocaleString("en-US")} active norms</strong>. Yet honest engineering requires separating automated structural classification from actual mathematical proof. Purely arithmetic rules cover only <strong>10.19%</strong> (10,428 norms). By adding structured obligations, prohibitions, powers, civil burden of proof (<em>Beweislast</em>), and precedent envelopes, our structural pre-compiler identifies <strong>71.13%</strong> (${formTot.toLocaleString("en-US")} norms) as formally modelable in principle—while marking <strong>28.87%</strong> (29,541 norms) as inherently open to judicial balancing.`; },
        art1_p2: () => `Inside that modelable frontier, <strong>${vStat} federal statutes</strong> currently have machine-checked Lean 4 proofs and matching integer-only Rust modules covering <strong>${provTot} high-stakes provisions</strong> (${thmTot} public theorems, 0 <code>sorry</code>, 0 floating point) alongside <strong>${euVer} of ${euTot} tracked EU acts</strong> and all 16 state holiday acts (<em>Feiertagsgesetze</em>). Across the remaining <strong>${formOpen.toLocaleString("en-US")} formalizable provisions</strong> in <strong>${oStat.toLocaleString("en-US")} open statutes</strong>—including high-traffic codes such as ZPO, VwVfG, SGB V, and remaining EU rules—formalization proceeds continuously via the 25-bounty open agent queue below.`,
        art2_p1: () => `Auditing all 304,929 citations and 11,110 currency expressions without careful filtering floods analysts with false positives—citing historical transitional clauses, static snapshots, or pre-euro restitution laws. Cross-checking directly against raw XML paragraphs cut spurious hits by <strong>15.10 percentage points</strong> (precision rising from 48/97 to 62/96) and suppressed 13,478 benign internal references.`,
        art2_p2: () => { const ft = getTotals(); return `What remains is an exact, falsifiable catalog of <strong>${(ft.total_defect_ledger_count ?? 0).toLocaleString("en-US")} findings</strong>: <strong>8 cross-code collisions and numerical cliffs</strong> proved in Lean 4, <strong>${(ft.dangling_total ?? 0).toLocaleString("en-US")} dangling internal cross-references</strong> pointing to deleted or non-existent paragraphs, <strong>${(ft.dm_residues_total ?? 0).toLocaleString("en-US")} non-historical Deutsche Mark thresholds</strong> still embedded in active 2026 XML, <strong>${ft.expired_sunsets ?? 0} past-date sunset or reunification clauses</strong> left unrepealed in active norms, <strong>${ft.verified_pure_ghost_count ?? 0} unreferenced statutes</strong> totaling ${(ft.pure_ghost_min_words ?? 0).toLocaleString("en-US")} words with zero incoming links or title citations, and <strong>${ft.definitional_cycles_total ?? 1} circular definitional loop</strong>.`; },
        art3_p1: () => `Because statutory schedules in German tax, transfer, and corporate law use hard binary cutoffs rather than smooth tapers, single-euro or single-cent transitions can invert marginal incentives. Every curve below runs bit-for-bit client-side using the same 64-bit integer rules verified against our Lean 4 theorems.`,
        art4_p1: () => `Cross-code legal hazards rarely come from simple arithmetic errors. Under the 2021 insolvency reform (<em>SanInsFoG</em>), <code>InsO § 15b Abs. 8</code> protects timely tax payments (<code>AO § 69</code>) after illiquidity occurs, yet omits employee social-security withholding criminalized by <code>StGB § 266a</code>. Paying breaches civil mass-preservation rules; withholding triggers criminal exposure.`,
        art4_p2: () => `Because German appellate courts resolve missing evidence through burden-of-proof rules (<em>Beweislast</em>) and bounded open-textured standards, the simulator below evaluates all 32 adversarial doctrinal combinations simultaneously and computes the lowest-cost sequence proven safe across every world.`,
        art5_p1: () => `Tracking surviving federal codes by original enactment year (<em>Ausfertigungsdatum</em>) reveals two long-term structural shifts: executive ministries now author roughly 60% of surviving federal instruments via <em>Rechtsverordnungen</em>, while statutory cross-references have woven a dense graph of 6,934 inter-law edges.`,
        art6_p1: () => `Every mathematical claim on this site is backed by <strong>${D.lean.total_loc.toLocaleString("en-US")} lines of Lean 4</strong> (${thmTot} public theorems, <code>0 sorry</code>, <code>0 Float</code>, <code>0 native_decide</code>), mirrored in integer-only <code>#![no_std]</code> Rust and verified client-side without server calls. NormVM explicitly declines to formalize open constitutional balancing or factual merits evaluations.`,
        rdg_body: () => `NormVM is an open-source formal verification software and academic <em>research artifact</em> (<em>Forschungsartefakt</em>) maintained by <strong>Khalil Ounzarni</strong> (Frankfurt am Main) under EUPL-1.2 (code) and CC-BY-4.0 (data/showcase). Its outputs constitute <strong>keine Rechtsberatung</strong>, <strong>keine Steuerberatung</strong>, and <strong>no individualized legal or tax advice</strong> under <code>§ 2 RDG</code> or <code>§§ 2, 5 StBerG</code>, create no confidential professional relationship under <code>§ 203 StGB</code>, and never replace qualified German <em>Rechtsanwälte</em>, <em>Notare</em>, <em>Steuerberater</em>, or <em>Insolvenzverwalter</em>. All client explorers execute locally with zero telemetry (<code>connect-src 'none'</code>).`,
      },
      de: {
        idx_3: () => I18N.de.idx_3,
        hero_lede: () => { const ft = getTotals(); return `Das geltende Bundesrecht umfasst <strong>${totStat.toLocaleString("de-DE")} Stammgesetze und Verordnungen</strong>, <strong>${(ft.active_norms || 102333).toLocaleString("de-DE")} aktive Einzelnormen</strong> und <strong>${(ft.total_words || 20515364).toLocaleString("de-DE")} Wörter</strong>. Diese Untersuchung wertet den gesamten XML-Bestand aus und formalisiert bislang <strong>${vStat} Kerngesetze</strong> (${provTot} geprüfte Einzelvorschriften, ${thmTot} Theoreme in Lean 4) sowie <strong>${euVer}/${euTot} EU-Rechtsakte</strong> und alle 16 Landesfeiertagsgesetze — während <strong>${oStat.toLocaleString("de-DE")} Gesetze</strong> noch offen stehen und bei ${fmtPct(D.corpus.abstention_pct, 2)} unbestimmter Wertungsnormen bewusst auf eine Formalisierung verzichtet wird.`; },
        art1_p1: () => { const ft = getTotals(); return `Die strukturelle Vermessung erfasst sämtliche <strong>${totStat.toLocaleString("de-DE")} XML-Rechtsakte</strong> und <strong>${(ft.active_norms || 102333).toLocaleString("de-DE")} aktiven Einzelnormen</strong>. Wissenschaftliche Redlichkeit gebietet eine strikte Trennung zwischen automatisierter Klassifikation und echten mathematischen Beweisen: Rein rechnerische Tarif- und Fristregeln bilden lediglich <strong>10,19\u00A0%</strong> (10.428 Normen). Erst die Einbindung von Pflichten, Verboten, Gestaltungsmacht, Beweislastregeln und Präzedenzgrenzen rückt <strong>71,13\u00A0%</strong> (${formTot.toLocaleString("de-DE")} Normen) in den formalisierbaren Horizont — bei bewusster Ausklammerung von <strong>28,87\u00A0%</strong> (29.541 Abwägungs- und Generalklauseln).`; },
        art1_p2: () => `Innerhalb dieses Bereichs verfügen derzeit <strong>${vStat} Kerngesetze des Bundes</strong> über maschinengeprüfte Lean-4-Beweise und gleitkommafreie Rust-Referenzmodule für <strong>${provTot} konkrete Vorschriften</strong> (${thmTot} Theoreme, 0 <code>sorry</code>, 0 Gleitkommazahlen) zuzüglich <strong>${euVer} von ${euTot} verfolgten EU-Rechtsakten</strong> und aller 16 Landesfeiertagsgesetze. Die verbleibenden <strong>${formOpen.toLocaleString("de-DE")} formalisierbaren Vorschriften</strong> in <strong>${oStat.toLocaleString("de-DE")} offenen Gesetzen</strong> — darunter ZPO, VwVfG und SGB V — stehen für offene Beiträge bereit.`,
        art2_p1: () => `Ungefilterte Suchläufe über 304.929 Querverweise und 11.110 Währungsbeträge erzeugen massenhaft Scheintreffer — etwa durch statische Verweisungen, Übergangsvorschriften, Kurzbezeichnungen oder Amtsabkürzungen. Erst der unmittelbare Abgleich am XML-Text bereinigte Fehlalarme und sortierte 13.478 unkritische Binnenverweise aus.`,
        art2_p2: () => { const ft = getTotals(); return `Es verbleibt ein vollständig überprüfbares Verzeichnis von <strong>${(ft.total_defect_ledger_count ?? 0).toLocaleString("de-DE")} Einzelfunden</strong>: <strong>8 in Lean 4 bewiesene Normkollisionen und Tarifsprünge</strong>, <strong>${(ft.dangling_total ?? 0).toLocaleString("de-DE")} ins Leere laufende Binnenverweise</strong> auf fehlende oder aufgehobene Vorschriften, <strong>${(ft.dm_residues_total ?? 0).toLocaleString("de-DE")} nicht-historische D-Mark-Beträge</strong> im geltenden XML-Bestand 2026, <strong>${ft.expired_sunsets ?? 0} abgelaufene Frist- oder Wiedervereinigungsstichtage</strong>, <strong>${ft.verified_pure_ghost_count ?? 0} unreferenzierte Rechtsakte</strong> (${(ft.pure_ghost_min_words ?? 0).toLocaleString("de-DE")} Wörter) ohne jeden Zitationskontakt sowie <strong>${ft.definitional_cycles_total ?? 1} zirkuläre Legaldefinition</strong>.`; },
        art3_p1: () => `Harte Freigrenzen und Abschmelzschwellen führen im deutschen Steuer-, Transfer- und Gesellschaftsrecht zu extremen Randverzerrungen. Alle Simulationen laufen im Browser in exakter 64-Bit-Ganzzahlarithmetik bitgenau zu den Lean-4-Beweisen.`,
        art4_p1: () => `Schwere Haftungsrisiken entstehen meist an den Nahtstellen zwischen Gesetzbüchern. Seit dem SanInsFoG (2021) privilegiert <code>§ 15b Abs. 8 InsO</code> zwar fristgerechte Steuerzahlungen (<code>§ 69 AO</code>) nach Eintritt der Zahlungsunfähigkeit, spart jedoch die strafbewehrten Arbeitnehmeranteile zur Sozialversicherung (<code>§ 266a StGB</code>) aus: Wer zahlt, verstößt gegen das Masseverbot; wer einbehält, riskiert Strafbarkeit.`,
        art4_p2: () => `Da im Ernstfall gerichtliche Entscheidungen anhand von Darlegungs- und Beweislastregeln fallen, wertet der Rechner alle 32 Auslegungs- und Beweislagen parallel aus und ermittelt das kostenminimale Handlungsbündel, das unter sämtlichen Konstellationen trägt.`,
        art5_p1: () => `Betrachtet man das 2026 geltende Bundesrecht nach dem Ausfertigungsjahr, treten zwei strukturelle Entwicklungen hervor: Ministerielle Rechtsverordnungen überwiegen mit rund 60\u00A0% die Parlamentsgesetze neuerer Legislaturperioden, während gesetzesübergreifende Zitationen ein dicht vermaschtes Abhängigkeitsnetz spannen.`,
        art6_p1: () => `Sämtliche mathematischen Befunde stützen sich auf <strong>${D.lean.total_loc.toLocaleString("de-DE")} Zeilen Lean 4</strong> (${thmTot} Theoreme, <code>0 sorry</code>, <code>0 Float</code>, <code>0 native_decide</code>), ein gleitkommafreies <code>#![no_std]</code>-Rust-Modul sowie reine Browserprüfung ohne Serverkontakt. Auf eine Formalisierung offener Wertungs- oder Abwägungsklauseln wird bewusst verzichtet.`,
        rdg_body: () => `NormVM ist ein quelloffenes Verifikationswerkzeug und wissenschaftliches <em>Forschungsartefakt</em> unter EUPL-1.2 (Code) und CC-BY-4.0 (Daten) — Betreuung: <strong>Khalil Ounzarni</strong>, Frankfurt am Main. Alle Ausgaben stellen <strong>keine Rechtsberatung</strong>, <strong>keine Steuerberatung</strong> und keine individuelle Rechts- oder Steuerdienstleistung gemäß <code>§ 2 RDG</code> bzw. <code>§§ 2, 5 StBerG</code> dar, begründen kein Mandats- oder Geheimnisverhältnis nach <code>§ 203 StGB</code> und ersetzen keine Prüfung durch zugelassene <em>Rechtsanwälte</em>, <em>Notare</em>, <em>Steuerberater</em> oder <em>Insolvenzverwalter</em>. Alle Rechner laufen lokal ohne Telemetrie (<code>connect-src 'none'</code>).`,
      },
    };

    function updateLiveProgressCounters(includeProse) {
      if (includeProse) {
        const hDict = HTML_PROSE[currentLang];
        document.querySelectorAll('[data-i18n-html="hero_lede"], [data-i18n-html="art1_p2"]').forEach((el) => {
          const k = el.getAttribute("data-i18n-html");
          if (hDict[k]) el.innerHTML = hDict[k]();
        });
      }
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
      const atDom = document.getElementById("atlasTabDomains");
      if (atDom) atDom.textContent = isDe() ? `9 Rechtsgebiete (Bund · ${fmtInt(totStat)})` : `9 Law Domains (Bund · ${fmtInt(totStat)})`;
      const atEu = document.getElementById("atlasTabEu");
      if (atEu) atEu.textContent = `EU (${euVer}/${euTot})`;
      const atB = document.getElementById("atlasTabBounties");
      const bCnt = Number(A?.bounties?.total ?? 25);
      if (atB) atB.textContent = isDe() ? `Offene Prüfaufgaben (${bCnt})` : `Open Agent Queue (${bCnt})`;
    }

    function applyStaticTranslations() {
      refreshSummaryCounters();
      const dict = I18N[currentLang];
      const hDict = HTML_PROSE[currentLang];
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
      const ALLOWED_I18N_ATTRS = new Set(["aria-label", "placeholder", "title", "alt", "aria-roledescription"]);
      document.querySelectorAll("[data-i18n-attr]").forEach((el) => {
        const spec = el.getAttribute("data-i18n-attr") || "";
        spec.split(/[;,]/).forEach((pair) => {
          const idx = pair.indexOf(":");
          if (idx <= 0) return;
          const attrName = pair.slice(0, idx).trim().toLowerCase();
          const key = pair.slice(idx + 1).trim();
          if (!ALLOWED_I18N_ATTRS.has(attrName) || !key) return;
          if (dict[key]) el.setAttribute(attrName, dict[key]);
        });
      });
      updateLiveProgressCounters(false);
      const led4 = document.querySelector('[data-i18n="led4_lbl"]');
      if (led4) {
        led4.textContent = isDe()
          ? `Strukturell formalisierbar (${fmtPct(D.corpus.abstention_pct, 2)} richterliches Ermessen)`
          : `Estimated formalizable frontier (${fmtPct(D.corpus.abstention_pct, 2)} judicial discretion)`;
      }
      const joinCmdEl = document.getElementById("heroJoinCmd");
      if (joinCmdEl) {
        const jUrl = isDe() ? "https://khaliloukarl.github.io/normvm/de/join.txt" : "https://khaliloukarl.github.io/normvm/join.txt";
        joinCmdEl.textContent = isDe() ? `Lies ${jUrl} und führe die Schritte aus.` : `Read ${jUrl} and follow it.`;
      }
      const atLa = document.getElementById("atlasTabLaender");
      if (atLa) atLa.textContent = "16 Bundesländer";
      if (typeof window.NORMVM_RENDER_V4 === "function") window.NORMVM_RENDER_V4();

      const progSearchEl = document.getElementById("progressSearch");
      if (progSearchEl) progSearchEl.placeholder = dict.prog_search_ph;
      const defSearchEl = document.getElementById("defectSearch");
      if (defSearchEl) defSearchEl.placeholder = dict.def_search_ph;
      const jengaSearchEl = document.getElementById("jengaSearch");
      if (jengaSearchEl) {
        jengaSearchEl.placeholder = dict.jenga_search_ph;
      }
      const phraseSearchEl = document.getElementById("phraseSearchInput");
      if (phraseSearchEl && dict.phrase_search_ph) {
        phraseSearchEl.placeholder = dict.phrase_search_ph;
      }
      const ggPlayEl = document.getElementById("ggPlayBtn");
      if (ggPlayEl && typeof updateGgPlayBtn === "function") updateGgPlayBtn();

      tapCursor?.refreshLocale?.();
      jengaCursor?.refreshLocale?.();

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

    // =========================================================================
    // ARTICLE I: 3-LEVEL PYRAMID CHART, LIVING PROGRESS ATLAS & LEDGER
    // =========================================================================
    const progSvg = document.getElementById("progressStackedSvg");

    function renderProgressStackedSvg() {
      if (!progSvg) return;

      const curEuVer = euVer;
      const curBundStat = vStat;
      const curProvedNorms = provTot;
      const curLaenderVer = Number(lPyr.laws_verified ?? 16);
      const curThms = thmTot;

      const narrow = isNarrowChart(progSvg);
      const W = narrow ? 360 : 960;
      const H = narrow ? 266 : 250;
      progSvg.setAttribute("viewBox", `0 0 ${W} ${H}`);
      const padL = narrow ? 12 : 176;
      const padR = narrow ? 12 : 24;
      const barW = W - padL - padR; // 336 narrow, 760 wide
      const capGap = 2.0;

      // Level 0: EU Supremacy (euTot tracked instruments)
      const wEuVerPx = curEuVer > 0 ? Math.max(10, (curEuVer / Math.max(1, euTot)) * barW - capGap) : 0;
      const wEuOpnPx = Math.max(0, barW - (wEuVerPx > 0 ? wEuVerPx + capGap : 0));

      // Level 1: Federal Bund active norms (totNorms = 102,333)
      const totNorms = Number(bPyr.norms_total ?? progSum.total_active_norms ?? 102333);
      const abstNorms = Number(bPyr.norms_abstained ?? progSum.abstained_norms ?? 29541);
      const openFormNorms = Math.max(0, formTot - curProvedNorms);
      const wVerNPx = curProvedNorms > 0 ? Math.max(6, (curProvedNorms / totNorms) * barW) : 0;
      const remBarN = barW - (wVerNPx > 0 ? wVerNPx + capGap : 0);
      const wOpnNPx = (openFormNorms / Math.max(1, openFormNorms + abstNorms)) * remBarN;
      const wAbsNPx = Math.max(0, remBarN - wOpnNPx);

      // Level 2: 16 Bundesländer (laws_total = 64 tracked across 4 core families x 16)
      const totLaenderLaws = Number(lPyr.laws_total ?? 64);
      const wLaVerPx = curLaenderVer > 0 ? Math.max(8, (curLaenderVer / Math.max(1, totLaenderLaws)) * barW - capGap) : 0;
      const wLaOpnPx = Math.max(0, barW - (wLaVerPx > 0 ? wLaVerPx + capGap : 0));

      const lbl0 = isDe() ? "Ebene 0 · EU-Recht" : "Level 0 · EU Law";
      const lbl1 = isDe() ? "Ebene 1 · Bundesrecht" : "Level 1 · Federal Law";
      const lbl2 = isDe() ? "Ebene 2 · 16 Länder" : "Level 2 · 16 Länder";

      const euInst = A?.pyramid?.level_0_eu?.instruments || [];
      const euVerNames = euInst.filter((x) => x.status === "verified").map((x) => {
        if (x.id === "eu_gdpr") return isDe() ? "DSGVO" : "GDPR";
        if (x.id === "eu_ai_act") return isDe() ? "KI-VO" : "AI Act";
        if (x.id === "eu_directives_transposition_overlay") return isDe() ? "RL-Overlay" : "Directives";
        return x.short_title;
      });
      const euOpenNames = euInst.filter((x) => x.status !== "verified").map((x) => x.short_title);
      const euListStr = euVerNames.length
        ? `${euVerNames.join(" · ")}${euOpenNames.length ? `; ${euOpenNames.join(", ")} ${isDe() ? "offen" : "open"}` : ""}`
        : (isDe() ? "EuGH · DSGVO · KI-VO · DORA · RL-Overlay; CRR III offen" : "EuGH · GDPR · AI Act · DORA · Directives; CRR III open");
      const top0 = isDe()
        ? `${curEuVer} / ${euTot} EU-Rechtsakte in Lean 4 geprüft (${euListStr})`
        : `${curEuVer} / ${euTot} EU acts proved in Lean 4 (${euListStr})`;
      const in0 = isDe()
        ? `${Math.max(0, euTot - curEuVer)} EU-Akt offen`
        : `${Math.max(0, euTot - curEuVer)} EU act open`;

      const top1 = isDe()
        ? `${curBundStat} / ${fmtInt(totStat)} Bundesgesetze · ${fmtInt(curProvedNorms)} Normen bewiesen (${fmtInt(curThms)} Theoreme)`
        : `${curBundStat} / ${fmtInt(totStat)} federal statutes · ${fmtInt(curProvedNorms)} norms proved (${fmtInt(curThms)} theorems)`;
      const in1Opn = isDe()
        ? `${fmtPct((100 * openFormNorms) / totNorms, 2)} offen (${fmtInt(openFormNorms)})`
        : `${fmtPct((100 * openFormNorms) / totNorms, 2)} open (${fmtInt(openFormNorms)})`;
      const in1Abs = isDe()
        ? `28,87\u00A0% Abwägung (${fmtInt(abstNorms)})`
        : `28.87% discretion (${fmtInt(abstNorms)})`;

      const top2 = isDe()
        ? `${curLaenderVer} / ${totLaenderLaws} Landesgesetze geprüft (16/16 Feiertagsgesetze · § 193 BGB)`
        : `${curLaenderVer} / ${totLaenderLaws} state acts proved (16/16 holiday laws · § 193 BGB)`;
      const in2Opn = isDe()
        ? `${Math.max(0, totLaenderLaws - curLaenderVer)} Landesgesetze offen (BauO · LDSG · PolG)`
        : `${Math.max(0, totLaenderLaws - curLaenderVer)} state codes open (BauO · LDSG · PolG)`;

      let svg = "";
      const legItems = isDe()
        ? [["var(--verified)", "In Lean 4 bewiesen"], ["var(--open)", "Formalisierbar (offen)"], ["var(--abstain)", "Richterliche Abwägung / Verzicht"]]
        : [["var(--verified)", "Proved in Lean 4"], ["var(--open)", "Formalizable (open)"], ["var(--abstain)", "Judicial balancing (abstained)"]];

      if (narrow) {
        const nTop0 = isDe()
          ? `${curEuVer}/${euTot} EU-Rechtsakte in Lean 4 geprüft`
          : `${curEuVer}/${euTot} EU acts proved in Lean 4`;
        const nTop1 = isDe()
          ? `${curBundStat}/${fmtInt(totStat)} Gesetze · ${fmtInt(curProvedNorms)} Normen bewiesen`
          : `${curBundStat}/${fmtInt(totStat)} statutes · ${fmtInt(curProvedNorms)} norms proved`;
        const nTop2 = isDe()
          ? `${curLaenderVer}/${totLaenderLaws} Landesgesetze (16/16 Feiertage)`
          : `${curLaenderVer}/${totLaenderLaws} state acts (16/16 holiday laws)`;
        const nIn1Opn = isDe()
          ? `${fmtPct((100 * openFormNorms) / totNorms, 1)} offen`
          : `${fmtPct((100 * openFormNorms) / totNorms, 1)} open`;
        const nIn1Abs = isDe() ? "28,9\u00A0% Erm." : "28.9% abs.";
        const nIn2Opn = isDe()
          ? `${Math.max(0, totLaenderLaws - curLaenderVer)} offen (BauO · LDSG · PolG)`
          : `${Math.max(0, totLaenderLaws - curLaenderVer)} open (BauO · LDSG · PolG)`;

        // Level 0
        svg += `<text x="${padL}" y="18" text-anchor="start" fill="var(--ink)" font-size="12" font-weight="700" font-family="var(--sans)">${esc(lbl0)}</text>`;
        svg += `<text x="${padL}" y="33" text-anchor="start" fill="var(--verified)" font-size="10.5" font-weight="600" font-family="var(--mono)">${esc(nTop0)}</text>`;
        if (wEuVerPx > 0) svg += `<rect x="${padL}" y="39" width="${wEuVerPx.toFixed(1)}" height="22" fill="var(--verified)" />`;
        svg += `<rect x="${(padL + (wEuVerPx > 0 ? wEuVerPx + capGap : 0)).toFixed(1)}" y="39" width="${wEuOpnPx.toFixed(1)}" height="22" fill="var(--open)" opacity="0.55" />`;
        if (wEuVerPx > 60) {
          svg += `<text x="${(padL + wEuVerPx * 0.5).toFixed(1)}" y="54" text-anchor="middle" fill="var(--bar-label-ink)" font-size="10.5" font-weight="600" font-family="var(--mono)">${curEuVer}/${euTot}</text>`;
        }
        if (wEuOpnPx > 46) {
          svg += `<text x="${(padL + barW - 6).toFixed(1)}" y="54" text-anchor="end" fill="var(--ink)" font-size="10.5" font-weight="600" font-family="var(--mono)">${Math.max(0, euTot - curEuVer)} ${isDe() ? "offen" : "open"}</text>`;
        }

        // Level 1
        svg += `<text x="${padL}" y="86" text-anchor="start" fill="var(--ink)" font-size="12" font-weight="700" font-family="var(--sans)">${esc(lbl1)}</text>`;
        svg += `<text x="${padL}" y="101" text-anchor="start" fill="var(--verified)" font-size="10.5" font-weight="600" font-family="var(--mono)">${esc(nTop1)}</text>`;
        if (wVerNPx > 0) svg += `<rect x="${padL}" y="107" width="${wVerNPx.toFixed(1)}" height="22" fill="var(--verified)" />`;
        const x1Opn = padL + (wVerNPx > 0 ? wVerNPx + capGap : 0);
        svg += `<rect x="${x1Opn.toFixed(1)}" y="107" width="${wOpnNPx.toFixed(1)}" height="22" fill="var(--open)" opacity="0.92" />`;
        svg += `<rect x="${(x1Opn + wOpnNPx).toFixed(1)}" y="107" width="${wAbsNPx.toFixed(1)}" height="22" fill="var(--abstain)" opacity="0.48" />`;
        svg += `<text x="${(x1Opn + wOpnNPx * 0.5).toFixed(1)}" y="122" text-anchor="middle" fill="var(--bar-label-ink)" font-size="10.5" font-weight="600" font-family="var(--mono)">${esc(nIn1Opn)}</text>`;
        svg += `<text x="${(x1Opn + wOpnNPx + wAbsNPx * 0.5).toFixed(1)}" y="122" text-anchor="middle" fill="var(--ink)" font-size="10.5" font-weight="600" font-family="var(--mono)">${esc(nIn1Abs)}</text>`;

        // Level 2
        svg += `<text x="${padL}" y="154" text-anchor="start" fill="var(--ink)" font-size="12" font-weight="700" font-family="var(--sans)">${esc(lbl2)}</text>`;
        svg += `<text x="${padL}" y="169" text-anchor="start" fill="var(--verified)" font-size="10.5" font-weight="600" font-family="var(--mono)">${esc(nTop2)}</text>`;
        if (wLaVerPx > 0) svg += `<rect x="${padL}" y="175" width="${wLaVerPx.toFixed(1)}" height="22" fill="var(--verified)" />`;
        const x2Opn = padL + (wLaVerPx > 0 ? wLaVerPx + capGap : 0);
        svg += `<rect x="${x2Opn.toFixed(1)}" y="175" width="${wLaOpnPx.toFixed(1)}" height="22" fill="var(--open)" opacity="0.92" />`;
        if (wLaVerPx > 46) {
          svg += `<text x="${(padL + wLaVerPx * 0.5).toFixed(1)}" y="190" text-anchor="middle" fill="var(--bar-label-ink)" font-size="10.5" font-weight="600" font-family="var(--mono)">${curLaenderVer}/${totLaenderLaws}</text>`;
        }
        if (wLaOpnPx > 140) {
          svg += `<text x="${(x2Opn + wLaOpnPx * 0.5).toFixed(1)}" y="190" text-anchor="middle" fill="var(--bar-label-ink)" font-size="10.5" font-weight="600" font-family="var(--mono)">${esc(nIn2Opn)}</text>`;
        }

        // 2-row stacked legend
        const legCoords = [[padL, 218], [padL + 168, 218], [padL, 240]];
        legItems.forEach((it, idx) => {
          const [lx, ly] = legCoords[idx];
          svg += `<rect x="${lx}" y="${ly}" width="11" height="11" fill="${it[0]}" opacity="${idx === 0 ? 1 : idx === 1 ? 0.92 : 0.48}" />`;
          svg += `<text x="${lx + 16}" y="${ly + 9.5}" fill="var(--mute)" font-size="11" font-family="var(--sans)">${esc(it[1])}</text>`;
        });
      } else {
        // Level 0
        svg += `<text x="${padL - 12}" y="58" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl0)}</text>`;
        svg += `<text x="${padL}" y="35" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top0)}</text>`;
        if (wEuVerPx > 0) svg += `<rect x="${padL}" y="42" width="${wEuVerPx.toFixed(1)}" height="24" fill="var(--verified)" />`;
        svg += `<rect x="${(padL + (wEuVerPx > 0 ? wEuVerPx + capGap : 0)).toFixed(1)}" y="42" width="${wEuOpnPx.toFixed(1)}" height="24" fill="var(--open)" opacity="0.55" />`;
        if (wEuVerPx > 140) {
          svg += `<text x="${(padL + wEuVerPx * 0.5).toFixed(1)}" y="58" text-anchor="middle" fill="var(--bar-label-ink)" font-size="11" font-weight="600" font-family="var(--mono)">${curEuVer}/${euTot}</text>`;
        }
        if (wEuOpnPx > 96) {
          svg += `<text x="${(padL + barW - 8).toFixed(1)}" y="58" text-anchor="end" fill="var(--ink)" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in0)}</text>`;
        }

        // Level 1
        svg += `<text x="${padL - 12}" y="120" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl1)}</text>`;
        svg += `<text x="${padL}" y="96" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top1)}</text>`;
        if (wVerNPx > 0) svg += `<rect x="${padL}" y="103" width="${wVerNPx.toFixed(1)}" height="26" fill="var(--verified)" />`;
        const x1Opn = padL + (wVerNPx > 0 ? wVerNPx + capGap : 0);
        svg += `<rect x="${x1Opn.toFixed(1)}" y="103" width="${wOpnNPx.toFixed(1)}" height="26" fill="var(--open)" opacity="0.92" />`;
        svg += `<rect x="${(x1Opn + wOpnNPx).toFixed(1)}" y="103" width="${wAbsNPx.toFixed(1)}" height="26" fill="var(--abstain)" opacity="0.48" />`;
        svg += `<text x="${(x1Opn + wOpnNPx * 0.5).toFixed(1)}" y="120" text-anchor="middle" fill="var(--bar-label-ink)" font-size="11" font-weight="600" font-family="var(--mono)">${esc(in1Opn)}</text>`;
        svg += `<text x="${(x1Opn + wOpnNPx + wAbsNPx * 0.5).toFixed(1)}" y="120" text-anchor="middle" fill="var(--ink)" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in1Abs)}</text>`;

        // Level 2
        svg += `<text x="${padL - 12}" y="182" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl2)}</text>`;
        svg += `<text x="${padL}" y="158" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top2)}</text>`;
        if (wLaVerPx > 0) svg += `<rect x="${padL}" y="165" width="${wLaVerPx.toFixed(1)}" height="24" fill="var(--verified)" />`;
        const x2Opn = padL + (wLaVerPx > 0 ? wLaVerPx + capGap : 0);
        svg += `<rect x="${x2Opn.toFixed(1)}" y="165" width="${wLaOpnPx.toFixed(1)}" height="24" fill="var(--open)" opacity="0.92" />`;
        if (wLaVerPx > 72) {
          svg += `<text x="${(padL + wLaVerPx * 0.5).toFixed(1)}" y="181" text-anchor="middle" fill="var(--bar-label-ink)" font-size="10.8" font-weight="600" font-family="var(--mono)">${curLaenderVer}/${totLaenderLaws}</text>`;
        }
        if (wLaOpnPx > 240) {
          svg += `<text x="${(x2Opn + wLaOpnPx * 0.5).toFixed(1)}" y="181" text-anchor="middle" fill="var(--bar-label-ink)" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in2Opn)}</text>`;
        }

        // Legend Row (y=220, cleanly inside 250 height)
        const lxStarts = [padL, padL + 195, padL + 435];
        legItems.forEach((it, idx) => {
          const lx = lxStarts[idx];
          svg += `<rect x="${lx}" y="216" width="11" height="11" fill="${it[0]}" opacity="${idx === 0 ? 1 : idx === 1 ? 0.92 : 0.48}" />`;
          svg += `<text x="${lx + 16}" y="225.5" fill="var(--mute)" font-size="11" font-family="var(--sans)">${esc(it[1])}</text>`;
        });
      }

      progSvg.innerHTML = svg;
    }

    // Living 3-Level Progress & Bounty Atlas (#progressAtlasStage)
    let atlasTab = "domains";
    let atlasDomainIdx = 0;
    let atlasSelectedBook = null;
    let atlasBountyFilter = "all";
    let atlasSelectedPrompt = null;
    let atlasDrilldownOpen = false;
    let startHereOpen = false;

    function formatBountyLabel(jurabk, sinneinheit) {
      const j = String(jurabk || "").trim();
      let s = String(sinneinheit || "").trim();
      const m = j.match(/(§+\s*\d+[a-z]?|Art\.?\s*\d+[a-z]?)\s*$/i);
      if (m) {
        const tok = m[1].replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
        s = s.replace(new RegExp("^" + tok + "\\s*", "i"), "").trim();
      }
      if (s.startsWith("(") && s.endsWith(")")) s = s.slice(1, -1).trim();
      return s ? `${j} — ${s}` : j;
    }

    function pickLocaleField(obj, key) {
      if (!obj) return "";
      if (isDe()) {
        const deVal = obj[`${key}_de`];
        if (deVal !== undefined && deVal !== null && String(deVal).trim() !== "") return deVal;
      }
      return obj[key] ?? "";
    }

    function fallbackAgentPrompt(jurabk, targetDir, packPath) {
      if (isDe()) {
        return `Lies AGENTS.md und ./normvm vor jeder Änderung.\nZiel: ${targetDir} (${jurabk})\nSpezifikation: ${packPath}\nLokal prüfen: ./normvm check ${targetDir}`;
      }
      return `Read AGENTS.md and ./normvm before editing any files.\nTarget: ${targetDir} (${jurabk})\nSpec: ${packPath}\nVerify locally: ./normvm check ${targetDir}`;
    }

    function copyPromptText(btn, text) {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).catch(() => {});
      }
      const old = btn.textContent;
      btn.textContent = isDe() ? "Kopiert ✓" : "Copied ✓";
      setTimeout(() => { btn.textContent = old; }, 1400);
    }

    function renderPromptBox(title, promptStr) {
      const cleanPrompt = String(promptStr || "").replace(/`/g, "");
      return `<div class="agent-prompt-box">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">
          <strong style="font-size:0.82rem">${esc(title)}</strong>
          <button type="button" class="ed-btn" data-copy-prompt="1">${isDe() ? "Agenten-Auftrag kopieren" : "Send Your Agent Here (Copy)"}</button>
        </div>
        <pre class="agent-prompt-pre">${esc(cleanPrompt)}</pre>
      </div>`;
    }

    function wirePromptCopyButtons(root) {
      root?.querySelectorAll("[data-copy-prompt]").forEach((btn) => {
        btn.addEventListener("click", () => {
          const pre = btn.closest(".agent-prompt-box")?.querySelector(".agent-prompt-pre");
          if (pre) copyPromptText(btn, pre.textContent || "");
        });
      });
    }

    function renderProgressAtlas() {
      const subCtrl = document.getElementById("atlasSubControls");
      const gridEl = document.getElementById("atlasGrid");
      const drillEl = document.getElementById("atlasDrilldown");
      if (!subCtrl || !gridEl || !drillEl || !A) return;

      const atlasTabBtns = document.querySelectorAll("[data-atlas-tab]");
      let activeAtlasBtn = null;
      atlasTabBtns.forEach((b) => {
        const isAct = b.getAttribute("data-atlas-tab") === atlasTab;
        b.classList.toggle("active", isAct);
        if (isAct) activeAtlasBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(atlasTabBtns, activeAtlasBtn);

      if (atlasTab === "domains") {
        const doms = A.domains || [];
        if (atlasDomainIdx >= doms.length) atlasDomainIdx = 0;
        subCtrl.innerHTML = `<div class="waffle-legend">
            <span class="waffle-leg-item"><span class="waffle-swatch c"></span>${isDe() ? "Bewiesene Kollision/Klippe" : "Proved cliff/collision"}</span>
            <span class="waffle-leg-item"><span class="waffle-swatch v"></span>${isDe() ? "Lean 4 bewiesen" : "Lean 4 verified"}</span>
            <span class="waffle-leg-item"><span class="waffle-swatch a"></span>${isDe() ? "Vorkompiliert" : "Pre-compiled"}</span>
            <span class="waffle-leg-item"><span class="waffle-swatch o"></span>${isDe() ? "Formalisierbar offen" : "Open formalizable"}</span>
            <span class="waffle-leg-item"><span class="waffle-swatch s"></span>${isDe() ? "Ermessen" : "Discretion"}</span>
          </div>
          <span class="mono mute" style="font-size:0.78rem">${doms.length} ${isDe() ? "Rechtsgebiete · 1 Kachel ≈ 2 %" : "domains · 1 tile ≈ 2%"}</span>`;

        gridEl.className = "atlas-domain-grid";
        gridEl.innerHTML = doms.map((d, idx) => {
          const vCount = (d.verified_statutes || []).length;
          const cells = (d.waffle_50 || []).slice(0, 50).map((k) => `<span class="waffle-cell ${esc(k)}"></span>`).join("");
          const badgeCls = vCount > 0 ? "emerald" : "open";
          const badgeTxt = vCount > 0
            ? (isDe() ? `${vCount} geprüft` : `${vCount} verified`)
            : (isDe() ? "0 geprüft" : "0 verified");
          const selDom = atlasDrilldownOpen && idx === atlasDomainIdx;
          return `<button type="button" class="domain-card ${vCount > 0 ? "has-verified" : ""} ${selDom ? "selected" : ""}" aria-pressed="${selDom ? "true" : "false"}" data-domain-idx="${idx}">
            <div class="domain-card-top">
              <span class="domain-card-title">${esc(isDe() ? d.de : d.en)}</span>
              <span class="verdict-pill ${badgeCls}">${esc(badgeTxt)}</span>
            </div>
            <div class="waffle-50" aria-hidden="true">${cells}</div>
            <div class="domain-card-meta">
              <span>${fmtInt(d.statutes_total)} ${isDe() ? "Gesetze" : "statutes"} · ${fmtInt(d.active_norms)} ${isDe() ? "Normen" : "norms"}</span>
              <span>${d.open_bounties_count} ${isDe() ? (d.open_bounties_count === 1 ? "Aufgabe" : "Aufgaben") : (d.open_bounties_count === 1 ? "bounty" : "bounties")}</span>
            </div>
          </button>`;
        }).join("");

        gridEl.querySelectorAll("[data-domain-idx]").forEach((btn) => {
          btn.addEventListener("click", () => {
            atlasDomainIdx = Number(btn.getAttribute("data-domain-idx"));
            atlasSelectedBook = null;
            atlasSelectedPrompt = null;
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        });

        const d = doms[atlasDomainIdx];
        if (!atlasDrilldownOpen) {
          drillEl.className = "atlas-drilldown collapsed";
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar">
            <span class="atlas-drill-hint">${isDe() ? "Rechtsgebiet oben anklicken, um XML-Bücher, geprüfte Module und Agenten-Aufträge anzuzeigen." : "Select any domain card above to inspect statutory books, verified modules, and copyable agent prompts."}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="open" aria-expanded="false">${isDe() ? `Details öffnen (${esc(d ? d.de : "")}) ▾` : `Inspect domain details (${esc(d ? d.en : "")}) ▾`}</button>
          </div>`;
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        } else if (d) {
          drillEl.className = "atlas-drilldown";
          const flags = d.flagship_statutes || [];
          const verList = d.verified_statutes || [];
          const dBounties = d.bounties || [];
          const allBooks = [];
          flags.slice(0, 5).forEach((fs) => {
            (fs.books || []).slice(0, 3).forEach((bk) => {
              allBooks.push({ jurabk: fs.jurabk, slug: fs.slug, name: bk.name, active_norms: bk.active_norms, proved: fs.proved_norms, total_norms: fs.active_norms });
            });
          });
          if (!atlasSelectedBook && allBooks.length) atlasSelectedBook = `${allBooks[0].slug}::${allBooks[0].name}`;

          const bookBarsHtml = allBooks.slice(0, 8).map((bk) => {
            const bkKey = `${bk.slug}::${bk.name}`;
            const isSel = atlasSelectedBook === bkKey;
            const sharePct = Math.max(8, Math.min(100, Math.round((bk.active_norms / Math.max(1, allBooks[0].active_norms)) * 100)));
            const verPct = bk.proved > 0 ? Math.max(4, Math.min(sharePct, Math.round((bk.proved / Math.max(1, bk.total_norms)) * sharePct))) : 0;
            return `<button type="button" class="book-bar-row ${isSel ? "selected" : ""}" data-book-key="${esc(bkKey)}" data-book-stat="${esc(bk.jurabk)}" data-book-slug="${esc(bk.slug)}" aria-pressed="${isSel ? "true" : "false"}">
              <span style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap"><strong>${esc(bk.jurabk)}</strong> · ${esc(bk.name)}</span>
              <span class="book-bar-track"><span class="book-bar-fill-ver" style="width:${verPct}%"></span><span class="book-bar-fill-form" style="width:${Math.max(0, sharePct - verPct)}%"></span></span>
              <span class="mono mute" style="font-size:0.74rem">${fmtInt(bk.active_norms)} §§</span>
            </button>`;
          }).join("") || `<p class="mute" style="font-size:0.84rem">${isDe() ? "Keine Einzelbücher ausgewiesen." : "Single-part statutes in this domain."}</p>`;

          const verHtml = verList.length
            ? verList.map((v) => `<span class="statute-chip verified" title="${esc(v.lean_module)}">${esc(v.jurabk)} (${v.proved_sections_count} §§)</span>`).join("")
            : `<span class="mute" style="font-size:0.84rem">${isDe() ? "Noch kein Kerngesetz in Lean 4 bewiesen — idealer Einstieg für Agenten-Aufgaben." : "No core federal statute proved here yet — open for contributor agents."}</span>`;

          const bItem = dBounties[0] || (A.bounties?.items || []).find((b) => b.good_first_agent_task) || null;
          const promptTitle = atlasSelectedPrompt?.title || (bItem ? formatBountyLabel(bItem.jurabk, pickLocaleField(bItem, "sinneinheit")) : (isDe() ? `${d.de} · Beitragsziel` : `${d.en} Contribution Target`));
          const promptStr = atlasSelectedPrompt?.prompt || (bItem ? pickLocaleField(bItem, "agent_prompt_3line") : fallbackAgentPrompt(flags[0]?.jurabk || (isDe() ? d.short_de : d.short_en), `clusters/${flags[0]?.slug || "bounty"}/`, "bounties/BOUNTY_PACKS.json"));

          const clustersHtml = (d.seeded_clusters || []).length
            ? `<div style="margin-top:8px;font-size:0.8rem"><strong>${isDe() ? "Geprüfte Referenz-Cluster (SSH-signiert):" : "Reviewed Seed Clusters (SSH-signed):"}</strong> ${(d.seeded_clusters || []).map((c) => `<code>${esc(c.target_dir)}</code>`).join(" · ")}</div>`
            : "";

          drillEl.innerHTML = `
            <div class="drill-head">
              <h4>${esc(isDe() ? d.de : d.en)} — ${fmtInt(d.statutes_total)} ${isDe() ? "Gesetze" : "statutes"} · ${fmtInt(d.proved_norms)} / ${fmtInt(d.formalizable_norms)} ${isDe() ? "formalisierbare Normen bewiesen" : "formalizable norms proved"}</h4>
              <div style="display:inline-flex;align-items:center;gap:10px;flex-wrap:wrap">
                <span class="mono mute" style="font-size:0.78rem">${fmtInt(d.active_norms)} ${isDe() ? "Normen gesamt" : "total norms"} · ${fmtInt(d.abstained_norms)} ${isDe() ? "Ermessen" : "discretion"}</span>
                <button type="button" class="ed-btn" data-atlas-drill-toggle="close" aria-expanded="true">${isDe() ? "Details ausblenden ▴" : "Hide details ▴"}</button>
              </div>
            </div>
            <div class="drill-cols">
              <div>
                <p class="fig-label" style="margin-bottom:6px">${isDe() ? "GLIEDERUNG & BÜCHER (XML-HAUPTKAPITEL)" : "STATUTORY BOOKS & SECTIONS (FROM XML GLIEDERUNG)"}</p>
                ${bookBarsHtml}
              </div>
              <div>
                <p class="fig-label" style="margin-bottom:6px">${isDe() ? "VERIFIZIERTE MODULE & OFFENE AUFGABEN" : "VERIFIED STATUTES & AGENT BOUNTIES"}</p>
                <div class="statute-pill-list">${verHtml}</div>
                ${dBounties.length ? `<div class="statute-pill-list">${dBounties.slice(0, 6).map((b) => { const lbl = formatBountyLabel(b.jurabk, pickLocaleField(b, "sinneinheit")); return `<button type="button" class="statute-chip" data-bounty-pick="${esc(b.bounty_id)}" title="${esc(lbl)}">${esc(lbl)}</button>`; }).join("")}</div>` : ""}
                ${clustersHtml}
              </div>
            </div>
            <div class="drill-prompt-band">
              ${renderPromptBox(promptTitle, promptStr)}
            </div>`;

          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = false;
            renderProgressAtlas();
          });
          drillEl.querySelectorAll("[data-book-key]").forEach((row) => {
            row.addEventListener("click", () => {
              atlasSelectedBook = row.getAttribute("data-book-key");
              const st = row.getAttribute("data-book-stat") || (isDe() ? "Gesetz" : "Statute");
              const sl = row.getAttribute("data-book-slug") || "leaf";
              const matchB = dBounties.find((b) => b.jurabk === st || b.slug === sl);
              atlasSelectedPrompt = {
                title: `${st} · ${atlasSelectedBook.split("::")[1] || (isDe() ? "Buch" : "Book")}`,
                prompt: matchB ? pickLocaleField(matchB, "agent_prompt_3line") : fallbackAgentPrompt(st, `clusters/${sl}/leaf_01/`, `bounties/BOUNTY_PACKS.json`),
              };
              renderProgressAtlas();
            });
          });
          drillEl.querySelectorAll("[data-bounty-pick]").forEach((chip) => {
            chip.addEventListener("click", () => {
              const bid = chip.getAttribute("data-bounty-pick");
              const found = (A.bounties?.items || []).find((b) => b.bounty_id === bid);
              if (found) {
                atlasSelectedPrompt = { title: formatBountyLabel(found.jurabk, pickLocaleField(found, "sinneinheit")), prompt: pickLocaleField(found, "agent_prompt_3line") };
                renderProgressAtlas();
              }
            });
          });
          wirePromptCopyButtons(drillEl);
        }
      } else if (atlasTab === "laender") {
        const states = A.pyramid?.level_2_laender?.states || [];
        subCtrl.innerHTML = `<span class="mute" style="font-size:0.86rem">${isDe() ? "Alle 16 Landesfeiertagsgesetze sind für § 193 BGB in Lean 4 & Rust bewiesen; 48 Fachkodizes der Länder (BauO, LDSG, PolG) sind offen." : "All 16 state holiday acts are proved for BGB § 193 in Lean 4 & Rust; 48 state codes (building, data protection, police) remain open."}</span>
          <span class="verdict-pill emerald">16 / 16 ${isDe() ? "Feiertage" : "Holiday Acts"}</span>`;
        gridEl.className = "state-grid-4x4";
        gridEl.innerHTML = states.map((s) => `
          <button type="button" class="state-card" style="text-align:left;cursor:pointer;font:inherit" data-state-code="${esc(s.state_code)}">
            <div class="state-card-head">
              <strong>${esc(s.state_name)} <span class="mono mute nowrap">${esc(s.state_code)}</span></strong>
              <span class="verdict-pill emerald">${s.verified_laws}/${s.total_laws}</span>
            </div>
            <div class="mono" style="font-size:0.75rem;color:var(--verified)">✓ ${esc(s.statute_short)} (${s.holiday_2026_count} ${isDe() ? "Feiertage 2026" : "2026 holidays"})</div>
            <div class="mute" style="font-size:0.74rem">${isDe() ? "Offen:" : "Open:"} ${esc((s.open_families || []).join(" · "))}</div>
          </button>`).join("");
        const fmtStateOpenTitle = (stObj) => isDe()
          ? `${stObj?.state_name || "Bayern"} · Landesbauordnung (lbo_core · offen)`
          : `${stObj?.state_name || "Bayern"} · State Building Code (lbo_core · open)`;
        gridEl.querySelectorAll("[data-state-code]").forEach((c) => {
          c.addEventListener("click", () => {
            const sc = c.getAttribute("data-state-code");
            const stObj = states.find((x) => x.state_code === sc);
            if (stObj) {
              atlasSelectedPrompt = {
                stateCode: sc,
                title: fmtStateOpenTitle(stObj),
                prompt: pickLocaleField(stObj, "agent_prompt_3line") || fallbackAgentPrompt("Landesbauordnung", `clusters/${sc.toLowerCase().replace("-", "_")}/lbo_core/`, `bounties/BOUNTY_PACKS.json`),
              };
              atlasDrilldownOpen = true;
              renderProgressAtlas();
            }
          });
        });
        if (!atlasDrilldownOpen) {
          drillEl.className = "atlas-drilldown collapsed";
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar">
            <span class="atlas-drill-hint">${isDe() ? "Bundesland oben anklicken, um den offenen Agenten-Auftrag anzuzeigen." : "Select any state card above to inspect its open coding-agent prompt."}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="open" aria-expanded="false">${isDe() ? "Agenten-Auftrag einblenden ▾" : "Show agent prompt ▾"}</button>
          </div>`;
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        } else {
          drillEl.className = "atlas-drilldown";
          const selState = states.find((x) => atlasSelectedPrompt?.stateCode === x.state_code || atlasSelectedPrompt?.title?.includes(x.state_name)) || states[0];
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar" style="margin-bottom:8px">
            <span class="fig-label" style="margin:0">${isDe() ? "AUSGEWÄHLTES BUNDESLAND" : "SELECTED STATE TARGET"}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="close" aria-expanded="true">${isDe() ? "Ausblenden ▴" : "Hide ▴"}</button>
          </div>` + renderPromptBox(
            atlasSelectedPrompt?.title || fmtStateOpenTitle(selState),
            atlasSelectedPrompt?.prompt || pickLocaleField(selState, "agent_prompt_3line") || fallbackAgentPrompt("Landesbauordnung", "clusters/laender/lbo_core/", "bounties/BOUNTY_PACKS.json")
          );
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = false;
            renderProgressAtlas();
          });
          wirePromptCopyButtons(drillEl);
        }
      } else if (atlasTab === "eu") {
        const inst = A.pyramid?.level_0_eu?.instruments || [];
        subCtrl.innerHTML = `<span class="mute" style="font-size:0.86rem">${isDe() ? "Ebene 0 · Unmittelbar geltendes Unionsrecht genießt Anwendungsvorrang vor dem Bundes- und Landesrecht (Priorität 3000..3999)." : "Level 0 · Directly applicable EU regulations take priority over Bund & Länder rules in DeonticCore (Priority 3000..3999)."}</span>
          <span class="verdict-pill emerald">${euVer} / ${euTot} ${isDe() ? "geprüft" : "Verified"}</span>`;
        gridEl.className = "eu-grid";
        gridEl.innerHTML = inst.map((x) => {
          const isV = x.status === "verified";
          const shortTitle = pickLocaleField(x, "short_title");
          const title = pickLocaleField(x, "title");
          const citation = pickLocaleField(x, "citation");
          return `<button type="button" class="eu-card" style="text-align:left;cursor:pointer;font:inherit" data-eu-id="${esc(x.id)}">
            <div class="eu-card-head">
              <strong>${esc(shortTitle)}</strong>
              <span class="verdict-pill ${isV ? "emerald" : "amber"}">${isV ? (isDe() ? "Geprüft (Kern)" : "Verified Core") : (isDe() ? "Offen" : "Open")}</span>
            </div>
            <div style="font-size:0.82rem;color:var(--ink-2)">${esc(title)}</div>
            <div class="mono mute" style="font-size:0.74rem">${esc(citation)}${x.celex ? ` · CELEX ${esc(x.celex)}` : ""} · ${isDe() ? "Rang" : "Rank"} ${x.priority_rank}</div>
          </button>`;
        }).join("");
        gridEl.querySelectorAll("[data-eu-id]").forEach((card) => {
          card.addEventListener("click", () => {
            const obj = inst.find((z) => z.id === card.getAttribute("data-eu-id"));
            if (obj) {
              const shortTitle = pickLocaleField(obj, "short_title");
              const citation = pickLocaleField(obj, "citation");
              atlasSelectedPrompt = { title: `${shortTitle} (${citation})`, prompt: pickLocaleField(obj, "agent_prompt_3line") || fallbackAgentPrompt(shortTitle, `clusters/eu/${obj.id}/`, "bounties/BOUNTY_PACKS.json") };
              atlasDrilldownOpen = true;
              renderProgressAtlas();
            }
          });
        });
        if (!atlasDrilldownOpen) {
          drillEl.className = "atlas-drilldown collapsed";
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar">
            <span class="atlas-drill-hint">${isDe() ? "EU-Rechtsakt oben anklicken, um den zugehörigen Agenten-Auftrag anzuzeigen." : "Select any EU act card above to inspect its coding-agent prompt."}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="open" aria-expanded="false">${isDe() ? "Agenten-Auftrag einblenden ▾" : "Show agent prompt ▾"}</button>
          </div>`;
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        } else {
          drillEl.className = "atlas-drilldown";
          const firstOpenEu = inst.find((x) => x.status !== "verified") || inst[0];
          const firstEuShort = pickLocaleField(firstOpenEu, "short_title");
          const firstEuCit = pickLocaleField(firstOpenEu, "citation");
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar" style="margin-bottom:8px">
            <span class="fig-label" style="margin:0">${isDe() ? "AUSGEWÄHLTER EU-RECHTSAKT" : "SELECTED EU INSTRUMENT"}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="close" aria-expanded="true">${isDe() ? "Ausblenden ▴" : "Hide ▴"}</button>
          </div>` + renderPromptBox(
            atlasSelectedPrompt?.title || `${firstEuShort} (${firstEuCit})`,
            atlasSelectedPrompt?.prompt || pickLocaleField(firstOpenEu, "agent_prompt_3line") || fallbackAgentPrompt(firstEuShort, `clusters/eu/${firstOpenEu.id}/`, "bounties/BOUNTY_PACKS.json")
          );
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = false;
            renderProgressAtlas();
          });
          wirePromptCopyButtons(drillEl);
        }
      } else {
        const allB = A.bounties?.items || [];
        const gfCount = allB.filter((b) => b.good_first_agent_task).length;
        const filtered = allB.filter((b) => {
          const isBund = (b.jurisdiction || "").toLowerCase() === "bund";
          if (atlasBountyFilter === "good_first") return Boolean(b.good_first_agent_task);
          if (atlasBountyFilter === "bund") return isBund;
          if (atlasBountyFilter === "other") return !isBund;
          return true;
        });
        subCtrl.innerHTML = `<div class="btn-group">
            <button type="button" class="ed-btn ${atlasBountyFilter === "all" ? "primary" : ""}" aria-pressed="${atlasBountyFilter === "all" ? "true" : "false"}" data-bf="all">${isDe() ? `Alle (${allB.length})` : `All (${allB.length})`}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "good_first" ? "primary" : ""}" aria-pressed="${atlasBountyFilter === "good_first" ? "true" : "false"}" data-bf="good_first">${isDe() ? `Einstieg (${gfCount})` : `Good First Tasks (${gfCount})`}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "bund" ? "primary" : ""}" aria-pressed="${atlasBountyFilter === "bund" ? "true" : "false"}" data-bf="bund">${isDe() ? "Bund-Blätter" : "Federal Leaves"}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "other" ? "primary" : ""}" aria-pressed="${atlasBountyFilter === "other" ? "true" : "false"}" data-bf="other">${isDe() ? "Länder & Kollisionen" : "State & Bridges"}</button>
          </div>
          <span class="mono mute" style="font-size:0.78rem">${filtered.length} ${isDe() ? "gezeigt · 1 Sinneinheit = 1 Verzeichnis" : "shown · 1 unit = 1 isolated folder"}</span>`;
        subCtrl.querySelectorAll("[data-bf]").forEach((fb) => {
          fb.addEventListener("click", () => { atlasBountyFilter = fb.getAttribute("data-bf"); renderProgressAtlas(); });
        });
        gridEl.className = "bounty-grid";
        gridEl.innerHTML = filtered.slice(0, 12).map((b) => `
          <div class="bounty-card">
            <div class="bounty-card-head">
              <strong>${esc(formatBountyLabel(b.jurabk, pickLocaleField(b, "sinneinheit")))}</strong>
              <span class="verdict-pill ${b.good_first_agent_task ? "emerald" : "open"}">${b.good_first_agent_task ? (isDe() ? "Einstiegsaufgabe" : "good-first-agent-task") : esc(b.jurisdiction)}</span>
            </div>
            <div class="mono mute" style="font-size:0.75rem">${esc(b.target_dir)} · SHA256 ${esc((b.xml_sha256 || "").slice(0, 12))}…</div>
            <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;margin-top:4px">
              <span class="mono mute" style="font-size:0.72rem">${esc(b.bounty_id)}</span>
              <button type="button" class="ed-btn" data-select-bounty="${esc(b.bounty_id)}">${isDe() ? "Agenten-Auftrag öffnen" : "Send Your Agent Here"}</button>
            </div>
          </div>`).join("");
        gridEl.querySelectorAll("[data-select-bounty]").forEach((bb) => {
          bb.addEventListener("click", () => {
            const item = allB.find((x) => x.bounty_id === bb.getAttribute("data-select-bounty"));
            if (item) {
              atlasSelectedPrompt = { title: formatBountyLabel(item.jurabk, pickLocaleField(item, "sinneinheit")), prompt: pickLocaleField(item, "agent_prompt_3line") };
              atlasDrilldownOpen = true;
              renderProgressAtlas();
            }
          });
        });
        if (!atlasDrilldownOpen) {
          drillEl.className = "atlas-drilldown collapsed";
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar">
            <span class="atlas-drill-hint">${isDe() ? "Aufgabe oben wählen, um den kopierbaren Agenten-Auftrag einzublenden." : "Select any bounty card above to inspect its copyable agent prompt."}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="open" aria-expanded="false">${isDe() ? "Agenten-Auftrag einblenden ▾" : "Show agent prompt ▾"}</button>
          </div>`;
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = true;
            renderProgressAtlas();
          });
        } else {
          drillEl.className = "atlas-drilldown";
          const activeB = (atlasSelectedPrompt ? null : (filtered[0] || allB[0]));
          drillEl.innerHTML = `<div class="atlas-drill-toggle-bar" style="margin-bottom:8px">
            <span class="fig-label" style="margin:0">${isDe() ? "AUSGEWÄHLTE PRÜFAUFGABE" : "SELECTED BOUNTY PROMPT"}</span>
            <button type="button" class="ed-btn" data-atlas-drill-toggle="close" aria-expanded="true">${isDe() ? "Ausblenden ▴" : "Hide ▴"}</button>
          </div>` + renderPromptBox(
            atlasSelectedPrompt?.title || (activeB ? formatBountyLabel(activeB.jurabk, pickLocaleField(activeB, "sinneinheit")) : (isDe() ? "Aufgabenliste" : "Bounty Queue")),
            atlasSelectedPrompt?.prompt || pickLocaleField(activeB, "agent_prompt_3line") || fallbackAgentPrompt("BGB", "clusters/bgb/", "bounties/BOUNTY_PACKS.json")
          );
          drillEl.querySelector("[data-atlas-drill-toggle]")?.addEventListener("click", () => {
            atlasDrilldownOpen = false;
            renderProgressAtlas();
          });
          wirePromptCopyButtons(drillEl);
        }
      }
    }

    const atlasTabsAll = document.querySelectorAll("[data-atlas-tab]");
    const selectAtlasTab = (b) => {
      atlasTab = b.getAttribute("data-atlas-tab");
      atlasSelectedPrompt = null;
      atlasDrilldownOpen = false;
      renderProgressAtlas();
    };
    atlasTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectAtlasTab(b));
    });
    if (atlasTabsAll.length) {
      window.NORMVM_A11Y?.bindTablist(atlasTabsAll[0].closest("[role='tablist']"), atlasTabsAll, {
        label: isDe() ? "Ansichten des Formalisierungsfortschritts" : "Formalization progress views",
        panel: "atlasPanel",
        onSelect: selectAtlasTab,
      });
    }

    // Figure 2: Progress Ledger Table (Verified / Top 40 Open / All 6153 / EU Tracked)
    let progTab = "verified";
    let progPage = 0;
    const PROG_PAGE_SIZE = 20;
    const progHead = document.getElementById("progressHead");
    const progBody = document.getElementById("progressBody");
    const progPager = document.getElementById("progressPager");
    const progNote = document.getElementById("progressCountNote");
    const progSearch = document.getElementById("progressSearch");
    const progDetail = document.getElementById("progressDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(progDetail);

    function ensureCorpusIndexes() {
      const atlasNow = getAtlas();
      const hasAtlas = Boolean(atlasNow?.domains?.length);
      const hasCore = Boolean(F?.progress_ledger);
      const hasCatalog = Boolean(atlasNow?.statutes_catalog?.length);
      const hasDefects = Boolean(F?.dangling_findings || D?.traps?.length);
      if (hasDefects && !defSearchIndexesReady) ensureDefSearchIndexes();
      if (
        (!hasAtlas || atlasIndicesSynced) &&
        (!hasCore || coreIndicesSynced) &&
        (!hasCatalog || graphIndicesSynced)
      ) {
        return;
      }
      const metaUpdated = (hasAtlas && !atlasIndicesSynced) || (hasCore && !coreIndicesSynced);
      if (hasAtlas) atlasIndicesSynced = true;
      if (hasCore) coreIndicesSynced = true;

      if (metaUpdated) {
        A = atlasNow;
        syncVerifiedStatutes();
        openPriorityBySlug = new Map((F?.progress_ledger?.open_priority_statutes || []).map((x) => [x.slug, x]));
        (D.statutes || []).forEach((s) => { titleLookup[s.slug] = s.title || s.jurabk; });
        allVerifiedStatutes.forEach((s) => { titleLookup[s.slug] = s.title || s.jurabk; });
        (F?.progress_ledger?.open_priority_statutes || []).forEach((s) => { titleLookup[s.slug] = s.title || s.jurabk; });
        verifiedSearchIdx = allVerifiedStatutes.map((x) => ({
          item: x,
          key: `${x.jurabk}\0${x.slug}\0${x.proved_sections_list}\0${x.scope_de || ""}\0${x.scope_en || ""}`.toLowerCase(),
        }));
        openPrioritySearchIdx = (F?.progress_ledger?.open_priority_statutes || []).map((x) => ({
          item: x,
          key: `${x.jurabk}\0${x.slug}\0${x.title || ""}`.toLowerCase(),
        }));
        allEuRows = (atlasNow?.pyramid?.level_0_eu?.instruments?.length
          ? atlasNow.pyramid.level_0_eu.instruments
          : (F?.progress_ledger?.eu_tracked || []));
        euTrackedSearchIdx = allEuRows.map((x) => ({
          item: x,
          key: `${x.short_title}\0${x.title}\0${x.citation}`.toLowerCase(),
        }));
        ensureDefSearchIndexes();
      }

      if (hasCatalog && !graphIndicesSynced) {
        graphIndicesSynced = true;
        fullStatRows = (atlasNow.statutes_catalog || []).map((r) => {
          const slug = r[0];
          const jurabk = r[1];
          return {
            slug,
            jurabk,
            active_norms: r[3],
            year: r[7],
            in_deg: r[8],
            depth: r[9],
            words: r[10],
            wstf: r[11],
            slugLower: String(slug || "").toLowerCase(),
            jurabkLower: String(jurabk || "").toLowerCase(),
            titleLower: String(titleLookup[slug] || "").toLowerCase(),
          };
        });
        statIdxBySlug.clear();
        statIdxByJurabkLower.clear();
        fullStatRows.forEach((r, idx) => {
          if (!statIdxBySlug.has(r.slugLower)) statIdxBySlug.set(r.slugLower, idx);
          if (!statIdxByJurabkLower.has(r.jurabkLower)) statIdxByJurabkLower.set(r.jurabkLower, idx);
        });
        tapBucketsReady = false;
        jengaGraphReady = false;
        syncTapestryBuckets();
      } else if (fullStatRows.length && metaUpdated) {
        fullStatRows.forEach((r) => {
          r.titleLower = String(titleLookup[r.slug] || "").toLowerCase();
        });
      }
    }
    const syncCoreIndices = ensureCorpusIndexes;
    const syncGraphIndices = ensureCorpusIndexes;

    function renderProgressLedger() {
      ensureCorpusIndexes();
      if (!progBody || !progHead || !F) return;
      const progTabBtns = document.querySelectorAll("[data-prog-tab]");
      let activeProgBtn = null;
      progTabBtns.forEach((b) => {
        const isAct = b.getAttribute("data-prog-tab") === progTab;
        b.classList.toggle("active", isAct);
        if (isAct) activeProgBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(progTabBtns, activeProgBtn);
      const q = (progSearch?.value || "").trim().toLowerCase();

      if (progTab === "verified") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Bewiesene Vorschriften</th><th>Tiefe</th><th class="num">Bewiesen / Formalisierbar</th><th>Abdeckung</th></tr>`
          : `<tr><th>Statute</th><th>Verified Provisions</th><th>Depth</th><th class="num">Proved / Formalizable</th><th>Share</th></tr>`;
        const VERIFIED_PAGE_SIZE = 10;
        const allVerRows = allVerifiedStatutes;
        const rows = q ? verifiedSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : allVerRows;
        const pages = Math.max(1, Math.ceil(rows.length / VERIFIED_PAGE_SIZE));
        if (progPage >= pages) progPage = 0;
        const startIdx = progPage * VERIFIED_PAGE_SIZE;
        const slice = rows.slice(startIdx, startIdx + VERIFIED_PAGE_SIZE);
        if (progNote) {
          if (rows.length > VERIFIED_PAGE_SIZE) {
            progNote.textContent = isDe()
              ? `${startIdx + 1}–${startIdx + slice.length} von ${rows.length} Kerngesetzen`
              : `${startIdx + 1}–${startIdx + slice.length} of ${rows.length} verified statutes`;
          } else {
            progNote.textContent = isDe()
              ? `${rows.length} von ${allVerRows.length} Kerngesetzen`
              : `${rows.length} of ${allVerRows.length} verified statutes`;
          }
        }
        progBody.innerHTML = slice.map((x) => {
          const pct = x.formalizable_norms > 0 ? Math.min(100, Math.max(1, (100 * x.proved_sections_count / x.formalizable_norms))).toFixed(1) : "0.0";
          const lvlLbl = x.verification_level === "court_checked"
            ? (isDe() ? "Gerichtsfest (Rechtsprechung)" : "Precedent-checked")
            : (isDe() ? "Gesetzestext (Lean 4)" : "Statutory Lean 4");
          return `<tr class="clickable" data-prog-ver="${esc(x.slug)}">
            <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong></button> <span class="mono mute">${esc(x.slug)}</span></td>
            <td class="mono" style="font-size:0.79rem">${esc(x.proved_sections_list)}</td>
            <td><span class="tag ver">${esc(lvlLbl)}</span></td>
            <td class="num"><span class="ver-ink">${x.proved_sections_count}</span> / ${fmtInt(x.formalizable_norms)}</td>
            <td><span class="prog-track"><span class="prog-fill-ver" style="width:${pct}%"></span></span> <span class="mono mute" style="font-size:0.74rem">${fmtPct(pct, 1)}</span></td>
          </tr>`;
        }).join("") || `<tr><td colspan="5" class="mute">${isDe() ? "Keine Treffer." : "No matching verified statutes."}</td></tr>`;
        renderSimplePager(progPager, progPage, pages, (np) => { progPage = np; renderProgressLedger(); });
      } else if (progTab === "open") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Rang</th><th>Gesetz</th><th>Status</th><th class="num">Aktive Normen</th><th class="num">Formalisierbar</th><th class="num">Rückverweise</th></tr>`
          : `<tr><th>Rank</th><th>Statute</th><th>Status</th><th class="num">Active Norms</th><th class="num">Formalizable</th><th class="num">Incoming Citations</th></tr>`;
        const allOpenRows = F.progress_ledger?.open_priority_statutes || [];
        const rows = q ? openPrioritySearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : allOpenRows;
        const pages = Math.max(1, Math.ceil(rows.length / PROG_PAGE_SIZE));
        if (progPage >= pages) progPage = 0;
        const slice = rows.slice(progPage * PROG_PAGE_SIZE, (progPage + 1) * PROG_PAGE_SIZE);
        if (progNote) progNote.textContent = isDe() ? `${rows.length} priorisierte offene Gesetze` : `${rows.length} high-priority open statutes`;
        progBody.innerHTML = slice.map((x) => `
          <tr class="clickable" data-prog-open="${esc(x.slug)}">
            <td class="num">#${x.rank}</td>
            <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong></button> <span class="mono mute">${esc(x.slug)}</span><br><span class="mute" style="font-size:0.78rem">${esc((x.title || "").slice(0, 72))}</span></td>
            <td><span class="tag opn">${isDe() ? "Offen (0 %)" : "Open (0%)"}</span></td>
            <td class="num">${fmtInt(x.active_norms)}</td>
            <td class="num">${fmtInt(x.formalizable_norms)}</td>
            <td class="num">${fmtInt(x.cites_in)}</td>
          </tr>`).join("");
        renderSimplePager(progPager, progPage, pages, (np) => { progPage = np; renderProgressLedger(); });
      } else if (progTab === "all") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Jahr</th><th>Verifikationsstatus</th><th class="num">Normen</th><th class="num">Wörter</th><th class="num">Verweise</th></tr>`
          : `<tr><th>Statute</th><th>Year</th><th>Verification Status</th><th class="num">Norms</th><th class="num">Words</th><th class="num">In-Links</th></tr>`;
        const matched = q
          ? fullStatRows.filter((x) => x.jurabkLower.includes(q) || x.slugLower.includes(q) || x.titleLower.includes(q))
          : fullStatRows;
        const pages = Math.max(1, Math.ceil(matched.length / PROG_PAGE_SIZE));
        if (progPage >= pages) progPage = 0;
        const slice = matched.slice(progPage * PROG_PAGE_SIZE, (progPage + 1) * PROG_PAGE_SIZE);
        if (progNote) progNote.textContent = isDe() ? `${fmtInt(matched.length)} von 6.153 Gesetzen` : `${fmtInt(matched.length)} of 6,153 statutes`;
        progBody.innerHTML = slice.map((x) => {
          const isVer = verifiedSlugSet.has(x.slug);
          const badge = isVer
            ? `<span class="tag ver">${isDe() ? "Verifiziert (" + verifiedBySlug[x.slug].proved_sections_count + " §§)" : "Verified (" + verifiedBySlug[x.slug].proved_sections_count + " §§)"}</span>`
            : (x.depth === "D2"
              ? `<span class="tag opn">${isDe() ? "Vor-analysiert · Offen" : "Pre-Compiled · Open"}</span>`
              : `<span class="tag">${isDe() ? "Registriert · Offen" : "Registered · Open"}</span>`);
          return `<tr class="clickable" data-prog-any="${esc(x.slug)}">
            <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong></button> <span class="mono mute">${esc(x.slug)}</span></td>
            <td class="mono">${x.year}</td>
            <td>${badge}</td>
            <td class="num">${fmtInt(x.active_norms)}</td>
            <td class="num">${fmtInt(x.words)}</td>
            <td class="num">${fmtInt(x.in_deg)}</td>
          </tr>`;
        }).join("");
        renderSimplePager(progPager, progPage, pages, (np) => { progPage = np; renderProgressLedger(); });
      } else {
        progHead.innerHTML = isDe()
          ? `<tr><th>EU-Rechtsakt</th><th>Titel</th><th>Fundstelle</th><th>Status</th></tr>`
          : `<tr><th>EU Instrument</th><th>Title</th><th>Citation</th><th>Status</th></tr>`;
        const rows = q ? euTrackedSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : allEuRows;
        if (progNote) progNote.textContent = isDe() ? `${euVer} / ${rows.length} EU-Rechtsakte verifiziert` : `${euVer} / ${rows.length} tracked EU instruments verified`;
        progBody.innerHTML = rows.map((x) => {
          const isVer = x.status === "verified";
          const stBadge = isVer
            ? `<span class="tag ver">${isDe() ? "Verifiziert (" + esc(x.proved_sections_count || "Kern") + ")" : "Verified (" + esc(x.proved_sections_count || "Core") + ")"}</span>`
            : `<span class="tag cau">${isDe() ? "Offen (EUR-Lex ausstehend)" : "Open (Awaiting EUR-Lex sync)"}</span>`;
          return `<tr>
            <td><strong>${esc(x.short_title)}</strong></td>
            <td>${esc(x.title)}</td>
            <td class="mono" style="font-size:0.78rem">${esc(x.citation)}</td>
            <td>${stBadge}</td>
          </tr>`;
        }).join("");
        if (progPager) progPager.innerHTML = "";
      }
    }

    if (progBody) {
      progBody.addEventListener("click", (e) => {
        const tr = e.target.closest("tr[data-prog-ver], tr[data-prog-open], tr[data-prog-any]");
        if (!tr || !progDetail) return;
        const verSlug = tr.getAttribute("data-prog-ver");
        if (verSlug) {
          const x = verifiedBySlug[verSlug];
          if (!x) return;
          const remain = Math.max(0, x.formalizable_norms - x.proved_sections_count);
          progDetail.innerHTML = isDe()
            ? `<strong>${esc(x.jurabk)} — ${esc(x.title)}</strong><br>` +
              `<span><strong>Bewiesener Umfang (${x.proved_sections_count} Normen):</strong> ${esc(x.proved_sections_list)}</span><br>` +
              `<span><strong>Abgedeckte Logik:</strong> ${esc(x.scope_de)}</span><br>` +
              `<span class="mono mute" style="font-size:0.78rem">Lean-Modul: ${esc(x.lean_module)} · Formalisierbar offen: ${fmtInt(remain)} Normen · Bewusster Verzicht (Ermessen): ${fmtInt(x.abstained_norms)} Normen</span>`
            : `<strong>${esc(x.jurabk)} — ${esc(x.title)}</strong><br>` +
              `<span><strong>Proved Clauses (${x.proved_sections_count}):</strong> ${esc(x.proved_sections_list)}</span><br>` +
              `<span><strong>Scope:</strong> ${esc(x.scope_en)}</span><br>` +
              `<span class="mono mute" style="font-size:0.78rem">Lean module: ${esc(x.lean_module)} · Remaining open formalizable norms: ${fmtInt(remain)} · Abstained discretionary norms: ${fmtInt(x.abstained_norms)}</span>`;
          return;
        }
        const openSlug = tr.getAttribute("data-prog-open");
        if (openSlug) {
          const x = openPriorityBySlug.get(openSlug);
          if (!x) return;
          progDetail.innerHTML = isDe()
            ? `<strong>${esc(x.jurabk)} (${esc(x.slug)}) — Noch nicht formalisiert</strong><br>` +
              `<span>${esc(x.title)}</span><br>` +
              `<span class="mono mute" style="font-size:0.78rem">Prioritätsrang #${x.rank} · ${fmtInt(x.cites_in)} eingehende Gesetzesverweise · ${fmtInt(x.formalizable_norms)} strukturell formalisierbare Normen warten auf Lean-4-Umsetzung.</span>`
            : `<strong>${esc(x.jurabk)} (${esc(x.slug)}) — Not Yet Formalized</strong><br>` +
              `<span>${esc(x.title)}</span><br>` +
              `<span class="mono mute" style="font-size:0.78rem">Priority rank #${x.rank} · ${fmtInt(x.cites_in)} incoming statutory callers · ${fmtInt(x.formalizable_norms)} formalizable norms awaiting Lean 4 mechanization.</span>`;
          return;
        }
        const anySlug = tr.getAttribute("data-prog-any");
        if (anySlug) {
          const idx = statIdxBySlug.get(anySlug.toLowerCase());
          const r = idx != null ? fullStatRows[idx] : null;
          const v = verifiedBySlug[anySlug];
          if (!r) return;
          progDetail.innerHTML = v
            ? `<strong>${esc(r.jurabk)} (${r.year})</strong> — <span class="ver-ink">${esc(v.proved_sections_list)}</span><br><span class="mute">${esc(isDe() ? v.scope_de : v.scope_en)}</span>`
            : `<strong>${esc(r.jurabk)} (${r.year})</strong> — ${esc(titleLookup[anySlug] || r.jurabk)}<br><span class="mono mute">${r.active_norms} ${isDe() ? "Normen" : "norms"} · ${fmtInt(r.words)} ${isDe() ? "Wörter" : "words"} · WSTF ${r.wstf} · ${isDe() ? "Noch offen für formale Beweise." : "Open for Lean 4 mechanization."}</span>`;
        }
      });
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

    const debouncedProgSearch = debounce(() => {
      progPage = 0;
      renderProgressLedger();
      if (progNote?.textContent) window.NORMVM_A11Y?.announcePolite(progNote.textContent, 300);
    }, 120);
    const progTabsAll = document.querySelectorAll("[data-prog-tab]");
    const selectProgTab = (b) => { debouncedProgSearch.cancel(); progTab = b.getAttribute("data-prog-tab"); progPage = 0; renderProgressLedger(); };
    progTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectProgTab(b));
    });
    if (progTabsAll.length) {
      window.NORMVM_A11Y?.bindTablist(progTabsAll[0].closest("[role='tablist']"), progTabsAll, {
        label: isDe() ? "Ansichten des Fortschrittsregisters" : "Statute progress ledger views",
        panel: "progressLedgerPanel",
        onSelect: selectProgTab,
      });
    }
    progSearch?.addEventListener("input", debouncedProgSearch);

    // Figure 3: Compact 6,153-Statute Logarithmic Architectural Skyline
    const tapCanvas = document.getElementById("tapestryCanvas");
    const tapHover = document.getElementById("tapestryHover");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(tapHover);
    let tapMode = "progress";
    let tapBoxes = [];
    let tapHoverSlug = null;
    let tapKeyFocused = false;
    let tapCursor = null;
    const decKeys = ["1871-1948", "1949-1969", "1970-1989", "1990-1999", "2000-2009", "2010-2019", "2020-2026"];
    function decOf(y) {
      if (y < 1949) return 0; if (y < 1970) return 1; if (y < 1990) return 2;
      if (y < 2000) return 3; if (y < 2010) return 4; if (y < 2020) return 5;
      return 6;
    }
    let tapBucketsReady = false;
    let tapBuckets = decKeys.map(() => []);
    let maxLogNorms = 4;
    function ensureTapestryData() {
      if (tapBucketsReady || !F) return;
      ensureCorpusIndexes();
      if (!fullStatRows.length) return;
      tapBucketsReady = true;
      tapBuckets = decKeys.map(() => []);
      maxLogNorms = Math.max(4, Math.log2(1 + Math.max(100, ...fullStatRows.map((r) => r.active_norms || 1))));
      fullStatRows.forEach((r) => {
        const pc = verifiedSlugSet.has(r.slug) ? 2 : (r.depth === "D2" ? 1 : 0);
        tapBuckets[decOf(r.year)].push({ ...r, tier: pc });
      });
      tapBuckets.forEach((b) => b.sort((a, b2) => b2.active_norms - a.active_norms || b2.tier - a.tier));
    }
    const syncTapestryBuckets = ensureTapestryData;

    function drawTapestry(measuredWidth) {
      if (!tapCanvas || !F) return;
      ensureTapestryData();
      if (!fullStatRows.length) return;
      const rawW = (typeof measuredWidth === "number" && measuredWidth > 0)
        ? measuredWidth
        : tapCanvas.getBoundingClientRect().width;
      const cssW = Math.max(320, Math.round(rawW || 1000));
      const isNarrow = cssW < 640;
      const cssH = isNarrow ? 258 : 230;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      tapCanvas.width = cssW * dpr;
      tapCanvas.height = cssH * dpr;
      tapCanvas.style.height = cssH + "px";
      const ctx = tapCanvas.getContext("2d");
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const bg = getCssVar("--bg-elev");
      const cVer = getCssVar("--verified");
      const cOpn = getCssVar("--open");
      const cAbs = getCssVar("--abstain");
      const cMute = getCssVar("--mute");
      const cRule = getCssVar("--rule");
      const cInk = getCssVar("--ink");
      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, cssW, cssH);

      const padX = isNarrow ? 12 : 16, topY = 34, botY = 202, maxH = botY - topY, plotW = cssW - 2 * padX;
      const total = fullStatRows.length || 6153;

      // Subtle architectural datum guidelines
      ctx.strokeStyle = cRule;
      ctx.lineWidth = 1;
      [botY, botY - maxH * 0.5, topY].forEach((gy, gi) => {
        ctx.beginPath();
        ctx.setLineDash(gi === 0 ? [] : [2, 4]);
        ctx.moveTo(padX, gy);
        ctx.lineTo(cssW - padX, gy);
        ctx.stroke();
      });
      ctx.setLineDash([]);

      const decShortKeys = ["<49", "'49", "'70", "'90", "'00", "'10", "'20"];
      const colGap = isNarrow ? 6 : 10;
      const gapTot = (decKeys.length - 1) * colGap;
      const minW = Math.min(72, Math.floor((plotW - gapTot) / decKeys.length));
      const flexW = Math.max(0, (plotW - gapTot) - minW * decKeys.length);
      let curX = padX;
      tapBoxes = [];
      let hoverRect = null;
      let lastLblRight = -Infinity;
      ctx.font = "600 10px ui-monospace, monospace";
      ctx.textAlign = "left";
      tapBuckets.forEach((b, di) => {
        const w = minW + (b.length / total) * flexW;
        const decLbl = isNarrow ? decShortKeys[di] : decKeys[di];
        const lblW = ctx.measureText(decLbl).width;
        const lblX = curX + 2;
        if (!isNarrow || (lblX >= lastLblRight + 6 && lblX + lblW <= cssW - padX)) {
          ctx.fillStyle = cMute;
          ctx.fillText(decLbl, lblX, 16);
          lastLblRight = lblX + lblW;
        }
        const colStep = w / Math.max(1, b.length);
        const peaks = [];
        for (let i = 0; i < b.length; i++) {
          const item = b[i];
          const x = curX + i * colStep;
          const tw = Math.max(1.2, colStep * 0.86);
          const h = Math.max(5, (Math.log2(1 + (item.active_norms || 1)) / maxLogNorms) * maxH);
          const yTop = botY - h;
          const isVer = verifiedSlugSet.has(item.slug);
          const isHov = tapHoverSlug === item.slug;

          if (isHov) {
            ctx.fillStyle = cInk;
            ctx.globalAlpha = 0.95;
            hoverRect = { x: x + tw * 0.5, yTop, item };
          } else if (tapMode === "progress") {
            ctx.fillStyle = isVer ? cVer : (item.depth === "D2" ? cOpn : cAbs);
            ctx.globalAlpha = isVer ? 0.98 : (item.depth === "D2" ? 0.54 : 0.25);
          } else if (tapMode === "v2") {
            ctx.fillStyle = item.depth === "D4" || item.depth === "D3" || item.depth === "D2" ? cOpn : cAbs;
            ctx.globalAlpha = item.depth === "D4" || item.depth === "D3" ? 0.95 : (item.depth === "D2" ? 0.72 : 0.28);
          } else {
            ctx.fillStyle = item.depth === "D3" ? cOpn : cAbs;
            ctx.globalAlpha = item.depth === "D3" ? 0.9 : 0.28;
          }
          ctx.fillRect(x, yTop, tw, h);
          if (isVer && tapMode === "progress") {
            peaks.push({ px: x + Math.max(1.5, tw * 0.5), py: yTop - 3 });
          }
          tapBoxes.push({ x0: x, x1: x + Math.max(tw, 2.2), item });
        }
        ctx.globalAlpha = 1.0;
        peaks.forEach((pk) => {
          ctx.beginPath();
          ctx.arc(pk.px, pk.py, 2.5, 0, Math.PI * 2);
          ctx.fillStyle = cVer;
          ctx.fill();
        });
        curX += w + colGap;
      });

      if (hoverRect) {
        const focusRing = getCssVar("--focus-ring") || cInk;
        const focusHalo = getCssVar("--focus-ring-halo") || bg;
        ctx.save();
        ctx.strokeStyle = tapKeyFocused ? focusRing : cInk;
        ctx.lineWidth = tapKeyFocused ? 1.8 : 1;
        ctx.setLineDash(tapKeyFocused ? [] : [3, 3]);
        ctx.beginPath();
        ctx.moveTo(hoverRect.x, topY - 8);
        ctx.lineTo(hoverRect.x, botY);
        ctx.stroke();
        ctx.restore();
        if (tapKeyFocused) {
          ctx.beginPath();
          ctx.arc(hoverRect.x, hoverRect.yTop, 6.5, 0, Math.PI * 2);
          ctx.fillStyle = focusHalo;
          ctx.fill();
          ctx.lineWidth = 2.4;
          ctx.strokeStyle = focusRing;
          ctx.stroke();
        }
        ctx.beginPath();
        ctx.arc(hoverRect.x, hoverRect.yTop, 3.5, 0, Math.PI * 2);
        ctx.fillStyle = tapKeyFocused ? focusRing : cInk;
        ctx.fill();
      }

      // Bottom scale & 3-swatch legend (stacked into two rows on narrow viewports)
      ctx.font = "500 10px ui-monospace, monospace";
      ctx.textAlign = "left";
      ctx.fillStyle = cMute;
      const capStr = isDe() ? "Höhe = log₂(1 + aktive Normen)" : "Spire height = log₂(1 + active norms)";
      const tapLeg = isDe()
        ? [[cVer, "Lean 4"], [cOpn, "Formalisierbar"], [cAbs, "Ermessen"]]
        : [[cVer, "Lean 4"], [cOpn, "Formalizable"], [cAbs, "Abstained"]];
      if (isNarrow) {
        ctx.fillText(capStr, padX, 222);
        let lx = padX;
        for (let li = 0; li < tapLeg.length; li++) {
          const [col, txt] = tapLeg[li];
          ctx.fillStyle = col;
          ctx.fillRect(lx, 236, 9, 9);
          ctx.fillStyle = cMute;
          ctx.fillText(txt, lx + 13, 244);
          lx += 13 + ctx.measureText(txt).width + 14;
        }
      } else {
        ctx.fillText(capStr, padX, 220);
        let rx = cssW - padX;
        ctx.textAlign = "right";
        for (let li = tapLeg.length - 1; li >= 0; li--) {
          const [col, txt] = tapLeg[li];
          const tw = ctx.measureText(txt).width;
          ctx.fillStyle = cMute;
          ctx.fillText(txt, rx, 220);
          ctx.fillStyle = col;
          ctx.fillRect(rx - tw - 14, 212, 9, 9);
          rx -= (tw + 28);
        }
        ctx.textAlign = "left";
      }
    }
    drawTapestryFn = drawTapestry;
    const tapModeBtns = document.querySelectorAll("[data-tap-mode]");
    tapModeBtns.forEach((b) => {
      b.addEventListener("click", () => {
        tapMode = b.getAttribute("data-tap-mode");
        tapModeBtns.forEach((x) => x.classList.toggle("active", x === b));
        window.NORMVM_A11Y?.setPressedGroup(tapModeBtns, b);
        drawTapestry();
      });
    });
    if (tapCanvas && tapHover) {
      function renderTapReadout(r) {
        if (!r || !tapHover) return;
        const stLbl = verifiedSlugSet.has(r.slug) ? (isDe() ? "In Lean 4 verifiziert" : "Verified in Lean 4") : (isDe() ? "Offen (" + r.depth + ")" : "Open (" + r.depth + ")");
        tapHover.innerHTML = `<strong>${esc(r.jurabk)} (${r.year})</strong> — ${fmtInt(r.active_norms)} ${isDe() ? "Normen" : "norms"} · ${fmtInt(r.words)} ${isDe() ? "Wörter" : "words"} · <span class="mono">${esc(stLbl)}</span>`;
      }
      tapHover.textContent = isDe()
        ? "Bewegen Sie den Mauszeiger über eine Spitze — oder fokussieren Sie die Grafik (Pfeiltasten / Bild↑ / Bild↓ / Enter) — um das Gesetz im Jenga-Turm zu ziehen."
        : "Move across any vertical spire—or focus the canvas and use Arrow / PageUp / PageDown / Enter keys—to inspect one of the 6,153 laws and pull it in the Jenga Tower.";
      tapCanvas.addEventListener("mousemove", (e) => {
        const rect = tapCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left;
        const hitIdx = tapBoxes.findIndex((b) => mx >= b.x0 && mx <= b.x1);
        if (hitIdx < 0) return;
        const r = tapBoxes[hitIdx].item;
        tapKeyFocused = false;
        if (tapHoverSlug !== r.slug) {
          tapHoverSlug = r.slug;
          drawTapestry();
        }
        renderTapReadout(r);
      });
      tapCanvas.addEventListener("mouseleave", () => {
        if (!tapKeyFocused && tapHoverSlug !== null) { tapHoverSlug = null; drawTapestry(); }
      });
      tapCanvas.addEventListener("click", (e) => {
        const rect = tapCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left;
        const hit = tapBoxes.find((b) => mx >= b.x0 && mx <= b.x1);
        if (!hit) return;
        if (typeof selectJengaStatute === "function") {
          ensureActHydrated("corpus");
          selectJengaStatute(hit.item.slug, true);
          document.getElementById("jengaCanvas")?.closest(".figure-stage")?.scrollIntoView({ behavior: prefersReduced() ? "auto" : "smooth", block: "start" });
        }
      });
      if (window.NormVmA11y) {
        tapCursor = window.NormVmA11y.bindCanvasKeyboardCursor(tapCanvas, {
          pageStep: 50,
          rowStep: 1,
          roleDescription: () => (isDe() ? "Interaktive Korpus-Grafik (Pfeiltasten, Bild↑/↓, Pos1/Ende, Enter)" : "Interactive statute skyline (Arrow keys, PageUp/PageDown, Home/End, Enter)"),
          getCount: () => tapBoxes.length,
          onFocusChange: (idx) => {
            const box = tapBoxes[idx];
            if (!box) return;
            tapKeyFocused = true;
            tapHoverSlug = box.item.slug;
            drawTapestry();
            renderTapReadout(box.item);
          },
          onActivate: (idx) => {
            const box = tapBoxes[idx];
            if (!box) return;
            if (typeof selectJengaStatute === "function") {
              ensureActHydrated("corpus");
              selectJengaStatute(box.item.slug, true);
              document.getElementById("jengaCanvas")?.closest(".figure-stage")?.scrollIntoView({ behavior: prefersReduced() ? "auto" : "smooth", block: "start" });
            }
          },
          onBlur: () => {
            tapKeyFocused = false;
            if (tapHoverSlug !== null) { tapHoverSlug = null; drawTapestry(); }
          },
          getFallbackText: (idx) => {
            const box = tapBoxes[idx];
            if (!box) {
              return isDe()
                ? "Nationaler Normbestand (6.153 Bundesgesetze nach Jahrzehnt). Pfeiltasten und Bild↑/↓ zur Navigation, Enter zum Ziehen im Jenga-Turm."
                : "National corpus tapestry of 6,153 federal statutes by enactment decade. Use Arrow keys, PageUp, PageDown, Home, End to inspect and Enter to pull in the Jenga Tower.";
            }
            const r = box.item;
            return isDe()
              ? `Fokussiert (${idx + 1}/${tapBoxes.length}): ${r.jurabk} (${r.year}), ${fmtInt(r.active_norms)} aktive Normen, ${fmtInt(r.words)} Wörter, Status ${verifiedSlugSet.has(r.slug) ? "Lean 4 verifiziert" : r.depth}.`
              : `Focused (${idx + 1}/${tapBoxes.length}): ${r.jurabk} (${r.year}), ${fmtInt(r.active_norms)} active norms, ${fmtInt(r.words)} words, status ${verifiedSlugSet.has(r.slug) ? "Verified in Lean 4" : r.depth}.`;
          },
        });
      }
    }

    // =========================================================================
    // ARTICLE II: COMPLETE 990-FINDING DEFECT SUMMARY & EXPLORER
    // =========================================================================
    const narrowTouchMql = typeof window.matchMedia === "function"
      ? window.matchMedia("(max-width: 960px), (pointer: coarse)")
      : null;
    const isNarrowTouch = () => Boolean(narrowTouchMql && narrowTouchMql.matches);
    const svgInteractiveAttrs = (opts) => (
      window.NormVmA11y && typeof window.NormVmA11y.svgInteractiveAttrs === "function"
        ? window.NormVmA11y.svgInteractiveAttrs(opts)
        : ""
    );
    const setSvgInteractiveSemantics = (el, interactive, opts) => (
      window.NormVmA11y && typeof window.NormVmA11y.setSvgInteractiveSemantics === "function"
        ? window.NormVmA11y.setSvgInteractiveSemantics(el, interactive, opts)
        : el
    );
    const setSvgInteractivePressed = (el, pressed) => (
      window.NormVmA11y && typeof window.NormVmA11y.setSvgInteractivePressed === "function"
        ? window.NormVmA11y.setSvgInteractivePressed(el, pressed)
        : false
    );

    function ensureMobileChartPicker(svgEl, pickerId, labelText, options, selectedValue, onSelect) {
      const anchor = svgEl?.closest(".svg-frame") || svgEl;
      if (!anchor || !anchor.parentNode) return null;
      let wrap = document.getElementById(`${pickerId}Wrap`);
      let sel = document.getElementById(pickerId);
      let lbl = wrap ? wrap.querySelector("label") : null;
      if (!wrap) {
        wrap = document.createElement("div");
        wrap.className = "mobile-chart-picker";
        wrap.id = `${pickerId}Wrap`;
        lbl = document.createElement("label");
        lbl.setAttribute("for", pickerId);
        sel = document.createElement("select");
        sel.id = pickerId;
        sel.className = "ctrl-select";
        wrap.appendChild(lbl);
        wrap.appendChild(sel);
        anchor.insertAdjacentElement("afterend", wrap);
      }
      if (lbl) lbl.textContent = labelText;
      if (sel) {
        const keySig = options.map((o) => `${o.value}\u001f${o.label}`).join("\u001e");
        if (sel.dataset.optSig !== keySig) {
          sel.innerHTML = options.map((o) => `<option value="${esc(o.value)}">${esc(o.label)}</option>`).join("");
          sel.dataset.optSig = keySig;
        }
        if (selectedValue !== undefined && selectedValue !== null) {
          sel.value = String(selectedValue);
        }
        sel.onchange = () => onSelect(sel.value);
      }
      return sel;
    }

    const defSummarySvg = document.getElementById("defectSummarySvg");
    function renderDefectSummarySvg() {
      if (!defSummarySvg || !F) return;
      const ghostW = Number(F?.totals?.pure_ghost_min_words ?? 0);
      const items = [
        { key: "dangling", cnt: (F.dangling_findings || []).length, color: "var(--defect)", en: "Broken Internal References (Dangling / Repealed)", de: "Ins Leere führende Binnenverweise" },
        { key: "dm", cnt: (F.dm_residues || []).length, color: "var(--caution)", en: "Active D-Mark Clauses (2026 Federal XML)", de: "Aktive D-Mark-Beträge im Bundesrecht 2026" },
        { key: "zombies", cnt: (F.zombie_sunsets || []).length, color: "var(--open)", en: "Past-Date Sunset & Reunification Clauses", de: "Abgelaufene Frist- & Stichtagsklauseln" },
        { key: "ghosts", cnt: (F.ghost_cemetery || []).length, color: "var(--abstain)", en: `Unreferenced Acts (${ghostW.toLocaleString("en-US")} words)`, de: `Unreferenzierte Rechtsakte (${ghostW.toLocaleString("de-DE")} Wörter)` },
        { key: "traps", cnt: (D.traps || []).length, color: "var(--verified)", en: "Machine-Proved Cross-Code Collisions & Cliffs", de: "In Lean 4 bewiesene Normkollisionen & Sprünge" },
        { key: "cycles", cnt: (F.definitional_cycles || []).length, color: "var(--ink)", en: "Circular Definitional Loop (InvZulG 1991)", de: "Zirkuläre Legaldefinition (InvZulG 1991)" },
      ];
      const narrow = isNarrowChart(defSummarySvg);
      const W = narrow ? 360 : 940;
      const padL = narrow ? 10 : 395;
      const padR = narrow ? 10 : 65;
      const rowH = narrow ? 44 : 34;
      const topY = narrow ? 10 : 20;
      const H = narrow ? (topY + items.length * rowH + 8) : 245;
      defSummarySvg.setAttribute("viewBox", `0 0 ${W} ${H}`);
      const plotW = W - padL - padR;
      const maxC = 550;
      const compactSvg = isNarrowTouch();
      let svg = "";
      items.forEach((it, idx) => {
        const y = topY + idx * rowH;
        const bw = Math.max(4, (it.cnt / maxC) * plotW);
        const lbl = isDe() ? it.de : it.en;
        const ariaLbl = isDe()
          ? `${lbl}: ${fmtInt(it.cnt)} Einträge. Enter öffnet das Register.`
          : `${lbl}: ${fmtInt(it.cnt)} findings. Press Enter to open ledger.`;
        const defInteractiveAttrs = svgInteractiveAttrs({
          interactive: !compactSvg,
          label: ariaLbl,
        });
        svg += `<g class="def-sum-row" data-jump-def="${it.key}"${defInteractiveAttrs} style="cursor:pointer">`;
        svg += `<rect x="0" y="${y - 5}" width="${W}" height="44" fill="transparent" />`;
        if (narrow) {
          svg += `<text x="${padL}" y="${y + 13}" text-anchor="start" fill="var(--ink-2)" font-size="11" font-family="var(--sans)">${esc(lbl)}</text>`;
          svg += `<text x="${W - padR}" y="${y + 13}" text-anchor="end" fill="var(--ink)" font-size="11.5" font-weight="700" font-family="var(--mono)">${fmtInt(it.cnt)}</text>`;
          svg += `<rect x="${padL}" y="${y + 19}" width="${plotW}" height="14" fill="var(--bg-inset)" rx="1" />`;
          svg += `<rect x="${padL}" y="${y + 19}" width="${bw.toFixed(1)}" height="14" fill="${it.color}" opacity="0.88" rx="1" />`;
        } else {
          svg += `<text x="${padL - 12}" y="${y + 18}" text-anchor="end" fill="var(--ink-2)" font-size="12.5" font-family="var(--sans)">${esc(lbl)}</text>`;
          svg += `<rect x="${padL}" y="${y + 5}" width="${bw.toFixed(1)}" height="18" fill="${it.color}" opacity="0.88" rx="1" />`;
          svg += `<text x="${(padL + bw + 8).toFixed(1)}" y="${y + 18}" fill="var(--ink)" font-size="12.5" font-weight="600" font-family="var(--mono)">${fmtInt(it.cnt)}</text>`;
        }
        svg += `</g>`;
      });
      defSummarySvg.innerHTML = svg;
      const jumpDefByKey = (key) => {
        if (!key) return;
        defTab = key;
        defPage = 0;
        renderDefectExplorer();
        document.getElementById("defectLedgerStage")?.scrollIntoView({ behavior: "smooth", block: "start" });
      };
      const activateDefRow = (g) => jumpDefByKey(g.getAttribute("data-jump-def"));
      defSummarySvg.querySelectorAll("[data-jump-def]").forEach((g) => {
        g.addEventListener("click", () => activateDefRow(g));
      });
      if (window.NormVmA11y && !compactSvg) {
        window.NormVmA11y.bindRovingGroup(defSummarySvg, "g.def-sum-row", {
          onActivate: activateDefRow,
          getAccessibleSuffix: () => (isDe()
            ? "Einträge. Enter öffnet das Register."
            : "findings. Press Enter to open ledger."),
        });
      }
      ensureMobileChartPicker(
        defSummarySvg,
        "defectSummaryPicker",
        isDe() ? "Befund-Kategorie öffnen:" : "Jump to finding category:",
        items.map((it) => ({ value: it.key, label: `${isDe() ? it.de : it.en} (${fmtInt(it.cnt)})` })),
        defTab,
        (val) => jumpDefByKey(val),
      );
    }

    let defTab = "traps";
    let defPage = 0;
    const DEF_PAGE_SIZE = 20;
    const defHead = document.getElementById("defectHead");
    const defBody = document.getElementById("defectBody");
    const defPager = document.getElementById("defectPager");
    const defNote = document.getElementById("defectCountNote");
    const defSearch = document.getElementById("defectSearch");
    const defDistinct = document.getElementById("defectDistinctChk");
    const defDetail = document.getElementById("defectDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(defDetail);

    const TRAP_LOCALE = {
      day22_double_bind: {
        en: {
          headline: "Day-22 Insolvency vs. Social Security Double Bind",
          trace: "Day 22 past § 17 InsO onset: § 15b(8) shields § 69 AO taxes, leaving § 266a StGB unshielded (0/32 safe corners).",
        },
        de: {
          tag: "InsO § 15b Abs. 8 vs. StGB § 266a",
          headline: "Tag-22-Pflichtenkollision zwischen § 15b InsO und § 266a StGB",
          trace: "Ab Tag 22 nach Zahlungsunfähigkeit schützt § 15b Abs. 8 InsO zwar Steuern (§ 69 AO), spart aber Sozialabgaben (§ 266a StGB) aus (0/32 sichere Eckfälle).",
          summary: "Nach Ablauf der 21-Tages-Frist schützt § 15b Abs. 8 InsO fristgerechte Steuerabführungen (§ 69 AO), nicht jedoch Arbeitnehmeranteile zur Sozialversicherung (§ 266a StGB). Erst Insolvenzantrag (§ 15a InsO) mit Verwalterzustimmung oder Selbstanzeige (§ 266a Abs. 6 StGB) stellt alle 32 Auslegungswelten sicher.",
          cure: "Ganzzahlig geprüfte Sanierungsfolge: Insolvenzantrag + Verwalterzustimmung bzw. § 266a Abs. 6 StGB → 32/32 sichere Welten.",
        },
      },
      one_cent_illiquidity: {
        en: {
          headline: "+1 Cent Crosses the 10.00% Illiquidity Cliff",
          trace: "At €100,000 due: €90,000.00 liquid = 10.00% gap (illiquid, 24/32 trap) vs. €90,000.01 = 9.9999% (32/32 safe).",
        },
        de: {
          tag: "InsO § 17 Abs. 2 · BGH IX ZR 123/04",
          headline: "+1\u00A0Cent überschreitet die 10,00\u00A0%-Zahlungsunfähigkeitsschwelle",
          trace: "Bei 100.000\u00A0€ Fälligkeiten: 90.000,00\u00A0€ liquide = 10,00\u00A0% Lücke (illiquide, 24/32 blockierte Eckfälle) vs. 90.000,01\u00A0€ = 9,9999\u00A0% (32/32 sichere Eckfälle).",
          summary: "Gegenüber 100.000,00\u00A0€ fälligen Verbindlichkeiten begründen 90.000,00\u00A0€ Liquidität exakt 10,0000\u00A0% Deckungslücke (BGH IX ZR 123/04). Ein zusätzlicher Cent (90.000,01\u00A0€) senkt die Lücke auf 9,9999\u00A0% und beseitigt die Zahlungseinstellung.",
          cure: "Exakte ganzzahlige Kreuzmultiplikation (Lücke × 10 ≥ Fälligkeit) verhindert Rundungsdrift zwischen Lean 4 und Rust.",
        },
      },
      bavaria_berlin_holiday: {
        en: {
          headline: "Fronleichnam Saves Bavaria While Berlin Defaults",
          trace: "2026-05-14 + 21d hits 2026-06-04: Bavaria (Fronleichnam) shifts to June 5 (+1d via BGB § 193); Berlin does not.",
        },
        de: {
          tag: "BGB § 193 · FTG BY vs. FTG BE",
          headline: "Fronleichnam rettet die bayerische Frist, während sie in Berlin verstreicht",
          trace: "14.05.2026 + 21 Tage = 04.06.2026: Bayern verschiebt per Feiertagsgesetz nach § 193 BGB auf den 05.06.; Berlin hat Werktag.",
          summary: "Eine ab 14.05.2026 laufende 21-Tages-Frist endet am Donnerstag, 04.06.2026 (Fronleichnam). In München verlängert § 193 BGB i. V. m. BayFTG die Frist auf Freitag, 05.06.2026; in Berlin verstreicht die Frist bereits am 04.06.2026.",
          cure: "Auswertung aller 16 Landesfeiertagsgesetze per Bitmaske vor jeder Fristberechnung nach § 193 BGB.",
        },
      },
      valid_yet_forbidden: {
        en: {
          headline: "The Valid-Yet-Forbidden M&A Agency Trap",
          trace: "External power valid (§ 37(2) GmbHG, 32/32) collides with missing internal consent (§§ 37(1), 43(2)) → 0/32 safe.",
        },
        de: {
          tag: "GmbHG § 37 Abs. 2 vs. §§ 37 Abs. 1, 43 Abs. 2",
          headline: "Wirksam im Außenverhältnis, pflichtwidrig im Innenverhältnis (§ 37 GmbHG)",
          trace: "Vertretungsmacht unbeschränkt wirksam (§ 37 Abs. 2 GmbHG, 32/32 Eckfälle), aber Innenverbot verletzt (§ 43 Abs. 2) → 0/32 sichere Eckfälle.",
          summary: "Schließt ein alleinvertretungsberechtigter Geschäftsführer einen notariellen Anteilsverkauf über 500.000\u00A0€ ohne internen Gesellschafterbeschluss (>100.000\u00A0€), bindet der Vertrag die GmbH außenwirksam (§ 37 Abs. 2 GmbHG), löst jedoch im Innenverhältnis Schadensersatz nach § 43 Abs. 2 GmbHG aus.",
          cure: "Trennung von rechtlichem Können und Dürfen plus vorheriger Gesellschafterbeschluss → 32/32 Welten sicher.",
        },
      },
      stimmverbot_47_4: {
        en: {
          headline: "Dual Stimmverbot Exclusion Flips Majorities",
          trace: "8,500 bps cast yes, 4,000 bps conflicted: subtracting from both gives 4,500/6,000 = 75.00% (passes UmwG § 50).",
        },
        de: {
          tag: "GmbHG § 47 Abs. 4 · UmwG § 50",
          headline: "Doppelabzug beim Stimmverbot (§ 47 Abs. 4 GmbHG) kippt Mehrheitsquoten",
          trace: "85,00 % Ja-Stimmen, 40,00 % ausgeschlossen: Kürzung in Zähler und Nenner ergibt 45 / 60 = 75,00 % (§ 50 UmwG erreicht).",
          summary: "Sind 4.000 Basispunkte (40 %) wegen Insichgeschäft oder Entlastung nach § 47 Abs. 4 GmbHG vom Stimmrecht ausgeschlossen, müssen diese Anteile sowohl im Zähler als auch im Nenner abgezogen werden.",
          cure: "Exakte ganzzahlige Verhältnisprüfung auf dem stimmberechtigten Restkapital.",
        },
      },
      erbstg_90m_cliff: {
        en: {
          headline: "+€1 Triggers a +€4,050,030 Inheritance Tax Cliff",
          trace: "€89,999,999 → 15% relief (€22,829,970 tax) vs. €90,000,000 → 0% relief (€26,880,000 tax).",
        },
        de: {
          tag: "ErbStG § 13c Abs. 1 S. 2 · Art. 3 GG",
          headline: "+1 € Erwerbswert löst +4.050.030 € Erbschaftsteuer-Sprung aus (§ 13c ErbStG)",
          trace: "89.999.999 € → 15 % Abschlag (22.829.970 € Steuer) vs. 90.000.000 € → 0 % Abschlag (26.880.000 € Steuer).",
          summary: "Unter der Optionsverschonung (§ 13a Abs. 10 ErbStG) sinkt der Abschlag je volle 750.000 € über 26 Mio. € um einen Prozentpunkt auf 15 % bei 89.999.999 € — und fällt bei 90.000.000 € schlagartig auf 0 %.",
          cure: "Geprüft über vier Reformmodelle zu BVerfG 1 BvR 804/22 ohne Gleitkommaarithmetik.",
        },
      },
      vc_waterfall_cliff: {
        en: {
          headline: "€41M vs. €45M Exit: Founders Lose €2.20M When Exit Grows",
          trace: "€41M exit → €32.80M common vs. €45M exit (15% binary VSOP triggered) → €30.60M common (−€2.20M).",
        },
        de: {
          tag: "Beteiligungswasserfall · VSOP vs. GESSI",
          headline: "Exit steigt von 41 auf 45 Mio. €, Gründererlös fällt um 2,20 Mio. €",
          trace: "41 Mio. € Exit → 32,80 Mio. € Stammanteil vs. 45 Mio. € Exit (15-%-VSOP-Sprung) → 30,60 Mio. € (−2,20 Mio. €).",
          summary: "Eine diskrete 44-Mio.-€-VSOP-Zielschwelle (15 % des Gesamterlöses) kehrt den Auszahlungs-Wasserfall um: Bei 41 Mio. € Exit erhalten Stammaktionäre 32,80 Mio. €, bei 45 Mio. € hingegen nur 30,60 Mio. €.",
          cure: "Ein stetiger GESSI-Ausübungspreis stellt die Monotonie wieder her (35,87 Mio. € Stammanteil bei 45 Mio. € Exit).",
        },
      },
      xml_dm_dangling: {
        en: {
          headline: "1 USD = 1.70 DM & Unexecutable 2024 AML Cross-Refs",
          trace: "GwG § 55(3b) → missing § 50c; BörsG § 50(2) → repealed § 26e; SachenR-DV § 12 pegs 1 USD = 1.70 DM.",
        },
        de: {
          tag: "SachenR-DV § 12 · GwG § 55 Abs. 3b",
          headline: "1 US-Dollar = 1,70 DM & Verweis auf fehlenden § 50c GwG (Bundesrecht 2026)",
          trace: "GwG § 55 Abs. 3b → fehlender § 50c; BörsG § 50 → aufgehobener § 26e; SachenR-DV § 12 normiert noch 1,70 DM.",
          summary: "Die Volltextprüfung aller 6.153 XML-Dateien dokumentiert 365 aktive D-Mark-Werte (u. a. SachenR-DV § 12) sowie 519 geprüfte defekte interne Querverweise wie § 55 Abs. 3b GwG auf den nicht existierenden § 50c.",
          cure: "Bereinigung historischer Verweisungen senkte Scheintreffer um 15,10 Prozentpunkte vor der Katalogisierung.",
        },
      },
    };

    let trapsList = Array.isArray(D.traps) ? D.traps : [];
    const trapById = new Map(trapsList.map((t) => [t.id, t]));
    let defSearchIndexesReady = false;
    let dangSearchIdx = [];
    let dmSearchIdx = [];
    let zombSearchIdx = [];
    let ghostSearchIdx = [];
    function ensureDefSearchIndexes() {
      if (defSearchIndexesReady || (!F?.dangling_findings && !D.traps?.length)) return;
      defSearchIndexesReady = true;
      trapsList = Array.isArray(D.traps) ? D.traps : [];
      trapById.clear();
      trapsList.forEach((t) => trapById.set(t.id, t));
      if (typeof trapSearchCache === "object" && trapSearchCache) {
        trapSearchCache.en = null;
        trapSearchCache.de = null;
      }
      dangSearchIdx = (F?.dangling_findings || []).map((x) => ({
        item: x,
        key: `${x.jurabk}\0${x.slug}\0${x.src}\0${x.tgt}\0${x.snippet}`.toLowerCase(),
      }));
      dmSearchIdx = (F?.dm_residues || []).map((x) => ({
        item: x,
        key: `${x.jurabk}\0${x.slug}\0${x.raw}\0${x.snippet}`.toLowerCase(),
      }));
      zombSearchIdx = (F?.zombie_sunsets || []).map((x) => ({
        item: x,
        key: `${x.jurabk}\0${x.enbez}\0${x.category || ""}\0${x.snippet}`.toLowerCase(),
      }));
      ghostSearchIdx = (F?.ghost_cemetery || []).map((x) => ({
        item: x,
        key: `${x.jurabk}\0${x.title}\0${x.role || ""}`.toLowerCase(),
      }));
    }
    const locTrap = (x) => {
      const ov = (TRAP_LOCALE[x.id] && TRAP_LOCALE[x.id][isDe() ? "de" : "en"]) || {};
      return {
        ...x,
        tag: ov.tag || x.tag,
        headline: ov.headline || x.headline,
        trace: ov.trace || x.trace,
        summary: ov.summary || x.summary,
        cure: ov.cure || x.cure,
      };
    };
    const trapSearchCache = { en: null, de: null };
    const getTrapSearchIdx = () => {
      const lang = isDe() ? "de" : "en";
      if (!trapSearchCache[lang]) {
        trapSearchCache[lang] = trapsList.map((raw) => {
          const item = locTrap(raw);
          return { item, key: `${item.tag}\0${item.headline}\0${item.summary}`.toLowerCase() };
        });
      }
      return trapSearchCache[lang];
    };
    let defLastRows = [];

    function renderDefectExplorer() {
      if (!defBody || !defHead || !F) return;
      ensureDefSearchIndexes();
      const defTabBtns = document.querySelectorAll("[data-def-tab]");
      let activeDefBtn = null;
      defTabBtns.forEach((b) => {
        const isAct = b.getAttribute("data-def-tab") === defTab;
        b.classList.toggle("active", isAct);
        if (isAct) activeDefBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(defTabBtns, activeDefBtn);
      const q = (defSearch?.value || "").trim().toLowerCase();
      const useDistinct = Boolean(defDistinct?.checked) && !q;

      const traps = trapsList;
      const dang = (F.dangling_findings || []);
      const dms = (F.dm_residues || []);
      const zombs = (F.zombie_sunsets || []);
      const ghosts = (F.ghost_cemetery || []);
      const cycs = (F.definitional_cycles || []);

      if (defTab === "traps") {
        defHead.innerHTML = isDe()
          ? `<tr><th>#</th><th>Vorschriften</th><th>Befund</th><th>Lean-4-Beweis / Ergebnis</th></tr>`
          : `<tr><th>#</th><th>Statutes</th><th>Finding</th><th>Proof / Measured Effect</th></tr>`;
        const idxList = getTrapSearchIdx();
        const rows = q ? idxList.filter((e) => e.key.includes(q)).map((e) => e.item) : idxList.map((e) => e.item);
        defLastRows = rows;
        if (defNote) defNote.textContent = `${rows.length} / ${traps.length}`;
        defBody.innerHTML = rows.map((x) => `
          <tr class="clickable" data-def-kind="trap" data-def-id="${esc(x.id)}">
            <td class="mono"><button type="button" class="table-row-btn">${esc(x.num)}</button></td>
            <td class="mono" style="font-size:0.79rem">${esc(x.tag)}</td>
            <td><strong>${esc(x.headline)}</strong></td>
            <td style="font-size:0.81rem">${esc(x.trace)}</td>
          </tr>`).join("");
        if (defPager) defPager.innerHTML = "";
      } else if (defTab === "dangling") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Fundstelle</th><th>Zielverweis</th><th>Typ</th><th>Wortlaut</th></tr>`
          : `<tr><th>Source</th><th>Broken Target</th><th>Kind</th><th>Statutory Snippet</th></tr>`;
        let rows = q ? dangSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : dang;
        if (useDistinct) {
          const seen = {};
          rows = rows.filter((x) => { seen[x.jurabk] = (seen[x.jurabk] || 0) + 1; return seen[x.jurabk] <= 2; });
        }
        defLastRows = rows;
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = isDe() ? `${fmtInt(rows.length)} Treffer (Gesamt: ${fmtInt(dang.length)})` : `${fmtInt(rows.length)} shown (Total audited: ${fmtInt(dang.length)})`;
        defBody.innerHTML = slice.map((x, idx) => {
          const kindLbl = x.type === "MISSING_TARGET_NORM"
            ? (isDe() ? "Ziel fehlt" : "Missing target")
            : (isDe() ? "Aufgehoben" : "Repealed");
          return `
            <tr class="clickable" data-def-kind="dang" data-def-idx="${defPage * DEF_PAGE_SIZE + idx}">
              <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong> <span class="mono">${esc(x.src)}</span></button></td>
              <td class="mono def-ink">→ ${esc(x.tgt)}</td>
              <td><span class="tag def">${kindLbl}</span></td>
              <td style="font-size:0.81rem">${esc(x.snippet.slice(0, 110))}…</td>
            </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else if (defTab === "dm") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Norm</th><th>DM-Betrag</th><th>Kategorie</th><th>Jahr</th></tr>`
          : `<tr><th>Statute</th><th>Provision</th><th>D-Mark Amount</th><th>Category</th><th>Year</th></tr>`;
        let rows = q ? dmSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : dms;
        if (useDistinct) {
          const seen = {};
          rows = rows.filter((x) => { seen[x.jurabk] = (seen[x.jurabk] || 0) + 1; return seen[x.jurabk] <= 2; });
        }
        defLastRows = rows;
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = isDe() ? `${fmtInt(rows.length)} Treffer (Gesamt: ${fmtInt(dms.length)})` : `${fmtInt(rows.length)} shown (Total active DM: ${fmtInt(dms.length)})`;
        defBody.innerHTML = slice.map((x, idx) => {
          const catLbl = x.cat === "ACTIVE_POST_2001_DM_RESIDUE"
            ? (isDe() ? "Nach 2001" : "Post-2001")
            : (isDe() ? "Vor Euro" : "Pre-Euro");
          return `
            <tr class="clickable" data-def-kind="dm" data-def-idx="${defPage * DEF_PAGE_SIZE + idx}">
              <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong></button> <span class="mono mute">${esc(x.slug)}</span></td>
              <td class="mono">${esc(x.enbez)}</td>
              <td class="mono cau-ink"><strong>${esc(x.raw)}</strong></td>
              <td><span class="tag cau">${catLbl}</span></td>
              <td class="mono">${x.year || "—"}</td>
            </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else if (defTab === "zombies") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Kategorie</th><th>Fristdatum</th><th class="num">Überfällig</th><th>Wortlaut</th></tr>`
          : `<tr><th>Statute</th><th>Category</th><th>Sunset Date</th><th class="num">Overdue</th><th>Context Excerpt</th></tr>`;
        const rows = q ? zombSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : zombs;
        defLastRows = rows;
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = `${rows.length} / ${zombs.length}`;
        defBody.innerHTML = slice.map((x, idx) => {
          const isReunif = x.category === "reunification_cutoff";
          const catLbl = isDe()
            ? (isReunif ? "Wiedervereinigungs-Stichtag" : "Abgelaufene Frist")
            : (isReunif ? "Reunification Cutoff" : "Obsolete Sunset");
          const catCls = isReunif ? "open" : "defect";
          return `<tr class="clickable" data-def-kind="zomb" data-def-idx="${defPage * DEF_PAGE_SIZE + idx}">
            <td><button type="button" class="table-row-btn"><strong>${esc(x.jurabk)}</strong> <span class="mono">${esc(x.enbez)}</span></button></td>
            <td><span class="verdict-pill ${catCls}">${esc(catLbl)}</span></td>
            <td class="mono">${esc(x.date)}</td>
            <td class="num def-ink">${x.years_overdue} ${isDe() ? "J." : "yrs"}</td>
            <td style="font-size:0.81rem">${esc(x.snippet.slice(0, 120))}…</td>
          </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else if (defTab === "ghosts") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Einordnung</th><th>Titel</th><th class="num">Jahr</th><th class="num">Normen</th><th class="num">Wörter</th></tr>`
          : `<tr><th>Statute</th><th>Classification</th><th>Title</th><th class="num">Year</th><th class="num">Norms</th><th class="num">Words</th></tr>`;
        const rows = q ? ghostSearchIdx.filter((e) => e.key.includes(q)).map((e) => e.item) : ghosts;
        defLastRows = rows;
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = `${rows.length} / ${ghosts.length}`;
        defBody.innerHTML = slice.map((x) => {
          const isPre = x.role === "pre_2000_unreferenced";
          const roleLbl = isDe()
            ? (isPre ? "Vor 2000 unreferenziert" : "Durchführungs-/Einzel-VO")
            : (isPre ? "Pre-2000 Unreferenced" : "Leaf Ordinance");
          const aufTag = x.has_enabling_clause ? ` <span class="mono mute" style="font-size:0.72rem">(Art. 80 GG)</span>` : "";
          return `<tr>
            <td><strong>${esc(x.jurabk)}</strong><br><span class="mono mute" style="font-size:0.74rem">${esc(x.slug)} · ${esc(x.sha)}</span></td>
            <td><span class="verdict-pill ${isPre ? "defect" : "open"}">${esc(roleLbl)}</span>${aufTag}</td>
            <td>${esc(x.title)}</td>
            <td class="num">${x.year}</td>
            <td class="num">${x.active_norms}</td>
            <td class="num">${fmtInt(x.words)}</td>
          </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Beteiligte Normen</th><th>Typ</th><th>Auszug</th></tr>`
          : `<tr><th>Statute</th><th>Cycle Nodes</th><th>Type</th><th>Excerpt</th></tr>`;
        defLastRows = cycs;
        if (defNote) defNote.textContent = `${cycs.length} / ${cycs.length}`;
        defBody.innerHTML = cycs.map((x) => `
          <tr>
            <td><strong>${esc(x.jurabk)}</strong> <span class="mono mute">${esc(x.sha)}</span></td>
            <td class="mono">${esc((x.nodes || []).join(" ↔ "))}</td>
            <td><span class="tag">${isDe() && x.cycle_type === "DEFINITIONAL_CYCLE" ? "ZIRKELSCHLUSS" : esc(x.cycle_type)}</span></td>
            <td style="font-size:0.82rem">${esc(x.snippet)}</td>
          </tr>`).join("");
        if (defPager) defPager.innerHTML = "";
      }
    }
    if (defBody) {
      defBody.addEventListener("click", (e) => {
        const tr = e.target.closest("tr[data-def-kind]");
        if (!tr || !defDetail) return;
        const kind = tr.getAttribute("data-def-kind");
        if (kind === "trap") {
          const raw = trapById.get(tr.getAttribute("data-def-id"));
          if (!raw) return;
          const x = locTrap(raw);
          defDetail.innerHTML = `<strong>${esc(x.headline)}</strong> (${esc(x.tag)})<br>${esc(x.summary)}<blockquote class="statute-quote">${esc(x.statute_quote)}</blockquote><span class="mono mute">${esc(x.lean_theorem)} · ${esc(x.cure)}</span>`;
        } else if (kind === "dang") {
          const x = defLastRows[Number(tr.getAttribute("data-def-idx"))];
          if (!x) return;
          defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.src)} → ${esc(x.tgt)}</strong> (<span class="mono">${esc(x.type)}</span>)<blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">${esc(x.reason)} · XML SHA-256: ${esc(x.sha)}</span>`;
        } else if (kind === "dm") {
          const x = defLastRows[Number(tr.getAttribute("data-def-idx"))];
          if (!x) return;
          defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.enbez)} — ${esc(x.raw)}</strong><blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">${esc(x.cat)} · XML SHA-256: ${esc(x.sha)}</span>`;
        } else if (kind === "zomb") {
          const x = defLastRows[Number(tr.getAttribute("data-def-idx"))];
          if (!x) return;
          const isReunif = x.category === "reunification_cutoff";
          const catLbl = isDe()
            ? (isReunif ? "Wiedervereinigungs-Stichtag (Einigungsvertrag/Übergang)" : "Abgelaufene Fristklausel")
            : (isReunif ? "Reunification Cutoff" : "Obsolete Sunset");
          defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.enbez)}</strong> · <span class="mono">${esc(catLbl)}</span> (${isDe() ? "Stichtag" : "date"} ${esc(x.date)})<blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">XML SHA-256: ${esc(x.sha)}</span>`;
        }
      });
    }
    const debouncedDefSearch = debounce(() => {
      defPage = 0;
      renderDefectExplorer();
      if (defNote?.textContent) window.NORMVM_A11Y?.announcePolite(defNote.textContent, 300);
    }, 120);
    const defTabsAll = document.querySelectorAll("[data-def-tab]");
    const selectDefTab = (b) => { debouncedDefSearch.cancel(); defTab = b.getAttribute("data-def-tab"); defPage = 0; renderDefectExplorer(); };
    defTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectDefTab(b));
    });
    if (defTabsAll.length) {
      window.NORMVM_A11Y?.bindTablist(defTabsAll[0].closest("[role='tablist']"), defTabsAll, {
        label: isDe() ? "Kategorien der Befunde und Anomalien" : "Defect and anomaly categories",
        panel: "defectLedgerPanel",
        onSelect: selectDefTab,
      });
    }
    defSearch?.addEventListener("input", debouncedDefSearch);
    defDistinct?.addEventListener("change", () => {
      debouncedDefSearch.cancel();
      defPage = 0;
      renderDefectExplorer();
      if (defNote?.textContent) window.NORMVM_A11Y?.announcePolite(defNote.textContent, 300);
    });
    window.NORMVM_HASH_HANDLERS.defect = (tab) => {
      loadChunk("defects").then(() => {
        syncCoreIndices();
        debouncedDefSearch.cancel();
        if (["traps", "dangling", "dm", "zombies", "ghosts", "cycles"].includes(tab)) { defTab = tab; defPage = 0; }
        renderDefectSummarySvg();
        renderDefectExplorer();
        hydrated.defects = true;
        hydratedActs.add("defects");
        document.getElementById("defects")?.scrollIntoView({ behavior: "smooth" });
      });
    };

    // =========================================================================
    // ARTICLE III: INTERACTIVE +€1 CLIFF EXPLORER
    // =========================================================================
    let cliffTab = "bkgg";
    let bkggGross = 2007;
    let erbstgVal = 89999999;
    let erbOpt = true;
    let erbScen = 0;
    let wfExitM = 43.999999;
    let cliffPulseAnim = false;
    const cliffSvg = document.getElementById("cliffChartSvg");
    const cliffControls = document.getElementById("cliffControlsGroup");
    const cliffSliderRow = document.getElementById("cliffSliderRow");
    const cliffMetrics = document.getElementById("cliffMetrics");
    const cliffDetail = document.getElementById("cliffDetail");

    const SVG_NS = "http://www.w3.org/2000/svg";
    const erbCurveCache = new Map();
    const bkggCurveCache = new Map();
    const wfCurveCache = new Map();
    let cliffMountKey = "";
    let cliffDom = null;

    function getCliffGeom(narrow) {
      if (narrow) {
        return { W: 360, H: 280, padL: 58, padR: 16, padT: 36, padB: 36, narrow: true };
      }
      return { W: 940, H: 300, padL: 94, padR: 48, padT: 36, padB: 46, narrow: false };
    }

    function getBkggCurveData(narrow) {
      const cacheKey = narrow ? "n" : "w";
      const hit = bkggCurveCache.get(cacheKey);
      if (hit) return hit;
      const { W, H, padL, padR, padT, padB } = getCliffGeom(narrow);
      const plotW = W - padL - padR, plotH = H - padT - padB;
      const pts = (F.transfer_mountains?.[0]?.points || []).filter((p) => p.gross_eur >= 1500 && p.gross_eur <= 2600);
      const byGross = new Map(pts.map((p) => [p.gross_eur, p]));
      const xOf = (g) => padL + ((g - 1500) / 1100) * plotW;
      const ys = pts.map((p) => p.net_cents / 100);
      const yMin = Math.floor(Math.min(...ys) / 100) * 100 - 100;
      const yMax = Math.ceil(Math.max(...ys) / 100) * 100 + 80;
      const yOf = (y) => padT + plotH - ((y - yMin) / Math.max(1, yMax - yMin)) * plotH;
      let polyD = "", pathD = "";
      if (pts.length > 1) {
        const firstX = xOf(pts[0].gross_eur).toFixed(1), lastX = xOf(pts[pts.length - 1].gross_eur).toFixed(1);
        const baseY = (padT + plotH).toFixed(1);
        polyD = `M${firstX},${baseY} ` + pts.map((p) => `L${xOf(p.gross_eur).toFixed(1)},${yOf(p.net_cents / 100).toFixed(1)}`).join(" ") + ` L${lastX},${baseY} Z`;
        pathD = pts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.gross_eur).toFixed(1)},${yOf(p.net_cents / 100).toFixed(1)}`).join(" ");
      }
      const entry = { pts, byGross, xOf, yMin, yMax, yOf, polyD, pathD };
      bkggCurveCache.set(cacheKey, entry);
      return entry;
    }

    function getErbCurveData(opt, scen, narrow) {
      const key = `${narrow ? "n" : "w"}:${opt ? 1 : 0}:${scen}`;
      const hit = erbCurveCache.get(key);
      if (hit) return hit;
      const { W, H, padL, padR, padT, padB } = getCliffGeom(narrow);
      const plotW = W - padL - padR, plotH = H - padT - padB;
      const xOf = (m) => padL + ((m - 26) / 70) * plotW;
      const yMax = 30;
      const yOf = (ym) => padT + plotH - (Math.min(yMax, ym) / yMax) * plotH;
      const grid = [];
      for (let m = 26; m <= 95; m += 2) {
        const r = evalErbStG2026({ gemeiner_wert_cents: BigInt(m) * 1000000n * 100n, optionsverschonung: opt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: scen });
        grid.push({ m, taxM: Number(r.final_tax_cents) / 1e8 });
        if (m === 88) {
          const rPre = evalErbStG2026({ gemeiner_wert_cents: 8999999900n, optionsverschonung: opt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: scen });
          grid.push({ m: 89.9999, taxM: Number(rPre.final_tax_cents) / 1e8 });
        }
      }
      const pathD = grid.map((g, i) => `${i === 0 ? "M" : "L"}${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ");
      let areaD = "", diffPoly = "", ghostD = "";
      if (scen > 0) {
        const base = getErbCurveData(opt, 0, narrow);
        const baseGrid = base.grid;
        if (baseGrid.length === grid.length) {
          diffPoly = baseGrid.map((g, i) => `${i === 0 ? "M" : "L"}${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") +
            " " + [...grid].reverse().map((g) => `L${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") + " Z";
          ghostD = base.pathD;
        }
      } else if (grid.length > 1) {
        const baseY = yOf(0).toFixed(1);
        areaD = `M${xOf(grid[0].m).toFixed(1)},${baseY} ` + grid.map((g) => `L${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") + ` L${xOf(grid[grid.length - 1].m).toFixed(1)},${baseY} Z`;
      }
      const entry = { grid, xOf, yOf, pathD, areaD, diffPoly, ghostD };
      erbCurveCache.set(key, entry);
      return entry;
    }

    function evalWaterfallAt(exitM) {
      const exitCents = BigInt(Math.round(Number(exitM) * 1e6)) * 100n;
      const hurdleCents = 4400000000n;
      const calcSplit = (rem) => {
        const s0 = (rem * 20n) / 100n;
        return rem - s0;
      };
      if (exitCents < hurdleCents) {
        const common = calcSplit(exitCents);
        return { binaryCommonCents: common, gessiCommonCents: common };
      }
      const binVsop = (exitCents * 15n) / 100n;
      const binaryCommonCents = calcSplit(exitCents - binVsop);
      const gessiVsop = (exitCents - hurdleCents) / 6n;
      const gessiCommonCents = calcSplit(exitCents - gessiVsop);
      return { binaryCommonCents, gessiCommonCents };
    }

    function getWfCurveData(narrow) {
      const cacheKey = narrow ? "n" : "w";
      const hit = wfCurveCache.get(cacheKey);
      if (hit) return hit;
      const { W, H, padL, padR, padT, padB } = getCliffGeom(narrow);
      const plotW = W - padL - padR, plotH = H - padT - padB;
      const cPts = F.waterfall_curves?.cliff || [];
      const gPts = F.waterfall_curves?.gessi || [];
      const xOf = (e) => padL + ((e - 36) / 14) * plotW;
      const yOf = (m) => padT + plotH - ((m - 27) / 14) * plotH;
      const gGap = gPts.filter((p) => p.exit_m >= 44);
      const cGap = cPts.filter((p) => p.exit_m >= 44);
      let polyGap = "";
      if (gGap.length && cGap.length) {
        polyGap = gGap.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ") +
          " " + [...cGap].reverse().map((p) => `L${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ") + " Z";
      }
      const gAt44 = gPts.find((p) => p.exit_m === 44);
      const cPlotPts = [];
      cPts.forEach((p) => {
        if (p.exit_m === 44) {
          cPlotPts.push({ exit_m: 44, common_cents: gAt44 ? gAt44.common_cents : 3520000000 });
        }
        cPlotPts.push(p);
      });
      const dG = gPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ");
      const dC = cPlotPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 100000000).toFixed(1)}`).join(" ");
      const entry = { cPts, gPts, xOf, yOf, polyGap, dG, dC };
      wfCurveCache.set(cacheKey, entry);
      return entry;
    }

    function syncCliffPulse(dotX, dotY, doPulse, beforeEl) {
      if (!cliffSvg || !cliffDom) return;
      if (cliffDom.pulseEl && cliffDom.pulseEl.parentNode) {
        cliffDom.pulseEl.parentNode.removeChild(cliffDom.pulseEl);
      }
      if (!doPulse) {
        cliffDom.pulseEl = null;
        return;
      }
      const c = document.createElementNS(SVG_NS, "circle");
      c.setAttribute("cx", dotX);
      c.setAttribute("cy", dotY);
      c.setAttribute("r", "6");
      c.setAttribute("fill", "none");
      c.setAttribute("stroke", "var(--defect)");
      c.setAttribute("stroke-width", "2");
      c.setAttribute("class", "cliff-pulse");
      if (beforeEl && beforeEl.parentNode === cliffSvg) cliffSvg.insertBefore(c, beforeEl);
      else cliffSvg.appendChild(c);
      cliffDom.pulseEl = c;
    }

    function renderCliffSection(shouldAnnounce = false) {
      const cliffTabBtns = document.querySelectorAll("[data-cliff-tab]");
      let activeCliffBtn = null;
      cliffTabBtns.forEach((b) => {
        const isAct = b.getAttribute("data-cliff-tab") === cliffTab;
        b.classList.toggle("active", isAct);
        if (isAct) activeCliffBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(cliffTabBtns, activeCliffBtn);
      if (!cliffSvg || (cliffTab !== "erbstg" && !F)) return;
      const narrow = isNarrowChart(cliffSvg);
      const { W, H, padL, padR, padT, padB } = getCliffGeom(narrow);
      cliffSvg.setAttribute("viewBox", `0 0 ${W} ${H}`);
      const plotW = W - padL - padR, plotH = H - padT - padB;
      const doPulse = cliffPulseAnim && !prefersReduced();
      cliffPulseAnim = false;

      const areaDefs = `<defs>
        <linearGradient id="cliffAreaGrad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="var(--open)" stop-opacity="0.18"/>
          <stop offset="100%" stop-color="var(--open)" stop-opacity="0.01"/>
        </linearGradient>
        <linearGradient id="wfGapGrad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="var(--defect)" stop-opacity="0.18"/>
          <stop offset="100%" stop-color="var(--defect)" stop-opacity="0.04"/>
        </linearGradient>
      </defs>`;

      const mountKey = `${cliffTab}:${currentLang}:${narrow ? "n" : "w"}:${cliffTab === "erbstg" ? `${erbOpt ? 1 : 0}:${erbScen}` : ""}`;
      const needsMount = mountKey !== cliffMountKey || !cliffDom;

      if (cliffTab === "bkgg") {
        const { pts, byGross, xOf, yMin, yMax, yOf, polyD, pathD } = getBkggCurveData(narrow);
        if (needsMount) {
          if (cliffControls) cliffControls.innerHTML = "";
          if (cliffSliderRow) {
            cliffSliderRow.innerHTML = `<div class="ctrl-group" style="grid-column:1 / -1"><label for="bkggSlider"><span>${isDe() ? "Monatliches Bruttoeinkommen (Paar + 1 Kind)" : "Monthly Gross Wage (Couple + 1 Child)"}</span><strong id="bkggWageVal">${fmtEurWhole(bkggGross)}</strong></label><input type="range" id="bkggSlider" min="1500" max="2500" step="1" value="${bkggGross}"></div>`;
            const bkggEl = document.getElementById("bkggSlider");
            window.NORMVM_A11Y?.syncSliderValueText(bkggEl, (v) => fmtEurWhole(Number(v)));
            bkggEl?.addEventListener("input", (e) => { bkggGross = Number(e.target.value); renderCliffSection(true); });
          }

          let svg = areaDefs;
          const yTicks = narrow ? 3 : 4;
          for (let t = 0; t <= yTicks; t++) {
            const val = Math.round(yMin + (t / yTicks) * (yMax - yMin));
            const y = yOf(val).toFixed(1);
            svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
            svg += `<text x="${padL - (narrow ? 6 : 10)}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="${narrow ? "10.5" : "11"}" font-family="var(--mono)">${esc(fmtEurWhole(val))}</text>`;
          }
          const bkggXTicks = narrow ? [1500, 2008, 2500] : [1500, 1800, 2008, 2200, 2500];
          bkggXTicks.forEach((gx) => {
            const x = xOf(gx).toFixed(1);
            const anc = narrow ? (gx === 1500 ? "start" : (gx === 2500 ? "end" : "middle")) : "middle";
            svg += `<text x="${x}" y="${narrow ? (H - 22) : (padT + plotH + 17)}" text-anchor="${anc}" fill="${gx === 2008 ? "var(--defect)" : "var(--mute)"}" font-size="${narrow ? "10.5" : "11"}" font-family="var(--mono)">${esc(fmtEurWhole(gx))}</text>`;
          });
          svg += `<text x="${(padL + plotW / 2).toFixed(1)}" y="${H - 6}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-weight="600" font-family="var(--sans)">${isDe() ? "Monatliches Bruttoeinkommen (€)" : "Monthly Gross Wage (€)"}</text>`;
          svg += `<text x="12" y="${(padT + plotH / 2).toFixed(1)}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-weight="600" font-family="var(--sans)" transform="rotate(-90, 12, ${(padT + plotH / 2).toFixed(1)})">${isDe() ? "Verfügbares Netto (€)" : "Net Disposable Income (€)"}</text>`;

          const cx = xOf(2008);
          svg += `<rect x="${(cx - 3).toFixed(1)}" y="${padT}" width="6" height="${plotH}" fill="var(--defect)" opacity="0.11" />`;

          if (pts.length > 1) {
            svg += `<path d="${polyD}" fill="url(#cliffAreaGrad)" />`;
            svg += `<path d="${pathD}" fill="none" stroke="var(--open)" stroke-width="2.5" />`;
          }

          // Discontinuity bracket at €2,007 -> €2,008
          const p2007 = byGross.get(2007);
          const p2008 = byGross.get(2008);
          if (p2007 && p2008) {
            const yA = yOf(p2007.net_cents / 100), yB = yOf(p2008.net_cents / 100);
            const bx = cx - 9;
            svg += `<path d="M${(bx + 5).toFixed(1)},${yA.toFixed(1)} H${bx.toFixed(1)} V${yB.toFixed(1)} H${(bx + 5).toFixed(1)}" fill="none" stroke="var(--defect)" stroke-width="1.5" />`;
          }
          svg += `<line x1="${cx.toFixed(1)}" y1="${padT}" x2="${cx.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
          if (narrow) {
            svg += `<text x="${W - padR}" y="${padT - 12}" text-anchor="end" fill="var(--defect)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Δ −99,64\u00A0€ (−9.964\u00A0% auf +1\u00A0€)" : "Δ −€99.64 (−9,964% on +€1)"}</text>`;
          } else {
            svg += `<text x="${(cx + 12).toFixed(1)}" y="${padT + 14}" text-anchor="start" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Δ −99,64\u00A0€ (−9.964\u00A0% auf +1\u00A0€)" : "Δ −€99.64 (−9,964% on +€1)"}</text>`;
          }
          svg += `<circle id="cliffPrimaryDot" cx="0" cy="0" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
          cliffSvg.innerHTML = svg;

          if (cliffMetrics) {
            cliffMetrics.innerHTML = `
              <div class="metric-cell"><div class="lbl">${isDe() ? "Bruttolohn" : "Gross Wage"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Verfügbares Netto" : "Net Disposable"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">Bürgergeld (SGB II)</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">Kinderzuschlag (KiZ)</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">Wohngeld (WoGG)</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "+1-€-Schwellenwert" : "+€1 Edge Delta"}</div><div class="val def"></div></div>`;
          }
          if (cliffDetail) {
            cliffDetail.textContent = isDe()
              ? "BKGG § 6a + SGB II + WoGG: Steigt das Monatsbrutto von 2.007\u00A0€ auf 2.008\u00A0€, qualifiziert sich der Haushalt für KiZ (297,00\u00A0€) und WoGG (498,00\u00A0€), wodurch 895,43\u00A0€ SGB II entfallen und das Netto um 99,64\u00A0€ für +1\u00A0€ brutto sinkt. Ziehen Sie direkt im Diagramm."
              : "BKGG § 6a + SGB II + WoGG: Moving from €2,007 to €2,008 monthly gross qualifies the household for KiZ (€297.00) and WoGG (€498.00), ending €895.43 SGB II and cutting net income by €99.64 on +€1 gross. Drag directly along the chart to scrub.";
          }
          cliffDom = {
            slider: document.getElementById("bkggSlider"),
            valLbl: document.getElementById("bkggWageVal"),
            dot: cliffSvg.querySelector("#cliffPrimaryDot"),
            pulseEl: null,
            metricVals: cliffMetrics ? Array.from(cliffMetrics.querySelectorAll(".val")) : [],
          };
          cliffMountKey = mountKey;
        } else {
          if (cliffDom.slider && cliffDom.slider.value !== String(bkggGross)) cliffDom.slider.value = String(bkggGross);
          if (cliffDom.slider) window.NORMVM_A11Y?.syncSliderValueText(cliffDom.slider, (v) => fmtEurWhole(Number(v)));
          if (cliffDom.valLbl) cliffDom.valLbl.textContent = fmtEurWhole(bkggGross);
        }

        const pCur = byGross.get(bkggGross) || pts.reduce((a, b) => Math.abs(b.gross_eur - bkggGross) < Math.abs(a.gross_eur - bkggGross) ? b : a, pts[0]);
        if (pCur) {
          const dotX = xOf(bkggGross).toFixed(1), dotY = yOf(pCur.net_cents / 100).toFixed(1);
          if (cliffDom.dot) {
            cliffDom.dot.setAttribute("cx", dotX);
            cliffDom.dot.setAttribute("cy", dotY);
          }
          syncCliffPulse(dotX, dotY, doPulse, cliffDom.dot);
          const mv = cliffDom.metricVals;
          if (mv.length >= 6) {
            mv[0].textContent = fmtEurWhole(bkggGross);
            mv[1].textContent = fmtEurLoc(pCur.net_cents);
            mv[1].className = `val ${bkggGross >= 2008 ? "def" : "ver"}`;
            mv[2].textContent = fmtEurLoc(pCur.sgb2_cents ?? 0);
            mv[3].textContent = fmtEurLoc(pCur.kiz_cents);
            mv[4].textContent = fmtEurLoc(pCur.wogg_cents);
            mv[5].textContent = bkggGross >= 2008 ? (isDe() ? "−99,64\u00A0€" : "−€99.64") : (isDe() ? "Vor Klippe (2.007\u00A0€)" : "Pre-cliff (€2,007)");
          }
        }
        window.NORMVM_STATE.cliff = { mode: "bkgg" };
        if (shouldAnnounce && pCur) {
          window.NORMVM_A11Y?.announcePolite(
            isDe()
              ? `Brutto ${fmtEurWhole(bkggGross)}, Netto ${fmtEurLoc(pCur.net_cents)}${bkggGross >= 2008 ? ", Klippe −99,64 €" : ""}`
              : `Gross ${fmtEurWhole(bkggGross)}, net ${fmtEurLoc(pCur.net_cents)}${bkggGross >= 2008 ? ", cliff −€99.64" : ""}`,
            300
          );
        }
      } else if (cliffTab === "erbstg") {
        const { xOf, yOf, pathD, areaD, diffPoly, ghostD } = getErbCurveData(erbOpt, erbScen, narrow);
        if (needsMount) {
          if (cliffControls) {
            const scens = isDe()
              ? ["Geltendes Recht (§ 13c)", "5-Mio.-Deckel + 30\u00A0%", "10\u00A0% Einheitssteuer", "26-Mio.-Kappung"]
              : ["Current Law (§ 13c)", "€5M Cap + 30%", "10% Flat", "€26M Hard Cap"];
            cliffControls.innerHTML = scens.map((lbl, idx) => `<button type="button" class="ed-btn ${erbScen === idx ? "active" : ""}" aria-pressed="${erbScen === idx ? "true" : "false"}" data-erb-s="${idx}">${esc(lbl)}</button>`).join("");
            cliffControls.querySelectorAll("[data-erb-s]").forEach((b) => {
              b.addEventListener("click", () => { erbScen = Number(b.getAttribute("data-erb-s")); renderCliffSection(true); });
            });
          }
          if (cliffSliderRow) {
            cliffSliderRow.innerHTML = `
              <div class="ctrl-group"><label for="erbSlider"><span>${isDe() ? "Begünstigtes Betriebsvermögen" : "Eligible Business Value"}</span><strong id="erbAssetVal">${esc(fmtEurWhole(erbstgVal))}</strong></label><input type="range" id="erbSlider" min="26000000" max="95000000" step="500000" value="${erbstgVal}"></div>
              <div class="ctrl-group" style="display:flex;align-items:flex-end"><label><input type="checkbox" id="erbOptChk" ${erbOpt ? "checked" : ""}> Optionsverschonung (§ 13a Abs. 10)</label></div>`;
            const erbEl = document.getElementById("erbSlider");
            window.NORMVM_A11Y?.syncSliderValueText(erbEl, (v) => fmtEurWhole(Number(v)));
            erbEl?.addEventListener("input", (e) => { erbstgVal = Number(e.target.value); renderCliffSection(true); });
            document.getElementById("erbOptChk")?.addEventListener("change", (e) => { erbOpt = Boolean(e.target.checked); renderCliffSection(true); });
          }

          let svg = areaDefs;
          [0, 10, 20, 30].forEach((ym) => {
            const y = yOf(ym).toFixed(1);
            svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
            svg += `<text x="${padL - (narrow ? 6 : 10)}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="${narrow ? "10.5" : "11"}" font-family="var(--mono)">${esc(narrow ? (isDe() ? `${ym}M` : `€${ym}M`) : fmtMio(ym))}</text>`;
          });
          const erbXTicks = narrow ? [26, 60, 90] : [26, 45, 60, 75, 90];
          erbXTicks.forEach((mx) => {
            const anc = narrow ? (mx === 26 ? "start" : (mx === 90 ? "end" : "middle")) : "middle";
            svg += `<text x="${xOf(mx).toFixed(1)}" y="${narrow ? (H - 22) : (padT + plotH + 17)}" text-anchor="${anc}" fill="${mx === 90 ? "var(--defect)" : "var(--mute)"}" font-size="${narrow ? "10.5" : "11"}" font-family="var(--mono)">${esc(fmtMio(mx))}</text>`;
          });
          svg += `<text x="${(padL + plotW / 2).toFixed(1)}" y="${H - 6}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-weight="600" font-family="var(--sans)">${isDe() ? "Begünstigtes Betriebsvermögen (Mio. €)" : "Eligible Business Value (€M)"}</text>`;
          svg += `<text x="12" y="${(padT + plotH / 2).toFixed(1)}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-weight="600" font-family="var(--sans)" transform="rotate(-90, 12, ${(padT + plotH / 2).toFixed(1)})">${isDe() ? "Erbschaftsteuer (Mio. €)" : "Inheritance Tax (€M)"}</text>`;
          const c90 = xOf(90);
          svg += `<rect x="${(c90 - 3).toFixed(1)}" y="${padT}" width="6" height="${plotH}" fill="var(--defect)" opacity="0.11" />`;

          if (erbScen > 0 && diffPoly) {
            svg += `<path d="${diffPoly}" fill="var(--open)" opacity="0.11" />`;
            svg += `<path d="${ghostD}" fill="none" stroke="var(--mute)" stroke-width="1.6" stroke-dasharray="4,3" />`;
            svg += `<line x1="${padL + 8}" y1="${padT + 11}" x2="${padL + 28}" y2="${padT + 11}" stroke="var(--mute)" stroke-width="1.8" stroke-dasharray="4,3" />`;
            svg += `<text x="${padL + 33}" y="${padT + 15}" text-anchor="start" fill="var(--mute)" font-size="${narrow ? "10.5" : "11"}" font-family="var(--sans)">${isDe() ? "Geltendes Recht (§ 13c)" : "Current Law (§ 13c)"}</text>`;
          } else if (areaD) {
            svg += `<path d="${areaD}" fill="url(#cliffAreaGrad)" />`;
          }
          svg += `<path d="${pathD}" fill="none" stroke="var(--open)" stroke-width="2.5" />`;
          svg += `<line x1="${c90.toFixed(1)}" y1="${padT}" x2="${c90.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
          if (narrow) {
            svg += `<text x="${W - padR}" y="${padT - 12}" text-anchor="end" fill="var(--defect)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "90-Mio.-€-Klippe (+4,05 Mio.\u00A0€)" : "€90M Cutoff (+€4.05M)"}</text>`;
          } else {
            svg += `<text x="${(c90 - 10).toFixed(1)}" y="${padT + 15}" text-anchor="end" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "90-Mio.-€-Klippe (+4,05 Mio.\u00A0€)" : "€90M Cutoff (+€4.05M)"}</text>`;
          }
          svg += `<circle id="cliffPrimaryDot" cx="0" cy="0" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
          cliffSvg.innerHTML = svg;

          if (cliffMetrics) {
            cliffMetrics.innerHTML = `
              <div class="metric-cell"><div class="lbl">${isDe() ? "Erwerbswert" : "Asset Value"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">Verschonung</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Erbschaftsteuer" : "Final Tax"}</div><div class="val def"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Effektivsatz" : "Effective Rate"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "+1-€-Grenzdifferenz" : "+€1 Marginal Delta"}</div><div class="val"></div></div>`;
          }
          if (cliffDetail) {
            cliffDetail.textContent = isDe()
              ? "ErbStG § 13c Abs. 1 S. 2 (BVerfG 1 BvR 804/22): Bei 90.000.000\u00A0€ fällt der Restabschlag von 15\u00A0% schlagartig auf 0\u00A0% (+4.050.030\u00A0€). Reformmodelle zeigen die Differenz zum geltenden Recht als Schattenfläche."
              : "ErbStG § 13c(1) S. 2 (pending BVerfG 1 BvR 804/22): Crossing €90,000,000 cuts Optionsverschonung relief from 15% to 0%, jumping tax by +€4,050,030. Reform tabs overlay Current Law as a dashed comparison curve.";
          }
          cliffDom = {
            slider: document.getElementById("erbSlider"),
            valLbl: document.getElementById("erbAssetVal"),
            dot: cliffSvg.querySelector("#cliffPrimaryDot"),
            pulseEl: null,
            metricVals: cliffMetrics ? Array.from(cliffMetrics.querySelectorAll(".val")) : [],
          };
          cliffMountKey = mountKey;
        } else {
          if (cliffDom.slider && cliffDom.slider.value !== String(erbstgVal)) cliffDom.slider.value = String(erbstgVal);
          if (cliffDom.slider) window.NORMVM_A11Y?.syncSliderValueText(cliffDom.slider, (v) => fmtEurWhole(Number(v)));
          if (cliffDom.valLbl) cliffDom.valLbl.textContent = fmtEurWhole(erbstgVal);
        }

        const cur = evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgVal) * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
        const prev = evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgVal - 1) * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
        const d1 = cur.final_tax_cents - prev.final_tax_cents;
        const dotX = xOf(erbstgVal / 1e6).toFixed(1), dotY = yOf(Number(cur.final_tax_cents) / 1e8).toFixed(1);
        if (cliffDom.dot) {
          cliffDom.dot.setAttribute("cx", dotX);
          cliffDom.dot.setAttribute("cy", dotY);
        }
        syncCliffPulse(dotX, dotY, doPulse, cliffDom.dot);
        const mv = cliffDom.metricVals;
        if (mv.length >= 5) {
          mv[0].textContent = fmtEurWhole(erbstgVal);
          mv[1].textContent = fmtBpsLoc(cur.verschonung_bps);
          mv[1].className = `val ${cur.verschonung_bps === 0n ? "def" : "ver"}`;
          mv[2].textContent = fmtEurLoc(cur.final_tax_cents);
          mv[3].textContent = fmtBpsLoc(cur.effective_tax_rate_bps);
          mv[4].textContent = `+${fmtEurLoc(d1)}`;
          mv[4].className = `val ${d1 > 1000000n ? "def" : "ver"}`;
        }
        window.NORMVM_STATE.cliff = { mode: "erbstg", valFormatted: fmtEurWhole(erbstgVal), taxFormatted: fmtEurLoc(cur.final_tax_cents) };
        if (shouldAnnounce) {
          window.NORMVM_A11Y?.announcePolite(
            isDe()
              ? `Betriebsvermögen ${fmtEurWhole(erbstgVal)}, Erbschaftsteuer ${fmtEurLoc(cur.final_tax_cents)}`
              : `Business value ${fmtEurWhole(erbstgVal)}, inheritance tax ${fmtEurLoc(cur.final_tax_cents)}`,
            300
          );
        }
      } else {
        const { cPts, gPts, xOf, yOf, polyGap, dG, dC } = getWfCurveData(narrow);
        const wfExitEur = Math.round(wfExitM * 1e6);
        const wfExitFmt = fmtEurWhole(wfExitEur);
        const wfSliderVal = String(Math.floor(wfExitM));
        if (needsMount) {
          if (cliffControls) cliffControls.innerHTML = "";
          if (cliffSliderRow) {
            cliffSliderRow.innerHTML = `<div class="ctrl-group" style="grid-column:1 / -1"><label for="wfExitSlider"><span>${isDe() ? "Exit-Bewertung (Liquidationswasserfall)" : "Exit Valuation (Liquidation Waterfall)"}</span><strong id="wfExitVal">${esc(wfExitFmt)}</strong></label><input type="range" id="wfExitSlider" min="36" max="50" step="1" value="${wfSliderVal}"></div>`;
            const wfEl = document.getElementById("wfExitSlider");
            window.NORMVM_A11Y?.syncSliderValueText(wfEl, (v) => fmtEurWhole(Number(v) * 1e6));
            wfEl?.addEventListener("input", (e) => { wfExitM = Number(e.target.value); renderCliffSection(true); });
          }

          let svg = areaDefs;
          [28, 32, 36, 40].forEach((ym) => {
            const y = yOf(ym).toFixed(1);
            svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
            svg += `<text x="${padL - (narrow ? 6 : 10)}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="${narrow ? "10.5" : "11"}" font-family="var(--mono)">${esc(narrow ? (isDe() ? `${ym}M` : `€${ym}M`) : fmtMio(ym))}</text>`;
          });
          const wfXTicks = narrow ? [36, 40, 44, 50] : [36, 38, 40, 42, 44, 46, 48, 50];
          wfXTicks.forEach((em) => {
            const anc = narrow ? (em === 36 ? "start" : (em === 50 ? "end" : "middle")) : "middle";
            svg += `<text x="${xOf(em).toFixed(1)}" y="${narrow ? (H - 22) : (padT + plotH + 17)}" text-anchor="${anc}" fill="${em === 44 ? "var(--defect)" : "var(--mute)"}" font-size="${narrow ? "10.5" : "11"}" font-family="var(--mono)">${esc(narrow ? (isDe() ? `${em}M` : `€${em}M`) : fmtMio(em))}</text>`;
          });
          svg += `<text x="${(padL + plotW / 2).toFixed(1)}" y="${H - 6}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-weight="600" font-family="var(--sans)">${isDe() ? "Exit-Bewertung (Mio. €)" : "Exit Valuation (€M)"}</text>`;
          svg += `<text x="12" y="${(padT + plotH / 2).toFixed(1)}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-weight="600" font-family="var(--sans)" transform="rotate(-90, 12, ${(padT + plotH / 2).toFixed(1)})">${isDe() ? "Stammanteil (Mio. €)" : "Common Equity (€M)"}</text>`;

          if (polyGap) svg += `<path d="${polyGap}" fill="url(#wfGapGrad)" />`;
          const c44 = xOf(44);
          svg += `<line x1="${c44.toFixed(1)}" y1="${padT}" x2="${c44.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
          svg += `<path d="${dG}" fill="none" stroke="var(--verified)" stroke-width="2.3" stroke-dasharray="5,3" />`;
          svg += `<path d="${dC}" fill="none" stroke="var(--defect)" stroke-width="2.5" />`;
          svg += `<line id="cliffWfHairline" x1="0" y1="${padT}" x2="0" y2="${padT + plotH}" stroke="var(--ink)" stroke-width="1" opacity="0.32" />`;
          svg += `<circle id="cliffWfGessiDot" cx="0" cy="0" r="5" fill="var(--verified)" stroke="var(--bg)" stroke-width="1.5" />`;
          svg += `<circle id="cliffPrimaryDot" cx="0" cy="0" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
          if (narrow) {
            svg += `<text x="${padL}" y="${padT - 12}" text-anchor="start" fill="var(--verified)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "GESSI stetig" : "GESSI Continuous"}</text>`;
            svg += `<text x="${W - padR}" y="${padT - 12}" text-anchor="end" fill="var(--defect)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "VSOP (−2,2 Mio.)" : "VSOP (−€2.2M)"}</text>`;
          } else {
            svg += `<text x="${xOf(49.6).toFixed(1)}" y="${padT + 14}" text-anchor="end" fill="var(--verified)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "GESSI stetig (schattierte Lücke)" : "GESSI Continuous"}</text>`;
            svg += `<text id="cliffWfCallout" x="${xOf(49.6).toFixed(1)}" y="${yOf(28.9).toFixed(1)}" text-anchor="end" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)"></text>`;
          }
          cliffSvg.innerHTML = svg;

          if (cliffMetrics) {
            cliffMetrics.innerHTML = `
              <div class="metric-cell"><div class="lbl">${isDe() ? "Exit-Bewertung" : "Selected Exit"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Stammanteil (Binär)" : "Common Equity (Binary)"}</div><div class="val"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Stammanteil (GESSI)" : "Common Equity (GESSI)"}</div><div class="val ver"></div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "VSOP-Klippenverlust" : "Gap vs. GESSI"}</div><div class="val"></div></div>`;
          }
          if (cliffDetail) {
            cliffDetail.textContent = isDe()
              ? "Eine diskrete 15-%-VSOP-Schwelle bei 44 Mio.\u00A0€ mindert den Gründeranteil bei 45 Mio.\u00A0€ Exit um 2,20 Mio.\u00A0€ gegenüber einem 41-Mio.-\u00A0€-Exit."
              : "A binary 15% VSOP bonus hurdle at €44M causes founder common equity to fall by −€2,200,000 when exit valuation grows from €41M to €45M; GESSI monotonic tapering eliminates the dip.";
          }
          cliffDom = {
            slider: document.getElementById("wfExitSlider"),
            valLbl: document.getElementById("wfExitVal"),
            hairline: cliffSvg.querySelector("#cliffWfHairline"),
            gessiDot: cliffSvg.querySelector("#cliffWfGessiDot"),
            dot: cliffSvg.querySelector("#cliffPrimaryDot"),
            wfCallout: cliffSvg.querySelector("#cliffWfCallout"),
            pulseEl: null,
            metricVals: cliffMetrics ? Array.from(cliffMetrics.querySelectorAll(".val")) : [],
          };
          cliffMountKey = mountKey;
        } else {
          if (cliffDom.slider && cliffDom.slider.value !== wfSliderVal) cliffDom.slider.value = wfSliderVal;
          if (cliffDom.slider) window.NORMVM_A11Y?.syncSliderValueText(cliffDom.slider, (v) => fmtEurWhole(Number(v) * 1e6));
          if (cliffDom.valLbl) cliffDom.valLbl.textContent = wfExitFmt;
        }

        const { binaryCommonCents, gessiCommonCents } = evalWaterfallAt(wfExitM);
        const mx = xOf(wfExitM).toFixed(1);
        const gy = yOf(Number(gessiCommonCents) / 1e8).toFixed(1);
        const cy = yOf(Number(binaryCommonCents) / 1e8).toFixed(1);
        if (cliffDom.hairline) {
          cliffDom.hairline.setAttribute("x1", mx);
          cliffDom.hairline.setAttribute("x2", mx);
        }
        if (cliffDom.gessiDot) {
          cliffDom.gessiDot.setAttribute("cx", mx);
          cliffDom.gessiDot.setAttribute("cy", gy);
        }
        if (cliffDom.dot) {
          cliffDom.dot.setAttribute("cx", mx);
          cliffDom.dot.setAttribute("cy", cy);
        }
        syncCliffPulse(mx, cy, doPulse, cliffDom.gessiDot);

        const gapCents = binaryCommonCents - gessiCommonCents;
        if (cliffDom.wfCallout) {
          if (gapCents < 0n) {
            const gapM = Math.abs(Number(gapCents)) / 1e8;
            const gapStr = isDe()
              ? `−${gapM.toLocaleString("de-DE", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} Mio.\u00A0€`
              : `−€${gapM.toFixed(2)}M`;
            const exitShort = Number.isInteger(wfExitM) ? fmtMio(wfExitM) : wfExitFmt;
            cliffDom.wfCallout.textContent = isDe()
              ? `Binäres VSOP (${gapStr} bei ${exitShort})`
              : `Binary VSOP (${gapStr} at ${exitShort})`;
          } else {
            cliffDom.wfCallout.textContent = isDe()
              ? "Binäres VSOP (0,00 Mio.\u00A0€ vor Klippe)"
              : "Binary VSOP (€0.00M pre-cliff)";
          }
        }
        const mv = cliffDom.metricVals;
        if (mv.length >= 4) {
          mv[0].textContent = wfExitFmt;
          mv[1].textContent = fmtEurLoc(binaryCommonCents);
          mv[1].className = `val ${wfExitM >= 44 ? "def" : "ver"}`;
          mv[2].textContent = fmtEurLoc(gessiCommonCents);
          mv[3].textContent = fmtEurLoc(gapCents);
          mv[3].className = `val ${gapCents < 0n ? "def" : "ver"}`;
        }
        window.NORMVM_STATE.cliff = { mode: "waterfall", exitM: wfExitM };
        if (shouldAnnounce) {
          window.NORMVM_A11Y?.announcePolite(
            isDe()
              ? `Exit ${wfExitFmt}, Stammanteil Binär ${fmtEurLoc(binaryCommonCents)}, Differenz ${fmtEurLoc(gapCents)}`
              : `Exit ${wfExitFmt}, binary common equity ${fmtEurLoc(binaryCommonCents)}, gap ${fmtEurLoc(gapCents)}`,
            300
          );
        }
      }
    }

    // Direct pointer scrubbing on #cliffChartSvg plot coordinates
    if (cliffSvg) {
      let cliffDragging = false;
      const scrubCliffAt = (clientX) => {
        const rect = cliffSvg.getBoundingClientRect();
        if (!rect.width) return;
        const geom = getCliffGeom(isNarrowChart(cliffSvg));
        const svgX = ((clientX - rect.left) / rect.width) * geom.W;
        const t = Math.max(0, Math.min(1, (svgX - geom.padL) / (geom.W - geom.padL - geom.padR)));
        if (cliffTab === "bkgg") {
          bkggGross = Math.max(1500, Math.min(2500, Math.round(1500 + t * 1100)));
        } else if (cliffTab === "erbstg") {
          const rawM = 26 + t * 70;
          erbstgVal = Math.max(26000000, Math.min(95000000, Math.round((rawM * 1e6) / 500000) * 500000));
        } else {
          wfExitM = Math.max(36, Math.min(50, Math.round(36 + t * 14)));
        }
        renderCliffSection();
      };
      cliffSvg.addEventListener("pointerdown", (e) => {
        cliffDragging = true;
        if (cliffSvg.setPointerCapture) { try { cliffSvg.setPointerCapture(e.pointerId); } catch (_) {} }
        scrubCliffAt(e.clientX);
      });
      cliffSvg.addEventListener("pointermove", (e) => { if (cliffDragging) scrubCliffAt(e.clientX); });
      window.addEventListener("pointerup", () => { cliffDragging = false; });
    }

    const cliffTabsAll = document.querySelectorAll("[data-cliff-tab]");
    const selectCliffTab = (b) => { cliffTab = b.getAttribute("data-cliff-tab"); renderCliffSection(false); };
    cliffTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectCliffTab(b));
    });
    if (cliffTabsAll.length) {
      window.NORMVM_A11Y?.bindTablist(cliffTabsAll[0].closest("[role='tablist']"), cliffTabsAll, {
        label: isDe() ? "Schwellenwert-Modelle" : "Statutory cliff models",
        panel: "cliffPanel",
        onSelect: selectCliffTab,
      });
    }
    document.getElementById("cliffPreBtn")?.addEventListener("click", () => {
      if (cliffTab === "bkgg") bkggGross = 2007;
      else if (cliffTab === "erbstg") erbstgVal = 89999999;
      else wfExitM = 43.999999;
      renderCliffSection(true);
    });
    document.getElementById("cliffPlus1Btn")?.addEventListener("click", () => {
      cliffPulseAnim = true;
      if (cliffTab === "bkgg") bkggGross = 2008;
      else if (cliffTab === "erbstg") erbstgVal = 90000000;
      else wfExitM = 44;
      renderCliffSection(true);
    });
    window.NORMVM_HASH_HANDLERS.cliff = (mode) => {
      loadChunk("cliffs").then(() => {
        syncCoreIndices();
        cliffTab = ["bkgg", "erbstg", "waterfall"].includes(mode) ? mode : "bkgg";
        if (cliffTab === "bkgg") bkggGross = 2008;
        if (cliffTab === "erbstg") erbstgVal = 90000000;
        renderCliffSection();
        hydrated.cliffs = true;
        hydratedActs.add("cliffs");
        document.getElementById("cliffs")?.scrollIntoView({ behavior: "smooth" });
      });
    };

    // =========================================================================
    // ARTICLE IV: DILEMMAS (LAB 1 INSOLVENCY & LAB 2 CORPORATE)
    // =========================================================================
    let dilTab = "insolvency";
    const dilInsoPanel = document.getElementById("dilInsolvencyPanel");
    const dilCorpPanel = document.getElementById("dilCorporatePanel");
    const dilTabsAll = document.querySelectorAll("[data-dil-tab]");
    function switchDilTab(t) {
      dilTab = t === "corporate" ? "corporate" : "insolvency";
      let activeBtn = null;
      dilTabsAll.forEach((x) => {
        const isAct = x.getAttribute("data-dil-tab") === dilTab;
        x.classList.toggle("active", isAct);
        if (isAct) activeBtn = x;
      });
      window.NORMVM_A11Y?.setTabSelected(dilTabsAll, activeBtn);
      if (dilInsoPanel) dilInsoPanel.hidden = dilTab !== "insolvency";
      if (dilCorpPanel) dilCorpPanel.hidden = dilTab !== "corporate";
    }
    const selectDilTab = (b) => switchDilTab(b.getAttribute("data-dil-tab"));
    dilTabsAll.forEach((b) => {
      b.addEventListener("click", () => selectDilTab(b));
    });
    if (dilTabsAll.length) {
      window.NORMVM_A11Y?.bindTablist(dilTabsAll[0].closest("[role='tablist']"), dilTabsAll, {
        label: isDe() ? "Kollisionsrechner-Module" : "Normative collision labs",
        onSelect: selectDilTab,
      });
    }

    const holLookup = Object.fromEntries((D.holidays_2026 || []).map((h) => [h.code || h.state_code, h]));
    const l1Days = document.getElementById("l1DaysSlider");
    const l1Liq = document.getElementById("l1LiqSlider");
    const l1State = document.getElementById("l1State");
    const l1Regime = document.getElementById("l1Regime");
    const l1Ep = document.getElementById("l1Epistemic");
    const l1Filed = document.getElementById("l1Filed");
    const l1Disc = document.getElementById("l1Disc");
    const l1Admin = document.getElementById("l1AdminConsent");
    let l1Choice = "pay";
    const l1Metrics = document.getElementById("l1Metrics");
    const l1Corners = document.getElementById("l1Corners");
    const l1Gutachten = document.getElementById("l1Gutachten");
    const l1ForkSvg = document.getElementById("dilemmaForkSvg");
    const l1CornerHint = document.getElementById("l1CornerHint");
    if (window.NormVmA11y) {
      window.NormVmA11y.bindLiveReadout(l1CornerHint);
    }
    const syncL1DaysText = window.NORMVM_A11Y?.syncSliderValueText(l1Days, (v) => `${v} ${isDe() ? "Tage" : "days"}`);
    const syncL1LiqText = window.NORMVM_A11Y?.syncSliderValueText(l1Liq, (v) => fmtEurLoc(Number(v)));

    function gatherL1Input() {
      const st = l1State?.value || "DE-BY";
      const hInfo = holLookup[st] || { mask_fronleichnam: 0 };
      const pre = l1Regime?.value === "pre";
      return {
        due_obligations_cents: 10000000,
        liquid_assets_3w_cents: Number(l1Liq?.value || 9000000),
        liquidity_gap_duration_days: Number(l1Days?.value || 22),
        assets_cents: 50000000, liabilities_cents: 45000000, subordinated_loans_19_2_cents: 0,
        fortfuehrungsprognose_positive: true, share_capital_cents: 2500000, equity_cents: 5000000,
        upstream_payment_cents: 0, upstream_adequate_consideration: true, upstream_consideration_epistemic: 3,
        trigger_year: 2026, trigger_month: 5, trigger_day: 14,
        days_since_insolvency: Number(l1Days?.value || 22),
        holiday_mask: hInfo.mask_fronleichnam ?? hInfo.fronleichnam_mask_8d ?? 0,
        as_of_ymd: pre ? 20190615 : 20260604,
        epistemic_mode: Number(l1Ep?.value || 1),
        petition_filed: Boolean(l1Filed?.checked),
        restructuring_measures_viable: false,
        restructuring_plan_certified: false,
        sorgfalt_epistemic: 1,
        sv_contribution_due_cents: 500000, sv_due_date_contested: false,
        self_disclosure_266a6_filed: Boolean(l1Disc?.checked),
        disclosure_266a6_epistemic: l1Disc?.checked ? 3 : 0,
        provisional_admin_consent: Boolean(l1Admin?.checked),
        provisional_admin_appointed: Boolean(l1Admin?.checked),
        enable_layer_b: true,
        tax_claim_due_cents: 300000,
        insolvency_opened_or_non_fault_rejection: true,
        creditor_deferral_epistemic: 0,
      };
    }

    let l1ActiveCornerIdx = 0;
    function cornerLabelText(idx, isSafe) {
      const b0 = Boolean(idx & 1), b1 = Boolean(idx & 2), b2 = Boolean(idx & 4), b3 = Boolean(idx & 8), b4 = Boolean(idx & 16);
      const statusKnown = typeof isSafe === "boolean";
      if (isDe()) {
        const statusStr = statusKnown ? (isSafe ? "Sicher" : "Pflichtverletzung") : "";
        const prefix = statusStr ? `Welt #${idx + 1}/32 (${statusStr})` : `Welt #${idx + 1}/32`;
        return `${prefix} — Sorgfalt § 15b: ${b0 ? "erfüllt" : "offen"} · SV-Fälligkeit: ${b1 ? "bestritten" : "fällig"} · Verwalterzustimmung: ${b2 ? "erteilt" : "fehlt"} · § 266a Abs. 6 rechtzeitig: ${b3 ? "ja" : "nein"} · ZPO-Beweis: ${b4 ? "erbracht" : "non liquet"}`;
      }
      const statusStr = statusKnown ? (isSafe ? "Safe" : "Breach") : "";
      const prefix = statusStr ? `World #${idx + 1}/32 (${statusStr})` : `World #${idx + 1}/32`;
      return `${prefix} — § 15b Sorgfalt: ${b0 ? "met" : "contested"} · SV Due: ${b1 ? "disputed" : "due"} · Admin Consent: ${b2 ? "granted" : "absent"} · § 266a(6) Cure: ${b3 ? "timely" : "absent"} · ZPO Proof: ${b4 ? "proven" : "non liquet"}`;
    }

    function applyL1Choice(choice) {
      l1Choice = choice;
      if (choice === "pay" || choice === "withhold") {
        if (l1Filed) l1Filed.checked = false;
        if (l1Admin) l1Admin.checked = false;
        if (l1Disc) l1Disc.checked = false;
      } else if (choice === "cure") {
        const plan = synthesizeSurvivalPlanC1(gatherL1Input());
        const m = Number(plan.action_mask);
        if (l1Filed) l1Filed.checked = Boolean(m & 1);
        if (l1Admin) l1Admin.checked = Boolean(m & 2);
        if (l1Disc) l1Disc.checked = Boolean(m & 4);
      }
      renderLab1(true);
    }

    function renderDilemmaForkSvg(inp, ev, plan) {
      if (!l1ForkSvg) return;
      const effChoice = ev.universally_safe_all_32_corners ? "cure" : (l1Choice === "cure" ? "pay" : l1Choice);
      const past21 = inp.days_since_insolvency > 21;
      const gapStr = fmtBpsLoc(ev.liquidity_gap_bps);
      const payRisk = !ev.universally_safe_all_32_corners && past21 && ev.illiquid_17;
      const holdRisk = !ev.universally_safe_all_32_corners && ev.sv_double_bind_possible;

      const branches = [
        {
          id: "pay", y: 32, by: 8, isActive: effChoice === "pay",
          stroke: payRisk ? "var(--defect)" : (ev.illiquid_17 ? "var(--caution)" : "var(--verified)"),
          title: isDe()
            ? (payRisk ? "1. Sozialabgaben zahlen → § 15b InsO Haftung" : "1. Sozialabgaben zahlen")
            : (payRisk ? "1. Pay Social Security → § 15b InsO Liability" : "1. Pay Social Security"),
          sub: isDe()
            ? (payRisk ? `§ 15b Abs. 8 schützt Steuern, keine SV-Beiträge (${ev.safe_corners_sv_count}/32 sicher)` : `Aktueller Zustand: ${ev.safe_corners_sv_count} / 32 sichere Welten`)
            : (payRisk ? `§ 15b(8) shields § 69 AO taxes, NOT social security (${ev.safe_corners_sv_count}/32 safe)` : `Current state: ${ev.safe_corners_sv_count} / 32 safe worlds`),
        },
        {
          id: "withhold", y: 102, by: 78, isActive: effChoice === "withhold",
          stroke: holdRisk ? "var(--defect)" : "var(--verified)",
          title: isDe()
            ? (holdRisk ? "2. Zahlung einbehalten → § 266a StGB Strafbarkeit" : "2. Zahlung einbehalten")
            : (holdRisk ? "2. Withhold Payment → § 266a StGB Criminal Risk" : "2. Withhold Payment"),
          sub: isDe()
            ? (holdRisk ? `Vorenthaltene AN-Beiträge strafbar (${ev.safe_corners_sv_count}/32 sichere Welten)` : `Aktueller Zustand: ${ev.safe_corners_sv_count} / 32 sichere Welten`)
            : (holdRisk ? `Unpaid employee contributions trigger criminal risk (${ev.safe_corners_sv_count}/32 safe)` : `Current state: ${ev.safe_corners_sv_count} / 32 safe worlds`),
        },
        {
          id: "cure", y: 172, by: 148, isActive: effChoice === "cure",
          stroke: plan.found ? "var(--verified)" : "var(--defect)",
          title: isDe()
            ? (plan.found ? "3. Synthetisierte Abhilfe → 32 / 32 Welten sicher" : "3. Keine sichere Abhilfe gefunden")
            : (plan.found ? "3. Synthesized Safe Plan → 32 / 32 Worlds Safe" : "3. No Safe Action Found"),
          sub: isDe()
            ? (plan.found ? `Antrag § 15a + Verwalter + § 266a Abs. 6 (${fmtEurLoc(plan.total_cost_cents)})` : "Verletzung nicht mehr heilbar")
            : (plan.found ? `§ 15a filing + admin consent + § 266a(6) cure (${fmtEurLoc(plan.total_cost_cents)})` : "UNSAT across remaining deadlines"),
        },
      ];

      const narrow = isNarrowChart(l1ForkSvg);
      const hadForkFocus = l1ForkSvg.contains(document.activeElement);
      const compactFork = isNarrowTouch();
      let out = "";

      if (narrow) {
        const W = 360;
        const banX = 4, banY = 4, banW = W - 8, banH = 54;
        out += `<rect x="${banX}" y="${banY}" width="${banW}" height="${banH}" rx="4" fill="var(--bg-elev)" stroke="var(--rule-strong)" stroke-width="1" />`;
        out += `<text x="${banX + 12}" y="${banY + 21}" text-anchor="start" fill="var(--ink)" font-size="12.5" font-weight="700" font-family="var(--mono)">${isDe() ? `Tag ${inp.days_since_insolvency} · Lücke ${esc(gapStr)}` : `Day ${inp.days_since_insolvency} · Gap ${esc(gapStr)}`}</text>`;
        out += `<text x="${banX + 12}" y="${banY + 41}" text-anchor="start" fill="${past21 ? "var(--defect)" : "var(--open)"}" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? (past21 ? "21-Tage-Frist überschritten" : "Innerhalb 21-Tage-Frist") : (past21 ? "Past 21d Filing Limit" : "Inside 21d Window")}</text>`;

        const railX = 11;
        const cardX = 24;
        const cardW = W - cardX - 4;
        let curY = banY + banH + 12;
        const cardGap = 10;
        let lastTickY = curY + 20;
        let cardsMarkup = "";

        branches.forEach((br) => {
          const titleLines = wrapSvgLines(br.title, 40);
          const subLines = wrapSvgLines(br.sub, 44);
          const cardH = 14 + titleLines.length * 16 + 4 + subLines.length * 15 + 10;
          const tickY = curY + 22;
          lastTickY = tickY;

          const forkInteractiveAttrs = svgInteractiveAttrs({
            interactive: !compactFork,
            label: `${br.title}. ${br.sub}`,
            pressed: br.isActive,
          });
          cardsMarkup += `<g class="fork-branch" data-fork-choice="${br.id}"${forkInteractiveAttrs} style="cursor:pointer">`;
          cardsMarkup += `<line x1="${railX}" y1="${tickY}" x2="${cardX}" y2="${tickY}" stroke="${br.isActive ? br.stroke : "var(--rule-strong)"}" stroke-width="${br.isActive ? 1.8 : 1.1}" />`;
          cardsMarkup += `<rect x="${cardX}" y="${curY}" width="${cardW}" height="${cardH}" rx="4" fill="var(--bg-elev)" stroke="${br.stroke}" stroke-width="${br.isActive ? 1.4 : 1.0}" opacity="${br.isActive ? 1.0 : 0.85}" />`;
          if (br.isActive) {
            cardsMarkup += `<rect x="${cardX}" y="${curY}" width="${cardW}" height="${cardH}" rx="4" fill="${br.stroke}" opacity="0.06" />`;
            cardsMarkup += `<rect x="${cardX}" y="${curY}" width="4" height="${cardH}" rx="1.5" fill="${br.stroke}" />`;
          }
          const tx = cardX + 12;
          let ty = curY + 22;
          cardsMarkup += `<text x="${tx}" y="${ty}" text-anchor="start" fill="var(--ink)" font-size="12" font-weight="700" font-family="var(--sans)">`;
          titleLines.forEach((ln, li) => {
            cardsMarkup += `<tspan x="${tx}" dy="${li === 0 ? 0 : 16}">${esc(ln)}</tspan>`;
          });
          cardsMarkup += `</text>`;
          ty += (titleLines.length - 1) * 16 + 19;
          cardsMarkup += `<text x="${tx}" y="${ty}" text-anchor="start" fill="var(--mute)" font-size="11" font-family="var(--sans)">`;
          subLines.forEach((ln, li) => {
            cardsMarkup += `<tspan x="${tx}" dy="${li === 0 ? 0 : 15}">${esc(ln)}</tspan>`;
          });
          cardsMarkup += `</text>`;
          cardsMarkup += `</g>`;
          curY += cardH + cardGap;
        });

        out += `<line x1="${railX}" y1="${banY + banH}" x2="${railX}" y2="${lastTickY}" stroke="var(--rule-strong)" stroke-width="1.2" />`;
        out += cardsMarkup;
        const totalH = curY - cardGap + 6;
        l1ForkSvg.setAttribute("viewBox", `0 0 ${W} ${totalH}`);
      } else {
        l1ForkSvg.setAttribute("viewBox", "0 0 940 205");
        out += `<rect x="12" y="62" width="196" height="80" rx="4" fill="var(--bg-elev)" stroke="var(--rule-strong)" stroke-width="1.3" />`;
        out += `<text x="110" y="86" text-anchor="middle" fill="var(--ink)" font-size="11.5" font-weight="700" font-family="var(--mono)">${isDe() ? `Tag ${inp.days_since_insolvency} · Lücke ${esc(gapStr)}` : `Day ${inp.days_since_insolvency} · Gap ${esc(gapStr)}`}</text>`;
        out += `<text x="110" y="106" text-anchor="middle" fill="${past21 ? "var(--defect)" : "var(--open)"}" font-size="10.8" font-weight="600" font-family="var(--sans)">${isDe() ? (past21 ? "21-Tage-Frist überschritten" : "Innerhalb 21-Tage-Frist") : (past21 ? "Past 21d Filing Limit" : "Inside 21d Window")}</text>`;
        out += `<text x="110" y="126" text-anchor="middle" fill="var(--mute)" font-size="10.2" font-family="var(--sans)">${isDe() ? "Pfad wählen oder klicken →" : "Select or click path →"}</text>`;

        branches.forEach((br) => {
          const dPath = `M208,102 C300,102 312,${br.y} 392,${br.y}`;
          const forkInteractiveAttrs = svgInteractiveAttrs({
            interactive: !compactFork,
            label: `${br.title}. ${br.sub}`,
            pressed: br.isActive,
          });
          out += `<g class="fork-branch" data-fork-choice="${br.id}"${forkInteractiveAttrs} style="cursor:pointer">`;
          out += `<rect x="388" y="${br.by - 2}" width="544" height="52" fill="transparent" />`;
          out += `<path d="${dPath}" fill="none" stroke="${br.stroke}" stroke-width="${br.isActive ? 2.6 : 1.5}" opacity="${br.isActive ? 0.95 : 0.42}" class="${br.isActive ? "fork-flow" : ""}" />`;
          out += `<rect x="392" y="${br.by}" width="536" height="48" rx="4" fill="var(--bg-elev)" stroke="${br.stroke}" stroke-width="${br.isActive ? 2.0 : 1.0}" opacity="${br.isActive ? 1.0 : 0.72}" />`;
          out += `<text x="408" y="${br.by + 20}" text-anchor="start" fill="${br.isActive ? br.stroke : "var(--ink)"}" font-size="12" font-weight="700" font-family="var(--sans)">${esc(br.title)}</text>`;
          out += `<text x="408" y="${br.by + 37}" text-anchor="start" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(br.sub)}</text>`;
          out += `</g>`;
        });
      }

      l1ForkSvg.innerHTML = out;
      l1ForkSvg.querySelectorAll("[data-fork-choice]").forEach((g) => {
        g.addEventListener("click", () => applyL1Choice(g.getAttribute("data-fork-choice")));
      });
      if (window.NormVmA11y && !compactFork) {
        window.NormVmA11y.bindRovingGroup(l1ForkSvg, "g.fork-branch", {
          isSelected: (g) => g.getAttribute("aria-pressed") === "true",
          restoreFocus: hadForkFocus,
          onActivate: (g) => applyL1Choice(g.getAttribute("data-fork-choice")),
        });
      }
    }

    function renderLab1(shouldAnnounce = false) {
      const inp = gatherL1Input();
      const ev = evalDirectorInsolvency2026(inp);
      const plan = synthesizeSurvivalPlanC1(inp);
      const dEl = document.getElementById("l1DaysVal");
      const lEl = document.getElementById("l1LiqVal");
      if (dEl) dEl.textContent = `${inp.days_since_insolvency} ${isDe() ? "T." : "d"}`;
      if (lEl) lEl.textContent = fmtEurLoc(inp.liquid_assets_3w_cents);
      syncL1DaysText?.();
      syncL1LiqText?.();

      const effChoice = ev.universally_safe_all_32_corners ? "cure" : (l1Choice === "cure" ? "pay" : l1Choice);
      const l1PayBtn = document.getElementById("l1PaySvBtn");
      const l1WithBtn = document.getElementById("l1WithholdBtn");
      const l1SafeBtn = document.getElementById("l1MakeSafeBtn");
      l1PayBtn?.classList.toggle("active", effChoice === "pay");
      l1WithBtn?.classList.toggle("active", effChoice === "withhold");
      l1SafeBtn?.classList.toggle("active", effChoice === "cure");
      window.NORMVM_A11Y?.setPressed(l1PayBtn, effChoice === "pay");
      window.NORMVM_A11Y?.setPressed(l1WithBtn, effChoice === "withhold");
      window.NORMVM_A11Y?.setPressed(l1SafeBtn, effChoice === "cure");

      renderDilemmaForkSvg(inp, ev, plan);

      if (l1Metrics) {
        l1Metrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Liquiditätslücke (§ 17)" : "Liquidity Gap (§ 17)"}</div><div class="val ${ev.illiquid_17 ? "def" : "ver"}">${esc(fmtEurLoc(ev.liquidity_gap_cents))} (${esc(fmtBpsLoc(ev.liquidity_gap_bps))})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Frist § 193 BGB" : "BGB § 193 Deadline"}</div><div class="val">${fmtYmd(ev.shifted_deadline_ymd)} (+${ev.bgb193_shift_days}${isDe() ? " T." : "d"})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "§ 266a StGB Konflikt" : "StGB § 266a Double Bind"}</div><div class="val ${ev.sv_double_bind_possible ? "def" : "ver"}">${ev.double_bind_corners_count}/32 ${isDe() ? "blockiert" : "trapped"}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Steuerschild (§ 15b Abs. 8)" : "Tax Shield (§ 15b(8))"}</div><div class="val ${ev.tax_shield_corners_count === 32n ? "ver" : "def"}">${ev.tax_shield_corners_count}/32 ${isDe() ? "geschützt" : "shielded"}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Sichere Welten" : "Universally Safe Corners"}</div><div class="val ${ev.universally_safe_all_32_corners ? "ver" : "def"}">${ev.safe_corners_sv_count} / 32</div></div>`;
      }
      if (l1Corners) {
        const hadL1Focus = l1Corners.contains(document.activeElement);
        l1Corners.setAttribute("role", "group");
        l1Corners.setAttribute("aria-label", isDe() ? "32 Beweislast- und Auslegungswelten" : "32 doctrinal and evidentiary worlds");
        l1Corners.innerHTML = ev.corners.map((c, idx) => {
          const lbl = cornerLabelText(idx, Boolean(c.safe));
          return `<div class="corner-cell ${c.safe ? "" : "fail"}" data-cidx="${idx}" data-safe="${c.safe ? "1" : "0"}" role="button" aria-label="${esc(lbl)}" title="${esc(lbl)}"></div>`;
        }).join("");
        const showCorner = (cell, announce) => {
          const idx = Number(cell.getAttribute("data-cidx"));
          const safe = cell.getAttribute("data-safe") === "1";
          l1ActiveCornerIdx = idx;
          const txt = cornerLabelText(idx, safe);
          if (l1CornerHint) l1CornerHint.textContent = txt;
          if (announce) window.NORMVM_A11Y?.announcePolite(txt, 180);
        };
        l1Corners.querySelectorAll("[data-cidx]").forEach((cell) => {
          cell.addEventListener("mouseenter", () => showCorner(cell, false));
          cell.addEventListener("click", () => showCorner(cell, true));
        });
        if (window.NormVmA11y) {
          window.NormVmA11y.bindRovingGroup(l1Corners, ".corner-cell", {
            initialIndex: l1ActiveCornerIdx,
            restoreFocus: hadL1Focus,
            activateOnFocus: false,
            pageStep: 8,
            onFocus: (cell) => showCorner(cell, true),
            onActivate: (cell) => showCorner(cell, true),
          });
        }
      }
      if (l1CornerHint) {
        l1CornerHint.textContent = isDe()
          ? `Zeigen Sie auf eines der 32 Felder oder navigieren Sie per Pfeiltasten (${ev.safe_corners_sv_count}/32 gepunktet/grün = sicher, schraffiert/rot = Pflichtverletzung), um die 5 Beweislast-Dimensionen anzuzeigen.`
          : `Hover or focus any of the 32 world cells with Arrow keys (${ev.safe_corners_sv_count}/32 dotted/green = safe, hatched/red = breach) to inspect its 5 contested judicial & evidentiary assumptions.`;
      }
      if (l1Gutachten) {
        let choiceExpl = "";
        if (effChoice === "withhold" && !ev.universally_safe_all_32_corners) {
          choiceExpl = isDe()
            ? `<strong>Gewählter Pfad — Zahlung einbehalten:</strong> Schont die Masse im Sinne von § 15b InsO, löst aber wegen fälliger Arbeitnehmeranteile Strafbarkeit nach § 266a StGB aus.`
            : `<strong>Selected Path — Withhold Payment:</strong> Avoids § 15b InsO payout liability, but triggers § 266a StGB criminal exposure on withheld employee social security.`;
        } else if (effChoice === "cure") {
          choiceExpl = isDe()
            ? `<strong>Gewählter Pfad — Sicheres Minimum:</strong> Kombination aus Insolvenzantrag, Verwalterzustimmung und § 266a Abs. 6 StGB trägt in allen 32 Auslegungswelten.`
            : `<strong>Selected Path — Safe Minimum Cure:</strong> Filing § 15a petition, securing provisional admin consent, and triggering § 266a(6) cure clears all 32 worlds.`;
        } else {
          choiceExpl = isDe()
            ? `<strong>Gewählter Pfad (${esc(l1State?.value || "DE-BY")}):</strong> Bei ${esc(fmtEurLoc(inp.liquid_assets_3w_cents))} Liquidität gegen 100.000,00\u00A0€ fällige Verbindlichkeiten (${esc(fmtBpsLoc(ev.liquidity_gap_bps))} Lücke) greift nach Tag 21 die Pflichtenkollision (${ev.safe_corners_sv_count}/32 sicher).`
            : `<strong>Selected Path (${esc(l1State?.value || "DE-BY")}):</strong> With ${esc(fmtEurLoc(inp.liquid_assets_3w_cents))} liquid cash against €100,000.00 due (${esc(fmtBpsLoc(ev.liquidity_gap_bps))} gap), post-Day-21 conflict leaves ${ev.safe_corners_sv_count}/32 corners safe.`;
        }
        const sTxt = plan.found
          ? `<br><span class="ver-ink">${isDe() ? "Minimale sichere Abhilfe" : "Minimum Safe Action"} (${isDe() ? "Maske" : "mask"}=${plan.action_mask}): ${esc(fmtEurLoc(plan.total_cost_cents))} → 32/32</span>`
          : `<br><span class="def-ink">${isDe() ? "KEINE SICHERE ABHILFE" : "UNSAT (no cure)"}</span>`;
        l1Gutachten.innerHTML = choiceExpl + sTxt;
      }
      window.NORMVM_STATE.inso = { gapLabel: fmtBpsLoc(ev.liquidity_gap_bps), safeCount: String(ev.safe_corners_sv_count) };
      if (shouldAnnounce) {
        window.NORMVM_A11Y?.announcePolite(
          isDe()
            ? `Insolvenzrechner: ${ev.safe_corners_sv_count} von 32 Welten sicher, Liquiditätslücke ${fmtBpsLoc(ev.liquidity_gap_bps)}.`
            : `Insolvency calculator: ${ev.safe_corners_sv_count} of 32 worlds safe, liquidity gap ${fmtBpsLoc(ev.liquidity_gap_bps)}.`,
          300
        );
      }
    }
    [l1Days, l1Liq].forEach((x) => x?.addEventListener("input", () => renderLab1(true)));
    [l1State, l1Regime, l1Ep, l1Filed, l1Disc, l1Admin].forEach((x) => x?.addEventListener("change", () => renderLab1(true)));
    document.getElementById("l1PaySvBtn")?.addEventListener("click", () => applyL1Choice("pay"));
    document.getElementById("l1WithholdBtn")?.addEventListener("click", () => applyL1Choice("withhold"));
    document.getElementById("l1MakeSafeBtn")?.addEventListener("click", () => applyL1Choice("cure"));

    // Lab 2 Corporate
    const l2Vote = document.getElementById("l2VoteYes");
    const l2Conf = document.getElementById("l2Conflicted");
    const l2Rep = document.getElementById("l2RepKind");
    const l2Umwg = document.getElementById("l2UmwgKind");
    const l2Reg = document.getElementById("l2Regime");
    const l2App = document.getElementById("l2Approval");
    const l2Deed = document.getElementById("l2Deed");
    const l2Side = document.getElementById("l2SideLetter");
    const l2Re = document.getElementById("l2RealEstate");
    const l2Ekg = document.getElementById("l2Einheits");
    const l2Metrics = document.getElementById("l2Metrics");
    const l2Corners = document.getElementById("l2Corners");
    let l2CornerHint = document.getElementById("l2CornerHint");
    if (!l2CornerHint && l2Corners && l2Corners.parentElement) {
      l2CornerHint = document.createElement("div");
      l2CornerHint.id = "l2CornerHint";
      l2CornerHint.className = "fig-source";
      l2CornerHint.style.margin = "6px 0 10px 0";
      l2Corners.insertAdjacentElement("afterend", l2CornerHint);
    }
    if (window.NormVmA11y && l2CornerHint) {
      window.NormVmA11y.bindLiveReadout(l2CornerHint);
    }
    let l2ActiveCornerIdx = 0;
    function l2CornerLabelText(idx, isSafe) {
      const c0 = Boolean(idx & 1), c1 = Boolean(idx & 2), c2 = Boolean(idx & 4), c3 = Boolean(idx & 8), c4 = Boolean(idx & 16);
      if (isDe()) {
        const statusStr = isSafe ? "Sicher" : "Pflichtverletzung";
        return `Welt #${idx + 1}/32 (${statusStr}) — BGH Evidenz: ${c0 ? "widerlegt" : "streitig"} · § 14 UmwG § 193: ${c1 ? "verschoben" : "streng"} · § 203 Hemmung: ${c2 ? "streng" : "gehemmt"} · § 134 UmwG: ${c3 ? "ausgenommen" : "haftbar"} · § 15 Abs. 4 Side-Letter: ${c4 ? "nichtig" : "geheilt"}`;
      }
      const statusStr = isSafe ? "Safe" : "Breach";
      return `World #${idx + 1}/32 (${statusStr}) — BGH Evidenz: ${c0 ? "rebutted" : "contested"} · § 14 UmwG § 193: ${c1 ? "shifted" : "raw"} · § 203 Tolling: ${c2 ? "strict" : "tolled"} · § 134 UmwG: ${c3 ? "exempt" : "liable"} · § 15(4) Side-Letter: ${c4 ? "void" : "cured"}`;
    }
    const l2Gut = document.getElementById("l2Gutachten");
    const fmtBpsSliderText = (v) => {
      const n = Number(v);
      return `${(n / 100).toFixed(0)}% (${fmtInt(n)} bps)`;
    };
    const syncL2VoteText = window.NORMVM_A11Y?.syncSliderValueText(l2Vote, fmtBpsSliderText);
    const syncL2ConfText = window.NORMVM_A11Y?.syncSliderValueText(l2Conf, fmtBpsSliderText);

    function gatherL2Input() {
      const pre = l2Reg?.value === "pre";
      return {
        transaction_value_cents: 50000000, approval_threshold_cents: 10000000,
        rep_kind: Number(l2Rep?.value || 0), joint_co_signer_present: true,
        is_real_estate_deal: Boolean(l2Re?.checked),
        self_dealing_181_present: false, self_dealing_181_exempted: true,
        einheits_kg_mode: Boolean(l2Ekg?.checked), kommanditist_voted_approval: Boolean(l2Ekg?.checked),
        has_internal_approval: Boolean(l2App?.checked),
        counterparty_bad_faith_epistemic: 0,
        share_transfer_deal: Number(l2Umwg?.value || 0) === 0,
        notarial_deed_present: Boolean(l2Deed?.checked),
        informal_earnout_side_letter: Boolean(l2Side?.checked),
        umwg_kind: Number(l2Umwg?.value || 0),
        vote_yes_bps: Number(l2Vote?.value || 8500),
        conflicted_shares_bps: Number(l2Conf?.value || 4000),
        sonderrechte_impaired: false, sonderrechte_consented: true,
        anlagegesellschaft_asset_split: false, operates_business_only_transferor: false,
        spaltung_operating_unit_cents: 0, pension_obligation_claim: false,
        claim_arose_year: 2026, claim_arose_month: 5, claim_arose_day: 4,
        knowledge_year: 2026, knowledge_month: 5, knowledge_day: 4,
        tolling_start_days: 0, tolling_days_negotiation_203: 0, neg_end_year: 2026, neg_end_month: 5, neg_end_day: 4,
        litigation_tolling_days_204: 0, restarted_neubeginn_212: false, restarted_year: 2026, restarted_month: 1, restarted_day: 1,
        action_year: 2026, action_month: 5, action_day: 20,
        holiday_mask: 0, as_of_ymd: pre ? 20231215 : 20261209, epistemic_mode: 0, enable_layer_b: true,
      };
    }

    function renderLab2(shouldAnnounce = false) {
      const inp = gatherL2Input();
      const ev = evalCorporateDeal2026(inp);
      const rew = synthesizeClauseRewriteC2(inp);
      const yEl = document.getElementById("l2VoteYesVal");
      const cEl = document.getElementById("l2ConflictedVal");
      if (yEl) yEl.textContent = `${fmtInt(inp.vote_yes_bps)} bps`;
      if (cEl) cEl.textContent = `${fmtInt(inp.conflicted_shares_bps)} bps`;
      syncL2VoteText?.();
      syncL2ConfText?.();

      if (l2Metrics) {
        const extLbl = ev.external_power_valid ? (isDe() ? "WIRKSAM" : "VALID") : (isDe() ? "UNWIRKSAM" : "VOID");
        const intLbl = ev.internal_duty_forbidden ? (isDe() ? "VERLETZT" : "BREACH") : (isDe() ? "FREI" : "CLEAN");
        l2Metrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Außenwirkung (§ 37(2))" : "External Power"}</div><div class="val ${ev.external_power_valid ? "ver" : "def"}">${extLbl}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Innenpflicht" : "Internal Duty"}</div><div class="val ${ev.internal_duty_forbidden ? "def" : "ver"}">${intLbl}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Stimmquote (§ 47(4))" : "§ 47(4) Net Ratio"}</div><div class="val">${esc(fmtBpsLoc(ev.effective_vote_bps))}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Sichere Welten" : "Safe Corners"}</div><div class="val ${ev.universally_safe_all_32_corners ? "ver" : "def"}">${ev.safe_corners_count} / 32</div></div>`;
      }
      if (l2Corners) {
        const hadL2Focus = l2Corners.contains(document.activeElement);
        l2Corners.setAttribute("role", "group");
        l2Corners.setAttribute("aria-label", isDe() ? "32 Gesellschaftsrechts- und Beweislastwelten" : "32 corporate deal doctrinal and evidentiary worlds");
        l2Corners.innerHTML = ev.corners.map((c, idx) => {
          const lbl = l2CornerLabelText(idx, Boolean(c.safe));
          return `<div class="corner-cell ${c.safe ? "" : "fail"}" data-cidx="${idx}" data-safe="${c.safe ? "1" : "0"}" role="button" aria-label="${esc(lbl)}" title="${esc(lbl)}"></div>`;
        }).join("");
        const showL2Corner = (cell, announce) => {
          const idx = Number(cell.getAttribute("data-cidx"));
          const safe = cell.getAttribute("data-safe") === "1";
          l2ActiveCornerIdx = idx;
          const txt = l2CornerLabelText(idx, safe);
          if (l2CornerHint) l2CornerHint.textContent = txt;
          if (announce) window.NORMVM_A11Y?.announcePolite(txt, 180);
        };
        l2Corners.querySelectorAll("[data-cidx]").forEach((cell) => {
          cell.addEventListener("mouseenter", () => showL2Corner(cell, false));
          cell.addEventListener("click", () => showL2Corner(cell, true));
        });
        if (window.NormVmA11y) {
          window.NormVmA11y.bindRovingGroup(l2Corners, ".corner-cell", {
            initialIndex: l2ActiveCornerIdx,
            restoreFocus: hadL2Focus,
            activateOnFocus: false,
            pageStep: 8,
            onFocus: (cell) => showL2Corner(cell, true),
            onActivate: (cell) => showL2Corner(cell, true),
          });
        }
      }
      if (l2CornerHint) {
        l2CornerHint.textContent = isDe()
          ? `Zeigen Sie auf eines der 32 Felder oder navigieren Sie per Pfeiltasten (${ev.safe_corners_count}/32 gepunktet/grün = sicher, schraffiert/rot = Pflichtverletzung), um die 5 Auslegungs-Dimensionen anzuzeigen.`
          : `Hover or focus any of the 32 world cells with Arrow keys (${ev.safe_corners_count}/32 dotted/green = safe, hatched/red = breach) to inspect its 5 corporate deal doctrinal assumptions.`;
      }
      if (l2Gut) {
        const umwgKind = Number(l2Umwg?.value || 0);
        const confBpsVal = Number(l2Conf?.value || 0);
        const bghzNote = (umwgKind > 0 && confBpsVal > 0)
          ? `<br><span class="mute">${isDe()
              ? "Doktrin-Hinweis (BGHZ 18, 205 · § 47 Abs. 4 GmbHG): Bei strukturellen Umwandlungsbeschlüssen (UmwG) greift § 47 Abs. 4 GmbHG mangels individuellen Insichgeschäfts regelmäßig nicht — im Gegensatz zu klassischen Share-Deal- oder Entlastungsbeschlüssen."
              : "Doctrinal note (BGHZ 18, 205 · § 47 Abs. 4 GmbHG): Structural reorganization resolutions under UmwG are generally exempt from § 47(4) GmbHG voting disqualification absent individual self-dealing, unlike pure Share Deal or discharge votes."}</span>`
          : "";
        l2Gut.innerHTML = (ev.valid_yet_forbidden_trap
          ? `<span class="def-ink">${isDe() ? "Außenwirksam aber innenpflichtwidrig (§ 37 GmbHG)." : "Valid externally (§ 37(2)) yet forbidden internally (§ 43 GmbHG)."}</span> `
          : `<span class="ver-ink">${ev.safe_corners_count}/32 ${isDe() ? "Konstellationen geprüft." : "corners evaluated."}</span> `) +
          (rew.found ? `${isDe() ? "Geringste Abhilfekosten" : "Minimal cure cost"}: ${esc(fmtEurLoc(rew.total_cost_cents))}` : (isDe() ? "Unter aktuellen Annahmen nicht heilbar." : "UNSAT under current authority/form constraints.")) +
          bghzNote;
      }
      if (shouldAnnounce) {
        window.NORMVM_A11Y?.announcePolite(
          isDe()
            ? `Gesellschaftsrecht: ${ev.safe_corners_count} von 32 Welten sicher, Außenwirkung ${ev.external_power_valid ? "wirksam" : "unwirksam"}.`
            : `Corporate deal: ${ev.safe_corners_count} of 32 worlds safe, external power ${ev.external_power_valid ? "valid" : "void"}.`,
          300
        );
      }
    }
    [l2Vote, l2Conf].forEach((x) => x?.addEventListener("input", () => renderLab2(true)));
    [l2Rep, l2Umwg, l2Reg, l2App, l2Deed, l2Side, l2Re, l2Ekg].forEach((x) => x?.addEventListener("change", () => renderLab2(true)));
    document.getElementById("l2TrapAgencyBtn")?.addEventListener("click", () => { if (l2App) l2App.checked = false; if (l2Re) l2Re.checked = false; if (l2Rep) l2Rep.value = "0"; renderLab2(true); });
    document.getElementById("l2TrapVoteBtn")?.addEventListener("click", () => { if (l2Umwg) l2Umwg.value = "0"; if (l2Vote) l2Vote.value = "7500"; if (l2Conf) l2Conf.value = "2000"; if (l2App) l2App.checked = true; renderLab2(true); });
    document.getElementById("l2MakeSafeBtn")?.addEventListener("click", () => {
      const rew = synthesizeClauseRewriteC2(gatherL2Input());
      const m = Number(rew.action_mask);
      if (m & 1 && l2Deed) l2Deed.checked = true;
      if (m & 2 && l2App) l2App.checked = true;
      if (m & 4 && l2Side) l2Side.checked = false;
      renderLab2(true);
    });

    // =========================================================================
    // ARTICLE V: ERAS, GRUNDGESETZ RING, DEPENDENCY JENGA, LOLLIPOP READABILITY
    // =========================================================================
    let eraMetric = "statutes";
    let selEraId = "merkel";
    const eraSvg = document.getElementById("eraChartSvg");
    const eraDetail = document.getElementById("eraDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(eraDetail);

    function renderEraChart() {
      if (!eraSvg || !F?.era_scorecard) return;
      const hadEraFocus = eraSvg.contains(document.activeElement);
      const rows = F.era_scorecard;
      const key = eraMetric === "norms" ? "active_norms" : (eraMetric === "words" ? "words" : "statutes");
      const maxVal = Math.max(1, ...rows.map((r) => r[key]));
      const narrow = isNarrowChart(eraSvg);
      const W = narrow ? 360 : 960;
      const padL = narrow ? 10 : (isDe() ? 245 : 215);
      const padR = narrow ? 10 : 175;
      const rowH = narrow ? 42 : 32;
      const topY = narrow ? 30 : 24;
      const H = narrow ? (topY + rows.length * rowH + 34) : 310;
      eraSvg.setAttribute("viewBox", `0 0 ${W} ${H}`);
      const plotW = W - padL - padR;
      const eraLabel = (r) => (isDe() && r.id === "pre_1949") ? "Vor 1949 (Kaiserreich & Weimar)" : r.label;
      const compactEra = isNarrowTouch();
      let svg = narrow
        ? `<text x="${padL}" y="16" text-anchor="start" fill="var(--caution)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "VO-Anteil: 21,2\u00A0% (Vor 49) → 59,7\u00A0% (Merkel)" : "Decree share: 21.2% (Pre-49) → 59.7% (Merkel)"}</text>`
        : `<text x="${W - 16}" y="15" text-anchor="end" fill="var(--caution)" font-size="11" font-weight="600" font-family="var(--mono)">${isDe() ? "Verordnungsanteil: 21,2\u00A0% (Vor 1949) → 59,7\u00A0% (Merkel)" : "Decree share: 21.2% (Pre-1949) → 59.7% (Merkel)"}</text>`;
      rows.forEach((r, idx) => {
        const y = topY + idx * rowH;
        const totW = Math.max(4, (r[key] / maxVal) * plotW);
        const gFrac = (r.gesetze || 0) / Math.max(1, r.statutes);
        const wG = totW * gFrac;
        const wV = totW - wG;
        const isSel = r.id === selEraId;
        const lblVal = eraMetric === "words"
          ? (isDe() ? `${(r.words / 1e6).toFixed(1).replace(".", ",")} Mio.` : `${(r.words / 1e6).toFixed(1)}M`)
          : fmtInt(r[key]);
        const rLabel = eraLabel(r);
        const eraAria = `${rLabel}: ${lblVal}, ${fmtPct(r.verordnung_pct, 1)} ${isDe() ? "Verordnungen" : "executive decrees"}`;
        const eraInteractiveAttrs = svgInteractiveAttrs({
          interactive: !compactEra,
          label: eraAria,
          pressed: isSel,
        });
        svg += `<g class="era-row" data-era-id="${esc(r.id)}"${eraInteractiveAttrs} style="cursor:pointer">`;
        svg += `<rect x="0" y="${y - 6}" width="${W}" height="44" fill="transparent" />`;
        if (narrow) {
          svg += `<text x="${padL}" y="${y + 13}" text-anchor="start" fill="${isSel ? "var(--ink)" : "var(--mute)"}" font-weight="${isSel ? "700" : "500"}" font-size="11.5" font-family="var(--sans)">${esc(rLabel)}</text>`;
          svg += `<text x="${W - padR}" y="${y + 13}" text-anchor="end" fill="var(--ink-2)" font-size="11" font-family="var(--mono)">${lblVal} (${fmtPct(r.verordnung_pct, 1)} VO)</text>`;
          svg += `<rect x="${padL}" y="${y + 19}" width="${plotW}" height="14" fill="var(--bg-inset)" rx="1" />`;
          svg += `<rect x="${padL}" y="${y + 19}" width="${wG.toFixed(1)}" height="14" fill="var(--open)" opacity="0.88" />`;
          svg += `<rect x="${(padL + wG).toFixed(1)}" y="${y + 19}" width="${wV.toFixed(1)}" height="14" fill="var(--caution)" opacity="0.82" />`;
        } else {
          svg += `<text x="${padL - 12}" y="${y + 16}" text-anchor="end" fill="${isSel ? "var(--ink)" : "var(--mute)"}" font-weight="${isSel ? "700" : "500"}" font-size="12" font-family="var(--sans)">${esc(rLabel)}</text>`;
          svg += `<rect x="${padL}" y="${y + 4}" width="${wG.toFixed(1)}" height="16" fill="var(--open)" opacity="0.88" />`;
          svg += `<rect x="${(padL + wG).toFixed(1)}" y="${y + 4}" width="${wV.toFixed(1)}" height="16" fill="var(--caution)" opacity="0.82" />`;
          svg += `<text x="${(padL + totW + 8).toFixed(1)}" y="${y + 16}" fill="var(--ink-2)" font-size="11.5" font-family="var(--mono)">${lblVal} (${fmtPct(r.verordnung_pct, 1)} VO)</text>`;
        }
        svg += `</g>`;
      });
      // Legend bottom cleanly placed inside viewBox
      if (narrow) {
        const ly = topY + rows.length * rowH + 10;
        svg += `<rect x="${padL}" y="${ly}" width="11" height="10" fill="var(--open)" opacity="0.88" />`;
        svg += `<text x="${padL + 16}" y="${ly + 9}" fill="var(--mute)" font-size="11" font-family="var(--sans)">Gesetze</text>`;
        svg += `<rect x="${padL + 92}" y="${ly}" width="11" height="10" fill="var(--caution)" opacity="0.82" />`;
        svg += `<text x="${padL + 108}" y="${ly + 9}" fill="var(--mute)" font-size="11" font-family="var(--sans)">${isDe() ? "Rechtsverordnungen" : "Rechtsverordnungen (Decrees)"}</text>`;
      } else {
        svg += `<rect x="${padL}" y="290" width="11" height="10" fill="var(--open)" opacity="0.88" />`;
        svg += `<text x="${padL + 16}" y="299" fill="var(--mute)" font-size="11" font-family="var(--sans)">Gesetze</text>`;
        svg += `<rect x="${padL + 110}" y="290" width="11" height="10" fill="var(--caution)" opacity="0.82" />`;
        svg += `<text x="${padL + 126}" y="299" fill="var(--mute)" font-size="11" font-family="var(--sans)">${isDe() ? "Rechtsverordnungen" : "Rechtsverordnungen (Executive Decrees)"}</text>`;
      }
      eraSvg.innerHTML = svg;
      eraSvg.querySelectorAll("[data-era-id]").forEach((g) => {
        g.addEventListener("click", () => { selEraId = g.getAttribute("data-era-id"); renderEraChart(); });
      });
      if (window.NormVmA11y && !compactEra) {
        window.NormVmA11y.bindRovingGroup(eraSvg, "g.era-row", {
          isSelected: (g) => g.getAttribute("data-era-id") === selEraId,
          restoreFocus: hadEraFocus,
          onActivate: (g) => { selEraId = g.getAttribute("data-era-id"); renderEraChart(); },
          getAccessibleSuffix: () => (isDe() ? "VO = Verordnungen" : "VO = executive decrees"),
        });
      }
      ensureMobileChartPicker(
        eraSvg,
        "eraChartPicker",
        isDe() ? "Kanzler-Ära auswählen:" : "Inspect chancellor era:",
        rows.map((r) => ({ value: r.id, label: `${r.label} (${fmtInt(r[key])} · ${fmtPct(r.verordnung_pct, 1)} VO)` })),
        selEraId,
        (val) => { selEraId = val; renderEraChart(); },
      );
      const sel = rows.find((r) => r.id === selEraId) || rows[0];
      if (eraDetail && sel) {
        const normLbl = isDe() ? "Normen" : "norms";
        const wordLbl = isDe() ? "Wörter" : "words";
        const t5 = (sel.top5 || []).map((t) => `<li class="mono" style="font-size:0.79rem"><strong>${esc(t.jurabk)}</strong> (${t.year}) — ${fmtInt(t.norms)} ${normLbl} · ${fmtInt(t.words)} ${wordLbl}</li>`).join("");
        eraDetail.innerHTML = `<strong>${esc(eraLabel(sel))}</strong><br><span class="mute">${fmtInt(sel.gesetze)} Gesetze · ${fmtInt(sel.verordnungen)} Verordnungen (${fmtPct(sel.verordnung_pct, 1)} VO)</span><ul style="margin:8px 0 0 0;padding-left:18px">${t5}</ul>`;
      }
    }
    const eraMetricBtns = document.querySelectorAll("[data-era-metric]");
    eraMetricBtns.forEach((b) => {
      b.addEventListener("click", () => {
        eraMetric = b.getAttribute("data-era-metric");
        eraMetricBtns.forEach((x) => x.classList.toggle("active", x === b));
        window.NORMVM_A11Y?.setPressedGroup(eraMetricBtns, b);
        renderEraChart();
      });
    });

    // Fig 9: Living Grundgesetz Constitutional Clock
    let ggYear = 2026;
    let ggSel = "1";
    let ggPlayTimer = null;
    const ggSvg = document.getElementById("ggRingSvg");
    const ggSlider = document.getElementById("ggYearSlider");
    const ggYearLbl = document.getElementById("ggYearLabel");
    const ggPlayBtn = document.getElementById("ggPlayBtn");
    const ggMiles = document.getElementById("ggMilestones");
    const ggMBox = document.getElementById("ggMilestoneBox");
    const ggDetail = document.getElementById("ggDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(ggDetail);
    const syncGgSliderText = window.NORMVM_A11Y?.syncSliderValueText(ggSlider, (v) => `${isDe() ? "Jahr" : "Year"} ${v}`);

    updateGgPlayBtn = () => {
      if (!ggPlayBtn) return;
      if (ggPlayTimer) {
        ggPlayBtn.textContent = isDe() ? "⏸ Pause" : "⏸ Pause";
        ggPlayBtn.classList.add("active");
        window.NORMVM_A11Y?.setPressed(ggPlayBtn, true);
      } else {
        ggPlayBtn.textContent = isDe() ? "▶ 1949–2026 abspielen" : "▶ Play 1949–2026";
        ggPlayBtn.classList.remove("active");
        window.NORMVM_A11Y?.setPressed(ggPlayBtn, false);
      }
    };

    function stopGgPlay() {
      if (ggPlayTimer) { clearInterval(ggPlayTimer); ggPlayTimer = null; }
      updateGgPlayBtn();
    }

    const GG_MILESTONE_DE = {
      1949: ["Parlamentarischer Rat (146 Stammartikel)", "Ausgangsfassung vom 23.05.1949: Art. 1 (Menschenwürde) und Art. 20 (Staatsstrukturprinzipien) unter Schutz von Art. 79 Abs. 3 GG."],
      1956: ["Wehrverfassung (Art. 12a, 45a, 87a)", "Einführung von Wehrpflicht, Verteidigungsausschuss und verfassungsrechtlichem Rahmen der Bundeswehr."],
      1968: ["Notstandsverfassung (Art. 10, 11, 115a–l)", "17. Änderungsgesetz ergänzt Notstandsartikel sowie das Widerstandsrecht in Art. 20 Abs. 4 GG."],
      1990: ["Wiedervereinigung (Präambel, Art. 23, 146)", "Einigungsvertrag ändert Präambel, Art. 146 und Übergangsregelungen."],
      1993: ["Maastricht & Asylkompromiss (Art. 23, 16a)", "Neufassung des Europaartikels (Art. 23) sowie Grundrechtsänderung beim Asylrecht (Art. 16a)."],
      2006: ["Föderalismusreform I (Art. 70–74, 84)", "Bislang größte Neuordnung der Gesetzgebungszuständigkeiten zwischen Bund und Ländern (BGBl. I S. 2034)."],
      2009: ["Schuldenbremse (Art. 109, 115)", "Verfassungsrechtliche Verankerung der strukturellen Verschuldungsgrenze von 0,35 % des BIP."],
      2025: ["Sondervermögen & Verteidigungsausgaben (Art. 109, 115, 143h)", "Grundgesetzänderung vom 22.03.2025 (BGBl. I Nr. 94) mit Ausnahmen für Verteidigung und 500-Mrd.-€-Sondervermögen."],
    };

    let ggRingDom = null;
    const ggArticleByCode = new Map();
    let ggLastLang = "";
    let ggLastNarrow = null;
    let ggClickBound = false;
    let ggLastMilestoneKey = "";
    let ggLastDetailKey = "";

    function initGgRingDom(ring, narrow) {
      if (ggRingDom && ggLastNarrow === narrow) return;
      if (!ggSvg || !ring) return;
      ggLastNarrow = narrow;
      ggLastLang = "";
      ggSvg.setAttribute("viewBox", narrow ? "0 0 480 546" : "0 0 480 500");
      const arts = ring.articles || [];
      const N = arts.length || 201;
      const cx = 240, cy = narrow ? 228 : 236, rIn = narrow ? 88 : 78, rOutMax = 148, rArc = 158;

      let arcs = "";
      [
        [0.01, 0.14],
        [0.16, 0.42],
        [0.44, 0.72],
        [0.74, 0.98],
      ].forEach(([f0, f1]) => {
        const a0 = -Math.PI / 2 + f0 * 2 * Math.PI;
        const a1 = -Math.PI / 2 + f1 * 2 * Math.PI;
        const sx = cx + Math.cos(a0) * rArc, sy = cy + Math.sin(a0) * rArc;
        const ex = cx + Math.cos(a1) * rArc, ey = cy + Math.sin(a1) * rArc;
        arcs += `<path d="M${sx.toFixed(1)},${sy.toFixed(1)} A${rArc},${rArc} 0 0,1 ${ex.toFixed(1)},${ey.toFixed(1)}" fill="none" stroke="var(--rule-strong)" stroke-width="1.2" opacity="0.55" />`;
      });

      let spokes = "";
      let hits = "";
      let leaders = "";
      const meta = [];

      const compactGgInit = isNarrowTouch();
      arts.forEach((a, i) => {
        ggArticleByCode.set(a.code, a);
        const ang = -Math.PI / 2 + (i / N) * 2 * Math.PI;
        const cosA = Math.cos(ang), sinA = Math.sin(ang);
        const lenDef = rIn + (narrow ? 22 : 28) + Math.min(narrow ? 34 : 40, (a.rev_count || 0) * (narrow ? 5 : 6));
        const lenRep = rIn + (narrow ? 16 : 20);
        const x1 = (cx + cosA * rIn).toFixed(1), y1 = (cy + sinA * rIn).toFixed(1);
        const x2Def = (cx + cosA * lenDef).toFixed(1), y2Def = (cy + sinA * lenDef).toFixed(1);
        const x2Rep = (cx + cosA * lenRep).toFixed(1), y2Rep = (cy + sinA * lenRep).toFixed(1);
        spokes += `<line data-gg-spoke="${i}" x1="${x1}" y1="${y1}" x2="${x2Def}" y2="${y2Def}" stroke="var(--abstain)" stroke-width="1.35" opacity="0.82" />`;
        const hx2 = (cx + cosA * (rOutMax + 6)).toFixed(1), hy2 = (cy + sinA * (rOutMax + 6)).toFixed(1);
        const ggInteractiveAttrs = svgInteractiveAttrs({
          interactive: !compactGgInit,
          label: `${a.art} GG`,
          pressed: a.code === ggSel,
        });
        hits += `<g class="gg-spoke-hit" data-gg="${esc(a.code)}"${ggInteractiveAttrs} style="cursor:pointer"><line x1="${x1}" y1="${y1}" x2="${hx2}" y2="${hy2}" stroke="transparent" stroke-width="6" /></g>`;

        if (a.code === "1" || a.code === "20" || a.code === "79" || a.code === "146") {
          let lx = cx + cosA * (rArc + 18);
          let ly = cy + sinA * (rArc + 18);
          let anc = "middle";
          if (a.code === "1") { lx = 278; ly = narrow ? 30 : 34; anc = "start"; }
          else if (a.code === "146") { lx = 202; ly = narrow ? 30 : 34; anc = "end"; }
          else if (a.code === "20") { lx += 10; anc = "start"; }
          else if (a.code === "79") {
            lx = cx + cosA * (rArc + 18) - 8;
            ly = Math.min(narrow ? 420 : 432, cy + sinA * (rArc + 18) + 6);
            anc = "end";
          }
          const txEdge = anc === "start" ? lx - 4 : (anc === "end" ? lx + 4 : lx);
          const tyEdge = ly - 3;
          leaders += `<line x1="${x2Def}" y1="${y2Def}" x2="${txEdge.toFixed(1)}" y2="${tyEdge.toFixed(1)}" stroke="${a.eternity ? "var(--verified)" : "var(--rule-strong)"}" stroke-width="1" />`;
          leaders += `<text x="${lx.toFixed(1)}" y="${ly.toFixed(1)}" text-anchor="${anc}" fill="${a.eternity ? "var(--verified)" : "var(--ink-2)"}" font-size="${narrow ? "13.5" : "10.5"}" font-weight="700" font-family="var(--mono)">${esc(a.art)}</text>`;
        }
        meta.push({ a, x2Def, y2Def, x2Rep, y2Rep, el: null, lastStroke: "var(--abstain)", lastSw: "1.35", lastOp: "0.82", lastRep: false });
      });

      const center = `<circle cx="${cx}" cy="${cy}" r="${rIn - 8}" fill="none" stroke="var(--verified)" stroke-width="1.6" stroke-dasharray="4,3" />` +
        `<circle cx="${cx}" cy="${cy}" r="${rIn}" fill="var(--bg-elev)" stroke="var(--rule)" />` +
        `<text x="${cx}" y="${cy - (narrow ? 28 : 22)}" text-anchor="middle" fill="var(--verified)" font-size="${narrow ? "12.5" : "9.8"}" font-weight="700" font-family="var(--mono)">ART. 79 ABS. 3 GG</text>` +
        `<text id="ggCenterCount" x="${cx}" y="${cy + (narrow ? 3 : 5)}" text-anchor="middle" fill="var(--ink)" font-size="${narrow ? "22" : "21"}" font-weight="700" font-family="var(--serif)"></text>` +
        `<text id="ggCenterNote" x="${cx}" y="${cy + (narrow ? 24 : 23)}" text-anchor="middle" fill="var(--mute)" font-size="${narrow ? "12.5" : "9.8"}" font-family="var(--sans)"></text>` +
        `<text id="ggCenterSel" x="${cx}" y="${cy + (narrow ? 43 : 39)}" text-anchor="middle" fill="var(--open)" font-size="${narrow ? "12.5" : "9.4"}" font-weight="600" font-family="var(--mono)"></text>`;

      const lgSepY = narrow ? 434 : 444;
      let legend = `<line x1="20" y1="${lgSepY}" x2="460" y2="${lgSepY}" stroke="var(--rule)" stroke-width="1" />`;
      const lgCols = ["var(--verified)", "var(--open)", "var(--defect)", "var(--abstain)"];
      lgCols.forEach((col, idx) => {
        if (narrow) {
          const row = Math.floor(idx / 2);
          const ry = 450 + row * 28;
          const rx = idx % 2 === 0 ? 22 : 244;
          legend += `<rect data-gg-lgr="${idx}" x="${rx}" y="${ry}" width="11" height="11" fill="${col}" />`;
          legend += `<text data-gg-lgt="${idx}" x="${rx + 17}" y="${ry + 10}" fill="var(--mute)" font-size="13.5" font-family="var(--sans)"></text>`;
        } else {
          legend += `<rect data-gg-lgr="${idx}" x="20" y="456" width="9" height="9" fill="${col}" />`;
          legend += `<text data-gg-lgt="${idx}" x="33" y="464" fill="var(--mute)" font-size="10" font-family="var(--sans)"></text>`;
        }
      });
      legend += `<text id="ggLegendCap" x="${cx}" y="${narrow ? 528 : 486}" text-anchor="middle" fill="var(--mute)" font-size="${narrow ? "13" : "10"}" font-family="${narrow ? "var(--sans)" : "var(--mono)"}"></text>`;

      ggSvg.innerHTML = center + arcs + spokes + leaders + hits + legend;

      const spokeNodes = ggSvg.querySelectorAll("[data-gg-spoke]");
      const hitNodes = ggSvg.querySelectorAll("[data-gg]");
      for (let i = 0; i < meta.length; i++) {
        meta[i].el = spokeNodes[i];
        meta[i].hitEl = hitNodes[i] || null;
      }

      if (!ggClickBound) {
        ggClickBound = true;
        ggSvg.addEventListener("click", (e) => {
          const hit = e.target.closest("[data-gg]");
          if (!hit) return;
          ggSel = hit.getAttribute("data-gg");
          renderGgRing();
        });
      }
      if (window.NormVmA11y && !isNarrowTouch()) {
        window.NormVmA11y.bindRovingGroup(ggSvg, "[data-gg]", {
          pageStep: 10,
          isSelected: (el) => el.getAttribute("data-gg") === ggSel,
          onActivate: (el) => { ggSel = el.getAttribute("data-gg"); renderGgRing(); },
        });
      }

      ggRingDom = {
        N,
        spokes: meta,
        lastCompact: compactGgInit,
        countEl: ggSvg.querySelector("#ggCenterCount"),
        noteEl: ggSvg.querySelector("#ggCenterNote"),
        selEl: ggSvg.querySelector("#ggCenterSel"),
        lgRects: Array.from(ggSvg.querySelectorAll("[data-gg-lgr]")),
        lgTexts: Array.from(ggSvg.querySelectorAll("[data-gg-lgt]")),
        lgCap: ggSvg.querySelector("#ggLegendCap"),
      };
    }

    function syncGgSpokeRoles() {
      if (!ggRingDom || !ggSvg) return;
      const compact = isNarrowTouch();
      if (compact === ggRingDom.lastCompact) return;
      ggRingDom.lastCompact = compact;
      for (let i = 0; i < ggRingDom.spokes.length; i++) {
        const s = ggRingDom.spokes[i];
        const hitEl = s.hitEl;
        if (!hitEl) continue;
        const isSel = s.a.code === ggSel;
        setSvgInteractiveSemantics(hitEl, !compact, {
          label: `${s.a.art} GG`,
          pressed: isSel,
        });
        s.lastPressed = isSel;
      }
      if (window.NormVmA11y && !compact) {
        window.NormVmA11y.bindRovingGroup(ggSvg, "[data-gg]", {
          pageStep: 10,
          isSelected: (el) => el.getAttribute("data-gg") === ggSel,
          onActivate: (el) => { ggSel = el.getAttribute("data-gg"); renderGgRing(); },
        });
      }
    }

    function renderGgRing() {
      const ring = F?.grundgesetz_ring;
      if (!ggSvg || !ring) return;
      const narrow = isNarrowChart(ggSvg);
      initGgRingDom(ring, narrow);
      if (!ggRingDom) return;
      syncGgSpokeRoles();
      ensureMobileChartPicker(
        ggSvg,
        "ggArticlePicker",
        isDe() ? "Grundgesetz-Artikel auswählen:" : "Select Basic Law article:",
        (ring.articles || []).map((a) => ({
          value: a.code,
          label: `${a.art} GG${a.section ? ` — ${String(a.section).slice(0, 36)}` : ""}`,
        })),
        ggSel,
        (val) => { ggSel = val; renderGgRing(); },
      );

      const { N, spokes, countEl, noteEl, selEl, lgRects, lgTexts, lgCap } = ggRingDom;
      let untouched = 0, amended = 0, repealedShown = 0;

      for (let i = 0; i < spokes.length; i++) {
        const s = spokes[i];
        const a = s.a;
        const modBy = a.mod_years && a.mod_years.some((y) => y <= ggYear);
        const modExact = Boolean(ggPlayTimer) && ((a.mod_years && a.mod_years.includes(ggYear)) || a.first_mod_year === ggYear);
        const isRepealed = a.origin === "repealed" && (!a.first_mod_year || a.first_mod_year <= ggYear);
        const touched = !a.untouched && (a.first_mod_year ? a.first_mod_year <= ggYear : (ggYear >= 1990 && a.rev_count > 0));
        if (isRepealed) repealedShown++;
        else if (touched || modBy) amended++;
        else untouched++;

        const stroke = modExact ? "var(--caution)" : (a.eternity ? "var(--verified)" : (isRepealed ? "var(--defect)" : (touched || modBy ? "var(--open)" : "var(--abstain)")));
        const sw = String(a.code === ggSel ? 3.4 : (modExact ? 2.8 : (a.eternity ? 2.4 : 1.35)));
        const op = (a.eternity || a.code === ggSel || modExact || isRepealed) ? "1" : "0.82";

        if (isRepealed !== s.lastRep) {
          s.el.setAttribute("x2", isRepealed ? s.x2Rep : s.x2Def);
          s.el.setAttribute("y2", isRepealed ? s.y2Rep : s.y2Def);
          s.lastRep = isRepealed;
        }
        if (stroke !== s.lastStroke) {
          s.el.setAttribute("stroke", stroke);
          s.lastStroke = stroke;
        }
        if (sw !== s.lastSw) {
          s.el.setAttribute("stroke-width", sw);
          s.lastSw = sw;
        }
        if (op !== s.lastOp) {
          s.el.setAttribute("opacity", op);
          s.lastOp = op;
        }
        const isSel = a.code === ggSel;
        if (isSel !== s.lastPressed) {
          if (s.hitEl) setSvgInteractivePressed(s.hitEl, isSel);
          s.lastPressed = isSel;
        }
      }

      const selArt = ggArticleByCode.get(ggSel) || (ring.articles && ring.articles[0]);
      const rawSec = selArt ? String(selArt.section || "") : "";
      const secShort = narrow ? (rawSec.length > 9 ? rawSec.slice(0, 9) + "…" : rawSec) : rawSec.slice(0, 26);
      const baseNote = ggYear >= 1976
        ? (isDe() ? (narrow ? `≥ 1976 · ${repealedShown} aufg.` : `XML ≥ 1976 · ${repealedShown} aufgehoben`) : (narrow ? `≥ 1976 · ${repealedShown} rep.` : `XML ≥ 1976 · ${repealedShown} repealed`))
        : (isDe() ? `Stand ${ggYear}` : `As of ${ggYear}`);

      if (countEl) countEl.textContent = `${untouched} / ${N}`;
      if (noteEl) noteEl.textContent = baseNote;
      if (selEl) selEl.textContent = `${selArt ? selArt.art : "Art 1"}: ${secShort}`;

      if (ggLastLang !== currentLang) {
        ggLastLang = currentLang;
        const lgItems = isDe()
          ? [[20, "Art. 79 III"], [118, "Geändert/Neu"], [236, "Aufgehoben"], [342, "Unverändert (XML ≥ 76)"]]
          : [[20, "Art. 79 III"], [118, "Amended/New"], [236, "Repealed"], [332, "Unchanged (XML ≥ 76)"]];
        lgItems.forEach(([lx, lbl], idx) => {
          if (narrow) {
            if (lgTexts[idx]) lgTexts[idx].textContent = lbl;
          } else {
            if (lgRects[idx]) lgRects[idx].setAttribute("x", String(lx));
            if (lgTexts[idx]) {
              lgTexts[idx].setAttribute("x", String(lx + 13));
              lgTexts[idx].textContent = lbl;
            }
          }
        });
        if (lgCap) lgCap.textContent = isDe() ? "Strichlänge = Änderungshäufigkeit je Vorschrift" : "Spoke height = revision count per constitutional provision";
      }

      if (ggYearLbl) ggYearLbl.textContent = String(ggYear);
      if (ggSlider && ggSlider.value !== String(ggYear)) ggSlider.value = String(ggYear);
      syncGgSliderText?.();
      if (ggMiles) {
        const ggBtns = ggMiles.querySelectorAll("[data-ggy]");
        let activeGgBtn = null;
        ggBtns.forEach((b) => {
          const isAct = Number(b.getAttribute("data-ggy")) === ggYear;
          b.classList.toggle("active", isAct);
          if (isAct) activeGgBtn = b;
        });
        window.NORMVM_A11Y?.setPressedGroup(ggBtns, activeGgBtn);
      }
      if (ggMBox && ring.milestones) {
        const ms = [...ring.milestones].reverse().find((m) => m.year <= ggYear) || ring.milestones[0];
        const mKey = `${ms.year}:${currentLang}`;
        if (mKey !== ggLastMilestoneKey) {
          ggLastMilestoneKey = mKey;
          const dePair = isDe() ? GG_MILESTONE_DE[ms.year] : null;
          const mLbl = dePair ? dePair[0] : ms.label;
          const mNote = dePair ? dePair[1] : ms.note;
          ggMBox.innerHTML = `<strong>${ms.year} · ${esc(mLbl)}</strong><br><span class="mute">${esc(mNote)}</span>`;
        }
      }
      if (selArt && ggDetail) {
        const dKey = `${selArt.code}:${currentLang}`;
        if (dKey !== ggLastDetailKey) {
          ggLastDetailKey = dKey;
          const cleanBody = String(selArt.excerpt || "").replace(/([.!?:;])\((\d+)\)/g, "$1 ($2)");
          const trail = cleanBody.length >= 990 ? "…" : "";
          ggDetail.innerHTML = `<strong>${esc(selArt.art)} GG</strong> (${esc(selArt.section)}) · <span class="mono">${selArt.words} ${isDe() ? "Wörter" : "words"}</span><blockquote class="statute-quote">${esc(cleanBody)}${trail}</blockquote>`;
        }
      }
      updateGgPlayBtn();
    }
    let ggMilesReady = false;
    function ensureGgMilestones() {
      if (ggMilesReady || !ggMiles || !F?.grundgesetz_ring?.milestones) return;
      ggMilesReady = true;
      ggMiles.innerHTML = F.grundgesetz_ring.milestones.map((m) => `<button type="button" class="ed-btn ${m.year === 2025 ? "active" : ""}" aria-pressed="${m.year === 2025 ? "true" : "false"}" data-ggy="${m.year}">${m.year}</button>`).join("");
      ggMiles.querySelectorAll("[data-ggy]").forEach((b) => {
        b.addEventListener("click", () => { stopGgPlay(); ggYear = Number(b.getAttribute("data-ggy")); renderGgRing(); });
      });
    }
    const ensureGgMiles = ensureGgMilestones;
    ggSlider?.addEventListener("input", (e) => { stopGgPlay(); ggYear = Number(e.target.value); renderGgRing(); });
    ggPlayBtn?.addEventListener("click", () => {
      if (ggPlayTimer) { stopGgPlay(); renderGgRing(); return; }
      if (prefersReduced()) {
        const ys = (F?.grundgesetz_ring?.milestones || []).map((m) => m.year).concat([2026]);
        const nxt = ys.find((y) => y > ggYear) ?? 1949;
        ggYear = nxt;
        renderGgRing();
        return;
      }
      if (ggYear >= 2026) ggYear = 1949;
      ggPlayTimer = setInterval(() => {
        ggYear++;
        if (ggYear >= 2026) {
          ggYear = 2026;
          stopGgPlay();
        }
        renderGgRing();
      }, 85);
      renderGgRing();
    });

    // Fig 10: Dual-Mode 2.5D Isometric Architectural Legal Jenga Tower
    // Mode A (default): Paragraph-by-Paragraph (§) within 10 Flagship Federal Laws
    // Mode B: Macro Dependency Tower across all 6,153 Federal Statutes
    const jengaCanvas = document.getElementById("jengaCanvas");
    const jengaModeParaBtn = document.getElementById("jengaModePara");
    const jengaModeLawsBtn = document.getElementById("jengaModeLaws");
    const jengaLawPills = document.getElementById("jengaLawPills");
    const jengaLawPresetsWrap = document.getElementById("jengaLawPresetsWrap");
    const jengaPresets = document.getElementById("jengaPresets");
    const jengaSearch = document.getElementById("jengaSearch");
    const jengaResetBtn = document.getElementById("jengaResetBtn");
    const jengaLegendLine = document.getElementById("jengaLegendLine");
    const jengaMetrics = document.getElementById("jengaMetrics");
    const jengaParaExcerpt = document.getElementById("jengaParaExcerpt");
    const jengaCallersLbl = document.getElementById("jengaCallersLbl");
    const jengaTopCallers = document.getElementById("jengaTopCallers");
    if (window.NormVmA11y) {
      window.NormVmA11y.bindLiveReadout(jengaLegendLine);
      window.NormVmA11y.bindLiveReadout(jengaParaExcerpt);
    }

    let paraLaws = [];
    const paraLawBySlug = new Map();
    const paraLawByJurabkLower = new Map();
    let jengaGraphReady = false;
    let revAdj = {};
    let inDegRanked = [];

    let jengaMode = "para";
    let jengaLawSlug = "bgb";
    let jengaParaPos = 0;
    let jengaSelIdx = 0;

    function ensureJengaGraph() {
      if (jengaGraphReady) return;
      ensureCorpusIndexes();
      if (!F?.compact_6153?.edges?.length && !D.paragraph_jenga?.laws?.length) return;
      jengaGraphReady = true;
      paraLaws = Array.isArray(D.paragraph_jenga?.laws) ? D.paragraph_jenga.laws : [];
      paraLawBySlug.clear();
      paraLawByJurabkLower.clear();
      paraLaws.forEach((l) => {
        paraLawBySlug.set(l.slug, l);
        paraLawByJurabkLower.set(String(l.jurabk || "").toLowerCase(), l);
        (l.stones || []).forEach((s) => {
          const el = String(s.enbez || "").toLowerCase();
          s._enbezLower = el;
          s._enbezNorm = el.replace(/^[§\s]+/, "");
          s._searchText = `${el}\0${String(s.titel || "").toLowerCase()}\0${String(s.excerpt || "").toLowerCase()}`;
        });
      });
      jengaMode = paraLaws.length ? "para" : "laws";
      jengaLawSlug = paraLawBySlug.get("bgb")?.slug || paraLaws[0]?.slug || "bgb";
      jengaParaPos = getDefaultParaPos(getActiveParaLaw());
      revAdj = {};
      (F?.compact_6153?.edges || []).forEach(([src, tgt]) => {
        if (!revAdj[tgt]) revAdj[tgt] = [];
        revAdj[tgt].push(src);
      });
      jengaSelIdx = statIdxBySlug.has("bgb") ? statIdxBySlug.get("bgb") : 0;
      // Precompute descending in-degree index list for 54-stone macro statutory tower
      inDegRanked = fullStatRows
        .map((r, i) => ({ i, in_deg: r.in_deg || 0, active_norms: r.active_norms || 0 }))
        .sort((a, b) => b.in_deg - a.in_deg || b.active_norms - a.active_norms)
        .map((x) => x.i);
    }
    const syncJengaIndices = ensureJengaGraph;

    let jengaAnimT = 1.0;
    let jengaIsIntact = false;
    let jengaAnimRaf = 0;
    let jengaHoverSlot = -1;
    let jengaKeyFocused = false;
    let jengaCursor = null;
    let jengaHitPolys = [];
    let jengaLastBlast = { mode: jengaMode, h1: new Set(), h2: new Set() };

    function getActiveParaLaw() {
      return paraLawBySlug.get(jengaLawSlug) || paraLaws[0] || null;
    }

    function computeLawBlast(rootIdx) {
      const h1 = new Set(revAdj[rootIdx] || []);
      h1.delete(rootIdx);
      const h2 = new Set();
      h1.forEach((n1) => {
        (revAdj[n1] || []).forEach((n2) => {
          if (n2 !== rootIdx && !h1.has(n2)) h2.add(n2);
        });
      });
      return { h1, h2 };
    }

    function computeParaBlast(law, pos) {
      const stones = law?.stones || [];
      const st = stones[pos];
      const idxToPos = new Map();
      stones.forEach((s, i) => idxToPos.set(s.idx != null ? s.idx : i, i));
      const h1 = new Set();
      const h2 = new Set();
      if (!st) return { h1, h2 };
      (st.intra_1st || []).forEach((id) => {
        const p = idxToPos.get(id);
        if (p != null && p !== pos) h1.add(p);
      });
      (st.intra_2nd || []).forEach((id) => {
        const p = idxToPos.get(id);
        if (p != null && p !== pos && !h1.has(p)) h2.add(p);
      });
      h1.forEach((p1) => {
        const s1 = stones[p1];
        (s1?.intra_1st || []).forEach((id2) => {
          const p2 = idxToPos.get(id2);
          if (p2 != null && p2 !== pos && !h1.has(p2)) h2.add(p2);
        });
      });
      return { h1, h2 };
    }

    function getDefaultParaPos(law) {
      const stones = law?.stones || [];
      const limit = Math.min(36, stones.length);
      let bestPos = 0;
      let bestTower = 0;
      let bestH1 = 0;
      let bestTotal = -1;
      for (let i = 0; i < limit; i++) {
        const { h1, h2 } = computeParaBlast(law, i);
        const tower = h1.size + h2.size;
        if (tower <= 0) continue;
        const total = (stones[i]?.intra_1st_total || 0) + (stones[i]?.intra_2nd_total || 0);
        if (
          tower > bestTower ||
          (tower === bestTower && h1.size > bestH1) ||
          (tower === bestTower && h1.size === bestH1 && total > bestTotal)
        ) {
          bestPos = i;
          bestTower = tower;
          bestH1 = h1.size;
          bestTotal = total;
        }
      }
      return bestPos;
    }

    function buildTowerSlotsLaws(targetIdx) {
      const top54 = inDegRanked.slice(0, 54);
      if (!top54.includes(targetIdx)) {
        const targetDeg = fullStatRows[targetIdx]?.in_deg || 0;
        let insertPos = top54.findIndex((idx) => (fullStatRows[idx]?.in_deg || 0) <= targetDeg);
        if (insertPos < 0) insertPos = 53;
        top54[insertPos] = targetIdx;
      }
      if (top54.length >= 3) {
        const b0 = top54[0], b2 = top54[2];
        top54[0] = b2;
        top54[2] = b0;
      }
      return top54;
    }

    function buildTowerSlotsPara(law) {
      const n = Math.min(36, (law?.stones || []).length);
      const slots = [];
      for (let i = 0; i < n; i++) slots.push(i);
      if (slots.length >= 3) {
        const b0 = slots[0], b2 = slots[2];
        slots[0] = b2;
        slots[2] = b0;
      }
      return slots;
    }

    function easeOutCubic(x) { const t = Math.max(0, Math.min(1, x)); return 1 - Math.pow(1 - t, 3); }
    function easeOutBack(x) {
      const t = Math.max(0, Math.min(1, x));
      const c1 = 1.70158, c3 = c1 + 1;
      return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2);
    }
    function pointInPoly(px, py, pts) {
      let inside = false;
      for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) {
        const xi = pts[i].x, yi = pts[i].y, xj = pts[j].x, yj = pts[j].y;
        const intersect = ((yi > py) !== (yj > py)) && (px < ((xj - xi) * (py - yi)) / ((yj - yi) || 1e-6) + xi);
        if (intersect) inside = !inside;
      }
      return inside;
    }

    function drawJengaCanvas(h1, h2, measuredWidth) {
      if (!jengaCanvas) return;
      ensureJengaGraph();
      const isPara = jengaMode === "para" && paraLaws.length > 0;
      const curLaw = isPara ? getActiveParaLaw() : null;
      jengaLastBlast = { mode: jengaMode, h1, h2 };

      const isLightbox = Boolean(jengaCanvas.closest("#chartLightboxBody"));
      const rawW = (typeof measuredWidth === "number" && measuredWidth > 0)
        ? measuredWidth
        : jengaCanvas.getBoundingClientRect().width;
      const cssW = Math.max(320, Math.round(rawW || (isLightbox ? 1160 : 1080)));
      const isNarrow = cssW < 720;
      const panelY = isNarrow ? (isLightbox ? 380 : 356) : 22;
      let cssH;
      if (isNarrow) {
        if (isPara && curLaw) {
          const stonesCnt = (curLaw.stones || []).length || 36;
          const rowsG = Math.max(1, Math.ceil(stonesCnt / 6));
          const cellH = 26, gap = 4;
          const gridH = rowsG * cellH + (rowsG - 1) * gap;
          // panelY + 66 (header+subtitle) + 3*35 (bars) + 12 (grid header gap) + 6 (grid top offset) + gridH + 16 (bottom pad)
          cssH = panelY + 189 + gridH + 16;
        } else {
          const totalLaws = fullStatRows.length || 6153;
          const rowsG = Math.ceil(totalLaws / 104);
          const gridH = Math.max(156, Math.ceil(rowsG * 2.8));
          // panelY + 52 (header) + 3*35 (bars) + 12 (grid header gap) + 6 (grid top offset) + gridH + 16 (bottom pad)
          cssH = panelY + 175 + gridH + 16;
        }
      } else {
        cssH = isLightbox ? 640 : 540;
      }
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      jengaCanvas.width = cssW * dpr;
      jengaCanvas.height = cssH * dpr;
      jengaCanvas.style.height = cssH + "px";
      const ctx = jengaCanvas.getContext("2d");
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const isDark = document.documentElement.getAttribute("data-theme") === "dark";
      const bg = getCssVar("--bg-elev");
      const cRule = getCssVar("--rule");
      const cMute = getCssVar("--mute");
      const cInk = getCssVar("--ink");
      const cDef = getCssVar("--defect");
      const cCau = getCssVar("--caution");
      const cOk = getCssVar("--ok") || (isDark ? "#4EA87E" : "#1F6E4A");
      const cOpen = getCssVar("--open") || (isDark ? "#66A3C2" : "#245B7A");
      const cBase = getCssVar("--bg-inset");

      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, cssW, cssH);

      const towerW = isNarrow ? cssW : Math.round(cssW * 0.55);
      const panelX = isNarrow ? 16 : towerW + 18;
      const panelW = isNarrow ? cssW - 32 : cssW - panelX - 18;
      const panelH = isNarrow ? (cssH - panelY - 12) : (cssH - 44);

      if (!isNarrow) {
        ctx.strokeStyle = cRule;
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.moveTo(towerW + 4, 18);
        ctx.lineTo(towerW + 4, cssH - 18);
        ctx.stroke();
      } else {
        ctx.strokeStyle = cRule;
        ctx.beginPath();
        ctx.moveTo(16, panelY - 10);
        ctx.lineTo(cssW - 16, panelY - 10);
        ctx.stroke();
      }

      const towerSlots = isPara ? buildTowerSlotsPara(curLaw) : buildTowerSlotsLaws(jengaSelIdx);
      const numTiers = Math.max(1, Math.ceil(towerSlots.length / 3));

      // Tower isometric projection constants bounded cleanly inside canvas margins
      const cx = isNarrow ? cssW * 0.47 : towerW * 0.45;
      const U = isNarrow
        ? Math.min(isPara ? 34 : 31, (cssW - 56) / 8.8)
        : Math.min(isLightbox ? (isPara ? 50 : 45) : (isPara ? 43 : 39), (towerW - 92) / 8.6);
      const tierH = isNarrow
        ? (isPara ? 15.5 : 10.6)
        : (isLightbox ? (isPara ? 26.5 : 19.5) : (isPara ? 22.5 : 16.5));
      const baseY = isNarrow ? (isLightbox ? 292 : 254) : (isLightbox ? 520 : 436);

      const proj = (u, v, z) => ({
        x: cx + ((u - 1.5) - (v - 1.5)) * U * 0.90,
        y: baseY + ((u - 1.5) + (v - 1.5)) * U * 0.42 - z * tierH,
      });

      // Architectural tower plinth shadow
      ctx.save();
      const s0 = proj(-0.2, -0.2, 0), s1 = proj(3.2, -0.2, 0), s2 = proj(3.2, 3.2, 0), s3 = proj(-0.2, 3.2, 0);
      ctx.beginPath();
      ctx.moveTo(s0.x, s0.y); ctx.lineTo(s1.x, s1.y); ctx.lineTo(s2.x, s2.y); ctx.lineTo(s3.x, s3.y);
      ctx.closePath();
      ctx.fillStyle = isDark ? "rgba(0,0,0,0.34)" : "rgba(26,25,22,0.06)";
      ctx.fill();
      ctx.restore();

      const tGlobal = jengaIsIntact ? 0 : jengaAnimT;
      const pPull = easeOutCubic(Math.min(1, tGlobal / 0.42));

      const pal = isDark
        ? {
            stone: ["#2E2B27", "#24211E", "#1C1A17"],
            pulled: ["#EDE7DC", "#DAD2C4", "#C2B9A9"],
            h1: ["#DF7570", "#BD5450", "#913B38"],
            h2: ["#E2B565", "#C08E3B", "#936A24"],
            stroke: "rgba(255,255,255,0.14)",
            pulledText: "#161513",
            faceText: "#EDE7DC",
            stoneText: "#A69E92",
          }
        : {
            stone: ["#EFEAE0", "#DFD8CA", "#CFC7B6"],
            pulled: ["#2C2A25", "#1C1B18", "#10100E"],
            h1: ["#BD4243", "#9E2A2B", "#7A1D1E"],
            h2: ["#D4A148", "#B3761F", "#8A5812"],
            stroke: "rgba(26,25,22,0.22)",
            pulledText: "#FAF8F3",
            faceText: "#FAF8F3",
            stoneText: "#5C564D",
          };

      const selTarget = isPara ? jengaParaPos : jengaSelIdx;
      const blocks = [];
      for (let slot = 0; slot < towerSlots.length; slot++) {
        const itemIdx = towerSlots[slot];
        const tier = Math.floor(slot / 3);
        const lane = slot % 3;
        const alongU = tier % 2 === 0;
        const g = 0.045;
        const zh = 0.88;
        const u0 = alongU ? g : lane + g;
        const u1 = alongU ? 3.0 - g : lane + 1.0 - g;
        const v0 = alongU ? lane + g : g;
        const v1 = alongU ? lane + 1.0 - g : 3.0 - g;
        const z0 = tier;
        const z1 = tier + zh;

        const isPulled = !jengaIsIntact && itemIdx === selTarget;
        const isH1 = !jengaIsIntact && h1.has(itemIdx);
        const isH2 = !jengaIsIntact && h2.has(itemIdx);
        const isHov = jengaHoverSlot === slot;

        let du = 0, dv = 0, dz = 0, tiltRad = 0;
        if (isPulled) {
          const slide = 2.22 * pPull;
          if (alongU) du += slide; else dv += slide;
          dz += 0.14 * Math.sin(Math.min(1, tGlobal * 2.2) * Math.PI);
        } else if (isH1) {
          const delay = 0.12 + (tier / numTiers) * 0.28;
          const q = easeOutBack(Math.max(0, Math.min(1, (tGlobal - delay) / 0.56)));
          const dir = lane === 0 ? -1 : 1;
          tiltRad = dir * (0.09 + (tier % 3) * 0.045) * q;
          if (alongU) dv += dir * 0.22 * q; else du += dir * 0.22 * q;
          dz -= 0.06 * q;
        } else if (isH2) {
          const delay = 0.24 + (tier / numTiers) * 0.32;
          const q = easeOutCubic(Math.max(0, Math.min(1, (tGlobal - delay) / 0.55)));
          const dir = (tier + lane) % 2 === 0 ? 1 : -1;
          tiltRad = dir * 0.055 * q;
          if (alongU) dv += dir * 0.09 * q; else du += dir * 0.09 * q;
        }
        if (isHov && !isPulled) {
          if (alongU) du += 0.26; else dv += 0.26;
          dz += 0.06;
        }

        const uc = (u0 + u1) * 0.5, vc = (v0 + v1) * 0.5, zc = (z0 + z1) * 0.5;
        const rotV = (u, v, z) => {
          let lu = u - uc, lv = v - vc, lz = (z - zc) * (tierH / U);
          if (tiltRad !== 0) {
            const ct = Math.cos(tiltRad), st = Math.sin(tiltRad);
            if (alongU) {
              const nv = lv * ct - lz * st;
              const nz = lv * st + lz * ct;
              lv = nv; lz = nz;
            } else {
              const nu = lu * ct - lz * st;
              const nz = lu * st + lz * ct;
              lu = nu; lz = nz;
            }
          }
          return proj(uc + lu + du, vc + lv + dv, zc + lz * (U / tierH) + dz);
        };

        const p001 = rotV(u0, v0, z1), p101 = rotV(u1, v0, z1), p111 = rotV(u1, v1, z1), p011 = rotV(u0, v1, z1);
        const p100 = rotV(u1, v0, z0), p110 = rotV(u1, v1, z0), p010 = rotV(u0, v1, z0);

        const paraStone = isPara ? curLaw?.stones[itemIdx] : null;
        const lawRow = !isPara ? fullStatRows[itemIdx] : null;
        const labelText = isPara ? (paraStone?.enbez || `§ ${itemIdx + 1}`) : (lawRow?.jurabk || "");

        blocks.push({
          slot, itemIdx, tier, lane, alongU, isPulled, isH1, isH2, isHov,
          depthKey: tier * 100 + uc + vc + (isPulled ? 12 : 0),
          topPoly: [p001, p101, p111, p011],
          rightPoly: [p101, p111, p110, p100],
          leftPoly: [p011, p111, p110, p010],
          u0, u1, v0, v1, z0, z1,
          center2d: proj(uc + du, vc + dv, zc + dz),
          labelText,
          verified: Boolean(isPara ? paraStone?.verified : false),
        });
      }
      blocks.sort((a, b) => a.depthKey - b.depthKey);

      jengaHitPolys = [];
      blocks.forEach((b) => {
        if (b.isPulled && pPull > 0.05) {
          const sv0 = proj(b.u0, b.v0, b.z1), sv1 = proj(b.u1, b.v0, b.z1), sv2 = proj(b.u1, b.v1, b.z1), sv3 = proj(b.u0, b.v1, b.z1);
          const sv1b = proj(b.u1, b.v0, b.z0), sv2b = proj(b.u1, b.v1, b.z0), sv3b = proj(b.u0, b.v1, b.z0);
          ctx.save();
          ctx.fillStyle = isDark ? "rgba(0,0,0,0.72)" : "rgba(26,25,22,0.34)";
          const rimPolys = [
            [sv0, sv1, sv2, sv3],
            [sv1, sv2, sv2b, sv1b],
            [sv3, sv2, sv2b, sv3b],
          ];
          rimPolys.forEach((poly, idx) => {
            ctx.beginPath();
            ctx.moveTo(poly[0].x, poly[0].y);
            for (let k = 1; k < poly.length; k++) ctx.lineTo(poly[k].x, poly[k].y);
            ctx.closePath();
            ctx.fill();
            if (idx === 0 || idx === 2) {
              ctx.save();
              ctx.setLineDash([3, 2]);
              ctx.strokeStyle = isDark ? "rgba(244,240,234,0.42)" : "rgba(26,25,22,0.42)";
              ctx.lineWidth = 1;
              ctx.stroke();
              ctx.restore();
            }
          });
          ctx.restore();
        }

        const cSet = b.isPulled ? pal.pulled : (b.isH1 ? pal.h1 : (b.isH2 ? pal.h2 : pal.stone));
        const faces = [
          { poly: b.leftPoly, fill: cSet[1] },
          { poly: b.rightPoly, fill: cSet[2] },
          { poly: b.topPoly, fill: cSet[0] },
        ];
        faces.forEach((f) => {
          ctx.beginPath();
          ctx.moveTo(f.poly[0].x, f.poly[0].y);
          for (let k = 1; k < f.poly.length; k++) ctx.lineTo(f.poly[k].x, f.poly[k].y);
          ctx.closePath();
          ctx.fillStyle = f.fill;
          ctx.fill();
          ctx.strokeStyle = b.isHov ? cInk : pal.stroke;
          ctx.lineWidth = b.isHov ? 1.6 : 0.85;
          ctx.stroke();
        });

        const showFaceLabel = b.isPulled || b.isHov || (b.lane === 2 && (isPara || b.tier % 2 === 0)) || b.tier === numTiers - 1;
        if (showFaceLabel) {
          const longFace = b.alongU ? b.leftPoly : b.rightPoly;
          const mx = (longFace[0].x + longFace[2].x) * 0.5;
          const my = (longFace[0].y + longFace[2].y) * 0.5;
          const dx = longFace[1].x - longFace[0].x, dy = longFace[1].y - longFace[0].y;
          const segLen = Math.hypot(dx, dy);
          let ang = Math.atan2(dy, dx);
          if (ang > Math.PI / 2) ang -= Math.PI;
          else if (ang < -Math.PI / 2) ang += Math.PI;
          ctx.save();
          const fontPx = isPara ? (b.isPulled ? 11 : 10) : (b.isPulled ? 10 : 8.5);
          ctx.font = `${b.isPulled ? "700" : "600"} ${fontPx}px ui-monospace, monospace`;
          const lbl = b.labelText.slice(0, isPara ? 11 : 7);
          const lblW = ctx.measureText(lbl).width;
          const dotPad = b.verified ? 11 : 0;
          if (segLen > 24 && lblW + dotPad <= segLen - 10) {
            ctx.translate(mx, my);
            ctx.rotate(ang);
            if (b.verified) {
              ctx.beginPath();
              ctx.arc(-lblW * 0.5 - 5.5, 0.2, 2.8, 0, Math.PI * 2);
              ctx.fillStyle = cOk;
              ctx.fill();
              ctx.strokeStyle = isDark ? "rgba(0,0,0,0.45)" : "rgba(255,255,255,0.72)";
              ctx.lineWidth = 0.8;
              ctx.stroke();
            }
            ctx.fillStyle = b.isPulled ? pal.pulledText : ((b.isH1 || b.isH2) ? pal.faceText : pal.stoneText);
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";
            ctx.fillText(lbl, b.verified ? 4 : 0, 0.5);
          }
          ctx.restore();
        }

        jengaHitPolys.unshift({
          slot: b.slot,
          itemIdx: b.itemIdx,
          polys: [b.topPoly, b.rightPoly, b.leftPoly],
        });
      });

      // Upward curved dependency arcs from hovered stone to visible 1st-order dependent blocks above
      if (jengaHoverSlot >= 0) {
        const hb = blocks.find((b) => b.slot === jengaHoverSlot);
        if (hb) {
          if (jengaKeyFocused) {
            const focusRing = getCssVar("--focus-ring") || cInk;
            const focusHalo = getCssVar("--focus-ring-halo") || (isDark ? "#151412" : "#FAF8F3");
            const strokePoly = (pts, strokeStyle, lineWidth) => {
              if (!pts || !pts.length) return;
              ctx.beginPath();
              ctx.moveTo(pts[0].x, pts[0].y);
              for (let pi = 1; pi < pts.length; pi++) ctx.lineTo(pts[pi].x, pts[pi].y);
              ctx.closePath();
              ctx.strokeStyle = strokeStyle;
              ctx.lineWidth = lineWidth;
              ctx.stroke();
            };
            ctx.save();
            [hb.topPoly, hb.rightPoly, hb.leftPoly].forEach((pl) => {
              strokePoly(pl, focusHalo, 5.0);
              strokePoly(pl, focusRing, 2.6);
            });
            ctx.restore();
          }
          const hovBlast = isPara ? computeParaBlast(curLaw, hb.itemIdx).h1 : new Set(revAdj[hb.itemIdx] || []);
          const deps = blocks.filter((b) => hovBlast.has(b.itemIdx) && b.tier > hb.tier).slice(0, 7);
          ctx.save();
          ctx.strokeStyle = cDef;
          ctx.lineWidth = 1.45;
          ctx.globalAlpha = 0.78;
          deps.forEach((db) => {
            const midX = (hb.center2d.x + db.center2d.x) * 0.5 - 24;
            const midY = Math.min(hb.center2d.y, db.center2d.y) - 14;
            ctx.beginPath();
            ctx.moveTo(hb.center2d.x, hb.center2d.y);
            ctx.quadraticCurveTo(midX, midY, db.center2d.x, db.center2d.y);
            ctx.stroke();
          });
          ctx.restore();
        }
      }

      // Architectural callout pill anchored to bottom-left tower margin with leader line
      const pulledB = blocks.find((b) => b.isPulled);
      if (pulledB && pPull > 0.15) {
        const prefix = isPara && curLaw ? `${curLaw.jurabk} ` : "";
        const tag = `${isDe() ? "GEZOGEN" : "PULLED"}: ${prefix}${pulledB.labelText}`;
        ctx.font = "700 10.5px ui-monospace, monospace";
        const tw = Math.min(towerW - 28, ctx.measureText(tag).width + 14);
        const px = 14;
        const py = isNarrow ? panelY - 28 : cssH - 22;
        ctx.save();
        ctx.strokeStyle = isDark ? "rgba(234,229,219,0.55)" : "rgba(28,27,24,0.45)";
        ctx.lineWidth = 1.1;
        ctx.setLineDash([3, 3]);
        ctx.beginPath();
        ctx.moveTo(px + tw, py - 1);
        ctx.lineTo(pulledB.center2d.x, pulledB.center2d.y);
        ctx.stroke();
        ctx.setLineDash([]);
        ctx.fillStyle = isDark ? "#EAE5DB" : "#1C1B18";
        ctx.beginPath();
        ctx.arc(pulledB.center2d.x, pulledB.center2d.y, 2.5, 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();
        ctx.fillStyle = isDark ? "#EAE5DB" : "#1C1B18";
        ctx.fillRect(px, py - 11, tw, 20);
        ctx.fillStyle = isDark ? "#161513" : "#FAF8F3";
        ctx.fillText(tag, px + 7, py + 2.5, tw - 14);
      }

      // Hover tooltip near upper-left corner of tower stage
      if (jengaHoverSlot >= 0) {
        const hb = blocks.find((b) => b.slot === jengaHoverSlot);
        if (hb) {
          let tip = "";
          if (isPara && curLaw) {
            const hs = curLaw.stones[hb.itemIdx];
            if (hs) {
              const vTag = hs.verified ? " · Lean 4 ✓" : "";
              tip = isDe()
                ? `${curLaw.jurabk} ${hs.enbez} · ${fmtInt(hs.intra_1st_total)} dir. Aufrufer · ${fmtInt(hs.ext_laws_count)} Fremdgesetze${vTag}`
                : `${curLaw.jurabk} ${hs.enbez} · ${fmtInt(hs.intra_1st_total)} direct callers · ${fmtInt(hs.ext_laws_count)} ext. laws${vTag}`;
            }
          } else {
            const hr = fullStatRows[hb.itemIdx];
            if (hr) {
              tip = isDe()
                ? `${hr.jurabk} · ${fmtInt(hr.in_deg)} direkte Aufrufer · Klicken zum Ziehen`
                : `${hr.jurabk} · ${fmtInt(hr.in_deg)} direct callers · Click to pull`;
            }
          }
          if (tip) {
            ctx.font = "600 11px ui-sans-serif, system-ui, sans-serif";
            const tw = Math.min(towerW - 24, ctx.measureText(tip).width + 18);
            ctx.fillStyle = isDark ? "rgba(28,26,23,0.94)" : "rgba(250,248,243,0.95)";
            ctx.strokeStyle = cInk;
            ctx.lineWidth = 1;
            ctx.fillRect(12, 12, tw, 24);
            ctx.strokeRect(12, 12, tw, 24);
            ctx.fillStyle = cInk;
            ctx.fillText(tip, 21, 27.5, tw - 16);
          }
        }
      }

      // Right Panel: Impact Summary + Proportion Bars + Matrix Grid
      const fracAnim = jengaIsIntact ? 0 : easeOutCubic(jengaAnimT);

      if (isPara && curLaw) {
        const stones = curLaw.stones || [];
        const st = stones[jengaParaPos] || stones[0];
        const totalTower = Math.max(1, stones.length);
        const normDenom = Math.max(totalTower, curLaw.active_norms || totalTower);

        ctx.font = "700 10px ui-monospace, monospace";
        ctx.fillStyle = cMute;
        ctx.fillText(
          jengaIsIntact
            ? (isDe() ? `${curLaw.jurabk} INTAKT · §-STEIN ANKLICKEN` : `${curLaw.jurabk} INTACT · CLICK ANY § STONE`)
            : (isDe() ? `${curLaw.jurabk} · INNERGESETZLICHE ABHÄNGIGKEITS-KASKADE` : `${curLaw.jurabk} · INTRA-STATUTE CASCADE RADIUS`),
          panelX, panelY + 8, panelW
        );
        ctx.font = "700 19px Georgia, serif";
        ctx.fillStyle = cInk;
        const vMark = st?.verified ? " · Lean 4 ✓" : "";
        const headStr = jengaIsIntact
          ? `${curLaw.jurabk}: ${fmtInt(curLaw.active_norms)} ${isDe() ? "Normen" : "Norms"}`
          : `${st?.enbez || "§"} ${isDe() ? "gezogen" : "Pulled"}${vMark}`;
        ctx.fillText(headStr, panelX, panelY + 32, panelW);

        let titleExtraH = 0;
        if (st?.titel) {
          ctx.font = "400 12px ui-sans-serif, system-ui, sans-serif";
          ctx.fillStyle = cMute;
          const words = String(st.titel).trim().split(/\s+/);
          const lines = [];
          let curLine = "";
          const clipToFit = (str) => {
            let s = str;
            while (s.length > 1 && ctx.measureText(s + "…").width > panelW) {
              s = s.slice(0, -1).trimEnd();
            }
            return s + "…";
          };
          for (let wi = 0; wi < words.length; wi++) {
            const w = words[wi];
            const cand = curLine ? `${curLine} ${w}` : w;
            if (ctx.measureText(cand).width <= panelW || !curLine) {
              curLine = cand;
            } else {
              lines.push(curLine);
              const rest = words.slice(wi).join(" ");
              lines.push(ctx.measureText(rest).width <= panelW ? rest : clipToFit(rest));
              curLine = "";
              break;
            }
          }
          if (curLine) {
            lines.push(ctx.measureText(curLine).width <= panelW ? curLine : clipToFit(curLine));
          }
          const lineH = 15;
          lines.slice(0, 2).forEach((ln, li) => {
            ctx.fillText(ln, panelX, panelY + 50 + li * lineH);
          });
          if (lines.length > 1) titleExtraH = lineH;
        }

        const pBars = [
          {
            lbl: isDe()
              ? `Direkte §-Aufrufer: ${fmtInt(st?.intra_1st_total || 0)} (${h1.size} im 36-Stein-Turm)`
              : `Direct § Callers: ${fmtInt(st?.intra_1st_total || 0)} (${h1.size} in 36-stone tower)`,
            frac: Math.min(1, (st?.intra_1st_total || 0) / Math.max(12, normDenom * 0.12)),
            col: cDef,
          },
          {
            lbl: isDe()
              ? `Transitive §-Kaskade: ${fmtInt(st?.intra_2nd_total || 0)} (${h2.size} im Turm)`
              : `2nd-Order § Cascade: ${fmtInt(st?.intra_2nd_total || 0)} (${h2.size} in tower)`,
            frac: Math.min(1, (st?.intra_2nd_total || 0) / Math.max(24, normDenom * 0.25)),
            col: cCau,
          },
          {
            lbl: isDe()
              ? `Externe Bundesgesetze (Aufrufer): ${fmtInt(st?.ext_laws_count || 0)}`
              : `External Citing Federal Laws: ${fmtInt(st?.ext_laws_count || 0)}`,
            frac: Math.min(1, (st?.ext_laws_count || 0) / 180),
            col: cOpen,
          },
        ];

        let by = panelY + 66 + titleExtraH;
        pBars.forEach((br) => {
          ctx.font = "600 11px ui-monospace, monospace";
          ctx.fillStyle = cInk;
          ctx.fillText(br.lbl, panelX, by + 10, panelW);
          ctx.fillStyle = cBase;
          ctx.fillRect(panelX, by + 16, panelW, 8);
          const rawW = br.frac * panelW * (jengaIsIntact ? 0 : fracAnim);
          const bw = rawW > 0 ? Math.max(2, rawW) : 0;
          if (bw > 0) {
            ctx.fillStyle = br.col;
            ctx.fillRect(panelX, by + 16, bw, 8);
          }
          by += 35;
        });

        // 6x6 Named Paragraph Grid for the Top-36 Core Norms of the Active Law
        const gTop = by + 12;
        const gH = Math.max(88, panelY + panelH - gTop - 10);
        const cols = 6;
        const rowsG = Math.max(1, Math.ceil(stones.length / cols));
        const gap = 4;
        const cw = (panelW - gap * (cols - 1)) / cols;
        const ch = (gH - gap * (rowsG - 1)) / rowsG;
        const cutoff = jengaIsIntact ? -1 : Math.floor(stones.length * easeOutCubic(Math.min(1, tGlobal / 0.85)));

        ctx.font = "600 10px ui-monospace, monospace";
        ctx.fillStyle = cMute;
        ctx.fillText(
          isDe() ? `${curLaw.jurabk}: Top-${stones.length}-Kernnormen (Kaskadenmatrix)` : `${curLaw.jurabk}: Top-${stones.length} Core Paragraphs (Cascade Matrix)`,
          panelX, gTop - 4, panelW
        );

        for (let i = 0; i < stones.length; i++) {
          const c = i % cols, r = Math.floor(i / cols);
          const gx = panelX + c * (cw + gap);
          const gy = gTop + 6 + r * (ch + gap);
          const sObj = stones[i];
          const active = !jengaIsIntact && i <= cutoff;
          const isMe = active && i === jengaParaPos;
          const isD1 = active && h1.has(i);
          const isD2 = active && h2.has(i);

          ctx.fillStyle = isMe ? cInk : (isD1 ? cDef : (isD2 ? cCau : cBase));
          ctx.fillRect(gx, gy, cw, ch);
          ctx.strokeStyle = isMe ? cInk : cRule;
          ctx.lineWidth = isMe ? 1.4 : 0.7;
          ctx.strokeRect(gx, gy, cw, ch);

          if (sObj.verified) {
            ctx.beginPath();
            ctx.arc(gx + cw - 5.5, gy + 5.5, 2.5, 0, Math.PI * 2);
            ctx.fillStyle = cOk;
            ctx.fill();
          }

          ctx.font = `${isMe ? "700" : "600"} ${cw > 66 ? 10 : 8.5}px ui-monospace, monospace`;
          ctx.fillStyle = (isMe || isD1 || isD2) ? (isDark && isMe ? "#161513" : "#FAF8F3") : cInk;
          ctx.textBaseline = "middle";
          ctx.fillText(String(sObj.enbez || "").slice(0, 9), gx + 5, gy + ch * 0.53, cw - 13);
        }
        ctx.textBaseline = "alphabetic";
      } else {
        const row = fullStatRows[jengaSelIdx] || fullStatRows[0];
        const totalLaws = fullStatRows.length || 6153;
        const totAffected = h1.size + h2.size;
        const intactCnt = Math.max(0, totalLaws - 1 - totAffected);

        ctx.font = "700 10px ui-monospace, monospace";
        ctx.fillStyle = cMute;
        ctx.fillText(
          jengaIsIntact
            ? (isDe() ? "TURM INTAKT · STEIN ANKLICKEN" : "TOWER INTACT · CLICK ANY BLOCK TO PULL")
            : (isDe() ? "EINSTURZ-WIRKUNG (ALLE 6.153 GESETZE)" : "COLLAPSE RIPPLE ACROSS 6,153 LAWS"),
          panelX, panelY + 8, panelW
        );
        ctx.font = "700 19px Georgia, serif";
        ctx.fillStyle = cInk;
        const headStr = jengaIsIntact
          ? (isDe() ? "Alle 54 Kernkodizes im Gleichgewicht" : "All 54 Core Statutes Balanced")
          : `${row.jurabk} ${isDe() ? "gezogen" : "Pulled"} · ${fmtPct((100 * totAffected) / totalLaws, 1)} ${isDe() ? "betroffen" : "Affected"}`;
        ctx.fillText(headStr, panelX, panelY + 32, panelW);

        const bars = [
          { lbl: isDe() ? `Direkte Aufrufer (${fmtInt(h1.size)})` : `1st-Order Callers (${fmtInt(h1.size)})`, cnt: h1.size, col: cDef },
          { lbl: isDe() ? `Transitive Kaskade (${fmtInt(h2.size)})` : `2nd-Order Cascade (${fmtInt(h2.size)})`, cnt: h2.size, col: cCau },
          { lbl: isDe() ? `Unberührt (${fmtInt(intactCnt)})` : `Unaffected (${fmtInt(intactCnt)})`, cnt: intactCnt, col: cMute },
        ];
        let by = panelY + 52;
        bars.forEach((br) => {
          ctx.font = "600 11px ui-monospace, monospace";
          ctx.fillStyle = cInk;
          ctx.fillText(br.lbl, panelX, by + 10, panelW);
          ctx.fillStyle = cBase;
          ctx.fillRect(panelX, by + 16, panelW, 8);
          const rawW = (br.cnt / totalLaws) * panelW * (jengaIsIntact && br.col !== cMute ? 0 : (br.col === cMute && jengaIsIntact ? 1 : fracAnim));
          const bw = (br.cnt > 0 && rawW > 0) ? Math.max(2, rawW) : 0;
          if (bw > 0) {
            ctx.fillStyle = br.col;
            ctx.fillRect(panelX, by + 16, bw, 8);
          }
          by += 35;
        });

        const gTop = by + 12;
        const gH = Math.max(64, panelY + panelH - gTop - 14);
        const cols = 104, rowsG = Math.ceil(totalLaws / cols);
        const cw = panelW / cols, ch = gH / rowsG;
        const cutoff = jengaIsIntact ? 0 : Math.floor(totalLaws * easeOutCubic(Math.min(1, tGlobal / 0.85)));
        ctx.font = "600 10px ui-monospace, monospace";
        ctx.fillStyle = cMute;
        ctx.fillText(isDe() ? "Gesamtbestand: 6.153 Bundesgesetze (Kaskadenwelle)" : "National Corpus: 6,153 Laws Ripple Matrix", panelX, gTop - 2);
        for (let i = 0; i < totalLaws; i++) {
          const c = i % cols, r = Math.floor(i / cols);
          const gx = panelX + c * cw, gy = gTop + 6 + r * ch;
          const active = !jengaIsIntact && i <= cutoff;
          ctx.fillStyle = (active && i === jengaSelIdx) ? cInk : ((active && h1.has(i)) ? cDef : ((active && h2.has(i)) ? cCau : cBase));
          ctx.fillRect(gx, gy, Math.max(1.2, cw - 0.6), Math.max(1.2, ch - 0.6));
        }
      }
    }

    function animateJenga(toIntact) {
      if (jengaAnimRaf) { cancelAnimationFrame(jengaAnimRaf); jengaAnimRaf = 0; }
      jengaIsIntact = toIntact;
      if (prefersReduced()) {
        jengaAnimT = toIntact ? 0.0 : 1.0;
        drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
        return;
      }
      const startT = performance.now();
      const dur = 820;
      const stepFrame = (now) => {
        const p = Math.min(1, (now - startT) / dur);
        jengaAnimT = toIntact ? (1.0 - p) : p;
        drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
        if (p < 1) jengaAnimRaf = requestAnimationFrame(stepFrame);
        else { jengaAnimRaf = 0; jengaAnimT = toIntact ? 0.0 : 1.0; }
      };
      jengaAnimRaf = requestAnimationFrame(stepFrame);
    }

    function syncJengaModeChrome() {
      const isPara = jengaMode === "para" && paraLaws.length > 0;
      if (jengaModeParaBtn) {
        jengaModeParaBtn.classList.toggle("active", isPara);
        window.NORMVM_A11Y?.setPressed(jengaModeParaBtn, isPara);
        jengaModeParaBtn.textContent = isDe()
          ? `§-für-§ im Gesetz (${paraLaws.length} Kerncodes)`
          : `Paragraph-by-Paragraph (${paraLaws.length} Core Laws)`;
      }
      if (jengaModeLawsBtn) {
        jengaModeLawsBtn.classList.toggle("active", !isPara);
        window.NORMVM_A11Y?.setPressed(jengaModeLawsBtn, !isPara);
        jengaModeLawsBtn.textContent = isDe() ? "Alle 6.153 Bundesgesetze" : "All 6,153 Federal Laws";
      }
      if (jengaLawPills) jengaLawPills.hidden = !isPara;
      if (jengaLawPresetsWrap) jengaLawPresetsWrap.hidden = isPara;
      if (jengaParaExcerpt) jengaParaExcerpt.hidden = !isPara;
      if (jengaSearch) {
        jengaSearch.placeholder = isPara
          ? (isDe() ? "§ oder Gesetz (z. B. § 281, BGB)…" : "Find § or law (e.g. § 281, BGB)…")
          : (isDe() ? "Gesetz suchen (z. B. StGB, InsO)…" : "Find statute (e.g. StGB, InsO)…");
      }
    }

    function selectParaStone(lawSlug, stonePos = null, shouldAnimate = false, measuredWidth = null) {
      ensureJengaGraph();
      const law = paraLawBySlug.get(lawSlug) || paraLaws[0];
      if (!law || !law.stones?.length) {
        jengaMode = "laws";
        selectJengaStatute(lawSlug || "bgb", shouldAnimate, measuredWidth);
        return;
      }
      jengaMode = "para";
      jengaLawSlug = law.slug;
      const resolvedPos = stonePos == null ? getDefaultParaPos(law) : stonePos;
      jengaParaPos = Math.max(0, Math.min(law.stones.length - 1, resolvedPos));
      jengaIsIntact = false;
      syncJengaModeChrome();

      const st = law.stones[jengaParaPos];
      const { h1, h2 } = computeParaBlast(law, jengaParaPos);
      jengaLastBlast = { mode: "para", h1, h2 };
      drawJengaFn = (w) => drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2, w);

      if (shouldAnimate && !prefersReduced()) {
        jengaAnimT = 0.05;
        animateJenga(false);
      } else {
        jengaAnimT = 1.0;
        drawJengaCanvas(h1, h2, measuredWidth);
      }

      if (jengaLawPills) {
        jengaLawPills.innerHTML = paraLaws.map((l) =>
          `<button type="button" class="ed-btn ${l.slug === law.slug ? "active" : ""}" aria-pressed="${l.slug === law.slug ? "true" : "false"}" data-jenga-law="${esc(l.slug)}">${esc(l.jurabk)} (${fmtInt(l.active_norms)})</button>`
        ).join("");
        jengaLawPills.querySelectorAll("[data-jenga-law]").forEach((b) => {
          b.addEventListener("click", () => selectParaStone(b.getAttribute("data-jenga-law"), null, true));
        });
      }

      if (jengaLegendLine) {
        jengaLegendLine.textContent = isDe()
          ? `${law.jurabk} ${st.enbez}: ${fmtInt(st.intra_1st_total)} direkte §-Aufrufer (rot) · ${fmtInt(st.intra_2nd_total)} transitive Kaskade (ocker) · ${fmtInt(st.ext_laws_count)} fremde Gesetze · Klicken Sie einen §-Stein an oder nutzen Sie Pfeiltasten + Enter.`
          : `${law.jurabk} ${st.enbez}: ${fmtInt(st.intra_1st_total)} direct § callers (oxblood) · ${fmtInt(st.intra_2nd_total)} transitive cascade (ochre) · ${fmtInt(st.ext_laws_count)} external laws · Click any § stone or use Arrow keys + Enter.`;
      }

      if (jengaMetrics) {
        const verTag = st.verified
          ? (isDe() ? `<span style="color:var(--ok)">Lean 4 ✓ verifiziert</span>` : `<span style="color:var(--ok)">Lean 4 ✓ Verified</span>`)
          : (isDe() ? `Offen (Bounty-Queue)` : `Open (Bounty Queue)`);
        jengaMetrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Ausgewählte Norm" : "Selected Paragraph"}</div><div class="val">${esc(law.jurabk)} ${esc(st.enbez)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Direkte §-Aufrufer" : "Direct § Callers"}</div><div class="val def">${fmtInt(st.intra_1st_total)} <span class="mute" style="font-size:0.78rem">(${h1.size} ${isDe() ? "im Turm" : "in tower"})</span></div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Indirekte Kaskade" : "2nd-Order Cascade"}</div><div class="val">${fmtInt(st.intra_2nd_total)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Fremdgesetze" : "External Laws"}</div><div class="val">${fmtInt(st.ext_laws_count)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Norm-Status" : "Verification"}</div><div class="val">${verTag}</div></div>`;
      }

      if (jengaParaExcerpt) {
        const verPill = st.verified
          ? `<span class="badge-chip ok" style="font-size:0.75rem">${isDe() ? "✓ Lean 4 verifiziert" : "✓ Lean 4 Verified"}</span>`
          : `<span class="badge-chip" style="font-size:0.75rem">${isDe() ? "Offener Kern" : "Open Corpus"}</span>`;
        const extLinks = (st.ext_sample || []).slice(0, 8).map((sl) => {
          const lrIdx = statIdxBySlug.get(String(sl || "").toLowerCase());
          const lr = lrIdx != null ? fullStatRows[lrIdx] : null;
          return `<button type="button" class="ed-btn" style="padding:2px 7px;font-size:0.74rem" data-jext="${esc(sl)}">${esc(lr ? lr.jurabk : sl.toUpperCase())}</button>`;
        }).join(" ");
        const cleanEx = String(st.excerpt || "").replace(/([.!?:;])\((\d+)\)/g, "$1 ($2)");
        const trail = cleanEx.length >= 255 ? "…" : "";
        jengaParaExcerpt.innerHTML = `
          <div style="display:flex;justify-content:space-between;align-items:baseline;flex-wrap:wrap;gap:8px;margin-bottom:6px">
            <div><strong>${esc(law.jurabk)} ${esc(st.enbez)}</strong> · ${esc(st.titel || (isDe() ? law.name_de : law.name_en))}${st.book ? ` <span class="mute mono" style="font-size:0.78rem">· ${esc(st.book)}</span>` : ""}</div>
            ${verPill}
          </div>
          <blockquote class="statute-quote">${esc(cleanEx)}${trail}</blockquote>
          ${extLinks ? `<div class="mute" style="font-size:0.8rem;margin-top:8px;display:flex;flex-wrap:wrap;gap:6px;align-items:center"><span>${isDe() ? "Externe Zitate aus:" : "Externally cited by:"}</span>${extLinks}</div>` : ""}`;
        jengaParaExcerpt.querySelectorAll("[data-jext]").forEach((b) => {
          b.addEventListener("click", () => {
            const targetSlug = b.getAttribute("data-jext");
            if (paraLawBySlug.has(targetSlug)) selectParaStone(targetSlug, null, true);
            else selectJengaStatute(targetSlug, true);
          });
        });
      }

      if (jengaCallersLbl) {
        jengaCallersLbl.textContent = isDe()
          ? `Direkte innergesetzliche Aufrufer von ${law.jurabk} ${st.enbez} im 36-Stein-Turm (klicken zum Ziehen):`
          : `Direct intra-statute callers of ${law.jurabk} ${st.enbez} inside the 36-stone tower (click to pull):`;
      }
      if (jengaTopCallers) {
        const callers = Array.from(h1)
          .sort((a, b) => (law.stones[b]?.intra_1st_total || 0) - (law.stones[a]?.intra_1st_total || 0))
          .slice(0, 12);
        jengaTopCallers.innerHTML = callers.length
          ? callers.map((pos) => `<button type="button" class="ed-btn" data-jpstone="${pos}">${esc(law.stones[pos].enbez)} (${fmtInt(law.stones[pos].intra_1st_total)})</button>`).join("")
          : `<span class="mute" style="font-size:0.84rem">${isDe() ? "Keine innergesetzlichen Aufrufer innerhalb der Top-36-Kernnormen." : "No direct intra-statute callers inside the top-36 core stones."}</span>`;
        jengaTopCallers.querySelectorAll("[data-jpstone]").forEach((b) => {
          b.addEventListener("click", () => selectParaStone(law.slug, Number(b.getAttribute("data-jpstone")), true));
        });
      }
      jengaCursor?.updateFallback();
    }

    function selectJengaStatute(slugOrQuery, shouldAnimate = false, measuredWidth = null) {
      ensureJengaGraph();
      jengaMode = "laws";
      syncJengaModeChrome();
      const q = String(slugOrQuery || "").trim().toLowerCase();
      let idx = statIdxBySlug.has(q) ? statIdxBySlug.get(q) : (statIdxByJurabkLower.has(q) ? statIdxByJurabkLower.get(q) : -1);
      if (idx < 0 && q) idx = fullStatRows.findIndex((r) => r.jurabkLower.includes(q) || r.slugLower.includes(q));
      if (idx < 0) idx = jengaSelIdx;
      jengaSelIdx = idx;
      jengaIsIntact = false;
      const row = fullStatRows[idx];
      const { h1, h2 } = computeLawBlast(idx);
      const totalBroken = h1.size + h2.size;
      const pctNum = (100 * totalBroken) / Math.max(1, fullStatRows.length);
      const pct = fmtPct(pctNum, 1);
      let normsImpacted = row.active_norms;
      h1.forEach((i) => { normsImpacted += fullStatRows[i].active_norms; });
      h2.forEach((i) => { normsImpacted += fullStatRows[i].active_norms; });

      jengaLastBlast = { mode: "laws", h1, h2 };
      drawJengaFn = (w) => drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2, w);
      if (shouldAnimate && !prefersReduced()) {
        jengaAnimT = 0.05;
        animateJenga(false);
      } else {
        jengaAnimT = 1.0;
        drawJengaCanvas(h1, h2, measuredWidth);
      }

      if (jengaLegendLine) {
        jengaLegendLine.textContent = isDe()
          ? `${row.jurabk}: ${fmtInt(h1.size)} direkte Aufrufer (rot) · ${fmtInt(h2.size)} transitive Kaskade (ocker) · ${fmtInt(totalBroken)} gesamt (${pct}) · Klicken Sie einen Stein an oder nutzen Sie Pfeiltasten + Enter.`
          : `${row.jurabk}: ${fmtInt(h1.size)} direct callers (oxblood) · ${fmtInt(h2.size)} transitive cascade (ochre) · ${fmtInt(totalBroken)} total (${pct}) · Click any stone or use Arrow keys + Enter to pull it.`;
      }
      if (jengaPresets) {
        const picks = ["bgb", "gg", "ao_1977", "zpo", "stgb", "hgb", "inso"];
        jengaPresets.innerHTML = picks.map((sl) => {
          const r2Idx = statIdxBySlug.get(sl);
          const r2 = r2Idx != null ? fullStatRows[r2Idx] : null;
          return r2 ? `<button type="button" class="ed-btn ${r2.slug === row.slug ? "active" : ""}" data-jp="${esc(r2.slug)}">${esc(r2.jurabk)} (${fmtInt(r2.in_deg)})</button>` : "";
        }).join("");
        jengaPresets.querySelectorAll("[data-jp]").forEach((b) => {
          b.addEventListener("click", () => selectJengaStatute(b.getAttribute("data-jp"), true));
        });
      }
      if (jengaMetrics) {
        jengaMetrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Ausgewähltes Gesetz" : "Selected Statute"}</div><div class="val">${esc(row.jurabk)} (${esc(row.slug)})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Direkte Aufrufer" : "1st-Order Callers"}</div><div class="val def">${fmtInt(h1.size)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Indirekte Kaskade" : "2nd-Order Cascade"}</div><div class="val">${fmtInt(h2.size)}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Betroffener Korpus" : "Corpus Impact"}</div><div class="val">${fmtInt(totalBroken)} / ${fmtInt(fullStatRows.length)} (${pct})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Normen im Radius" : "Impacted Norms"}</div><div class="val">${fmtInt(normsImpacted)}</div></div>`;
      }
      if (jengaCallersLbl) {
        jengaCallersLbl.textContent = isDe()
          ? `Größte direkt zitierende Gesetze für ${row.jurabk} (Klammern = aktive Normen je Gesetz; Auswahl oben = direkte Aufrufer):`
          : `Largest direct citing statutes of ${row.jurabk} (parentheses = active norms per statute; top buttons = direct callers):`;
      }
      if (jengaTopCallers) {
        const top1 = Array.from(h1).sort((a, b) => fullStatRows[b].active_norms - fullStatRows[a].active_norms).slice(0, 10);
        jengaTopCallers.innerHTML = top1.map((i) => `<button type="button" class="ed-btn" data-jj="${esc(fullStatRows[i].slug)}">${esc(fullStatRows[i].jurabk)} (${fmtInt(fullStatRows[i].active_norms)})</button>`).join("");
        jengaTopCallers.querySelectorAll("[data-jj]").forEach((b) => b.addEventListener("click", () => selectJengaStatute(b.getAttribute("data-jj"), true)));
      }
      jengaCursor?.updateFallback();
    }

    function searchJenga(query) {
      const qRaw = String(query || "").trim();
      if (!qRaw) return;
      const qLower = qRaw.toLowerCase();
      const qNorm = qLower.replace(/^[§\s]+/, "").replace(/\s+/g, " ");
      if (jengaMode === "para" && paraLaws.length) {
        const curLaw = getActiveParaLaw();
        const matchInLaw = (law) => {
          const stones = law?.stones || [];
          let p = stones.findIndex((s) => s._enbezLower === qLower || s._enbezNorm === qNorm);
          if (p >= 0) return p;
          p = stones.findIndex((s) => s._enbezLower.includes(qNorm) || s._searchText.includes(qLower));
          return p;
        };
        const pCur = matchInLaw(curLaw);
        if (pCur >= 0) { selectParaStone(curLaw.slug, pCur, true); return; }
        const lawHit = paraLawBySlug.get(qLower) || paraLawByJurabkLower.get(qLower);
        if (lawHit) { selectParaStone(lawHit.slug, null, true); return; }
        for (const l of paraLaws) {
          const pOther = matchInLaw(l);
          if (pOther >= 0) { selectParaStone(l.slug, pOther, true); return; }
        }
      }
      selectJengaStatute(qRaw, true);
    }

    function renderJengaActive(shouldAnimate = false, measuredWidth = null) {
      ensureJengaGraph();
      if (!fullStatRows.length) return;
      if (jengaMode === "para" && paraLaws.length) selectParaStone(jengaLawSlug, jengaParaPos, shouldAnimate, measuredWidth);
      else selectJengaStatute(fullStatRows[jengaSelIdx]?.slug || "bgb", shouldAnimate, measuredWidth);
    }

    jengaModeParaBtn?.addEventListener("click", () => {
      if (!paraLaws.length) return;
      jengaMode = "para";
      renderJengaActive(true);
    });
    jengaModeLawsBtn?.addEventListener("click", () => {
      jengaMode = "laws";
      renderJengaActive(true);
    });

    if (jengaCanvas) {
      function getOrderedJengaHits() {
        return jengaHitPolys.slice().sort((a, b) => a.slot - b.slot);
      }
      jengaCanvas.addEventListener("mousemove", (e) => {
        const rect = jengaCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left, my = e.clientY - rect.top;
        const hit = jengaHitPolys.find((hp) => hp.polys.some((pl) => pointInPoly(mx, my, pl)));
        const nextSlot = hit ? hit.slot : -1;
        jengaCanvas.style.cursor = nextSlot >= 0 ? "pointer" : "default";
        if (nextSlot !== jengaHoverSlot) {
          jengaKeyFocused = false;
          jengaHoverSlot = nextSlot;
          drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
        }
      });
      jengaCanvas.addEventListener("mouseleave", () => {
        jengaCanvas.style.cursor = "default";
        if (!jengaKeyFocused && jengaHoverSlot !== -1) { jengaHoverSlot = -1; drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2); }
      });
      jengaCanvas.addEventListener("click", (e) => {
        const rect = jengaCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left, my = e.clientY - rect.top;
        const hit = jengaHitPolys.find((hp) => hp.polys.some((pl) => pointInPoly(mx, my, pl)));
        if (!hit) return;
        if (jengaMode === "para" && paraLaws.length) {
          selectParaStone(jengaLawSlug, hit.itemIdx, true);
        } else if (fullStatRows[hit.itemIdx]) {
          selectJengaStatute(fullStatRows[hit.itemIdx].slug, true);
        }
      });
      if (window.NormVmA11y) {
        jengaCursor = window.NormVmA11y.bindCanvasKeyboardCursor(jengaCanvas, {
          rowStep: 3,
          pageStep: 9,
          roleDescription: () => (isDe() ? "Interaktiver Jenga-Abhängigkeitsturm (Pfeiltasten, Bild↑/↓, Pos1/Ende, Enter zum Ziehen)" : "Interactive dependency Jenga tower (Arrow keys, PageUp/PageDown, Home/End, Enter to pull stone)"),
          getCount: () => jengaHitPolys.length,
          onFocusChange: (idx) => {
            const ordered = getOrderedJengaHits();
            const hit = ordered[idx];
            if (!hit) return;
            jengaKeyFocused = true;
            jengaHoverSlot = hit.slot;
            drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
            if (window.NORMVM_A11Y) {
              let msg = "";
              if (jengaMode === "para" && paraLaws.length) {
                const law = getActiveParaLaw();
                const fSt = law?.stones?.[hit.itemIdx];
                if (law && fSt) {
                  msg = isDe()
                    ? `Jenga-Stein ${idx + 1} von ${ordered.length}: ${law.jurabk} ${fSt.enbez} (${fmtInt(fSt.intra_1st_total)} direkte Verweise). Enter zum Ziehen.`
                    : `Jenga stone ${idx + 1} of ${ordered.length}: ${law.jurabk} ${fSt.enbez} (${fmtInt(fSt.intra_1st_total)} direct callers). Press Enter to pull.`;
                }
              } else {
                const fRow = fullStatRows[hit.itemIdx];
                if (fRow) {
                  msg = isDe()
                    ? `Jenga-Stein ${idx + 1} von ${ordered.length}: ${fRow.jurabk}. Enter zum Ziehen.`
                    : `Jenga stone ${idx + 1} of ${ordered.length}: ${fRow.jurabk}. Press Enter to pull.`;
                }
              }
              if (msg) window.NORMVM_A11Y.announcePolite(msg, 180);
            }
          },
          onActivate: (idx) => {
            const ordered = getOrderedJengaHits();
            const hit = ordered[idx];
            if (!hit) return;
            if (jengaMode === "para" && paraLaws.length) {
              selectParaStone(jengaLawSlug, hit.itemIdx, true);
            } else if (fullStatRows[hit.itemIdx]) {
              selectJengaStatute(fullStatRows[hit.itemIdx].slug, true);
            }
          },
          onBlur: () => {
            jengaKeyFocused = false;
            if (jengaHoverSlot !== -1) {
              jengaHoverSlot = -1;
              drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
            }
          },
          getFallbackText: (idx) => {
            const de = isDe();
            const ordered = getOrderedJengaHits();
            const focusedHit = ordered[idx];
            if (jengaMode === "para" && paraLaws.length) {
              const law = getActiveParaLaw();
              const st = law?.stones?.[jengaParaPos];
              const fSt = focusedHit ? law?.stones?.[focusedHit.itemIdx] : null;
              if (de) {
                const pulledSummary = law && st
                  ? `${law.jurabk} ${st.enbez} (${fmtInt(st.intra_1st_total)} direkte Verweise, ${fmtInt(st.intra_2nd_total)} Kaskade 2. Ordnung, ${fmtInt(st.ext_laws_count)} externe Gesetze)`
                  : "Paragraphen-Turm";
                const focusPart = fSt ? ` Fokussierter Stein (${idx + 1}/${ordered.length}): ${law.jurabk} ${fSt.enbez}.` : "";
                return `Gezogen: ${pulledSummary}.${focusPart} Pfeiltasten zur Navigation zwischen den Steinen und Enter zum Ziehen.`;
              }
              const pulledSummary = law && st
                ? `${law.jurabk} ${st.enbez} (${fmtInt(st.intra_1st_total)} direct callers, ${fmtInt(st.intra_2nd_total)} 2nd-order cascade, ${fmtInt(st.ext_laws_count)} external laws)`
                : "Paragraph tower";
              const focusPart = fSt ? ` Focused stone (${idx + 1}/${ordered.length}): ${law.jurabk} ${fSt.enbez}.` : "";
              return `Pulled: ${pulledSummary}.${focusPart} Use Arrow keys to move between stones and Enter to pull.`;
            }
            const row = fullStatRows[jengaSelIdx];
            const fRow = focusedHit ? fullStatRows[focusedHit.itemIdx] : null;
            const blast1 = jengaLastBlast?.h1?.size || 0;
            const blast2 = jengaLastBlast?.h2?.size || 0;
            if (de) {
              const pulledSummary = row
                ? `${row.jurabk} (${fmtInt(blast1)} direkte Verweise, ${fmtInt(blast2)} Kaskade 2. Ordnung)`
                : "Gesetzes-Turm";
              const focusPart = fRow ? ` Fokussierter Stein (${idx + 1}/${ordered.length}): ${fRow.jurabk}.` : "";
              return `Gezogen: ${pulledSummary}.${focusPart} Pfeiltasten zur Navigation zwischen den Steinen und Enter zum Ziehen.`;
            }
            const pulledSummary = row
              ? `${row.jurabk} (${fmtInt(blast1)} direct callers, ${fmtInt(blast2)} 2nd-order cascade)`
              : "Statute tower";
            const focusPart = fRow ? ` Focused stone (${idx + 1}/${ordered.length}): ${fRow.jurabk}.` : "";
            return `Pulled: ${pulledSummary}.${focusPart} Use Arrow keys to move between stones and Enter to pull.`;
          },
        });
      }
    }
    jengaResetBtn?.addEventListener("click", () => animateJenga(true));
    jengaSearch?.addEventListener("keydown", (e) => {
      if (e.key === "Enter") {
        searchJenga(jengaSearch.value);
        if (jengaLegendLine?.textContent) window.NORMVM_A11Y?.announcePolite(jengaLegendLine.textContent, 300);
      }
    });
    window.NORMVM_HASH_HANDLERS.repeal = (slug) => {
      loadChunks([localeChunkName("atlas_core", currentLang), "jenga"]).then(() => {
        syncCoreIndices();
        syncGraphIndices();
        ensureJengaGraph();
        jengaMode = "laws";
        selectJengaStatute(slug, true);
        hydrated.jenga = true;
        hydratedActs.add("corpus");
        (jengaCanvas?.closest(".figure-stage") || document.getElementById("corpus"))?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.inso = () => {
      hydrateDilemmas();
      switchDilTab("insolvency");
      renderLab1();
      document.getElementById("dilemmas")?.scrollIntoView({ behavior: "smooth" });
    };
    window.NORMVM_HASH_HANDLERS.trap = () => {
      hydrateDilemmas();
      switchDilTab("insolvency");
      renderLab1();
      document.getElementById("dilemmas")?.scrollIntoView({ behavior: "smooth" });
    };

    // Fig 11: Ranked Horizontal Lollipop Readability + DNA + Defs + 16 States + Vocabulary
    let corpTab = "read";
    let selReadSlug = "hgb";
    const corpTabsAll = document.querySelectorAll("[data-corp-tab]");
    function switchCorpTab(t) {
      corpTab = t;
      let activeCorpBtn = null;
      corpTabsAll.forEach((b) => {
        const isAct = b.getAttribute("data-corp-tab") === t;
        b.classList.toggle("active", isAct);
        if (isAct) activeCorpBtn = b;
      });
      window.NORMVM_A11Y?.setTabSelected(corpTabsAll, activeCorpBtn);
      ["read", "dna", "defs", "states", "vocab"].forEach((k) => {
        const panel = document.getElementById("corpPanel" + k.charAt(0).toUpperCase() + k.slice(1));
        if (panel) panel.hidden = k !== t;
      });
      if (t === "read" || t === "dna") {
        loadChunk("dna").then(() => {
          syncCoreIndices();
          renderReadabilityLollipop();
          renderDnaStrips();
        });
      } else {
        loadChunk("corpus").then(() => {
          syncCoreIndices();
          if (t === "defs") renderDefsPanel();
          else if (t === "states") renderStatesPanel();
          else if (t === "vocab") renderVocabPanel();
        });
      }
    }
    corpTabsAll.forEach((b) => b.addEventListener("click", () => switchCorpTab(b.getAttribute("data-corp-tab"))));
    if (corpTabsAll.length) {
      window.NORMVM_A11Y?.bindTablist(corpTabsAll[0].closest("[role='tablist']"), corpTabsAll, {
        label: isDe() ? "Ansichten der Korpusanalyse" : "Corpus analysis views",
        onSelect: (b) => switchCorpTab(b.getAttribute("data-corp-tab")),
      });
    }

    const readSvg = document.getElementById("readabilitySvg");
    const readDetail = document.getElementById("readabilityDetail");
    if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(readDetail);
    function renderReadabilityLollipop() {
      if (!readSvg || !F?.dna_barcodes) return;
      const hadReadFocus = readSvg.contains(document.activeElement);
      const codes = ["gg", "bgb", "stgb", "hgb", "inso", "ao_1977", "estg", "sgb_2"];
      const items = codes.map((c) => ({ slug: c, ...F.dna_barcodes[c] })).filter((x) => x.jurabk).sort((a, b) => a.wstf - b.wstf);
      const narrow = isNarrowChart(readSvg);
      const W = narrow ? 360 : 920;
      const padL = narrow ? 12 : 140;
      const padR = narrow ? 12 : 175;
      const rowH = narrow ? 40 : 25.5;
      const topY = narrow ? 44 : 36;
      const H = narrow ? (topY + items.length * rowH + 44) : 290;
      readSvg.setAttribute("viewBox", `0 0 ${W} ${H}`);
      const plotW = W - padL - padR;
      const xMin = 8, xMax = 15;
      const xOf = (w) => padL + ((w - xMin) / (xMax - xMin)) * plotW;

      let svg = "";
      // Subtle readability complexity zones cleanly separated from ticks & median
      const zBot = topY + items.length * rowH - 2;
      svg += `<rect x="${xOf(8).toFixed(1)}" y="${topY - 6}" width="${(xOf(10) - xOf(8)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--verified)" opacity="0.045" />`;
      svg += `<rect x="${xOf(10).toFixed(1)}" y="${topY - 6}" width="${(xOf(12) - xOf(10)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--open)" opacity="0.035" />`;
      svg += `<rect x="${xOf(12).toFixed(1)}" y="${topY - 6}" width="${(xOf(15) - xOf(12)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--defect)" opacity="0.045" />`;
      if (narrow) {
        svg += `<text x="${padL}" y="31" text-anchor="start" fill="var(--verified)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Verständlich (8–10)" : "Plain Prose (8–10)"}</text>`;
        svg += `<text x="${W - padR}" y="31" text-anchor="end" fill="var(--defect)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Hochkomplex (12–15)" : "Complex (12–15)"}</text>`;
      } else {
        svg += `<text x="${xOf(9).toFixed(1)}" y="24" text-anchor="middle" fill="var(--verified)" font-size="10" font-weight="600" font-family="var(--mono)">${isDe() ? "Verständlich (8–10)" : "Plain Prose (8–10)"}</text>`;
        svg += `<text x="${xOf(13.6).toFixed(1)}" y="24" text-anchor="middle" fill="var(--defect)" font-size="10" font-weight="600" font-family="var(--mono)">${isDe() ? "Hochkomplex (12–15)" : "Complex Tax/Comm (12–15)"}</text>`;
      }

      [8, 10, 12, 14].forEach((tick) => {
        const tx = xOf(tick).toFixed(1);
        svg += `<line x1="${tx}" y1="${topY - 6}" x2="${tx}" y2="${zBot}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
        const anc = narrow && tick === 8 ? "start" : "middle";
        svg += `<text x="${tx}" y="${narrow ? (zBot + 17) : 258}" text-anchor="${anc}" fill="var(--mute)" font-size="${narrow ? "10.5" : "11"}" font-family="var(--mono)">WSTF ${tick}</text>`;
      });
      svg += `<text x="${(padL + plotW / 2).toFixed(1)}" y="${narrow ? (zBot + 36) : 280}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-weight="600" font-family="var(--sans)">${isDe() ? "Wiener Sachtextformel (WSTF-Klassenstufe)" : "Wiener Sachtextformel (WSTF Grade Level)"}</text>`;
      const mx = xOf(11.4).toFixed(1);
      svg += `<line x1="${mx}" y1="${topY - 10}" x2="${mx}" y2="${zBot}" stroke="var(--caution)" stroke-dasharray="4,2" />`;
      svg += `<text x="${mx}" y="${narrow ? 14 : 12}" text-anchor="middle" fill="var(--caution)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Korpus-Median (11,4)" : "Corpus Median (11.4)"}</text>`;

      const compactLol = isNarrowTouch();
      items.forEach((it, idx) => {
        const yRow = topY + idx * rowH;
        const y = narrow ? (yRow + 26) : (yRow + 10);
        const cx = xOf(it.wstf).toFixed(1);
        const col = it.wstf >= 13 ? "var(--defect)" : (it.wstf >= 12 ? "var(--caution)" : "var(--verified)");
        const isSel = it.slug === selReadSlug;
        const readSuffix = isDe() ? `WSTF-Index ${it.wstf}` : `WSTF grade ${it.wstf}`;
        const readAria = `${it.jurabk} (${it.year}): WSTF ${it.wstf}, ${fmtInt(it.norm_count)} ${isDe() ? "Normen" : "norms"}`;
        const lolInteractiveAttrs = svgInteractiveAttrs({
          interactive: !compactLol,
          label: readAria,
          pressed: isSel,
        });
        svg += `<g class="lol-row" data-lol-slug="${esc(it.slug)}"${lolInteractiveAttrs} data-a11y-suffix="${esc(readSuffix)}" style="cursor:pointer">`;
        if (narrow) {
          svg += `<rect x="0" y="${yRow}" width="${W}" height="44" fill="transparent" />`;
          svg += `<text x="${padL}" y="${yRow + 12}" text-anchor="start" fill="${isSel ? "var(--ink)" : "var(--ink-2)"}" font-size="11.5" font-weight="${isSel ? "700" : "600"}" font-family="var(--sans)">${esc(it.jurabk)} (${it.year})</text>`;
          svg += `<text x="${W - padR}" y="${yRow + 12}" text-anchor="end" fill="var(--ink-2)" font-size="10.5" font-weight="${isSel ? "700" : "400"}" font-family="var(--mono)">WSTF ${it.wstf} · ${fmtInt(it.norm_count)} ${isDe() ? "Normen" : "norms"}</text>`;
          svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-width="1" />`;
          svg += `<line x1="${padL}" y1="${y}" x2="${cx}" y2="${y}" stroke="${col}" stroke-width="${isSel ? 2.8 : 2}" />`;
          if (isSel) svg += `<circle cx="${cx}" cy="${y}" r="8.5" fill="none" stroke="${col}" stroke-width="1.3" opacity="0.55" />`;
          svg += `<circle cx="${cx}" cy="${y}" r="${isSel ? 6 : 4.8}" fill="${col}" />`;
        } else {
          svg += `<rect x="0" y="${(y - 22).toFixed(1)}" width="${W}" height="44" fill="transparent" />`;
          svg += `<text x="${padL - 12}" y="${y + 4}" text-anchor="end" fill="${isSel ? "var(--ink)" : "var(--ink-2)"}" font-size="12.5" font-weight="${isSel ? "700" : "600"}" font-family="var(--sans)">${esc(it.jurabk)} (${it.year})</text>`;
          svg += `<line x1="${padL}" y1="${y}" x2="${cx}" y2="${y}" stroke="${col}" stroke-width="${isSel ? 2.8 : 2}" />`;
          if (isSel) svg += `<circle cx="${cx}" cy="${y}" r="9.5" fill="none" stroke="${col}" stroke-width="1.3" opacity="0.55" />`;
          svg += `<circle cx="${cx}" cy="${y}" r="${isSel ? 6.5 : 5}" fill="${col}" />`;
          svg += `<text x="${Number(cx) + 12}" y="${y + 4}" text-anchor="start" fill="var(--ink-2)" stroke="var(--bg)" stroke-width="4" stroke-linejoin="round" paint-order="stroke" font-size="11.5" font-weight="${isSel ? "700" : "400"}" font-family="var(--mono)">${it.wstf} · ${fmtInt(it.norm_count)} ${isDe() ? "Normen" : "norms"}</text>`;
        }
        svg += `</g>`;
      });
      readSvg.innerHTML = svg;
      readSvg.querySelectorAll("[data-lol-slug]").forEach((g) => {
        g.addEventListener("click", () => { selReadSlug = g.getAttribute("data-lol-slug"); renderReadabilityLollipop(); });
      });
      if (window.NormVmA11y && !compactLol) {
        window.NormVmA11y.bindRovingGroup(readSvg, "g.lol-row", {
          isSelected: (g) => g.getAttribute("data-lol-slug") === selReadSlug,
          restoreFocus: hadReadFocus,
          onActivate: (g) => { selReadSlug = g.getAttribute("data-lol-slug"); renderReadabilityLollipop(); },
        });
      }
      ensureMobileChartPicker(
        readSvg,
        "readabilityPicker",
        isDe() ? "Gesetz für Lesbarkeitswert auswählen:" : "Inspect statute readability:",
        items.map((it) => ({ value: it.slug, label: `${it.jurabk} (${it.year}) — WSTF ${it.wstf}` })),
        selReadSlug,
        (val) => { selReadSlug = val; renderReadabilityLollipop(); },
      );
      if (readDetail) {
        const hs = F.hardest_sentence || {};
        const selIt = items.find((x) => x.slug === selReadSlug) || items[items.length - 1];
        readDetail.innerHTML = isDe()
          ? `<strong>Ausgewählt — ${esc(selIt.jurabk)} (${selIt.year}):</strong> WSTF <code>${selIt.wstf}</code> über <strong>${fmtInt(selIt.norm_count)}</strong> Normen (Klammerwerte: StGB 9,93 · BGB 10,15 vs. HGB 13,56). Längster Satz im Korpus: <strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${fmtInt(hs.words)} Wörter)</strong>.`
          : `<strong>Selected — ${esc(selIt.jurabk)} (${selIt.year}):</strong> WSTF Grade <code>${selIt.wstf}</code> across <strong>${fmtInt(selIt.norm_count)}</strong> norms (vs. StGB 9.93, BGB 10.15, HGB 13.56). Longest sentence in corpus: <strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${fmtInt(hs.words)} words)</strong>.`;
      }
    }

    function renderDnaStrips() {
      const el = document.getElementById("dnaList");
      const insp = document.getElementById("dnaInspector");
      const hardBox = document.getElementById("hardestSentenceBox");
      if (!el || !F?.dna_barcodes) return;
      if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(insp);
      el.innerHTML = Object.entries(F.dna_barcodes).map(([slug, d]) => {
        const segs = (d.bars || []).map((b, bi) => {
          const sc = b[1];
          const col = sc >= 55 ? "var(--defect)" : (sc >= 38 ? "var(--caution)" : (sc >= 24 ? "var(--open)" : "var(--verified)"));
          const segAria = `${d.jurabk} ${b[0]}: Score ${b[1]}, ${b[2]} ${isDe() ? "Wörter" : "words"}, ${b[4]} ${isDe() ? "Verweise" : "citations"}`;
          return `<div class="dna-seg" data-dslug="${esc(slug)}" data-didx="${bi}" role="button" aria-label="${esc(segAria)}" style="background:${col};opacity:${sc >= 38 ? 0.92 : 0.72}"></div>`;
        }).join("");
        const stripAria = `${d.jurabk} (${d.year}) ${isDe() ? "Normkomplexitäts-Barcode" : "norm complexity barcode"}`;
        return `<div class="dna-row"><div><strong>${esc(d.jurabk)}</strong> <span class="mono mute">${d.year}</span></div><div class="dna-strip" role="group" aria-label="${esc(stripAria)}">${segs}</div><div class="mono mute" style="text-align:right;font-size:0.78rem">avg ${d.avg_score}</div></div>`;
      }).join("");
      if (insp) {
        insp.textContent = isDe()
          ? "Bewegen Sie den Mauszeiger über ein Segment oder nutzen Sie Tab + Pfeiltasten / Bild↑ / Bild↓ für den genauen Paragraphen."
          : "Hover, click, or focus any segment (Arrow / PageUp / PageDown / Home / End keys) to inspect the specific statutory clause.";
      }
      const showDnaSeg = (s) => {
        const b = F.dna_barcodes[s.getAttribute("data-dslug")]?.bars?.[Number(s.getAttribute("data-didx"))];
        if (b && insp) insp.innerHTML = `<strong>${esc(b[0])}</strong> — Score ${b[1]} · ${b[2]} words · ${b[3]} Absätze · ${b[4]} citations<br><span class="mute">${esc(b[5])}</span>`;
      };
      el.querySelectorAll(".dna-seg").forEach((s) => {
        s.addEventListener("mouseenter", () => showDnaSeg(s));
        s.addEventListener("click", () => showDnaSeg(s));
      });
      if (window.NormVmA11y) {
        el.querySelectorAll(".dna-strip").forEach((strip) => {
          window.NormVmA11y.bindRovingGroup(strip, ".dna-seg", {
            activateOnFocus: true,
            pageStep: 10,
            onFocus: showDnaSeg,
            onActivate: showDnaSeg,
          });
        });
      }
      if (hardBox && F.hardest_sentence) {
        const hs = F.hardest_sentence;
        hardBox.innerHTML = `<strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${hs.words} words):</strong><blockquote class="statute-quote">${esc(hs.text)}</blockquote>`;
      }
    }

    let selDef = "Unternehmer";
    function renderDefsPanel() {
      const tabsEl = document.getElementById("defTabs");
      const gridEl = document.getElementById("defCardsGrid");
      if (!tabsEl || !gridEl || !F?.legal_definitions) return;
      const hadFocusInTabs = tabsEl.contains(document.activeElement);
      const keys = Object.keys(F.legal_definitions);
      tabsEl.innerHTML = keys.map((k, idx) => `<button type="button" class="tab-btn ${k === selDef ? "active" : ""}" id="defTab_${idx}" role="tab" aria-selected="${k === selDef ? "true" : "false"}" tabindex="${k === selDef ? "0" : "-1"}" aria-controls="defCardsGrid" data-def="${esc(k)}">${esc(k)} (${F.legal_definitions[k].length})</button>`).join("");
      const defBtns = tabsEl.querySelectorAll("[data-def]");
      const selectDef = (b) => { selDef = b.getAttribute("data-def"); renderDefsPanel(); };
      defBtns.forEach((b) => b.addEventListener("click", () => selectDef(b)));
      window.NORMVM_A11Y?.bindTablist(tabsEl, defBtns, {
        label: isDe() ? "Widersprüchliche Legaldefinitionen" : "Conflicting statutory terms",
        panel: gridEl,
        onSelect: selectDef,
      });
      if (hadFocusInTabs) {
        const activeBtn = Array.from(defBtns).find((b) => b.getAttribute("data-def") === selDef);
        activeBtn?.focus();
      }
      gridEl.innerHTML = (F.legal_definitions[selDef] || []).slice(0, 6).map((x) => `
        <div class="def-card">
          <strong>${esc(x.jurabk)} ${esc(x.enbez)}</strong> <span class="mono mute">(${x.year})</span>
          <p class="mute" style="margin:6px 0 0 0;line-height:1.45">${esc(x.quote)}</p>
        </div>`).join("");
    }

    let laenderMode = "hol";
    function renderStatesPanel() {
      const grid = document.getElementById("laenderGrid");
      const det = document.getElementById("laenderDetail");
      if (!grid || !F?.laender_matrix) return;
      if (window.NormVmA11y) window.NormVmA11y.bindLiveReadout(det);
      const laenderBtns = document.querySelectorAll("[data-laender-mode]");
      let activeLaenderBtn = null;
      laenderBtns.forEach((b) => {
        const isAct = b.getAttribute("data-laender-mode") === laenderMode;
        b.classList.toggle("active", isAct);
        if (isAct) activeLaenderBtn = b;
      });
      window.NORMVM_A11Y?.setPressedGroup(laenderBtns, activeLaenderBtn);
      grid.innerHTML = F.laender_matrix.map((l) => {
        const val = laenderMode === "hol"
          ? `${l.holiday_count} ${isDe() ? "Feiertage" : "holidays"}`
          : `${fmtPct(l.grest_bps / 100, 1)} · ${fmtEurWhole(l.grest_500k_eur)}`;
        const cls = l.fronleichnam || l.buss_bettag ? "land-tile shift" : "land-tile";
        return `<div class="${cls}" data-st="${esc(l.code)}"><strong>${esc(l.name)}</strong><div class="mono mute" style="font-size:0.78rem">${esc(l.code)} · ${esc(val)}</div></div>`;
      }).join("");
      if (det) {
        det.textContent = isDe()
          ? "Abweichungen 2026: Fronleichnam (04.06.2026) verschiebt Fristen nach § 193 BGB in 6 Bundesländern um +1 Tag; die Grunderwerbsteuer spannt sich von 3,5 % (Bayern/Sachsen) bis 6,5 %."
          : "Regional variation 2026: Fronleichnam (2026-06-04) shifts BGB § 193 deadlines +1 day in 6 states while Berlin expires; Real Estate Transfer Tax spans 3.5% (BY/SN) to 6.5%.";
      }
    }
    document.querySelectorAll("[data-laender-mode]").forEach((b) => b.addEventListener("click", () => { laenderMode = b.getAttribute("data-laender-mode"); renderStatesPanel(); }));

    let selPhrase = "Telefax";
    function renderVocabPanel() {
      const grid = document.getElementById("phraseGrid");
      const svg = document.getElementById("phraseTimelineSvg");
      const exOut = document.getElementById("phraseExamples");
      const inp = document.getElementById("phraseSearchInput");
      if (!grid || !F?.phrase_index) return;
      const q = (inp?.value || "").trim().toLowerCase();
      const keys = Object.keys(F.phrase_index).filter((k) => !q || k.toLowerCase().includes(q));
      if (!keys.includes(selPhrase) && keys.length) selPhrase = keys[0];
      grid.innerHTML = keys.map((k) => `<button type="button" class="phrase-tile ${k === selPhrase ? "active" : ""}" aria-pressed="${k === selPhrase ? "true" : "false"}" data-ph="${esc(k)}"><strong>${esc(k)}</strong><div class="mono mute" style="font-size:0.78rem">${fmtInt(F.phrase_index[k].statute_count)} ${isDe() ? "Gesetze" : "statutes"}</div></button>`).join("");
      grid.querySelectorAll("[data-ph]").forEach((b) => b.addEventListener("click", () => { debouncedPhraseSearch.cancel(); selPhrase = b.getAttribute("data-ph"); renderVocabPanel(); }));
      const p = F.phrase_index[selPhrase];
      if (svg && p) {
        const hitsMap = p.decade_hits || {};
        const narrow = isNarrowChart(svg);
        const W = narrow ? 360 : 920;
        const H = narrow ? 215 : 205;
        svg.setAttribute("viewBox", `0 0 ${W} ${H}`);
        let out = "";
        if (narrow) {
          const decs = Object.keys(hitsMap).sort();
          const maxH = Math.max(1, ...decs.map((d) => hitsMap[d] || 0));
          const padL = 10, padR = 10;
          const barW = (W - padL - padR) / Math.max(1, decs.length);
          let lastXLabelRight = -Infinity;
          let lastValRight = -Infinity;
          decs.forEach((d, i) => {
            const v = hitsMap[d] || 0;
            const bh = Math.max(2, (v / maxH) * 140);
            const x = padL + i * barW + barW * 0.15;
            const bw = barW * 0.7;
            const xc = x + bw / 2;
            const y = 174 - bh;
            out += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${bw.toFixed(1)}" height="${bh.toFixed(1)}" fill="var(--open)" opacity="0.82" />`;
            const vStr = String(v);
            const vHalf = (vStr.length * 6.4) * 0.5;
            if (v > 0 && xc - vHalf >= lastValRight + 3) {
              out += `<text x="${xc.toFixed(1)}" y="${Math.max(16, y - 5).toFixed(1)}" text-anchor="middle" fill="var(--ink)" font-size="10.5" font-family="var(--mono)">${vStr}</text>`;
              lastValRight = xc + vHalf;
            }
            const shortDec = /^(19|20)\d{2}/.test(d) ? `'${d.slice(2, 4)}` : (/^\d{4}/.test(d) ? d.slice(0, 4) : d.slice(0, 4));
            const lHalf = (shortDec.length * 6.4) * 0.5;
            if (xc - lHalf >= lastXLabelRight + 5 && xc + lHalf <= W - 4) {
              out += `<text x="${xc.toFixed(1)}" y="196" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">${esc(shortDec)}</text>`;
              lastXLabelRight = xc + lHalf;
            }
          });
        } else {
          const decNums = Object.keys(hitsMap).map((d) => parseInt(d, 10)).filter((n) => Number.isFinite(n));
          const decs = [];
          if (decNums.length) {
            const minDec = Math.min(...decNums);
            const maxDec = Math.max(...decNums);
            for (let yr = minDec; yr <= maxDec; yr += 10) decs.push(`${yr}s`);
          }
          const maxH = Math.max(1, ...decs.map((d) => hitsMap[d] || 0));
          const padL = 62, padR = 24, padT = 22, baseY = 158;
          const plotW = W - padL - padR, plotH = baseY - padT;
          const barW = plotW / Math.max(1, decs.length);
          const bw = Math.min(barW * 0.68, 72);
          const rawTicks = maxH <= 3
            ? Array.from({ length: maxH + 1 }, (_, i) => i)
            : [0, Math.round(maxH / 3), Math.round((2 * maxH) / 3), maxH];
          const yTicks = Array.from(new Set(rawTicks));
          yTicks.forEach((tv) => {
            const ty = baseY - (tv / maxH) * plotH;
            out += `<line x1="${padL}" y1="${ty.toFixed(1)}" x2="${W - padR}" y2="${ty.toFixed(1)}" stroke="var(--rule)" ${tv === 0 ? "" : 'stroke-dasharray="2,3"'} />`;
            out += `<text x="${padL - 8}" y="${(ty + 3.5).toFixed(1)}" text-anchor="end" fill="var(--mute)" font-size="10" font-family="var(--mono)">${tv}</text>`;
          });
          out += `<text x="14" y="${(padT + plotH / 2).toFixed(1)}" text-anchor="middle" fill="var(--mute)" font-size="10" font-weight="600" font-family="var(--sans)" transform="rotate(-90, 14, ${(padT + plotH / 2).toFixed(1)})">${isDe() ? "Normtreffer" : "Statute Hits"}</text>`;
          decs.forEach((d, i) => {
            const v = hitsMap[d] || 0;
            const cx = padL + (i + 0.5) * barW;
            const x = cx - bw / 2;
            if (v > 0) {
              const bh = Math.max(2, (v / maxH) * plotH);
              const y = baseY - bh;
              out += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${bw.toFixed(1)}" height="${bh.toFixed(1)}" fill="var(--open)" opacity="0.82" />`;
              out += `<text x="${cx.toFixed(1)}" y="${Math.max(13, y - 5).toFixed(1)}" text-anchor="middle" fill="var(--ink)" font-size="10" font-family="var(--mono)">${v}</text>`;
            } else {
              out += `<rect x="${x.toFixed(1)}" y="${baseY}" width="${bw.toFixed(1)}" height="0" fill="var(--open)" opacity="0.82" />`;
            }
            const decLbl = isDe() ? d.replace(/^(\d{4})s$/, "$1er") : d;
            out += `<text x="${cx.toFixed(1)}" y="175" text-anchor="middle" fill="var(--mute)" font-size="9.5" font-family="var(--mono)">${esc(decLbl)}</text>`;
          });
          out += `<text x="${(padL + plotW / 2).toFixed(1)}" y="197" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-weight="600" font-family="var(--sans)">${isDe() ? "Ausfertigungsjahrzehnt" : "Enactment Decade"}</text>`;
        }
        svg.innerHTML = out;
      }
      if (exOut && p) {
        exOut.innerHTML = (p.examples || []).slice(0, 4).map((e) => `<div class="inset-note" style="margin-bottom:8px"><strong>${esc(e.jurabk)} ${esc(e.enbez)} (${e.year})</strong> — ${esc(e.snippet)}</div>`).join("");
      }
    }
    const debouncedPhraseSearch = debounce(() => {
      renderVocabPanel();
      const count = document.querySelectorAll("#phraseGrid [data-ph]").length;
      window.NORMVM_A11Y?.announcePolite(
        isDe() ? `${count} Rechtsbegriffe gefunden.` : `${count} statutory phrases shown.`,
        300
      );
    }, 120);
    document.getElementById("phraseSearchInput")?.addEventListener("input", debouncedPhraseSearch);

    window.NORMVM_HASH_HANDLERS.phrase = (term) => {
      loadChunk("corpus").then(() => {
        syncCoreIndices();
        switchCorpTab("vocab");
        const keys = Object.keys(F.phrase_index || {});
        const match = keys.find((k) => k.toLowerCase() === String(term).toLowerCase()) || keys.find((k) => k.toLowerCase().includes(String(term).toLowerCase()));
        if (match) selPhrase = match;
        const inp = document.getElementById("phraseSearchInput");
        if (inp) inp.value = match ? "" : String(term);
        renderVocabPanel();
        hydratedActs.add("corpus");
        (document.getElementById("corpPanelVocab")?.closest(".figure-stage") || document.getElementById("corpus"))?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.def = (term) => {
      loadChunk("corpus").then(() => {
        syncCoreIndices();
        switchCorpTab("defs");
        const keys = Object.keys(F.legal_definitions || {});
        const match = keys.find((k) => k.toLowerCase() === String(term).toLowerCase()) || keys.find((k) => k.toLowerCase().includes(String(term).toLowerCase()));
        if (match) selDef = match;
        renderDefsPanel();
        hydratedActs.add("corpus");
        (document.getElementById("corpPanelDefs")?.closest(".figure-stage") || document.getElementById("corpus"))?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.pr = (prId) => {
      const isErbstg = /erbstg/i.test(String(prId));
      loadChunk(isErbstg ? "cliffs" : "defects").then(() => {
        syncCoreIndices();
        if (isErbstg) {
          cliffTab = "erbstg";
          erbstgVal = 90000000;
          renderCliffSection();
          hydrated.cliffs = true;
          hydratedActs.add("cliffs");
          document.getElementById("cliffs")?.scrollIntoView({ behavior: "smooth" });
        } else {
          renderDefectSummarySvg();
          renderDefectExplorer();
          hydrated.defects = true;
          hydratedActs.add("defects");
          document.getElementById("defects")?.scrollIntoView({ behavior: "smooth" });
        }
      });
    };
    window.NORMVM_HASH_HANDLERS.progress = (tab) => {
      loadChunks([localeChunkName("atlas_core", currentLang), localeChunkName("progress", currentLang), "progress_ui"]).then(() => {
        syncCoreIndices();
        syncGraphIndices();
        if (["domains", "laender", "bounties"].includes(tab)) {
          atlasTab = tab;
        } else if (["verified", "open", "all"].includes(tab)) {
          progTab = tab;
          progPage = 0;
        } else if (tab === "eu") {
          atlasTab = "eu";
          progTab = "eu";
          progPage = 0;
        }
        hydrateProgressAtlas();
        hydrateLedgerAndTapestry();
        document.getElementById("progress")?.scrollIntoView({ behavior: "smooth" });
      });
    };
    window.NORMVM_HASH_HANDLERS.inso = () => {
      hydrateDilemmas();
      switchDilTab("insolvency");
      renderLab1();
      document.getElementById("dilemmas")?.scrollIntoView({ behavior: "smooth" });
    };

    const hydrated = {};
    function markStageHydrated(target) {
      if (!target) return;
      const stages = target.classList?.contains("figure-stage")
        ? [target]
        : Array.from(target.querySelectorAll?.(".figure-stage[data-stage-pending]") || []);
      stages.forEach((stage) => {
        stage.removeAttribute("data-stage-pending");
        stage.querySelectorAll("tbody[aria-busy]").forEach((tb) => tb.removeAttribute("aria-busy"));
        stage.querySelectorAll(".skel-row").forEach((row) => row.remove());
      });
    }
    function hydrateProgressAtlas() {
      if (hydrated.progressAtlas) return Promise.resolve();
      return loadChunks([localeChunkName("atlas_core", currentLang), localeChunkName("progress", currentLang), "progress_ui"]).then(() => {
        if (hydrated.progressAtlas) return;
        hydrated.progressAtlas = true;
        hydratedActs.add("progress");
        refreshSummaryCounters();
        syncCoreIndices();
        applyStaticTranslations();
        renderProgressStackedSvg();
        renderDualProgressCard();
        requestAnimationFrame(() => window.NORMVM_PROGRESS_EXPLORER?.mount(A));
        renderProgressAtlas();
        renderStartHereQueue();
        markStageHydrated(document.querySelector("#progress .figure-stage"));
        initFigureLightboxes(document.getElementById("progress"));
      });
    }
    function hydrateLeaderboard() {
      if (hydrated.leaderboard) return Promise.resolve();
      return loadChunk("leaderboard").then(() => {
        if (hydrated.leaderboard) return;
        hydrated.leaderboard = true;
        hydratedActs.add("progress");
        renderLeaderboard();
        markStageHydrated(document.getElementById("leaderboardStage"));
      });
    }
    function hydrateLedgerAndTapestry() {
      if (hydrated.ledgerTapestry) return Promise.resolve();
      return loadChunks([localeChunkName("atlas_core", currentLang), localeChunkName("progress", currentLang)]).then(() => {
        if (hydrated.ledgerTapestry) return;
        hydrated.ledgerTapestry = true;
        hydratedActs.add("progress");
        syncCoreIndices();
        syncGraphIndices();
        const tapW = tapCanvas ? tapCanvas.getBoundingClientRect().width : 0;
        renderProgressLedger();
        drawTapestry(tapW);
        markStageHydrated(document.getElementById("progressLedgerStage"));
        markStageHydrated(document.getElementById("tapestryCanvas")?.closest(".figure-stage"));
        initFigureLightboxes(document.getElementById("progress"));
      });
    }
    function hydrateDefects() {
      if (hydrated.defects) return Promise.resolve();
      return loadChunk("defects").then(() => {
        if (hydrated.defects) return;
        hydrated.defects = true;
        hydratedActs.add("defects");
        syncCoreIndices();
        renderDefectSummarySvg();
        renderDefectExplorer();
        markStageHydrated(document.getElementById("defects"));
        initFigureLightboxes(document.getElementById("defects"));
      });
    }
    function hydrateCliffs() {
      if (hydrated.cliffs) return Promise.resolve();
      return loadChunk("cliffs").then(() => {
        if (hydrated.cliffs) return;
        hydrated.cliffs = true;
        hydratedActs.add("cliffs");
        syncCoreIndices();
        renderCliffSection();
        markStageHydrated(document.getElementById("cliffs"));
        initFigureLightboxes(document.getElementById("cliffs"));
      });
    }
    function hydrateDilemmas() {
      if (hydrated.dilemmas) return Promise.resolve();
      hydrated.dilemmas = true;
      hydratedActs.add("dilemmas");
      renderLab1();
      renderLab2();
      markStageHydrated(document.getElementById("dilemmas"));
      initFigureLightboxes(document.getElementById("dilemmas"));
      return Promise.resolve();
    }
    function hydrateCorpusCore() {
      if (hydrated.corpusCore) return Promise.resolve();
      return loadChunk("corpus").then(() => {
        if (hydrated.corpusCore) return;
        hydrated.corpusCore = true;
        hydratedActs.add("corpus");
        syncCoreIndices();
        ensureGgMilestones();
        renderEraChart();
        renderGgRing();
        renderDefsPanel();
        renderStatesPanel();
        renderVocabPanel();
        markStageHydrated(document.getElementById("eraChartSvg")?.closest(".figure-stage"));
        markStageHydrated(document.getElementById("ggRingSvg")?.closest(".figure-stage"));
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateJenga() {
      if (hydrated.jenga) return Promise.resolve();
      return loadChunks([localeChunkName("atlas_core", currentLang), "jenga"]).then(() => {
        if (hydrated.jenga) return;
        hydrated.jenga = true;
        hydratedActs.add("corpus");
        syncCoreIndices();
        syncGraphIndices();
        ensureJengaGraph();
        const jengaW = jengaCanvas ? jengaCanvas.getBoundingClientRect().width : 0;
        renderJengaActive(false, jengaW);
        markStageHydrated(document.getElementById("jengaCanvas")?.closest(".figure-stage"));
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateDna() {
      if (hydrated.dna) return Promise.resolve();
      return loadChunk("dna").then(() => {
        if (hydrated.dna) return;
        hydrated.dna = true;
        hydratedActs.add("corpus");
        syncCoreIndices();
        renderReadabilityLollipop();
        renderDnaStrips();
        markStageHydrated(document.getElementById("corpPanelRead")?.closest(".figure-stage"));
        initFigureLightboxes(document.getElementById("corpus"));
      });
    }
    function hydrateContrast() {
      if (hydrated.contrast) return Promise.resolve();
      return loadChunk("contrast").then(() => {
        if (hydrated.contrast) return;
        hydrated.contrast = true;
        hydratedActs.add("architecture");
        syncCoreIndices();
        renderArchitecturalContrast();
        markStageHydrated(document.getElementById("contrastStage"));
        initFigureLightboxes(document.getElementById("architecture"));
      });
    }

    function renderAll() {
      debouncedProgSearch.cancel();
      debouncedDefSearch.cancel();
      debouncedPhraseSearch.cancel();
      applyStaticTranslations();
      initFigureLightboxes(document);
      if (hydrated.dilemmas) {
        renderLab1();
        renderLab2();
      }
      if (hydrated.progressAtlas) {
        renderProgressStackedSvg();
        renderDualProgressCard();
        window.NORMVM_PROGRESS_EXPLORER?.refresh?.(A);
        renderProgressAtlas();
        renderStartHereQueue();
      }
      if (hydrated.leaderboard) renderLeaderboard();
      if (hydrated.ledgerTapestry) {
        renderProgressLedger();
        drawTapestry();
      }
      if (hydrated.defects) {
        renderDefectSummarySvg();
        renderDefectExplorer();
      }
      if (hydrated.cliffs) {
        renderCliffSection();
      }
      if (hydrated.corpusCore) {
        ensureGgMilestones();
        renderEraChart();
        renderGgRing();
        renderDefsPanel();
        renderStatesPanel();
        renderVocabPanel();
      }
      if (hydrated.jenga) {
        renderJengaActive(false);
      }
      if (hydrated.dna) {
        renderReadabilityLollipop();
        renderDnaStrips();
      }
      if (hydrated.contrast) {
        renderArchitecturalContrast();
      }
      hydratedActs.forEach((id) => {
        const el = document.getElementById(id);
        if (el) initFigureLightboxes(el);
      });
    }

    let langSwitchSeq = 0;
    document.querySelectorAll("[data-set-lang]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const nextL = btn.getAttribute("data-set-lang");
        if (nextL !== "en" && nextL !== "de") return;
        if (nextL === currentLang && nextL === desiredLocale) return;
        const seq = ++langSwitchSeq;
        desiredLocale = nextL;
        const basesToSync = new Set(loadedLocaleBases);
        if (hydrated.progressAtlas) {
          basesToSync.add("atlas_core");
          basesToSync.add("progress");
        }
        if (hydrated.ledgerTapestry) {
          basesToSync.add("atlas_core");
          basesToSync.add("progress");
        }
        if (hydrated.jenga) basesToSync.add("atlas_core");
        const needed = Array.from(basesToSync).map((base) => localeChunkName(base, nextL));
        loadChunks(needed).then(() => {
          if (seq !== langSwitchSeq) return;
          basesToSync.forEach((base) => {
            if (activeLocaleByBase[base] !== nextL) restoreLocaleChunk(base, nextL);
          });
          currentLang = nextL;
          try { localStorage.setItem("normvm_lang", currentLang); } catch (_) {}
          atlasIndicesSynced = false;
          coreIndicesSynced = false;
          ensureCorpusIndexes();
          renderAll();
          renderLiveTicker();
        }).catch(() => {});
      });
    });

    // =========================================================================
    // v4 Showcase Suite: Onboarding, Dual-Layer Progress, Start-Here, Leaderboard,
    // Architectural Contrast (D.contrast), and Universal Interactive Lightbox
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
          btn.textContent = isDe() ? (I18N.de.join_copy_btn || "Zeile kopieren") : (I18N.en.join_copy_btn || "Copy Instruction");
        }, 1400);
      });
    }

    function renderDualProgressCard() {
      const el = document.getElementById("dualProgressCard");
      if (!el) return;
      const totStat = Number(F?.totals?.statutes || 6153);
      const totNorms = Number(F?.totals?.active_norms || 102333);
      const bPyr = A?.pyramid?.level_1_bund || {};
      const euPyr = A?.pyramid?.level_0_eu || {};
      const laPyr = A?.pyramid?.level_2_laender || {};
      const vStat = Number(bPyr.statutes_verified ?? F?.progress_ledger?.summary?.verified_statutes ?? D?.verified_core_count ?? 33);
      const provTot = Number(bPyr.norms_proved ?? F?.progress_ledger?.summary?.proved_sections_total ?? 187);
      const formTot = Number(bPyr.norms_formalizable_total ?? F?.progress_ledger?.summary?.formalizable_norms ?? 72792);
      const abstTot = Math.max(0, totNorms - formTot);
      const openStat = Math.max(0, totStat - vStat);
      const formOpen = Math.max(0, formTot - provTot);
      const thmTot = Number(D?.lean?.public_statements || bPyr.lean_public_theorems || F?.progress_ledger?.summary?.lean_public_theorems || 597);
      const euVer = Number(euPyr.verified ?? (F?.progress_ledger?.eu_tracked || []).filter((x) => x.status === "verified").length ?? 6);
      const euTot = Number(euPyr.total ?? (F?.progress_ledger?.eu_tracked || []).length ?? 6);
      const laVer = Number(laPyr.laws_verified ?? 16);
      const laTot = Number(laPyr.states_total ?? 16);

      const verPct = (100 * vStat) / Math.max(1, totStat);
      const verNormPct = (100 * provTot) / Math.max(1, totNorms);
      const formPct = (100 * formTot) / Math.max(1, totNorms);

      el.innerHTML = `
        <div class="layer-card proved">
          <div class="layer-card-head">
            <span class="kicker" style="margin:0">${isDe() ? "Schicht 1 · Maschinell bewiesener Kern" : "Layer 1 · Machine-Checked Core"}</span>
            <span class="layer-pct ver-ink">${esc(fmtPct(verPct, 2))}</span>
          </div>
          <div class="layer-bar-track"><div class="layer-bar-fill proved" style="width:${Math.max(2, Math.min(100, verPct)).toFixed(2)}%"></div></div>
          <div class="layer-sub">
            ${isDe()
              ? `<strong>${vStat} / ${fmtInt(totStat)} Bundesgesetze</strong> · ${provTot} Normen (${esc(fmtPct(verNormPct, 2))} aller Normen) · ${thmTot} Lean-4-Theoreme · ${euVer}/${euTot} EU · ${laVer}/${laTot} Länder`
              : `<strong>${vStat} / ${fmtInt(totStat)} Bund laws</strong> · ${provTot} provisions (${esc(fmtPct(verNormPct, 2))} of active norms) · ${thmTot} Lean 4 theorems · ${euVer}/${euTot} EU · ${laVer}/${laTot} states`}
          </div>
        </div>
        <div class="layer-card frontier">
          <div class="layer-card-head">
            <span class="kicker" style="margin:0">${isDe() ? "Schicht 2 · Formalisierbarer Horizont" : "Layer 2 · Formalizable Frontier"}</span>
            <span class="layer-pct opn-ink">${esc(fmtPct(formPct, 2))}</span>
          </div>
          <div class="layer-bar-track"><div class="layer-bar-fill frontier" style="width:${formPct.toFixed(2)}%"></div></div>
          <div class="layer-sub">
            ${isDe()
              ? `<strong>${fmtInt(formTot)} / ${fmtInt(totNorms)} aktive Normen</strong> prinzipiell formalisierbar (${fmtInt(formOpen)} noch offen in ${fmtInt(openStat)} Gesetzen); ${fmtInt(abstTot)} Wertungsnormen bewusst ausgeklammert.`
              : `<strong>${fmtInt(formTot)} / ${fmtInt(totNorms)} active norms</strong> modelable in principle (${fmtInt(formOpen)} open across ${fmtInt(openStat)} laws); ${fmtInt(abstTot)} judgment clauses explicitly abstained.`}
          </div>
        </div>`;
    }

    function renderStartHereQueue() {
      const wrap = document.getElementById("startHereWrap");
      if (!wrap) return;
      const rawItems = (A?.bounties?.items || []).filter((x) => (x.claim_status || "open") === "open");
      if (!rawItems.length) { wrap.innerHTML = ""; return; }
      const ranked = rawItems.slice().sort((a, b) => {
        const ga = a.good_first_agent_task ? 1 : 0;
        const gb = b.good_first_agent_task ? 1 : 0;
        if (ga !== gb) return gb - ga;
        return Number(b.citation_in_degree || 0) - Number(a.citation_in_degree || 0);
      });
      const top4 = ranked.slice(0, 4);
      wrap.innerHTML = `
        <details class="start-here-details" id="startHereDetails"${startHereOpen ? " open" : ""}>
          <summary class="start-here-summary">
            <span class="start-here-summary-left">
              <span class="start-here-chevron" aria-hidden="true">▸</span>
              <strong class="serif" style="font-size:1.0rem">${isDe() ? "Direkt starten · Top-4 offene Aufgaben" : "Start Here · Top 4 Open Agent Tasks"}</strong>
            </span>
            <span class="mono mute" style="font-size:0.76rem">${isDe() ? `4 von ${rawItems.length} offen · aufklappen` : `4 of ${rawItems.length} open · expand`}</span>
          </summary>
          <div class="start-here-body">
            <div class="start-here-head">
              <span class="mute" style="font-size:0.82rem">${isDe() ? "Isolierte Einstiegs-Bounties mit festem XML-Hash und eigenem Cluster-Ordner." : "Isolated starter bounties pinned to XML hashes with dedicated cluster folders."}</span>
              <a class="mono mute" style="font-size:0.78rem" href="${isDe() ? "../queue.json" : "queue.json"}" target="_blank" rel="noopener noreferrer">${isDe() ? `Alle ${rawItems.length} Aufgaben (queue.json) →` : `All ${rawItems.length} Tasks (queue.json) →`}</a>
            </div>
            <div class="start-here-grid">
              ${top4.map((b) => {
                const bid = b.bounty_id;
                const agentUrl = `https://khaliloukarl.github.io/normvm/b/${bid}/agent.txt`;
                const promptLine = isDe() ? `Lies ${agentUrl} und führe die Schritte aus.` : `Read ${agentUrl} and follow it.`;
                const relBrief = isDe() ? `../b/${bid}/agent.txt` : `b/${bid}/agent.txt`;
                return `<div class="start-card">
                  <div>
                    <div class="start-card-meta">
                      <span class="verdict-pill ${b.good_first_agent_task ? "emerald" : "open"}">${b.good_first_agent_task ? (isDe() ? "Einstieg" : "Good First") : (isDe() ? "Offen" : "Open")}</span>
                      <span class="mute">${fmtInt(b.active_norms_count || 0)} ${isDe() ? "Normen" : "norms"}</span>
                    </div>
                    <div class="start-card-title" style="margin-top:6px">${esc(formatBountyLabel(b.jurabk, pickLocaleField(b, "sinneinheit")))}</div>
                    <div class="start-card-sub mono" style="margin-top:4px">${esc(b.target_dir)}</div>
                  </div>
                  <div class="start-card-meta" style="margin-top:6px">
                    <button type="button" class="ed-btn" data-start-copy="${esc(promptLine)}" style="padding:4px 9px;font-size:0.75rem">${isDe() ? "Auftrag kopieren" : "Copy Prompt"}</button>
                    <a href="${esc(relBrief)}" target="_blank" rel="noopener noreferrer" style="color:var(--ink)">agent.txt ↗</a>
                  </div>
                </div>`;
              }).join("")}
            </div>
          </div>
        </details>`;
      wrap.querySelector("#startHereDetails")?.addEventListener("toggle", (ev) => {
        startHereOpen = Boolean(ev.currentTarget.open);
      });
      wrap.querySelectorAll("[data-start-copy]").forEach((btn) => {
        btn.addEventListener("click", () => {
          const txt = btn.getAttribute("data-start-copy") || "";
          if (navigator.clipboard && navigator.clipboard.writeText && txt) navigator.clipboard.writeText(txt).catch(() => {});
          const prev = btn.textContent;
          btn.textContent = isDe() ? "Kopiert ✓" : "Copied ✓";
          setTimeout(() => { btn.textContent = prev; }, 1400);
        });
      });
    }

    function renderLeaderboard() {
      const lb = window.NORMVM_LEADERBOARD;
      const rub = document.getElementById("leaderboardRubric");
      const head = document.getElementById("leaderboardHead");
      const body = document.getElementById("leaderboardBody");
      const foot = document.getElementById("leaderboardFootNote");
      if (!lb || !rub || !head || !body) return;
      const r = lb.rubric || {};
      rub.innerHTML = isDe()
        ? `<span class="lb-rubric-pill">+${r.verified_block_pts ?? 100} Pkt. Verifizierter Normblock</span>
           <span class="lb-rubric-pill">+${r.bridge_pts ?? 50} Pkt. Verweisbrücke</span>
           <span class="lb-rubric-pill">+${r.seat_check_pts ?? 25} Pkt. Parteispiegelung</span>
           <span class="lb-rubric-pill">+${r.lean_theorem_pts ?? 1} Pkt. Lean-4-Theorem</span>
           <span class="lb-rubric-pill zero">PR-Anzahl = ${r.pr_count_pts ?? 0} Pkt.</span>`
        : `<span class="lb-rubric-pill">+${r.verified_block_pts ?? 100} pts Verified Block</span>
           <span class="lb-rubric-pill">+${r.bridge_pts ?? 50} pts Bridge</span>
           <span class="lb-rubric-pill">+${r.seat_check_pts ?? 25} pts Seat Mirror Check</span>
           <span class="lb-rubric-pill">+${r.lean_theorem_pts ?? 1} pt Lean 4 Theorem</span>
           <span class="lb-rubric-pill zero">PR Count = ${r.pr_count_pts ?? 0} pts</span>`;
      head.innerHTML = isDe()
        ? `<tr><th>#</th><th>Mitwirkende</th><th>Schwerpunkt</th><th class="num">Blöcke</th><th class="num">Brücken</th><th class="num">Sitze</th><th class="num">Theoreme</th><th class="num">Punkte</th></tr>`
        : `<tr><th>#</th><th>Contributor</th><th>Scope</th><th class="num">Blocks</th><th class="num">Bridges</th><th class="num">Seats</th><th class="num">Theorems</th><th class="num">Score</th></tr>`;
      body.innerHTML = (lb.entries || []).map((e) => `
        <tr>
          <td class="mono">${e.rank}</td>
          <td class="mono"><strong>${esc(e.handle)}</strong></td>
          <td>${esc(isDe() ? e.role_de : e.role_en)}</td>
          <td class="num mono">${fmtInt(e.verified_blocks)}</td>
          <td class="num mono">${fmtInt(e.bridges)}</td>
          <td class="num mono">${fmtInt(e.seat_checks)}</td>
          <td class="num mono">${fmtInt(e.lean_theorems)}</td>
          <td class="num mono ver-ink"><strong>${fmtInt(e.score)}</strong></td>
        </tr>`).join("");
      if (foot) {
        foot.textContent = isDe()
          ? `Offene Aufgaben aktuell: ${lb.open_bounties_count ?? 25} · Externe Mitwirkende: ${lb.external_contributors_count ?? 0} · Jede Punktzahl entstammt unmittelbar geprüften Dateien im Repository.`
          : `Open queue tasks: ${lb.open_bounties_count ?? 25} · External contributors merged so far: ${lb.external_contributors_count ?? 0} · Scores recompute strictly from repository verification manifests.`;
      }
    }

    function summarizeContrastLead(text) {
      const raw = String(text || "").trim();
      if (!raw) return "";
      const colonIdx = raw.indexOf(": ");
      const hadColon = colonIdx > 24;
      let lead = hadColon ? raw.slice(0, colonIdx) : raw;
      if (lead.length > 165) {
        lead = lead.replace(/\s*\([^()]*\)/g, "").replace(/\s+,/g, ",").replace(/\s{2,}/g, " ").trim();
      }
      if (lead.length > 225) {
        const cut = lead.lastIndexOf(" ", 220);
        lead = lead.slice(0, cut > 80 ? cut : 220).replace(/[,;:\-–—]+$/, "").trim() + "…";
      } else if (hadColon && lead.length < 95) {
        lead += ":";
      } else if (!/[.!?…:]$/.test(lead)) {
        lead += ".";
      }
      return lead;
    }

    function renderArchitecturalContrast() {
      const cAll = D?.contrast;
      const c = cAll ? (cAll[isDe() ? "de" : "en"] || cAll.en) : null;
      const titleEl = document.getElementById("contrastTitle");
      const leadEl = document.getElementById("contrastLead");
      const headEl = document.getElementById("contrastHead");
      const bodyEl = document.getElementById("contrastBody");
      const credEl = document.getElementById("contrastCredit");
      if (!c || !headEl || !bodyEl) return;
      if (titleEl && c.title) titleEl.textContent = c.title;
      if (leadEl && c.lead) leadEl.textContent = c.lead;
      headEl.innerHTML = isDe()
        ? `<tr><th>Entwurfsachse</th><th>Satzweise Übersetzung &amp; reine Arithmetik</th><th>NormVM (Kontrolliertes bitemporales Modell)</th></tr>`
        : `<tr><th>Design Axis</th><th>Clause-by-Clause Translation &amp; Arithmetic-Only Pipelines</th><th>NormVM (Controlled Bitemporal Model)</th></tr>`;
      bodyEl.innerHTML = (c.axes || []).map((ax) => {
        const leadSummary = summarizeContrastLead(ax.normvm_approach);
        const receipts = String(ax.verifiable_receipt || "")
          .split(/\s*·\s*/)
          .map((p) => p.trim())
          .filter(Boolean);
        const toggleLabel = isDe()
          ? (receipts.length ? `Vollständige Details & ${receipts.length} Nachweise` : "Vollständige Details")
          : (receipts.length ? `Full breakdown & ${receipts.length} receipts` : "Full breakdown");
        return `
        <tr>
          <td class="contrast-axis-cell">${esc(ax.axis)}</td>
          <td class="contrast-paradigm-cell">${esc(ax.paradigm_text_calc)}</td>
          <td class="contrast-normvm-cell">
            <div class="contrast-lead-text">${esc(leadSummary)}</div>
            <details class="contrast-details">
              <summary class="contrast-summary">${esc(toggleLabel)}</summary>
              <div class="contrast-details-body">
                <p class="contrast-full-prose">${esc(ax.normvm_approach)}</p>
                ${receipts.length ? `<div class="receipt-pill-list">${receipts.map((r) => `<span class="receipt-pill">${esc(r)}</span>`).join("")}</div>` : ""}
              </div>
            </details>
          </td>
        </tr>`;
      }).join("");
      if (credEl && c.credit_note) credEl.textContent = c.credit_note;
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
        if (stage.hasAttribute("data-no-lightbox") || stage.closest("#leaderboardStage") || stage.closest("#progressLedgerStage")) return;
        const btn = stage.querySelector(".fig-max-btn");
        if (!btn) return;
        if (!btn.dataset.lbBound) {
          btn.dataset.lbBound = "1";
          btn.addEventListener("click", () => {
            if (activeLightboxRestore && activeLightboxRestore.stage === stage) closeChartLightbox();
            else openChartLightbox(stage, btn);
          });
        }
        const isOpen = activeLightboxRestore && activeLightboxRestore.stage === stage;
        const nextLabel = isOpen
          ? (isDe() ? "✕ Verkleinern" : "✕ Exit Fullscreen")
          : (isDe() ? "⤢ Vollbild" : "⤢ Maximize");
        if (btn.textContent !== nextLabel) btn.textContent = nextLabel;
      });
      bindLightboxGlobals();
    }

    // Per-Act renderers with batched layout reads before DOM writes
    function renderActProgress() {
      const actEl = document.getElementById("progress");
      const tapW = tapCanvas ? tapCanvas.getBoundingClientRect().width : 0;
      ensureCorpusIndexes();
      renderDualProgressCard();
      renderProgressStackedSvg();
      renderProgressAtlas();
      renderStartHereQueue();
      renderLeaderboard();
      renderProgressLedger();
      drawTapestry(tapW);
      if (actEl) initFigureLightboxes(actEl);
    }

    function renderActDefects() {
      const actEl = document.getElementById("defects");
      renderDefectSummarySvg();
      renderDefectExplorer();
      if (actEl) initFigureLightboxes(actEl);
    }

    function renderActCliffs() {
      const actEl = document.getElementById("cliffs");
      renderCliffSection();
      if (actEl) initFigureLightboxes(actEl);
    }

    function renderActDilemmas() {
      const actEl = document.getElementById("dilemmas");
      renderLab1();
      renderLab2();
      if (actEl) initFigureLightboxes(actEl);
    }

    function renderActCorpus() {
      const actEl = document.getElementById("corpus");
      const jengaW = jengaCanvas ? jengaCanvas.getBoundingClientRect().width : 0;
      ensureGgMilestones();
      ensureJengaGraph();
      renderEraChart();
      renderGgRing();
      renderJengaActive(false, jengaW);
      renderReadabilityLollipop();
      renderDnaStrips();
      renderDefsPanel();
      renderStatesPanel();
      renderVocabPanel();
      if (actEl) initFigureLightboxes(actEl);
    }

    function renderActArchitecture() {
      const actEl = document.getElementById("architecture");
      renderArchitecturalContrast();
      if (actEl) initFigureLightboxes(actEl);
    }

    const ACT_IDS = ["progress", "defects", "cliffs", "dilemmas", "corpus", "architecture"];
    const ACT_RENDERERS = {
      progress: renderActProgress,
      defects: renderActDefects,
      cliffs: renderActCliffs,
      dilemmas: renderActDilemmas,
      corpus: renderActCorpus,
      architecture: renderActArchitecture,
    };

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
      if (hydratedActs.has(actId)) return Promise.resolve();
      const fn = ACT_RENDERERS[actId];
      if (!fn) return Promise.resolve();
      hydratedActs.add(actId);
      fn();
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
      if (ACT_RENDERERS[targetId]) return targetId;
      const el = document.getElementById(targetId);
      const art = el ? el.closest("article.chapter[id]") : null;
      return art && ACT_RENDERERS[art.id] ? art.id : null;
    }

    function renderV4Components() {
      bindHeroJoinCopy();
      bindLightboxGlobals();
      if (hydrated.progressAtlas) {
        renderDualProgressCard();
        renderStartHereQueue();
      }
      if (hydrated.leaderboard) renderLeaderboard();
      if (hydrated.contrast) renderArchitecturalContrast();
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

    // Wire IntersectionObserver on below-the-fold stages (600px vertical prefetch margin, preserving per-article chunk isolation)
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
      const pendingTargets = new Set();
      let activeIo = null;
      const createStageObserver = (margin) => new IntersectionObserver((entries) => {
        entries.forEach((entry) => {
          if (!entry.isIntersecting) return;
          if (!userScrolled && window.scrollY === 0 && entry.boundingClientRect.top >= window.innerHeight) {
            deferredColdTargets.add(entry.target);
            activeIo?.unobserve(entry.target);
            return;
          }
          const fn = obsMap.get(entry.target);
          pendingTargets.delete(entry.target);
          deferredColdTargets.delete(entry.target);
          activeIo?.unobserve(entry.target);
          if (fn) fn();
        });
      }, { rootMargin: margin });

      activeIo = createStageObserver("600px 0px");
      stageHydrators.forEach(([el, fn]) => {
        obsMap.set(el, fn);
        pendingTargets.add(el);
        activeIo.observe(el);
      });
      const onFirstScroll = () => {
        if (window.scrollY > 0) {
          userScrolled = true;
          window.removeEventListener("scroll", onFirstScroll);
          activeIo.disconnect();
          activeIo = createStageObserver("600px 0px");
          pendingTargets.forEach((el) => activeIo.observe(el));
          deferredColdTargets.clear();
        }
      };
      if (!userScrolled) {
        window.addEventListener("scroll", onFirstScroll, { passive: true });
      }
    } else {
      stageHydrators.forEach(([, fn]) => fn());
    }

    // Global "/" search shortcut loads unified catalog (without Jenga graph edges) and focuses the 6,153-statute search
    document.addEventListener("keydown", (e) => {
      if (e.key !== "/" || e.ctrlKey || e.metaKey || e.altKey) return;
      const tag = (document.activeElement?.tagName || "").toLowerCase();
      if (tag === "input" || tag === "textarea" || tag === "select") return;
      e.preventDefault();
      loadChunks([localeChunkName("atlas_core", currentLang), localeChunkName("progress", currentLang)]).then(() => {
        syncCoreIndices();
        syncGraphIndices();
        hydrated.ledgerTapestry = true;
        hydratedActs.add("progress");
        progTab = "all";
        progPage = 0;
        renderProgressLedger();
        drawTapestry();
        document.getElementById("progressLedgerStage")?.scrollIntoView({ behavior: "smooth" });
        progSearch?.focus();
      });
    });

    // Ensure unified catalog loads if user focuses search inputs directly
    progSearch?.addEventListener("focus", hydrateLedgerAndTapestry);
    jengaSearch?.addEventListener("focus", hydrateJenga);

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
      const shareChunks = ["share", localeChunkName("progress", currentLang)];
      if (ctx === "cliff") shareChunks.push("cliffs");
      else if (ctx === "defect") shareChunks.push("defects");
      loadChunks(shareChunks).then(() => {
        const sh = window.NORMVM_SHARE;
        if (!sh) return;
        if (action === "card") sh.openShareModal(ctx, "landscape", btn);
        else if (action === "story") sh.openShareModal(ctx, "story", btn);
        else if (action === "brief") sh.triggerBrief(ctx);
      });
    });
    window.addEventListener("hashchange", dispatchShareHash);

    let tickerPaused = prefersReduced();
    let tickerRefreshing = false;
    let tickerPages = [];
    let tickerPageIndex = 0;
    let tickerRotateTimer = null;
    let tickerHovered = false;
    let tickerFocused = false;
    let tickerLayoutRaf = 0;
    const TICKER_PAGE_INTERVAL_MS = 6500;

    function updateTickerControlsState() {
      const bar = document.getElementById("liveProofTicker");
      const pauseBtn = document.getElementById("tickerPauseBtn");
      const prevBtn = document.getElementById("tickerPrevBtn");
      const nextBtn = document.getElementById("tickerNextBtn");
      if (pauseBtn) {
        pauseBtn.textContent = isDe() ? "Pausieren" : "Pause";
        if (window.NORMVM_A11Y?.setPressed) {
          window.NORMVM_A11Y.setPressed(pauseBtn, tickerPaused);
        } else {
          pauseBtn.setAttribute("aria-pressed", tickerPaused ? "true" : "false");
        }
      }
      if (prevBtn) {
        const lbl = isDe() ? "Vorherige Verifikationsereignisse" : "Previous verification events";
        prevBtn.setAttribute("aria-label", lbl);
        prevBtn.setAttribute("title", lbl);
      }
      if (nextBtn) {
        const lbl = isDe() ? "Nächste Verifikationsereignisse" : "Next verification events";
        nextBtn.setAttribute("aria-label", lbl);
        nextBtn.setAttribute("title", lbl);
      }
      if (bar) bar.classList.toggle("paused", tickerPaused);
    }

    function syncTickerRotation() {
      if (tickerRotateTimer !== null) {
        window.clearInterval(tickerRotateTimer);
        tickerRotateTimer = null;
      }
      if (tickerPaused || prefersReduced() || tickerPages.length <= 1) return;
      tickerRotateTimer = window.setInterval(() => {
        if (
          tickerPaused ||
          prefersReduced() ||
          tickerHovered ||
          tickerFocused ||
          document.visibilityState !== "visible" ||
          tickerPages.length <= 1
        ) {
          return;
        }
        applyTickerPage(tickerPageIndex + 1, false);
      }, TICKER_PAGE_INTERVAL_MS);
    }

    function applyTickerPage(index, announce = false) {
      const track = document.getElementById("tickerTrack");
      const prevBtn = document.getElementById("tickerPrevBtn");
      const nextBtn = document.getElementById("tickerNextBtn");
      const totalPages = tickerPages.length;
      if (prevBtn) prevBtn.hidden = totalPages <= 1;
      if (nextBtn) nextBtn.hidden = totalPages <= 1;
      if (!track || totalPages === 0) return;
      tickerPageIndex = ((index % totalPages) + totalPages) % totalPages;
      const activeSet = new Set(tickerPages[tickerPageIndex]);
      const chips = track.querySelectorAll(".ticker-chip");
      chips.forEach((chip, i) => {
        chip.hidden = !activeSet.has(i);
      });
      if (announce) {
        window.NORMVM_A11Y?.announcePolite(
          isDe()
            ? `Ticker-Seite ${tickerPageIndex + 1} von ${totalPages}.`
            : `Ticker page ${tickerPageIndex + 1} of ${totalPages}.`,
          0
        );
      }
    }

    function measureViewportInnerWidth(viewport) {
      const vpStyle = window.getComputedStyle(viewport);
      const padL = parseFloat(vpStyle.paddingLeft) || 0;
      const padR = parseFloat(vpStyle.paddingRight) || 0;
      return Math.floor(viewport.clientWidth - padL - padR);
    }

    function layoutTickerPages(resetIndex = false) {
      const viewport = document.getElementById("tickerViewport");
      const track = document.getElementById("tickerTrack");
      const prevBtn = document.getElementById("tickerPrevBtn");
      const nextBtn = document.getElementById("tickerNextBtn");
      if (!viewport || !track) return;
      const chips = Array.from(track.querySelectorAll(".ticker-chip"));
      if (!chips.length) {
        tickerPages = [];
        tickerPageIndex = 0;
        if (prevBtn) prevBtn.hidden = true;
        if (nextBtn) nextBtn.hidden = true;
        syncTickerRotation();
        return;
      }

      const activeFocused = document.activeElement;
      const focusedIdx = chips.indexOf(activeFocused);

      // Reveal all chips without wrapping in one synchronous batch to measure natural widths.
      for (let i = 0; i < chips.length; i += 1) {
        chips[i].hidden = false;
        chips[i].classList.remove("ticker-chip-wrap");
      }
      const trackStyle = window.getComputedStyle(track);
      const gap = parseFloat(trackStyle.columnGap || trackStyle.gap) || 8;
      const widths = chips.map((chip) => Math.ceil(chip.getBoundingClientRect().width));

      // Check whether all chips fit on a single page without step buttons.
      if (prevBtn) prevBtn.hidden = true;
      if (nextBtn) nextBtn.hidden = true;
      let availWidth = measureViewportInnerWidth(viewport);
      const totalWidth = widths.reduce((sum, w, idx) => sum + w + (idx > 0 ? gap : 0), 0);

      if (availWidth <= 0) {
        tickerPages = [chips.map((_, i) => i)];
      } else if (totalWidth <= availWidth) {
        tickerPages = [chips.map((_, i) => i)];
      } else {
        // Show step buttons first so viewport inner width accounts for their space.
        if (prevBtn) prevBtn.hidden = false;
        if (nextBtn) nextBtn.hidden = false;
        availWidth = measureViewportInnerWidth(viewport);
        const pages = [];
        let currentPage = [];
        let currentWidth = 0;
        for (let i = 0; i < chips.length; i += 1) {
          const w = widths[i];
          if (currentPage.length === 0) {
            currentPage.push(i);
            currentWidth = w;
          } else if (currentWidth + gap + w <= availWidth) {
            currentPage.push(i);
            currentWidth += gap + w;
          } else {
            pages.push(currentPage);
            currentPage = [i];
            currentWidth = w;
          }
        }
        if (currentPage.length) pages.push(currentPage);
        tickerPages = pages;
      }

      // Allow any lone chip wider than the viewport to wrap inside a full-width button.
      for (let i = 0; i < chips.length; i += 1) {
        if (availWidth > 0 && widths[i] > availWidth) {
          chips[i].classList.add("ticker-chip-wrap");
        }
      }

      if (resetIndex) {
        tickerPageIndex = 0;
      } else if (focusedIdx >= 0) {
        const pageWithFocus = tickerPages.findIndex((p) => p.includes(focusedIdx));
        if (pageWithFocus >= 0) tickerPageIndex = pageWithFocus;
      } else if (tickerPageIndex >= tickerPages.length) {
        tickerPageIndex = 0;
      }

      applyTickerPage(tickerPageIndex, false);
      syncTickerRotation();
    }

    function scheduleTickerLayout() {
      if (tickerLayoutRaf) return;
      const run = () => {
        tickerLayoutRaf = 0;
        layoutTickerPages(false);
      };
      if (typeof requestAnimationFrame === "function") {
        tickerLayoutRaf = requestAnimationFrame(run);
      } else {
        tickerLayoutRaf = window.setTimeout(run, 16);
      }
    }

    const tickerReducedMq = window.matchMedia ? window.matchMedia("(prefers-reduced-motion: reduce)") : null;
    const onTickerReducedChange = (ev) => {
      tickerPaused = Boolean(ev.matches);
      updateTickerControlsState();
      syncTickerRotation();
    };
    if (tickerReducedMq) {
      if (typeof tickerReducedMq.addEventListener === "function") {
        tickerReducedMq.addEventListener("change", onTickerReducedChange);
      } else if (typeof tickerReducedMq.addListener === "function") {
        tickerReducedMq.addListener(onTickerReducedChange);
      }
    }

    function getLiveProgressFingerprint(data) {
      const src = data || {};
      const events = Array.isArray(src.latest_verifications) ? src.latest_verifications : [];
      let newestTs = "";
      for (let i = 0; i < events.length; i += 1) {
        const ts = String(events[i]?.ts_utc || "");
        if (ts > newestTs) newestTs = ts;
      }
      return JSON.stringify([
        String(src.atlas_synced_utc || "").trim(),
        src.verified_core_count ?? null,
        src.ir_draft_quarantined_count ?? null,
        src.progress_summary ?? null,
        newestTs,
      ]);
    }

    let lastLiveProgressFingerprint = getLiveProgressFingerprint(D);

    function updateTickerRefreshButton() {
      const refreshBtn = document.getElementById("tickerRefreshBtn");
      if (refreshBtn) {
        refreshBtn.textContent = tickerRefreshing
          ? (isDe() ? "Lädt…" : "Refreshing…")
          : (isDe() ? "Aktualisieren" : "Refresh");
      }
    }

    function renderLiveTicker() {
      const bar = document.getElementById("liveProofTicker");
      if (!bar) return;
      const pill = document.getElementById("tickerStatusPill");
      const tsEl = document.getElementById("tickerSyncTs");
      const track = document.getElementById("tickerTrack");
      const coreCount = Number(D.verified_core_count ?? D.progress_summary?.verified_statutes ?? vStat ?? 33);
      const irCount = Number(D.ir_draft_quarantined_count ?? 364);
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
      updateTickerControlsState();
      updateTickerRefreshButton();
      if (!track) return;
      const events = Array.isArray(D.latest_verifications) ? D.latest_verifications : [];
      if (!events.length) {
        track.innerHTML = `<span class="mono mute" style="font-size:0.75rem">${isDe() ? "Keine aktuellen Verifikationsereignisse" : "No recent verification events"}</span>`;
        layoutTickerPages(true);
        return;
      }
      track.innerHTML = events.map((ev) => {
        const isCore = ev.kind === "verified_core";
        const note = isDe() ? (ev.note_de || ev.note_en || "") : (ev.note_en || ev.note_de || "");
        const hhmm = String(ev.ts_utc || "").slice(11, 16);
        return `<button type="button" class="ticker-chip ${isCore ? "core" : "ir"}" data-ticker-slug="${esc(ev.slug || "")}" title="${esc(note)}"><span>${isCore ? "✓" : "◫"}</span><strong>${esc(ev.jurabk || ev.slug || "")}</strong><span>${Number(ev.sections_count || 0)} §§</span>${hhmm ? `<span class="mute">${esc(hhmm)} UTC</span>` : ""}</button>`;
      }).join("");
      layoutTickerPages(false);
    }

    if (narrowTouchMql) {
      const onViewportModeChange = () => {
        if (F) {
          renderDefectSummarySvg();
          renderEraChart();
          renderGgRing();
          renderReadabilityLollipop();
        }
        if (typeof renderLab1 === "function") renderLab1(false);
      };
      if (typeof narrowTouchMql.addEventListener === "function") {
        narrowTouchMql.addEventListener("change", onViewportModeChange);
      } else if (typeof narrowTouchMql.addListener === "function") {
        narrowTouchMql.addListener(onViewportModeChange);
      }
    }

    function reloadScriptTagSafe(file, versionToken) {
      return new Promise((resolve) => {
        const s = document.createElement("script");
        const sep = file.includes("?") ? "&" : "?";
        const rawToken = versionToken != null ? String(versionToken).trim() : "";
        const token = rawToken
          ? (/^[A-Za-z0-9._:-]+$/.test(rawToken) ? rawToken : encodeURIComponent(rawToken))
          : String(Date.now());
        s.src = getDataUrl(file) + sep + "v=" + token;
        s.async = true;
        const done = () => { try { s.remove(); } catch (_) {} resolve(); };
        s.onload = done;
        s.onerror = done;
        document.head.appendChild(s);
      });
    }

    function nextAnimationFrame() {
      return new Promise((resolve) => {
        if (typeof requestAnimationFrame === "function" && document.visibilityState !== "hidden") {
          requestAnimationFrame(() => resolve());
        } else {
          setTimeout(resolve, 0);
        }
      });
    }

    function renderLiveProgressUpdate() {
      if (F?.progress_ledger?.summary && D.progress_summary) {
        Object.assign(F.progress_ledger.summary, D.progress_summary);
      }
      refreshSummaryCounters();
      atlasIndicesSynced = false;
      ensureCorpusIndexes();
      updateLiveProgressCounters(true);
      renderLiveTicker();

      const steps = [];
      if (hydrated.progressAtlas) {
        steps.push(() => {
          renderProgressStackedSvg();
          renderDualProgressCard();
          renderStartHereQueue();
        });
        steps.push(() => {
          window.NORMVM_PROGRESS_EXPLORER?.refresh?.(A);
        });
        steps.push(() => {
          renderProgressAtlas();
        });
      }
      if (hydrated.ledgerTapestry) {
        steps.push(() => {
          renderProgressLedger();
        });
        steps.push(() => {
          drawTapestry();
        });
      }

      return steps.reduce(
        (chain, step) => chain.then(() => nextAnimationFrame()).then(() => { step(); }),
        Promise.resolve()
      );
    }

    function refreshLiveProgressData(manual = false) {
      if (tickerRefreshing) return Promise.resolve();
      const prevFingerprint = lastLiveProgressFingerprint;
      tickerRefreshing = true;
      updateTickerRefreshButton();
      return reloadScriptTagSafe("showcase_data.js").then(() => {
        if (window.NORMVM_DATA && window.NORMVM_DATA !== D) Object.assign(D, window.NORMVM_DATA);
        const nextFingerprint = getLiveProgressFingerprint(D);
        const lang = currentLang === "de" ? "de" : "en";
        const atlasActive = Boolean(hydrated.progressAtlas || loadedLocaleBases.has("atlas_core") || window.NORMVM_PROGRESS_ATLAS);
        const nextAtlasUtc = String(D.atlas_synced_utc || "").trim();
        const loadedAtlasUtc = String(window.NORMVM_PROGRESS_ATLAS?.generated_utc || "").trim();
        const fingerprintChanged = nextFingerprint !== prevFingerprint;
        const atlasOutOfSync = atlasActive && Boolean(nextAtlasUtc) && loadedAtlasUtc !== nextAtlasUtc;
        if (!fingerprintChanged && !atlasOutOfSync) {
          return;
        }
        const vTok = nextAtlasUtc || String(Date.now());
        const tasks = [];
        const reloadedBases = [];
        if (atlasActive) {
          tasks.push(reloadScriptTagSafe(`progress_atlas_core.${lang}.js`, vTok));
          reloadedBases.push("atlas_core");
        }
        if (loadedLocaleBases.has("atlas_ir")) {
          tasks.push(reloadScriptTagSafe(`progress_atlas_ir.${lang}.js`, vTok));
          reloadedBases.push("atlas_ir");
        }
        if (loadedLocaleBases.has("atlas_timeline")) {
          tasks.push(reloadScriptTagSafe(`progress_atlas_timeline.${lang}.js`, vTok));
          reloadedBases.push("atlas_timeline");
        }
        return Promise.all(tasks).then(() => {
          reloadedBases.forEach((base) => {
            snapshotLocaleChunk(base, lang);
            if (desiredLocale !== lang && localeSnapshots[`${base}_${desiredLocale}`]) {
              restoreLocaleChunk(base, desiredLocale);
            }
          });
          lastLiveProgressFingerprint = nextFingerprint;
          return renderLiveProgressUpdate().then(() => {
            if (manual) {
              window.NORMVM_A11Y?.announcePolite(
                isDe() ? "Live-Beweis-Ticker aktualisiert." : "Live verification ticker refreshed.",
                0
              );
            }
          });
        });
      }).finally(() => {
        tickerRefreshing = false;
        updateTickerRefreshButton();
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
    document.getElementById("tickerPrevBtn")?.addEventListener("click", () => {
      if (tickerPages.length <= 1) return;
      applyTickerPage(tickerPageIndex - 1, true);
      syncTickerRotation();
    });
    document.getElementById("tickerNextBtn")?.addEventListener("click", () => {
      if (tickerPages.length <= 1) return;
      applyTickerPage(tickerPageIndex + 1, true);
      syncTickerRotation();
    });
    document.getElementById("tickerPauseBtn")?.addEventListener("click", () => {
      tickerPaused = !tickerPaused;
      updateTickerControlsState();
      syncTickerRotation();
      window.NORMVM_A11Y?.announcePolite(
        tickerPaused
          ? (isDe() ? "Live-Beweis-Ticker pausiert." : "Live verification ticker paused.")
          : (isDe() ? "Live-Beweis-Ticker fortgesetzt." : "Live verification ticker resumed."),
        0
      );
    });
    const tickerBarEl = document.getElementById("liveProofTicker");
    if (tickerBarEl) {
      tickerBarEl.addEventListener("mouseenter", () => { tickerHovered = true; });
      tickerBarEl.addEventListener("mouseleave", () => { tickerHovered = false; });
      tickerBarEl.addEventListener("focusin", () => { tickerFocused = true; });
      tickerBarEl.addEventListener("focusout", (e) => {
        tickerFocused = tickerBarEl.contains(e.relatedTarget);
      });
    }
    const tickerViewportEl = document.getElementById("tickerViewport");
    if (tickerViewportEl && typeof ResizeObserver === "function") {
      const tickerRo = new ResizeObserver(() => { scheduleTickerLayout(); });
      tickerRo.observe(tickerViewportEl);
    } else {
      window.addEventListener("resize", scheduleTickerLayout);
    }
    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(() => { scheduleTickerLayout(); }).catch(() => {});
    }
    document.getElementById("tickerRefreshBtn")?.addEventListener("click", () => {
      refreshLiveProgressData(true);
    });
    document.querySelectorAll("[data-set-lang]").forEach((btn) => {
      btn.addEventListener("click", () => { renderLiveTicker(); });
    });
    window.setInterval(() => {
      if (!tickerPaused && !prefersReduced() && document.visibilityState === "visible") {
        refreshLiveProgressData();
      }
    }, 60000);

    renderLiveTicker();
    renderAll();
    dispatchShareHash();
    hydratePlainHashTarget();
    window.addEventListener("resize", scheduleResizeRedraw);
  });
})();
