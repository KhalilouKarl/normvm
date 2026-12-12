// Lazy-loaded NormVM Exact BigInt Evaluators (Zero Floats)
// Strictly air-gapped: pure client-side BigInt evaluators, zero network egress.
(function () {
  "use strict";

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

})();
