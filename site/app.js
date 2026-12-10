// NormVM Exact BigInt Evaluators (Zero Floats) + Acts I-VI Editorial Scrollytelling Controller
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
  function getCssVar(name) {
    return getComputedStyle(document.documentElement).getPropertyValue(name).trim();
  }

  // =========================================================================
  // DOM Hydration (Browser Only)
  // =========================================================================
  document.addEventListener("DOMContentLoaded", () => {
    const D = window.NORMVM_DATA;
    const F = window.NORMVM_FORENSICS;
    const Share = window.NORMVM_SHARE || {};
    window.NORMVM_STATE = window.NORMVM_STATE || {};
    window.NORMVM_HASH_HANDLERS = window.NORMVM_HASH_HANDLERS || {};

    // 1. Theme Toggle (runs on index.html, about.html, and standalone bundle)
    const themeBtn = document.getElementById("themeToggleBtn");
    let drawTapestryFn = null;
    let drawJengaFn = null;
    let drawConstellationFn = null;
    let drawTaxCurveFn = null;
    function redrawDynamicCanvases() {
      if (drawTapestryFn) drawTapestryFn();
      if (drawJengaFn) drawJengaFn();
      if (drawConstellationFn) drawConstellationFn();
      if (drawTaxCurveFn) drawTaxCurveFn();
    }
    function applyTheme(t) {
      if (t === "light") document.documentElement.setAttribute("data-theme", "light");
      else document.documentElement.removeAttribute("data-theme");
      if (themeBtn) themeBtn.textContent = t === "light" ? "Dark Ink" : "Warm Paper";
      try { localStorage.setItem("normvm_theme", t); } catch (_) {}
      redrawDynamicCanvases();
    }
    let savedTheme = "dark";
    try { savedTheme = localStorage.getItem("normvm_theme") || "dark"; } catch (_) {}
    if (savedTheme === "light") document.documentElement.setAttribute("data-theme", "light");
    if (themeBtn) {
      themeBtn.textContent = savedTheme === "light" ? "Dark Ink" : "Warm Paper";
      themeBtn.addEventListener("click", () => {
        const cur = document.documentElement.getAttribute("data-theme") === "light" ? "light" : "dark";
        applyTheme(cur === "light" ? "dark" : "light");
      });
    }

    // Inline About Modal (used in standalone offline bundle)
    const aboutModal = document.getElementById("aboutModal");
    document.querySelectorAll("[data-open-about]").forEach((el) => {
      el.addEventListener("click", (e) => {
        if (!aboutModal) return;
        e.preventDefault();
        aboutModal.removeAttribute("hidden");
      });
    });
    document.getElementById("aboutCloseBtn")?.addEventListener("click", () => aboutModal?.setAttribute("hidden", ""));
    aboutModal?.addEventListener("click", (e) => { if (e.target === aboutModal) aboutModal.setAttribute("hidden", ""); });

    if (!D) return;

    // TOC Expand Toggle
    const tocBtn = document.getElementById("tocToggleBtn");
    const tocPanel = document.getElementById("tocPanel");
    if (tocBtn && tocPanel) {
      tocBtn.addEventListener("click", () => {
        const hidden = tocPanel.hasAttribute("hidden");
        if (hidden) { tocPanel.removeAttribute("hidden"); tocBtn.textContent = "Everything on this page −"; }
        else { tocPanel.setAttribute("hidden", ""); tocBtn.textContent = "Everything on this page +"; }
      });
    }

    // =========================================================================
    // 2. HERO: 6,153-Law Woven Tapestry
    // =========================================================================
    let tapestryMode = "v2";
    let sweepProgress = 1.0;
    let animId = null;
    let threadBoxes = [];
    const canvas = document.getElementById("tapestryCanvas");
    const hoverOut = document.getElementById("tapestryHover");

    function drawTapestry() {
      if (!canvas) return;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      const rect = canvas.getBoundingClientRect();
      const W = Math.max(320, Math.floor(rect.width));
      const H = 260;
      canvas.width = W * dpr;
      canvas.height = H * dpr;
      const ctx = canvas.getContext("2d");
      ctx.scale(dpr, dpr);
      ctx.clearRect(0, 0, W, H);

      const cCobalt = getCssVar("--cobalt");
      const cEmerald = getCssVar("--emerald");
      const cAmber = getCssVar("--amber");
      const cCrimson = getCssVar("--crimson");
      const cAsh = getCssVar("--ash");
      const cRule = getCssVar("--rule");

      const items = D.statutes.slice().sort((a, b) => b.active_norms - a.active_norms);
      const tail = D.remainder;
      const totalNorms = D.corpus.active_norms;
      const maxX = Math.floor(W * sweepProgress);
      threadBoxes = [];

      const headW = Math.floor(W * 0.68);
      const tailW = W - headW - 6;
      const weights = items.map((s) => Math.max(2, Math.sqrt(s.active_norms)));
      const sumW = weights.reduce((a, b) => a + b, 0);

      let x = 0;
      for (let i = 0; i < items.length; i++) {
        const s = items[i];
        const nextX = i === items.length - 1 ? headW : Math.round(x + (weights[i] / sumW) * headW);
        const w = Math.max(1, nextX - x - (headW > 600 ? 1 : 0));
        const activeSweep = x <= maxX;

        if (tapestryMode === "v1") {
          const [t1, t2, t3] = s.v1;
          const tot = Math.max(1, t1 + t2 + t3);
          const h1 = Math.round((t1 / tot) * (H - 18));
          const h2 = Math.round((t2 / tot) * (H - 18));
          const h3 = (H - 18) - h1 - h2;
          ctx.fillStyle = activeSweep ? cCobalt : cRule;
          ctx.fillRect(x, 8, w, h1);
          ctx.fillStyle = activeSweep ? cAmber : cRule;
          ctx.fillRect(x, 8 + h1, w, h2);
          ctx.fillStyle = activeSweep ? cAsh : cRule;
          ctx.globalAlpha = activeSweep ? 0.30 : 0.16;
          ctx.fillRect(x, 8 + h1 + h2, w, h3);
          ctx.globalAlpha = 1;
        } else if (tapestryMode === "v2") {
          const [t1a, t1b, t2, t3] = s.v2;
          const tot = Math.max(1, t1a + t1b + t2 + t3);
          const h1a = Math.round((t1a / tot) * (H - 18));
          const h1b = Math.round((t1b / tot) * (H - 18));
          const h2 = Math.round((t2 / tot) * (H - 18));
          const h3 = (H - 18) - h1a - h1b - h2;
          ctx.fillStyle = activeSweep ? cCobalt : cRule;
          ctx.fillRect(x, 8, w, h1a);
          ctx.fillStyle = activeSweep ? cEmerald : cRule;
          ctx.fillRect(x, 8 + h1a, w, h1b);
          ctx.fillStyle = activeSweep ? cAmber : cRule;
          ctx.fillRect(x, 8 + h1a + h1b, w, h2);
          ctx.fillStyle = activeSweep ? cAsh : cRule;
          ctx.globalAlpha = activeSweep ? 0.28 : 0.15;
          ctx.fillRect(x, 8 + h1a + h1b + h2, w, h3);
          ctx.globalAlpha = 1;
        } else {
          const col = s.depth === "D4" ? cEmerald : s.depth === "D3" ? cCobalt : s.depth === "D2" ? cAmber : cAsh;
          ctx.fillStyle = activeSweep ? col : cRule;
          ctx.globalAlpha = activeSweep ? (s.depth === "D1" ? 0.42 : 0.92) : 0.18;
          ctx.fillRect(x, 8, w, H - 18);
          ctx.globalAlpha = 1;
        }
        threadBoxes.push({ x1: x, x2: nextX, item: s });
        x = nextX;
      }

      const tx0 = headW + 6;
      const tailSlices = 48;
      const sliceW = Math.max(1, tailW / tailSlices);
      const tTot = Math.max(1, tail.active_norms);
      for (let k = 0; k < tailSlices; k++) {
        const sx = tx0 + k * sliceW;
        const activeSweep = sx <= maxX;
        if (tapestryMode === "v1") {
          const h1 = Math.round((tail.v1[0] / tTot) * (H - 18));
          const h2 = Math.round((tail.v1[1] / tTot) * (H - 18));
          const h3 = (H - 18) - h1 - h2;
          ctx.fillStyle = activeSweep ? cCobalt : cRule;
          ctx.fillRect(sx, 8, Math.max(1, sliceW - 1), h1);
          ctx.fillStyle = activeSweep ? cAmber : cRule;
          ctx.fillRect(sx, 8 + h1, Math.max(1, sliceW - 1), h2);
          ctx.fillStyle = activeSweep ? cAsh : cRule;
          ctx.globalAlpha = activeSweep ? 0.28 : 0.15;
          ctx.fillRect(sx, 8 + h1 + h2, Math.max(1, sliceW - 1), h3);
          ctx.globalAlpha = 1;
        } else if (tapestryMode === "v2") {
          const h1a = Math.round((tail.v2[0] / tTot) * (H - 18));
          const h1b = Math.round((tail.v2[1] / tTot) * (H - 18));
          const h2 = Math.round((tail.v2[2] / tTot) * (H - 18));
          const h3 = (H - 18) - h1a - h1b - h2;
          ctx.fillStyle = activeSweep ? cCobalt : cRule;
          ctx.fillRect(sx, 8, Math.max(1, sliceW - 1), h1a);
          ctx.fillStyle = activeSweep ? cEmerald : cRule;
          ctx.fillRect(sx, 8 + h1a, Math.max(1, sliceW - 1), h1b);
          ctx.fillStyle = activeSweep ? cAmber : cRule;
          ctx.fillRect(sx, 8 + h1a + h1b, Math.max(1, sliceW - 1), h2);
          ctx.fillStyle = activeSweep ? cAsh : cRule;
          ctx.globalAlpha = activeSweep ? 0.28 : 0.15;
          ctx.fillRect(sx, 8 + h1a + h1b + h2, Math.max(1, sliceW - 1), h3);
          ctx.globalAlpha = 1;
        } else {
          ctx.fillStyle = activeSweep ? (k % 2 === 0 ? cAmber : cAsh) : cRule;
          ctx.globalAlpha = activeSweep ? 0.45 : 0.16;
          ctx.fillRect(sx, 8, Math.max(1, sliceW - 1), H - 18);
          ctx.globalAlpha = 1;
        }
      }
      threadBoxes.push({
        x1: tx0,
        x2: W,
        item: {
          jurabk: `Long Tail (${tail.statute_count.toLocaleString()} federal laws)`,
          title: "Remaining German federal statutes & ordinances summed in exact corpus balance",
          active_norms: tail.active_norms,
          depth: "D2/D1",
          v1: tail.v1,
          v2: tail.v2,
          bugs: tail.bugs,
        },
      });

      if (sweepProgress < 1.0) {
        ctx.fillStyle = cCrimson;
        ctx.fillRect(maxX, 0, 2, H);
      }

      const legendEl = document.getElementById("tapestryLegend");
      if (legendEl) {
        if (tapestryMode === "v1") {
          legendEl.innerHTML =
            `<span><i class="swatch" style="background:${cCobalt}"></i>Tier 1 Arithmetic: ${D.corpus.v1_totals.TIER_1_COMPUTABLE.toLocaleString()} (10.19%)</span>` +
            `<span><i class="swatch" style="background:${cAmber}"></i>Tier 2 Penumbra: ${D.corpus.v1_totals.TIER_2_PENUMBRA.toLocaleString()} (1.79%)</span>` +
            `<span><i class="swatch" style="background:${cAsh};opacity:0.45"></i>Tier 3 Escapes Arithmetic: ${D.corpus.v1_totals.TIER_3_NON_FORMALIZABLE_BY_DESIGN.toLocaleString()} (88.02%)</span>`;
        } else if (tapestryMode === "v2") {
          legendEl.innerHTML =
            `<span><i class="swatch" style="background:${cCobalt}"></i>Tier 1A Arithmetic: ${D.corpus.v2_totals.V2_TIER_1A_ARITHMETIC_CALENDAR.toLocaleString()} (10.19%)</span>` +
            `<span><i class="swatch" style="background:${cEmerald}"></i>Tier 1B Deontic-Procedural: ${D.corpus.v2_totals.V2_TIER_1B_STRUCTURED_DEONTIC_PROCEDURAL.toLocaleString()} (58.54%)</span>` +
            `<span><i class="swatch" style="background:${cAmber}"></i>Tier 2 Precedent-Bounded: ${D.corpus.v2_totals.V2_TIER_2_PRECEDENT_BOUNDED_PENUMBRA.toLocaleString()} (2.40%)</span>` +
            `<span><i class="swatch" style="background:${cAsh};opacity:0.45"></i>Tier 3 Intentional Abstention: ${D.corpus.v2_totals.V2_TIER_3_GENUINE_BALANCING_OR_STRUCTURAL.toLocaleString()} (28.87%)</span>` +
            `<span><strong>71.13% Unified Frontier</strong> (${totalNorms.toLocaleString()} active norms)</span>`;
        } else {
          legendEl.innerHTML =
            `<span><i class="swatch" style="background:${cEmerald}"></i>D4 Closed-Loop Lean+MaxSMT: 8 statutes (5,426 norms)</span>` +
            `<span><i class="swatch" style="background:${cCobalt}"></i>D3 Lean+DiffSAT: 8 federal + 16 Länder</span>` +
            `<span><i class="swatch" style="background:${cAmber}"></i>D2 Pre-Compiled: 3,022 statutes (79,831 norms)</span>` +
            `<span><i class="swatch" style="background:${cAsh};opacity:0.45"></i>D1 Parsed/Abstained: 3,115 statutes (16,359 norms)</span>`;
        }
      }
    }

    document.querySelectorAll("[data-tapestry-mode]").forEach((btn) => {
      btn.addEventListener("click", () => {
        document.querySelectorAll("[data-tapestry-mode]").forEach((b) => b.classList.remove("active"));
        btn.classList.add("active");
        tapestryMode = btn.getAttribute("data-tapestry-mode");
        drawTapestry();
      });
    });

    document.getElementById("tapestryPlayBtn")?.addEventListener("click", () => {
      if (animId) cancelAnimationFrame(animId);
      sweepProgress = 0.02;
      const start = performance.now();
      function step(now) {
        sweepProgress = Math.min(1.0, (now - start) / 1450);
        drawTapestry();
        if (sweepProgress < 1.0) animId = requestAnimationFrame(step);
        else animId = null;
      }
      animId = requestAnimationFrame(step);
    });

    if (canvas && hoverOut) {
      canvas.addEventListener("mousemove", (e) => {
        const rect = canvas.getBoundingClientRect();
        const x = e.clientX - rect.left;
        const hit = threadBoxes.find((b) => x >= b.x1 && x <= b.x2);
        if (!hit) return;
        const s = hit.item;
        const f2 = s.v2[0] + s.v2[1] + s.v2[2];
        const pct = s.active_norms > 0 ? ((f2 * 100) / s.active_norms).toFixed(1) : "0.0";
        hoverOut.innerHTML =
          `<strong>${esc(s.jurabk)}</strong> <span class="badge">${esc(s.depth)}</span> — ` +
          `${esc(s.title)} · <span class="mono">${s.active_norms.toLocaleString()}</span> active norms · ` +
          `v2 formalizable: <span class="mono">${pct}%</span> · audited bugs: <span class="mono">${s.bugs}</span>`;
      });
    }
    drawTapestryFn = drawTapestry;
    drawTapestry();

    // =========================================================================
    // 3. HOW IT WORKS: Pyramid, Float vs BigInt, Prose <-> Lean 4 Switcher
    // =========================================================================
    const pyramidNotes = {
      eu: "Rank 3000–3999 (EU Supremacy): 6 manifest-registered instruments (EuGH, GDPR/DSGVO, EU AI Act, DORA, CRR III, Directives/AMLD6). Union law overrides inconsistent national provisions.",
      bund: "Rank 2000–2999 (Bund Federal): 6,153 federal statutes (102,333 active norms). Layer A literal code rules carry Rank 2500 and defeat conflicting contractual clauses.",
      laender: "Rank 1000–1999 (16 Bundesländer): 64 entries (16×4 statutory families) including all 16 executable Feiertagsgesetze driving BGB § 193 regional deadline shifts.",
      contract: "Rank 100–999 (Layer C Charter / Contract): Shareholder agreements, GmbH Satzungen, and earn-out side letters (Rank 500). Mandatory statutory rules (BGB § 134, GmbHG § 15(3), InsO § 15b(5)) defeat private waivers."
    };
    const pyrReadout = document.getElementById("pyramidReadout");
    document.querySelectorAll("[data-pyramid]").forEach((el) => {
      el.addEventListener("click", () => {
        const k = el.getAttribute("data-pyramid");
        if (pyrReadout) pyrReadout.textContent = pyramidNotes[k] || "";
      });
    });

    const cornerBtn = document.getElementById("demoCornerBtn");
    const cornerOut = document.getElementById("demoCornerOut");
    if (cornerBtn && cornerOut) {
      let showFloatBug = false;
      cornerBtn.addEventListener("click", () => {
        showFloatBug = !showFloatBug;
        if (showFloatBug) {
          cornerOut.innerHTML =
            `<span class="danger mono">IEEE-754 Float Trap:</span> 0.1 + 0.2 === ${0.1 + 0.2} (!== 0.3). ` +
            `In €90M tax cliffs or 10.00% liquidity tests, float rounding flips verdicts. ` +
            `<strong>NormVM uses 0 Floats</strong>: Euro-Cents (<code>BigInt</code>) + Basis Points (<code>1/10,000</code>).`;
          cornerBtn.textContent = "Show Exact BigInt Rule";
        } else {
          cornerOut.innerHTML =
            `<span class="pass mono">Exact Integer Law:</span> <code>gap * 10n >= due</code> (100,000,000¢ due vs 9,000,000¢ gap = exact 10.00%). ` +
            `Across 5 contested doctrinal bits (c0..c4), <code>2^5 = 32</code> corners must all pass (<code>32/32</code>).`;
          cornerBtn.textContent = "Demonstrate Float vs. BigInt";
        }
      });
    }

    const swTabs = document.getElementById("switcherTabs");
    const swGerman = document.getElementById("switcherGerman");
    const swLean = document.getElementById("switcherLean");
    const swMeta = document.getElementById("switcherMeta");
    function renderSwitcher(idx) {
      const item = D.switcher[idx];
      if (!item) return;
      swTabs?.querySelectorAll("button").forEach((b, i) => b.classList.toggle("active", i === idx));
      if (swMeta) swMeta.innerHTML = `<strong>${esc(item.code)}</strong> — ${esc(item.title)} <span class="badge info">${esc(item.lean_file)}</span>`;
      if (swGerman) swGerman.textContent = item.german_quote;
      if (swLean) swLean.textContent = item.lean_code;
    }
    if (swTabs && D.switcher?.length) {
      swTabs.innerHTML = D.switcher.map((s, i) =>
        `<button type="button" class="pill-btn ${i === 0 ? "active" : ""}" data-sw="${i}">${esc(s.code)}</button>`
      ).join("");
      swTabs.querySelectorAll("button").forEach((b) => {
        b.addEventListener("click", () => renderSwitcher(Number(b.getAttribute("data-sw"))));
      });
      renderSwitcher(0);
    }

    // =========================================================================
    // ACT I — WHO WROTE (AND BLOATED) GERMANY?
    // =========================================================================
    if (F) {
      // Viz 1: Era Scorecard (#1 + #15)
      let eraMetric = "statutes";
      let selectedEraId = "merkel";
      const eraSvg = document.getElementById("eraChartSvg");
      const eraDetail = document.getElementById("eraDetail");

      function renderEraScorecard() {
        if (!eraSvg || !F.era_scorecard) return;
        const eras = F.era_scorecard;
        const W = 940, H = 310, padL = 210, padR = 96, padT = 16, padB = 28;
        const rowH = Math.floor((H - padT - padB) / eras.length);
        const maxVal = Math.max(1, ...eras.map((e) => eraMetric === "statutes" ? e.statutes : eraMetric === "norms" ? e.active_norms : e.words));

        let out = "";
        eras.forEach((e, idx) => {
          const y = padT + idx * rowH + 4;
          const bh = Math.max(16, rowH - 10);
          const isSel = e.id === selectedEraId;
          const total = eraMetric === "statutes" ? e.statutes : eraMetric === "norms" ? e.active_norms : e.words;
          const fullW = (total / maxVal) * (W - padL - padR);

          out += `<g data-era="${esc(e.id)}" style="cursor:pointer">`;
          if (isSel) {
            out += `<rect x="2" y="${y - 3}" width="${W - 4}" height="${bh + 6}" fill="var(--press)" rx="3" />`;
          }
          out += `<text x="${padL - 10}" y="${y + bh / 2 + 4}" text-anchor="end" fill="${isSel ? "var(--gold)" : "var(--ink)"}" font-size="11.5" font-weight="${isSel ? "700" : "500"}" font-family="var(--sans)">${esc(e.label)}</text>`;

          if (eraMetric === "statutes") {
            const wG = (e.gesetze / maxVal) * (W - padL - padR);
            const wV = (e.verordnungen / maxVal) * (W - padL - padR);
            const wO = Math.max(0, fullW - wG - wV);
            out += `<rect x="${padL}" y="${y}" width="${wG.toFixed(1)}" height="${bh}" fill="var(--cobalt)" />`;
            out += `<rect x="${(padL + wG).toFixed(1)}" y="${y}" width="${wV.toFixed(1)}" height="${bh}" fill="var(--crimson)" />`;
            out += `<rect x="${(padL + wG + wV).toFixed(1)}" y="${y}" width="${wO.toFixed(1)}" height="${bh}" fill="var(--ash)" opacity="0.65" />`;
          } else {
            out += `<rect x="${padL}" y="${y}" width="${fullW.toFixed(1)}" height="${bh}" fill="${isSel ? "var(--gold)" : "var(--emerald)"}" opacity="0.88" />`;
          }
          const lblVal = eraMetric === "words" ? (total / 1e6).toFixed(2) + "M words" : total.toLocaleString();
          out += `<text x="${(padL + fullW + 8).toFixed(1)}" y="${y + bh / 2 + 4}" fill="var(--mute)" font-size="11" font-family="var(--mono)">${lblVal} · ${e.verordnung_pct}% decr.</text>`;
          out += `</g>`;
        });

        eraSvg.innerHTML = out;
        eraSvg.querySelectorAll("[data-era]").forEach((g) => {
          g.addEventListener("click", () => {
            selectedEraId = g.getAttribute("data-era");
            renderEraScorecard();
          });
        });

        const cur = eras.find((e) => e.id === selectedEraId) || eras[0];
        if (eraDetail && cur) {
          const topRows = cur.top5.map((t) =>
            `<tr><td><strong>${esc(t.jurabk)}</strong> <span class="mute mono" style="font-size:0.75rem">${esc(t.slug)}</span></td>` +
            `<td class="num">${t.year}</td><td class="num">${t.norms.toLocaleString()}</td><td class="num">${t.words.toLocaleString()}</td></tr>`
          ).join("");
          eraDetail.innerHTML =
            `<div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;margin-bottom:8px">` +
            `<strong>${esc(cur.label)}</strong>` +
            `<span class="badge warn">${cur.verordnung_pct}% Executive Decrees (${cur.verordnungen.toLocaleString()} VO vs ${cur.gesetze.toLocaleString()} Gesetze)</span></div>` +
            `<p class="mute" style="font-size:0.84rem;margin:0 0 8px 0">${cur.statutes.toLocaleString()} surviving federal laws · ${cur.active_norms.toLocaleString()} active norms · ${cur.words.toLocaleString()} words. Top 5 largest surviving codes:</p>` +
            `<div class="table-wrap"><table class="broadsheet"><thead><tr><th>Code</th><th class="num">Enacted</th><th class="num">Norms</th><th class="num">Words</th></tr></thead><tbody>${topRows}</tbody></table></div>`;
        }
      }
      document.querySelectorAll("[data-era-metric]").forEach((b) => {
        b.addEventListener("click", () => {
          document.querySelectorAll("[data-era-metric]").forEach((x) => x.classList.remove("active"));
          b.classList.add("active");
          eraMetric = b.getAttribute("data-era-metric");
          renderEraScorecard();
        });
      });
      renderEraScorecard();

      // Viz 2: Grundgesetz Eternity Ring (#2)
      const ggSvg = document.getElementById("ggRingSvg");
      const ggSlider = document.getElementById("ggYearSlider");
      const ggYearLbl = document.getElementById("ggYearLabel");
      const ggMilestonePills = document.getElementById("ggMilestones");
      const ggMilestoneBox = document.getElementById("ggMilestoneNote");
      const ggInsp = document.getElementById("ggArticleInspector");
      let ggScrubYear = 2026;
      let ggSelectedCode = "1";

      function isGgAmendedBy(a, yr) {
        if (a.untouched) return false;
        if (a.first_mod_year && a.first_mod_year <= yr) return true;
        if (a.mod_years && a.mod_years.some((y) => y <= yr)) return true;
        return yr >= 2025;
      }

      function renderGgRing() {
        const ring = F.grundgesetz_ring;
        if (!ggSvg || !ring) return;
        const arts = ring.articles;
        const N = arts.length;
        const W = 540, H = 540, cx = 270, cy = 270;
        const rInner = 115, rOuterMax = 236;

        let amendedCount = 0;
        let untouchedCount = 0;
        let spokes = "";

        arts.forEach((a, idx) => {
          const angle = -Math.PI / 2 + (idx / N) * Math.PI * 2;
          const amended = isGgAmendedBy(a, ggScrubYear);
          if (amended) amendedCount++; else untouchedCount++;

          const lenBoost = Math.min(72, Math.sqrt(Math.max(10, a.words)) * 2.3);
          const rOut = rInner + 28 + lenBoost;
          const x1 = cx + Math.cos(angle) * rInner;
          const y1 = cy + Math.sin(angle) * rInner;
          const x2 = cx + Math.cos(angle) * rOut;
          const y2 = cy + Math.sin(angle) * rOut;

          let stroke = "var(--alabaster)";
          let sw = 2.1;
          let op = 0.72;
          if (a.eternity) {
            stroke = "var(--gold)";
            sw = 4.6;
            op = 1;
          } else if (amended) {
            stroke = a.rev_count >= 3 ? "var(--crimson)" : (a.rev_count === 2 ? "var(--amber)" : "var(--cobalt)");
            sw = 2.6;
            op = 0.92;
          }
          if (a.code === ggSelectedCode) {
            sw += 2.2;
            op = 1;
          }
          spokes += `<line x1="${x1.toFixed(1)}" y1="${y1.toFixed(1)}" x2="${x2.toFixed(1)}" y2="${y2.toFixed(1)}" stroke="${stroke}" stroke-width="${sw}" opacity="${op}" data-gg-code="${esc(a.code)}" style="cursor:pointer" />`;
          if (a.eternity || a.code === "79" || a.code === "146") {
            let lx = cx + Math.cos(angle) * (rOuterMax + 15);
            let ly = cy + Math.sin(angle) * (rOuterMax + 15);
            let anc = "middle";
            if (a.code === "1") { lx += 8; ly -= 3; anc = "start"; }
            else if (a.code === "146") { lx -= 8; ly += 1; anc = "end"; }
            spokes += `<text x="${lx.toFixed(1)}" y="${(ly + 3).toFixed(1)}" text-anchor="${anc}" fill="${a.eternity ? "var(--gold)" : "var(--mute)"}" font-size="9.5" font-weight="700" font-family="var(--mono)">${esc(a.art)}</text>`;
          }
        });

        const eternityArc = `<circle cx="${cx}" cy="${cy}" r="${rInner - 10}" fill="none" stroke="var(--gold)" stroke-width="2" stroke-dasharray="4,3" opacity="0.85" />` +
          `<circle cx="${cx}" cy="${cy}" r="${rInner}" fill="var(--surface)" stroke="var(--rule)" stroke-width="1" />` +
          `<text x="${cx}" y="${cy - 18}" text-anchor="middle" fill="var(--gold)" font-size="11" font-weight="700" font-family="var(--mono)">ART. 79 ABS. 3 GG</text>` +
          `<text x="${cx}" y="${cy + 6}" text-anchor="middle" fill="var(--ink)" font-size="22" font-weight="700" font-family="var(--serif)">${untouchedCount} / ${N}</text>` +
          `<text x="${cx}" y="${cy + 26}" text-anchor="middle" fill="var(--mute)" font-size="11" font-family="var(--sans)">Untouched by ${ggScrubYear}</text>` +
          `<text x="${cx}" y="${cy + 44}" text-anchor="middle" fill="var(--cobalt)" font-size="10.5" font-family="var(--mono)">${amendedCount} Amended</text>`;

        ggSvg.innerHTML = eternityArc + spokes;
        ggSvg.querySelectorAll("[data-gg-code]").forEach((el) => {
          el.addEventListener("click", () => {
            ggSelectedCode = el.getAttribute("data-gg-code");
            renderGgRing();
          });
          el.addEventListener("mouseenter", () => {
            ggSelectedCode = el.getAttribute("data-gg-code");
            updateGgInspector();
          });
        });

        if (ggYearLbl) ggYearLbl.textContent = String(ggScrubYear);
        if (ggSlider) ggSlider.value = String(ggScrubYear);
        updateGgInspector();

        if (ggMilestoneBox && ring.milestones) {
          const activeM = [...ring.milestones].reverse().find((m) => m.year <= ggScrubYear) || ring.milestones[0];
          ggMilestoneBox.innerHTML = `<strong>${activeM.year} · ${esc(activeM.label)}</strong> — ${esc(activeM.note)}`;
        }
      }

      function updateGgInspector() {
        const ring = F.grundgesetz_ring;
        if (!ggInsp || !ring) return;
        const a = ring.articles.find((x) => x.code === ggSelectedCode) || ring.articles[0];
        if (!a) return;
        const badge = a.eternity
          ? `<span class="badge gold">ETERNITY CLAUSE ART. 79(3)</span>`
          : (a.untouched ? `<span class="badge ok">UNTOUCHED SINCE 1949</span>` : `<span class="badge warn">${a.rev_count}x AMENDED (${(a.mod_years || []).join(", ") || a.first_mod_year || "Post-1949"})</span>`);
        const bverf = a.bverfge?.length ? `<div class="mono mute" style="font-size:0.78rem;margin-top:6px">BVerfG refs: ${esc(a.bverfge.join(" · "))}</div>` : "";
        ggInsp.innerHTML =
          `<div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin-bottom:6px">` +
          `<strong>${esc(a.art)} GG</strong> <span class="mute">(${esc(a.section)})</span> ${badge}` +
          `<span class="badge">${a.words} words</span></div>` +
          `<blockquote class="statute-quote" style="margin-top:6px">${esc(a.excerpt)}…</blockquote>${bverf}`;
      }

      if (ggMilestonePills && F.grundgesetz_ring?.milestones) {
        ggMilestonePills.innerHTML = F.grundgesetz_ring.milestones.map((m) =>
          `<button type="button" class="pill-btn ${m.year === 2025 ? "active" : ""}" data-gg-yr="${m.year}">${m.year}</button>`
        ).join("");
        ggMilestonePills.querySelectorAll("button").forEach((b) => {
          b.addEventListener("click", () => {
            ggScrubYear = Number(b.getAttribute("data-gg-yr"));
            ggMilestonePills.querySelectorAll("button").forEach((x) => x.classList.remove("active"));
            b.classList.add("active");
            renderGgRing();
          });
        });
      }
      ggSlider?.addEventListener("input", (e) => { ggScrubYear = Number(e.target.value); renderGgRing(); });
      renderGgRing();

      // Viz 3: Karlsruhe Cemetery & Live 2027 Countdowns (#3)
      const clockWrap = document.getElementById("karlsruheCountdowns");
      const kSenateSel = document.getElementById("karlsruheSenate");
      const kOutcomeSel = document.getElementById("karlsruheOutcome");
      const kSvg = document.getElementById("karlsruheGanttSvg");
      const kDetail = document.getElementById("karlsruheDetail");

      if (clockWrap && F.karlsruhe_cemetery?.pending_clocks) {
        const nowMs = Date.now();
        clockWrap.innerHTML = F.karlsruhe_cemetery.pending_clocks.map((cl) => {
          const tgtMs = Date.parse(cl.target_iso + "T00:00:00Z");
          const daysLeft = Math.max(0, Math.ceil((tgtMs - nowMs) / 86400000));
          return `<div class="countdown-card">
            <div style="display:flex;justify-content:space-between;align-items:baseline;gap:10px">
              <span class="kicker gold" style="margin:0">${esc(cl.docket)} · ${esc(cl.expected_window)}</span>
              <span class="countdown-days">${daysLeft}d</span>
            </div>
            <h4 style="margin:6px 0 4px 0">${esc(cl.statute)}</h4>
            <div class="mute" style="font-size:0.84rem">${esc(cl.topic)}</div>
          </div>`;
        }).join("");
      }

      function renderKarlsruheGantt() {
        const kc = F.karlsruhe_cemetery;
        if (!kSvg || !kc) return;
        const senFilter = kSenateSel?.value || "ALL";
        const outFilter = kOutcomeSel?.value || "ALL";
        const bars = kc.bars.filter((b) =>
          (senFilter === "ALL" || b.senate === senFilter) &&
          (outFilter === "ALL" || b.outcome === outFilter)
        ).slice(0, 26);

        const W = 940, padL = 165, padR = 32, padT = 24, padB = 26, rowH = 19;
        const H = padT + padB + Math.max(4, bars.length) * rowH;
        kSvg.setAttribute("viewBox", `0 0 ${W} ${H}`);
        const minY = 1870, maxY = 2026;
        const xOf = (y) => padL + ((Math.max(minY, Math.min(maxY, y)) - minY) / (maxY - minY)) * (W - padL - padR);

        let out = "";
        for (const yr of [1871, 1900, 1949, 1975, 2000, 2026]) {
          const x = xOf(yr).toFixed(1);
          out += `<line x1="${x}" y1="${padT}" x2="${x}" y2="${H - padB}" stroke="var(--rule)" />`;
          out += `<text x="${x}" y="${padT - 8}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">${yr}</text>`;
        }
        bars.forEach((b, idx) => {
          const y = padT + idx * rowH + 3;
          const x1 = xOf(b.enacted_year);
          const x2 = Math.max(x1 + 5, xOf(b.bverf_year));
          const col = b.outcome === "nichtig" ? "var(--crimson)" : (b.outcome === "unvereinbar" ? "var(--amber)" : "var(--emerald)");
          out += `<g class="k-bar" data-kidx="${idx}" style="cursor:pointer">`;
          out += `<text x="${padL - 8}" y="${y + 10}" text-anchor="end" fill="var(--ink)" font-size="10.5" font-family="var(--mono)">${esc(b.jurabk)} ${esc(b.enbez)}</text>`;
          out += `<rect x="${x1.toFixed(1)}" y="${y}" width="${(x2 - x1).toFixed(1)}" height="11" rx="2" fill="${col}" opacity="0.88" />`;
          out += `<circle cx="${x2.toFixed(1)}" cy="${y + 5.5}" r="3.5" fill="var(--ink)" />`;
          out += `</g>`;
        });
        kSvg.innerHTML = out;
        kSvg.querySelectorAll(".k-bar").forEach((g) => {
          g.addEventListener("click", () => {
            const b = bars[Number(g.getAttribute("data-kidx"))];
            if (b && kDetail) {
              kDetail.innerHTML =
                `<strong>${esc(b.jurabk)} ${esc(b.enbez)}</strong> · <span class="badge">${esc(b.docket)}</span> ` +
                `<span class="badge ${b.outcome === "nichtig" ? "warn" : b.outcome === "unvereinbar" ? "amber" : "ok"}">${esc(b.outcome)}</span> · ` +
                `Lifespan: <span class="mono">${b.enacted_year} → ${b.bverf_year} (${b.lifespan} yrs)</span><br>` +
                `<span class="mute">${esc(b.note)}</span>`;
            }
          });
        });
      }
      kSenateSel?.addEventListener("change", renderKarlsruheGantt);
      kOutcomeSel?.addEventListener("change", renderKarlsruheGantt);
      renderKarlsruheGantt();

      // Viz 4: State Power vs Citizen Rights (#14)
      const modSvg = document.getElementById("modalitySvg");
      const modToggleBtn = document.getElementById("toggleDarfBtn");
      const modReadout = document.getElementById("modalityReadout");
      let showDarfSeries = false;

      function renderModalityChart() {
        if (!modSvg || !F.decade_series) return;
        const rows = F.decade_series;
        const W = 940, H = 260, padL = 56, padR = 26, padT = 22, padB = 34;
        const series = [
          { key: "muss_per_10k", label: "muss / verpflichtet (Obligation)", color: "var(--amber)" },
          { key: "darf_nicht_per_10k", label: "darf nicht / verboten (Prohibition)", color: "var(--crimson)" },
          { key: "anspruch_per_10k", label: "Anspruch / Recht auf (Citizen Right)", color: "var(--emerald)" },
        ];
        if (showDarfSeries) {
          series.unshift({ key: "darf_per_10k", label: "darf / kann (Discretionary Permission)", color: "var(--cobalt)" });
        }
        const maxY = Math.max(12, ...rows.flatMap((r) => series.map((s) => r[s.key] || 0))) * 1.1;
        const xOf = (i) => padL + (i / Math.max(1, rows.length - 1)) * (W - padL - padR);
        const yOf = (v) => H - padB - (v / maxY) * (H - padT - padB);

        let out = "";
        for (let g = 0; g <= 4; g++) {
          const val = (maxY * g) / 4;
          const y = yOf(val).toFixed(1);
          out += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" />`;
          out += `<text x="${padL - 8}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">${val.toFixed(1)}</text>`;
        }
        rows.forEach((r, i) => {
          if (i % 2 === 0 || i === rows.length - 1) {
            out += `<text x="${xOf(i).toFixed(1)}" y="${H - 12}" text-anchor="middle" fill="var(--mute)" font-size="10" font-family="var(--mono)">${esc(r.decade)}</text>`;
          }
        });
        series.forEach((s) => {
          const dPath = rows.map((r, i) => `${i === 0 ? "M" : "L"}${xOf(i).toFixed(1)},${yOf(r[s.key] || 0).toFixed(1)}`).join(" ");
          out += `<path d="${dPath}" fill="none" stroke="${s.color}" stroke-width="2.4" />`;
          rows.forEach((r, i) => {
            out += `<circle cx="${xOf(i).toFixed(1)}" cy="${yOf(r[s.key] || 0).toFixed(1)}" r="3.4" fill="${s.color}" data-dec-idx="${i}" style="cursor:pointer" />`;
          });
        });
        modSvg.innerHTML = out;
        modSvg.querySelectorAll("[data-dec-idx]").forEach((c) => {
          c.addEventListener("mouseenter", () => {
            const r = rows[Number(c.getAttribute("data-dec-idx"))];
            if (r && modReadout) {
              modReadout.innerHTML = `<strong>${esc(r.decade)}</strong> (${r.statutes} statutes, ${r.norms.toLocaleString()} norms) — ` +
                `<span class="caution mono">muss: ${r.muss_per_10k}</span> · ` +
                `<span class="danger mono">darf nicht: ${r.darf_nicht_per_10k}</span> · ` +
                `<span class="pass mono">Anspruch: ${r.anspruch_per_10k}</span> · ` +
                `<span class="mono" style="color:var(--cobalt)">darf: ${r.darf_per_10k}</span> per 10k words`;
            }
          });
        });
      }
      modToggleBtn?.addEventListener("click", () => {
        showDarfSeries = !showDarfSeries;
        modToggleBtn.textContent = showDarfSeries ? "Hide 'darf / kann' (Zoom In)" : "Overlay 'darf / kann' Series";
        renderModalityChart();
      });
      renderModalityChart();

      // =========================================================================
      // ACT II — THE BROKEN CODEBASE
      // =========================================================================
      // Viz 5: Full 6,153-Law "Jenga" Simulator (#5)
      const cRows = F.compact_6153.rows;
      const cEdges = F.compact_6153.edges;
      const slugToIdx6153 = {};
      const revAdj6153 = Array.from({ length: cRows.length }, () => []);
      cRows.forEach((r, idx) => { slugToIdx6153[r[0]] = idx; });
      cEdges.forEach(([src, tgt]) => {
        if (revAdj6153[tgt]) revAdj6153[tgt].push(src);
      });

      const jengaCanvas = document.getElementById("jengaCanvas");
      const jengaPresets = document.getElementById("jengaPresets");
      const jengaSearch = document.getElementById("jengaSearch");
      const jengaReadout = document.getElementById("jengaReadout");
      const jengaTopCallers = document.getElementById("jengaTopCallers");
      let jengaTargetIdx = slugToIdx6153["bgb"] ?? 0;
      let jengaHop1 = new Set();
      let jengaHop2 = new Set();

      // Order tile display sorted descending by in-degree so dense core sits top-left cleanly
      const jengaDisplayOrder = cRows.map((r, idx) => ({ idx, inDeg: r[6], norms: r[2] }))
        .sort((a, b) => b.inDeg - a.inDeg || b.norms - a.norms)
        .map((x) => x.idx);
      const jengaTilePos = new Int32Array(cRows.length);
      jengaDisplayOrder.forEach((origIdx, dispIdx) => { jengaTilePos[origIdx] = dispIdx; });

      function drawJengaCanvas() {
        if (!jengaCanvas) return;
        const dpr = Math.min(window.devicePixelRatio || 1, 2);
        const rect = jengaCanvas.getBoundingClientRect();
        const W = Math.max(320, Math.floor(rect.width));
        const cols = 108;
        const rowsGrid = Math.ceil(cRows.length / cols); // 57
        const cellW = W / cols;
        const cellH = 4.6;
        const H = Math.ceil(rowsGrid * cellH + 8);
        jengaCanvas.style.height = H + "px";
        jengaCanvas.width = W * dpr;
        jengaCanvas.height = H * dpr;
        const ctx = jengaCanvas.getContext("2d");
        ctx.scale(dpr, dpr);
        ctx.clearRect(0, 0, W, H);

        const cCrimson = getCssVar("--crimson");
        const cAmber = getCssVar("--amber");
        const cGold = getCssVar("--gold");
        const cRule = getCssVar("--rule");

        for (let disp = 0; disp < jengaDisplayOrder.length; disp++) {
          const orig = jengaDisplayOrder[disp];
          const gx = (disp % cols) * cellW;
          const gy = 4 + Math.floor(disp / cols) * cellH;
          if (orig === jengaTargetIdx) ctx.fillStyle = cGold;
          else if (jengaHop1.has(orig)) ctx.fillStyle = cCrimson;
          else if (jengaHop2.has(orig)) ctx.fillStyle = cAmber;
          else ctx.fillStyle = cRule;
          ctx.fillRect(gx, gy, Math.max(1, cellW - 0.7), cellH - 0.8);
        }
      }
      drawJengaFn = drawJengaCanvas;

      function selectJengaStatute(slug, skipHash) {
        const idx = slugToIdx6153[slug];
        if (idx === undefined) return;
        jengaTargetIdx = idx;
        jengaHop1 = new Set(revAdj6153[idx].filter((s) => s !== idx));
        jengaHop2 = new Set();
        jengaHop1.forEach((h1) => {
          revAdj6153[h1].forEach((h2) => {
            if (h2 !== idx && !jengaHop1.has(h2)) jengaHop2.add(h2);
          });
        });

        const row = cRows[idx];
        const brokenTotal = jengaHop1.size + jengaHop2.size;
        const brokenPct = ((brokenTotal * 100) / cRows.length).toFixed(1);
        let affectedNorms = row[2];
        jengaHop1.forEach((i) => { affectedNorms += cRows[i][2]; });
        jengaHop2.forEach((i) => { affectedNorms += cRows[i][2]; });

        const inCites = cEdges.filter((e) => e[1] === idx).reduce((acc, e) => acc + e[2], 0);
        window.NORMVM_STATE.jenga = {
          slug: row[0],
          jurabk: row[1],
          callers: jengaHop1.size,
          hop2: jengaHop2.size,
          brokenTotal,
          brokenPct,
          inCites,
        };
        if (!skipHash && Share.setHashParam) Share.setHashParam("repeal", row[0]);

        jengaPresets?.querySelectorAll("button").forEach((b) =>
          b.classList.toggle("active", b.getAttribute("data-jenga") === row[0])
        );
        if (jengaReadout) {
          jengaReadout.innerHTML =
            `<div class="metric-sm"><div class="lbl">Pulled Statute</div><div class="val">${esc(row[1])} (${esc(row[0])})</div></div>` +
            `<div class="metric-sm"><div class="lbl">1st-Order Callers (Crimson)</div><div class="val danger">${jengaHop1.size.toLocaleString()} laws</div></div>` +
            `<div class="metric-sm"><div class="lbl">2nd-Order Cascade (Amber)</div><div class="val" style="color:var(--amber)">${jengaHop2.size.toLocaleString()} laws</div></div>` +
            `<div class="metric-sm"><div class="lbl">Corpus Blast Radius</div><div class="val">${brokenTotal.toLocaleString()} / ${cRows.length.toLocaleString()} (${brokenPct}%)</div></div>` +
            `<div class="metric-sm"><div class="lbl">Active Norms Impacted</div><div class="val">${affectedNorms.toLocaleString()} (${inCites.toLocaleString()} cites)</div></div>`;
        }
        if (jengaTopCallers) {
          const top1 = Array.from(jengaHop1).sort((a, b) => cRows[b][2] - cRows[a][2]).slice(0, 14);
          jengaTopCallers.innerHTML = top1.map((i) =>
            `<button type="button" class="pill-btn" data-jenga-jump="${esc(cRows[i][0])}">${esc(cRows[i][1])} (${cRows[i][2]} norms)</button>`
          ).join("");
          jengaTopCallers.querySelectorAll("[data-jenga-jump]").forEach((b) => {
            b.addEventListener("click", () => selectJengaStatute(b.getAttribute("data-jenga-jump")));
          });
        }
        drawJengaCanvas();
      }

      if (jengaPresets) {
        const jList = ["bgb", "bbig_2005", "gg", "ao_1977", "zpo", "stgb", "hgb", "inso"];
        jengaPresets.innerHTML = jList.map((s) => {
          const idx = slugToIdx6153[s];
          const r = idx !== undefined ? cRows[idx] : null;
          return `<button type="button" class="pill-btn ${s === "bgb" ? "active" : ""}" data-jenga="${s}">${r ? `${esc(r[1])} (${r[6]})` : s}</button>`;
        }).join("");
        jengaPresets.querySelectorAll("button").forEach((b) => {
          b.addEventListener("click", () => selectJengaStatute(b.getAttribute("data-jenga")));
        });
      }
      jengaSearch?.addEventListener("input", () => {
        const q = jengaSearch.value.trim().toLowerCase();
        if (!q) return;
        const exact = cRows.find((r) => r[0].toLowerCase() === q || r[1].toLowerCase() === q);
        const partial = exact || cRows.find((r) => r[0].toLowerCase().includes(q) || r[1].toLowerCase().includes(q));
        if (partial) selectJengaStatute(partial[0]);
      });
      jengaCanvas?.addEventListener("click", (e) => {
        const rect = jengaCanvas.getBoundingClientRect();
        const cols = 108;
        const cellW = rect.width / cols;
        const cellH = 4.6;
        const c = Math.floor((e.clientX - rect.left) / cellW);
        const r = Math.floor((e.clientY - rect.top - 4) / cellH);
        const disp = r * cols + c;
        if (disp >= 0 && disp < jengaDisplayOrder.length) {
          const orig = jengaDisplayOrder[disp];
          selectJengaStatute(cRows[orig][0]);
        }
      });
      selectJengaStatute("bgb", true);
      window.NORMVM_HASH_HANDLERS.repeal = (slug, scroll) => {
        selectJengaStatute(slug, true);
        if (scroll) document.getElementById("act2-jenga")?.scrollIntoView({ behavior: "smooth" });
      };

      // Searchable 6,153-Law Corpus Inspector (Top 240+ slice)
      let inspSort = "norms";
      let inspQuery = "";
      const inspBody = document.getElementById("inspectorBody");
      const inspDetail = document.getElementById("inspectorDetail");
      const inspInput = document.getElementById("inspectorSearch");

      function renderInspector() {
        if (!inspBody) return;
        const q = inspQuery.trim().toLowerCase();
        let list = D.statutes.filter((s) =>
          !q || s.slug.toLowerCase().includes(q) || s.jurabk.toLowerCase().includes(q) || s.title.toLowerCase().includes(q)
        );
        if (inspSort === "norms") list.sort((a, b) => b.active_norms - a.active_norms);
        else if (inspSort === "bugs") list.sort((a, b) => b.bugs - a.bugs || b.unidx_eur - a.unidx_eur);
        else if (inspSort === "impact") list.sort((a, b) => b.score - a.score || b.in_callers - a.in_callers);
        else if (inspSort === "defeaters") list.sort((a, b) => b.defeaters - a.defeaters);
        else if (inspSort === "verified") {
          const order = { D4: 4, D3: 3, D2: 2, D1: 1 };
          list.sort((a, b) => (order[b.depth] - order[a.depth]) || (b.active_norms - a.active_norms));
        }
        const shown = list.slice(0, 16);
        inspBody.innerHTML = shown.map((s) => {
          const f2 = s.v2[0] + s.v2[1] + s.v2[2];
          const pct = s.active_norms > 0 ? ((f2 * 100) / s.active_norms).toFixed(1) + "%" : "0.0%";
          const dCls = s.depth === "D4" ? "d4" : s.depth === "D3" ? "d3" : "";
          return `<tr class="clickable" data-slug="${esc(s.slug)}">
            <td><strong>${esc(s.jurabk)}</strong> <span class="mute mono" style="font-size:0.74rem">${esc(s.slug)}</span></td>
            <td>${esc(s.title)}</td>
            <td class="num">${s.active_norms.toLocaleString()}</td>
            <td class="num">${pct}</td>
            <td class="num">${s.defeaters.toLocaleString()}</td>
            <td class="num">${s.dm}</td>
            <td class="num">${s.dangling}</td>
            <td class="num">${s.sunset}</td>
            <td><span class="badge ${dCls}">${esc(s.depth)}</span></td>
          </tr>`;
        }).join("");
        inspBody.querySelectorAll("tr").forEach((tr) => {
          tr.addEventListener("click", () => {
            const s = D.statutes.find((x) => x.slug === tr.getAttribute("data-slug"));
            if (!s || !inspDetail) return;
            inspDetail.innerHTML =
              `<strong>${esc(s.jurabk)} (${esc(s.slug)})</strong> · Power-Law Rank #${s.rank} · ` +
              `In-Callers: <span class="mono">${s.in_callers}</span> · ` +
              `Legal Definitions: <span class="mono">${s.legal_defs}</span> · ` +
              `v1 Arithmetic: <span class="mono">${s.v1[0]}/${s.active_norms}</span> · ` +
              `v2 Frontier: <span class="mono">${s.v2[0] + s.v2[1] + s.v2[2]}/${s.active_norms}</span> · ` +
              `Unindexed EUR candidates: <span class="mono">${s.unidx_eur}</span>`;
          });
        });
      }
      document.querySelectorAll("[data-insp-sort]").forEach((btn) => {
        btn.addEventListener("click", () => {
          document.querySelectorAll("[data-insp-sort]").forEach((b) => b.classList.remove("active"));
          btn.classList.add("active");
          inspSort = btn.getAttribute("data-insp-sort");
          renderInspector();
        });
      });
      inspInput?.addEventListener("input", () => { inspQuery = inspInput.value; renderInspector(); });
      renderInspector();

      // Viz 6: DM Scatter & Dead-Pointer Museum with Copy BMJ Bug Report (#6 + #22)
      function drawScatter() {
        const svg = document.getElementById("dmScatterSvg");
        const out = document.getElementById("scatterReadout");
        if (!svg) return;
        const pts = D.tidbits.scatter_points;
        const W = 940, H = 330, padL = 56, padR = 24, padT = 22, padB = 38;
        const minY = 1950, maxY = 2026;
        const minLog = -0.3, maxLog = 7.4;
        const xOf = (yr) => padL + ((Math.max(minY, Math.min(maxY, yr)) - minY) / (maxY - minY)) * (W - padL - padR);
        const yOf = (val) => H - padB - ((Math.log10(Math.max(0.5, val)) - minLog) / (maxLog - minLog)) * (H - padT - padB);

        let grid = "";
        for (const yr of [1960, 1980, 1995, 2002, 2015, 2025]) {
          const x = xOf(yr).toFixed(1);
          grid += `<line x1="${x}" y1="${padT}" x2="${x}" y2="${H - padB}" stroke="var(--rule)" stroke-dasharray="${yr === 2002 ? "4,3" : "none"}" />`;
          grid += `<text x="${x}" y="${H - 14}" fill="var(--mute)" font-size="11" text-anchor="middle" font-family="var(--mono)">${yr}</text>`;
        }
        grid += `<text x="${xOf(2002).toFixed(1)}" y="${padT - 6}" fill="var(--crimson)" font-size="10" text-anchor="middle" font-family="var(--mono)">2002 Euro Cutover</text>`;

        for (const [val, lbl] of [[1, "1"], [10, "10"], [100, "100"], [1000, "1k"], [10000, "10k"], [100000, "100k"], [1000000, "1M"], [10000000, "10M"]]) {
          const y = yOf(val).toFixed(1);
          grid += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" />`;
          grid += `<text x="${padL - 8}" y="${Number(y) + 4}" fill="var(--mute)" font-size="11" text-anchor="end" font-family="var(--mono)">${lbl}</text>`;
        }

        const dots = pts.map((p, i) => {
          const cx = xOf(p.year).toFixed(1);
          const cy = yOf(p.val).toFixed(1);
          const col = p.cat === "dm_post2001" ? "var(--crimson)" : (p.cat === "dm_pre_euro" ? "var(--amber)" : "var(--cobalt)");
          const r = p.anchor ? 6.5 : 4.2;
          const flip = Number(cx) > 700;
          const lx = flip ? Number(cx) - 8 : Number(cx) + 8;
          const anc = flip ? "end" : "start";
          const lbl = p.anchor ? `<text x="${lx}" y="${Number(cy) + 3}" text-anchor="${anc}" fill="var(--ink)" font-size="10.5" font-family="var(--sans)">${esc(p.label)}</text>` : "";
          return `<g class="scatter-pt" data-idx="${i}" style="cursor:pointer"><circle cx="${cx}" cy="${cy}" r="${r}" fill="${col}" stroke="var(--bg)" stroke-width="1.2" opacity="${p.anchor ? 1 : 0.85}" />${lbl}</g>`;
        }).join("");

        svg.innerHTML = grid + dots;
        svg.querySelectorAll(".scatter-pt").forEach((g) => {
          g.addEventListener("click", () => {
            const p = pts[Number(g.getAttribute("data-idx"))];
            if (p && out) {
              out.innerHTML = `<strong>${esc(p.slug)} ${esc(p.enbez)}</strong> (${p.year}) — <span class="mono">${esc(p.raw)}</span> · ${esc(p.snippet)}`;
            }
          });
        });
      }
      drawScatter();

      // Dead-Pointer Museum with 1-click Copy BMJ Bug Report
      const bugBody = document.getElementById("danglingTableBody");
      const bugFilter = document.getElementById("danglingFilter");
      const bugSearch = document.getElementById("danglingSearch");
      function renderDanglingMuseum() {
        if (!bugBody || !F.dangling_findings) return;
        const typ = bugFilter?.value || "ALL";
        const q = (bugSearch?.value || "").trim().toLowerCase();
        const filtered = F.dangling_findings.filter((x) =>
          (typ === "ALL" || x.type === typ) &&
          (!q || x.jurabk.toLowerCase().includes(q) || x.src.toLowerCase().includes(q) || x.tgt.toLowerCase().includes(q) || x.snippet.toLowerCase().includes(q))
        );
        let rows = filtered;
        if (!q) {
          const seenLaw = {};
          rows = filtered.filter((x) => {
            seenLaw[x.jurabk] = (seenLaw[x.jurabk] || 0) + 1;
            return seenLaw[x.jurabk] <= 2;
          });
        }
        rows = rows.slice(0, 12);

        bugBody.innerHTML = rows.map((x, idx) => `
          <tr>
            <td><strong>${esc(x.jurabk)}</strong> <span class="mono">${esc(x.src)}</span></td>
            <td class="mono danger">→ ${esc(x.tgt)}</td>
            <td><span class="badge warn">${esc(x.type)}</span><br><span class="mute" style="font-size:0.78rem">${esc(x.snippet)}</span></td>
            <td><button type="button" class="share-btn" data-bmj-idx="${idx}">Copy BMJ Bug Report</button></td>
          </tr>
        `).join("");

        bugBody.querySelectorAll("[data-bmj-idx]").forEach((btn) => {
          btn.addEventListener("click", () => {
            const item = rows[Number(btn.getAttribute("data-bmj-idx"))];
            if (!item) return;
            const report =
              `BMJ / NormVM Statutory Reference Bug Report\n` +
              `Statute: ${item.jurabk} (${item.slug}) ${item.src}\n` +
              `Broken Target: ${item.tgt}\n` +
              `Classification: ${item.type} — ${item.reason}\n` +
              `Pinned XML SHA-256 prefix: ${item.sha}\n` +
              `Excerpt: "${item.snippet}"\n` +
              `Source Corpus: QuantLaw/gesetze-im-internet@${F.corpus_pin}`;
            if (navigator.clipboard && navigator.clipboard.writeText) {
              navigator.clipboard.writeText(report).catch(() => {});
            }
            btn.textContent = "Copied Report ✓";
            setTimeout(() => { btn.textContent = "Copy BMJ Bug Report"; }, 1800);
          });
        });
      }
      bugFilter?.addEventListener("change", renderDanglingMuseum);
      bugSearch?.addEventListener("input", renderDanglingMuseum);
      renderDanglingMuseum();

      // Viz 7: Statutory DNA Barcodes + 4-Panel Decade Seismograph (#7)
      const dnaContainer = document.getElementById("dnaBarcodesContainer");
      const dnaInspector = document.getElementById("dnaBarInspector");
      if (dnaContainer && F.dna_barcodes) {
        const order = ["gg", "bgb", "stgb", "hgb", "inso", "ao_1977", "estg", "sgb_2"];
        dnaContainer.innerHTML = order.filter((k) => F.dna_barcodes[k]).map((k) => {
          const d = F.dna_barcodes[k];
          const barsHtml = d.bars.map((b, bi) => {
            const sc = b[1];
            const col = sc >= 80 ? "var(--crimson)" : sc >= 55 ? "var(--amber)" : sc >= 35 ? "var(--cobalt)" : "var(--emerald)";
            return `<div class="dna-cell" style="background:${col}" data-dna-code="${k}" data-dna-idx="${bi}" title="${esc(b[0])}: score ${sc}"></div>`;
          }).join("");
          return `<div class="dna-row">
            <div><strong>${esc(d.jurabk)}</strong> <span class="mute mono" style="font-size:0.75rem">${d.year}</span><br><span class="mute" style="font-size:0.75rem">${d.norm_count} norms · WSTF ${d.wstf}</span></div>
            <div class="dna-strip">${barsHtml}</div>
            <div class="num"><strong>${d.avg_score}</strong><br><span class="mute" style="font-size:0.72rem">avg score</span></div>
          </div>`;
        }).join("");

        const showDnaBar = (k, bi) => {
          const d = F.dna_barcodes[k];
          const b = d?.bars[bi];
          if (!d || !b || !dnaInspector) return;
          const m = d.monsters?.[0];
          dnaInspector.innerHTML =
            `<strong>${esc(d.jurabk)} ${esc(b[0])}</strong> · Complexity Score: <span class="mono">${b[1]}</span> · ` +
            `<span class="mono">${b[2]} words</span>, <span class="mono">${b[3]} Absätze</span>, <span class="mono">${b[4]} citations</span>` +
            `<blockquote class="statute-quote" style="margin-top:8px">${esc(b[5])}…</blockquote>` +
            (m ? `<div class="mute" style="font-size:0.8rem;margin-top:6px">Biggest Monster Clause in ${esc(d.jurabk)}: <strong>${esc(m.e)}</strong> (${esc(m.t)}) — ${m.w.toLocaleString()} words, ${m.cites} citations, score ${m.score}</div>` : "");
        };
        dnaContainer.querySelectorAll(".dna-cell").forEach((el) => {
          el.addEventListener("mouseenter", () => showDnaBar(el.getAttribute("data-dna-code"), Number(el.getAttribute("data-dna-idx"))));
          el.addEventListener("click", () => showDnaBar(el.getAttribute("data-dna-code"), Number(el.getAttribute("data-dna-idx"))));
        });
        showDnaBar("estg", 0);
      }

      const seismoSvg = document.getElementById("seismographSvg");
      if (seismoSvg && F.decade_series) {
        const rows = F.decade_series;
        const panels = [
          { key: "avg_words_per_sentence", title: "Avg Words / Sentence", color: "var(--crimson)" },
          { key: "exception_per_10k", title: "Exceptions / 10k Words", color: "var(--amber)" },
          { key: "cites_per_10k", title: "Cross-Citations / 10k Words", color: "var(--cobalt)" },
          { key: "norms", title: "Active Norms Surviving", color: "var(--emerald)" },
        ];
        const W = 940, H = 220, pw = 215, ph = 155, gap = 16;
        let out = "";
        panels.forEach((p, pi) => {
          const ox = 16 + pi * (pw + gap);
          const oy = 32;
          const maxV = Math.max(1, ...rows.map((r) => r[p.key] || 0));
          out += `<rect x="${ox}" y="${oy}" width="${pw}" height="${ph}" fill="var(--surface)" stroke="var(--rule)" />`;
          out += `<text x="${ox + 8}" y="${oy - 10}" fill="var(--ink)" font-size="11" font-weight="700" font-family="var(--sans)">${esc(p.title)}</text>`;
          const dPath = rows.map((r, i) => {
            const x = ox + 10 + (i / Math.max(1, rows.length - 1)) * (pw - 20);
            const y = oy + ph - 14 - ((r[p.key] || 0) / maxV) * (ph - 28);
            return `${i === 0 ? "M" : "L"}${x.toFixed(1)},${y.toFixed(1)}`;
          }).join(" ");
          out += `<path d="${dPath}" fill="none" stroke="${p.color}" stroke-width="2" />`;
          const first = rows[0], last = rows[rows.length - 1];
          out += `<text x="${ox + 8}" y="${oy + ph + 15}" fill="var(--mute)" font-size="9.5" font-family="var(--mono)">${esc(first.decade)}: ${first[p.key]}</text>`;
          out += `<text x="${ox + pw - 8}" y="${oy + ph + 15}" text-anchor="end" fill="${p.color}" font-size="9.5" font-weight="700" font-family="var(--mono)">${esc(last.decade)}: ${last[p.key]}</text>`;
        });
        seismoSvg.innerHTML = out;
      }

      // Viz 8: 16-Bundesländer Fragmentation 4x4 Tile Matrix (#8)
      const laenderGrid = document.getElementById("laenderGrid");
      const laenderDetail = document.getElementById("laenderDetail");
      let laenderMode = "fronleichnam";
      let activeLandCode = "DE-BY";
      const GEO_ORDER_4X4 = [
        "DE-SH", "DE-HH", "DE-MV", "DE-BB",
        "DE-HB", "DE-NI", "DE-BE", "DE-ST",
        "DE-NW", "DE-HE", "DE-TH", "DE-SN",
        "DE-RP", "DE-SL", "DE-BW", "DE-BY",
      ];

      function renderLaenderMatrix() {
        if (!laenderGrid || !F.laender_matrix) return;
        const byCode = {};
        F.laender_matrix.forEach((x) => { byCode[x.code] = x; });
        laenderGrid.innerHTML = GEO_ORDER_4X4.map((code) => {
          const st = byCode[code];
          if (!st) return "";
          let cls = "";
          let badge = "";
          if (laenderMode === "fronleichnam") {
            cls = st.fronleichnam ? "shift" : "";
            badge = st.fronleichnam ? `<span class="badge warn">+1d BGB § 193</span>` : `<span class="badge">Workday</span>`;
          } else if (laenderMode === "buss") {
            cls = st.buss_bettag ? "sn-shift" : "";
            badge = st.buss_bettag ? `<span class="badge amber">+1d Saxony Only</span>` : `<span class="badge">Workday</span>`;
          } else {
            cls = st.grest_bps <= 350 ? "low-tax" : st.grest_bps >= 650 ? "high-tax" : "mid-tax";
            badge = `<span class="badge ${st.grest_bps <= 350 ? "ok" : st.grest_bps >= 650 ? "warn" : "amber"}">${(st.grest_bps / 100).toFixed(1)}% · €${st.grest_500k_eur.toLocaleString()}</span>`;
          }
          const isAct = st.code === activeLandCode ? "active" : "";
          return `<button type="button" class="land-tile ${cls} ${isAct}" data-land="${esc(st.code)}">
            <div style="display:flex;justify-content:space-between;align-items:center;gap:6px">
              <strong class="mono">${esc(st.code)}</strong>
              ${badge}
            </div>
            <div style="font-size:0.86rem;font-weight:600;margin-top:4px">${esc(st.name)}</div>
            <div class="mute" style="font-size:0.74rem">${esc(st.statute)} · ${st.holiday_count} holidays</div>
          </button>`;
        }).join("");

        laenderGrid.querySelectorAll("[data-land]").forEach((btn) => {
          btn.addEventListener("click", () => {
            activeLandCode = btn.getAttribute("data-land");
            renderLaenderMatrix();
          });
        });

        const cur = byCode[activeLandCode] || F.laender_matrix[0];
        const hInfo = D.holidays_2026.find((x) => x.code === cur.code);
        if (laenderDetail && cur) {
          const holChips = (hInfo?.holidays || []).map((h) => `<span class="badge" style="margin:2px 4px 2px 0">${esc(h.date)} ${esc(h.name)}</span>`).join("");
          laenderDetail.innerHTML =
            `<strong>${esc(cur.name)} (${esc(cur.code)})</strong> · ${esc(cur.statute)} · ` +
            `2026 GrESt: <span class="mono">${(cur.grest_bps / 100).toFixed(1)}%</span> (€${cur.grest_500k_eur.toLocaleString()} on €500k home, ` +
            `<span class="${cur.grest_delta_vs_by_eur > 0 ? "danger" : "pass"}">+€${cur.grest_delta_vs_by_eur.toLocaleString()}</span> vs Bavaria/Saxony) · ` +
            `<span class="mute">${esc(F.grest_note || "")}</span><div style="margin-top:8px">${holChips}</div>`;
        }
      }
      document.querySelectorAll("[data-laender-mode]").forEach((b) => {
        b.addEventListener("click", () => {
          document.querySelectorAll("[data-laender-mode]").forEach((x) => x.classList.remove("active"));
          b.classList.add("active");
          laenderMode = b.getAttribute("data-laender-mode");
          renderLaenderMatrix();
        });
      });
      renderLaenderMatrix();

      // Viz 9: Infinite Rabbit Hole Unroller (#20) + Zombie Sunset Tracker (#21)
      const rhTabs = document.getElementById("rabbitTabs");
      const rhTimeline = document.getElementById("rabbitTimeline");
      const rhOdometer = document.getElementById("rabbitOdometer");
      let activeRhIdx = 0;
      let shownHops = 2;

      function renderRabbitHole() {
        const holes = F.rabbit_holes || [];
        const cur = holes[activeRhIdx];
        if (!cur || !rhTimeline) return;
        rhTabs?.querySelectorAll("button").forEach((b, i) => b.classList.toggle("active", i === activeRhIdx));
        shownHops = Math.min(cur.hops.length, Math.max(1, shownHops));
        const visible = cur.hops.slice(0, shownHops);
        const totalWords = visible.reduce((a, h) => a + (h.words || 0), 0);

        if (rhOdometer) {
          rhOdometer.innerHTML =
            `Hops unrolled: <span class="mono">${shownHops}/${cur.hops.length}</span> · ` +
            `Cumulative Word Odometer: <span class="mono caution">${totalWords.toLocaleString()} words</span> ` +
            (cur.has_cycle ? `<span class="badge warn">SOLE CORPUS CYCLE DETECTED</span>` : "");
        }
        rhTimeline.innerHTML = visible.map((h, i) => `
          <div class="rabbit-hop ${h.sha === "DANGLING_404" ? "dead" : ""}">
            <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;margin-bottom:4px">
              <strong>Hop ${i + 1}: ${esc(h.jurabk)} ${esc(h.enbez)}</strong>
              <span><span class="badge">${h.words} words</span> <span class="badge">${esc(h.sha)}</span></span>
            </div>
            <div class="mute" style="font-size:0.84rem">${esc(h.excerpt)}…</div>
          </div>
        `).join("");
      }
      if (rhTabs && F.rabbit_holes) {
        rhTabs.innerHTML = F.rabbit_holes.map((r, i) =>
          `<button type="button" class="pill-btn ${i === 0 ? "active" : ""}" data-rh="${i}">${esc(r.title.split("(")[0].trim())}</button>`
        ).join("");
        rhTabs.querySelectorAll("button").forEach((b) => {
          b.addEventListener("click", () => {
            activeRhIdx = Number(b.getAttribute("data-rh"));
            shownHops = 2;
            renderRabbitHole();
          });
        });
      }
      document.getElementById("rabbitNextBtn")?.addEventListener("click", () => { shownHops++; renderRabbitHole(); });
      document.getElementById("rabbitAllBtn")?.addEventListener("click", () => { shownHops = 99; renderRabbitHole(); });
      document.getElementById("rabbitResetBtn")?.addEventListener("click", () => { shownHops = 1; renderRabbitHole(); });
      renderRabbitHole();

      // Zombie Sunset Tracker (#21)
      const zBody = document.getElementById("zombieBody");
      const zSearch = document.getElementById("zombieSearch");
      const zSort = document.getElementById("zombieSort");
      function renderZombies() {
        if (!zBody || !F.zombie_sunsets) return;
        const q = (zSearch?.value || "").trim().toLowerCase();
        const sortBy = zSort?.value || "overdue";
        let list = F.zombie_sunsets.filter((z) =>
          !q || z.jurabk.toLowerCase().includes(q) || z.enbez.toLowerCase().includes(q) || z.titel.toLowerCase().includes(q) || z.snippet.toLowerCase().includes(q)
        );
        if (sortBy === "overdue") list.sort((a, b) => b.years_overdue - a.years_overdue);
        else if (sortBy === "recent") list.sort((a, b) => b.year - a.year);
        else list.sort((a, b) => a.jurabk.localeCompare(b.jurabk));

        zBody.innerHTML = list.slice(0, 15).map((z) => `
          <tr>
            <td><strong>${esc(z.jurabk)}</strong> <span class="mono">${esc(z.enbez)}</span></td>
            <td class="mono">${esc(z.date)}</td>
            <td class="num danger">${z.years_overdue} yrs</td>
            <td><span class="badge warn">${esc(z.marker)}</span> ${esc(z.titel)}<br><span class="mute" style="font-size:0.78rem">${esc(z.snippet)}…</span></td>
          </tr>
        `).join("");
      }
      zSearch?.addEventListener("input", renderZombies);
      zSort?.addEventListener("change", renderZombies);
      renderZombies();

      // =========================================================================
      // ACT III — WHERE THE MATH HURTS REAL PEOPLE
      // =========================================================================
      // Viz 10: +€1 Trap Cliff Explorer (#9) + VC Waterfall Paradox
      let cliffMode = "bkgg"; // 'bkgg' or 'erbstg'
      let bkggGrossEur = 2007;
      let erbstgValEur = 89999999;
      let wfMode = "both"; // 'both', 'cliff', 'gessi'
      const cliffReadout = document.getElementById("cliffTrapReadout");
      const cliffTitle = document.getElementById("cliffTrapTitle");

      function renderCliffTrap(skipHash) {
        if (!cliffReadout) return;
        document.querySelectorAll("[data-cliff-preset]").forEach((b) =>
          b.classList.toggle("active", b.getAttribute("data-cliff-preset") === cliffMode)
        );
        if (cliffMode === "bkgg") {
          const pts = F.transfer_mountains?.[0]?.points || [];
          const p = pts.find((x) => x.gross_eur === bkggGrossEur) || pts.find((x) => x.gross_eur === 2007) || pts[0];
          const pPrev = pts.find((x) => x.gross_eur === 2007);
          const pNext = pts.find((x) => x.gross_eur === 2008);
          const isPost = bkggGrossEur >= 2008;
          if (cliffTitle) cliffTitle.textContent = "Preset A · Family Welfare Cliff (BKGG § 6a + WoGG + SGB II): €2,007 ↔ €2,008 Gross Wage";
          cliffReadout.innerHTML = p ? `
            <div class="metric-sm"><div class="lbl">Monthly Gross Wage</div><div class="val">€${p.gross_eur.toLocaleString()}</div></div>
            <div class="metric-sm"><div class="lbl">Net Disposable Cash</div><div class="val ${isPost ? "danger" : "pass"}">${fmtEurCents(p.net_cents)}</div></div>
            <div class="metric-sm"><div class="lbl">Kinderzuschlag (KiZ)</div><div class="val ${p.kiz_cents > 0 ? "pass" : "danger"}">${fmtEurCents(p.kiz_cents)}</div></div>
            <div class="metric-sm"><div class="lbl">Wohngeld (WoGG)</div><div class="val">${fmtEurCents(p.wogg_cents)}</div></div>
            <div class="metric-sm"><div class="lbl">+€1 Cliff Delta</div><div class="val danger">${isPost && pPrev && pNext ? fmtEurCents(pNext.net_cents - pPrev.net_cents) + " (10,064% EMTR)" : "At Pre-Cliff Edge (€2,007)"}</div></div>
          ` : "";
          window.NORMVM_STATE.cliff = { mode: "bkgg" };
        } else {
          const r = evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgValEur) * 100n, optionsverschonung: true, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: 0 });
          const rPrev = evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgValEur - 1) * 100n, optionsverschonung: true, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: 0 });
          const delta = r.final_tax_cents - rPrev.final_tax_cents;
          if (cliffTitle) cliffTitle.textContent = "Preset B · Business Succession Cliff (ErbStG § 13c Abs. 1 S. 2): €89,999,999 ↔ €90,000,000";
          cliffReadout.innerHTML = `
            <div class="metric-sm"><div class="lbl">Business Valuation</div><div class="val">€${erbstgValEur.toLocaleString()}</div></div>
            <div class="metric-sm"><div class="lbl">Optionsverschonung</div><div class="val ${r.verschonung_bps === 0n ? "danger" : "pass"}">${fmtBpsPct(r.verschonung_bps)}</div></div>
            <div class="metric-sm"><div class="lbl">Final ErbStG Tax</div><div class="val danger">${fmtEurCents(r.final_tax_cents)}</div></div>
            <div class="metric-sm"><div class="lbl">Effective Tax Rate</div><div class="val">${fmtBpsPct(r.effective_tax_rate_bps)}</div></div>
            <div class="metric-sm"><div class="lbl">+€1 Marginal Jump</div><div class="val ${delta > 1000000n ? "danger" : "pass"}">+${fmtEurCents(delta)}</div></div>
          `;
          window.NORMVM_STATE.cliff = {
            mode: "erbstg",
            valFormatted: "€" + erbstgValEur.toLocaleString(),
            taxFormatted: fmtEurCents(r.final_tax_cents),
            verschonung: fmtBpsPct(r.verschonung_bps),
          };
        }
        if (!skipHash && Share.setHashParam) Share.setHashParam("cliff", cliffMode);
      }

      document.querySelectorAll("[data-cliff-preset]").forEach((b) => {
        b.addEventListener("click", () => {
          cliffMode = b.getAttribute("data-cliff-preset");
          renderCliffTrap();
        });
      });
      document.getElementById("cliffNudgePlusBtn")?.addEventListener("click", () => {
        if (cliffMode === "bkgg") bkggGrossEur = 2008;
        else erbstgValEur = 90000000;
        renderCliffTrap();
      });
      document.getElementById("cliffResetPreBtn")?.addEventListener("click", () => {
        if (cliffMode === "bkgg") bkggGrossEur = 2007;
        else erbstgValEur = 89999999;
        renderCliffTrap();
      });
      renderCliffTrap(true);
      window.NORMVM_HASH_HANDLERS = window.NORMVM_HASH_HANDLERS || {};
      window.NORMVM_HASH_HANDLERS.cliff = (mode) => {
        cliffMode = mode === "erbstg" ? "erbstg" : "bkgg";
        if (cliffMode === "erbstg") erbstgValEur = 90000000;
        else bkggGrossEur = 2008;
        renderCliffTrap(true);
        document.getElementById("act3-cliff")?.scrollIntoView({ behavior: "smooth", block: "start" });
      };

      // VC Waterfall Paradox SVG
      const wfSvg = document.getElementById("waterfallSvg");
      const wfReadout = document.getElementById("waterfallReadout");
      function renderWaterfallSvg() {
        if (!wfSvg || !F.waterfall_curves) return;
        const cliffPts = F.waterfall_curves.cliff;
        const gessiPts = F.waterfall_curves.gessi;
        const W = 900, H = 220, padL = 62, padR = 24, padT = 18, padB = 34;
        const minX = 36, maxX = 50, minY = 26, maxY = 41;
        const xOf = (m) => padL + ((m - minX) / (maxX - minX)) * (W - padL - padR);
        const yOf = (m) => H - padB - ((m - minY) / (maxY - minY)) * (H - padT - padB);

        let out = "";
        for (const m of [36, 40, 41, 44, 45, 50]) {
          const x = xOf(m).toFixed(1);
          out += `<line x1="${x}" y1="${padT}" x2="${x}" y2="${H - padB}" stroke="${m === 44 ? "var(--crimson)" : "var(--rule)"}" stroke-dasharray="${m === 44 ? "4,3" : "none"}" />`;
          out += `<text x="${x}" y="${H - 12}" text-anchor="middle" fill="${m === 44 ? "var(--crimson)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">€${m}M</text>`;
        }
        for (const ym of [28, 32, 36, 40]) {
          const y = yOf(ym).toFixed(1);
          out += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" />`;
          out += `<text x="${padL - 8}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">€${ym}M</text>`;
        }
        if (wfMode !== "gessi") {
          const dCliff = cliffPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ");
          out += `<path d="${dCliff}" fill="none" stroke="var(--crimson)" stroke-width="2.6" />`;
          cliffPts.forEach((p) => {
            out += `<circle cx="${xOf(p.exit_m).toFixed(1)}" cy="${yOf(p.common_cents / 1e8).toFixed(1)}" r="4" fill="var(--crimson)" />`;
          });
        }
        if (wfMode !== "cliff") {
          const dGessi = gessiPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ");
          out += `<path d="${dGessi}" fill="none" stroke="var(--emerald)" stroke-width="2.4" stroke-dasharray="5,3" />`;
          gessiPts.forEach((p) => {
            out += `<circle cx="${xOf(p.exit_m).toFixed(1)}" cy="${yOf(p.common_cents / 1e8).toFixed(1)}" r="3.6" fill="var(--emerald)" />`;
          });
        }
        wfSvg.innerHTML = out;
        if (wfReadout) {
          wfReadout.innerHTML = `Exit €41M → Common <span class="mono">€32.80M</span> (VSOP €0) · Exit €45M (binary VSOP hurdle) → Common drops to <span class="danger mono">€30.60M (−€2.20M!)</span> while continuous GESSI strike recovers Common to <span class="pass mono">€35.87M</span>.`;
        }
      }
      document.querySelectorAll("[data-wf-mode]").forEach((b) => {
        b.addEventListener("click", () => {
          document.querySelectorAll("[data-wf-mode]").forEach((x) => x.classList.remove("active"));
          b.classList.add("active");
          wfMode = b.getAttribute("data-wf-mode");
          renderWaterfallSvg();
        });
      });
      renderWaterfallSvg();

      // Viz 11: Transfer-Withdrawal Mountain Range (#10)
      const tmSvg = document.getElementById("transferMountainSvg");
      const tmReadout = document.getElementById("transferMountainReadout");
      let tmProfileId = "couple_1ch";
      let tmMetric = "net"; // 'net' or 'emtr'

      function renderTransferMountain() {
        const prof = (F.transfer_mountains || []).find((x) => x.id === tmProfileId) || F.transfer_mountains?.[0];
        if (!tmSvg || !prof) return;
        const pts = prof.points;
        const W = 940, H = 260, padL = 64, padR = 26, padT = 22, padB = 34;
        const xOf = (g) => padL + ((g - 500) / 4500) * (W - padL - padR);

        let out = "";
        if (tmMetric === "net") {
          const minN = 1200, maxN = 4500;
          const yOf = (c) => H - padB - ((c / 100 - minN) / (maxN - minN)) * (H - padT - padB);
          for (const v of [1500, 2500, 3500, 4500]) {
            const y = yOf(v * 100).toFixed(1);
            out += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" />`;
            out += `<text x="${padL - 8}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">€${v}</text>`;
          }
          const dPath = pts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.gross_eur).toFixed(1)},${yOf(p.net_cents).toFixed(1)}`).join(" ");
          out += `<path d="${dPath}" fill="none" stroke="var(--cobalt)" stroke-width="2.5" />`;
          pts.forEach((p, idx) => {
            const isCliff = p.emtr_pct >= 100;
            out += `<circle cx="${xOf(p.gross_eur).toFixed(1)}" cy="${yOf(p.net_cents).toFixed(1)}" r="${isCliff ? 4.8 : 3}" fill="${isCliff ? "var(--crimson)" : "var(--cobalt)"}" data-tm-idx="${idx}" style="cursor:pointer" />`;
          });
        } else {
          // Clamped EMTR display (0% to 180% with callout for >180% BKGG spike)
          const maxE = 180;
          const yOf = (e) => H - padB - (Math.min(maxE, Math.max(0, e)) / maxE) * (H - padT - padB);
          const y100 = yOf(100).toFixed(1);
          out += `<rect x="${padL}" y="${padT}" width="${W - padL - padR}" height="${Number(y100) - padT}" fill="rgba(239, 68, 68, 0.10)" />`;
          out += `<line x1="${padL}" y1="${y100}" x2="${W - padR}" y2="${y100}" stroke="var(--crimson)" stroke-dasharray="4,3" stroke-width="1.5" />`;
          out += `<text x="${W - padR - 6}" y="${Number(y100) - 6}" text-anchor="end" fill="var(--crimson)" font-size="10" font-family="var(--mono)">100% EMTR Ceiling (Negative-Work Zone Above)</text>`;
          for (const e of [0, 50, 100, 150]) {
            const y = yOf(e).toFixed(1);
            out += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" />`;
            out += `<text x="${padL - 8}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">${e}%</text>`;
          }
          const dPath = pts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.gross_eur).toFixed(1)},${yOf(p.emtr_pct).toFixed(1)}`).join(" ");
          out += `<path d="${dPath}" fill="none" stroke="var(--amber)" stroke-width="2.4" />`;
          pts.forEach((p, idx) => {
            if (p.emtr_pct >= 100) {
              out += `<circle cx="${xOf(p.gross_eur).toFixed(1)}" cy="${yOf(p.emtr_pct).toFixed(1)}" r="4.8" fill="var(--crimson)" data-tm-idx="${idx}" style="cursor:pointer" />`;
            } else {
              out += `<circle cx="${xOf(p.gross_eur).toFixed(1)}" cy="${yOf(p.emtr_pct).toFixed(1)}" r="2.8" fill="var(--amber)" data-tm-idx="${idx}" style="cursor:pointer" />`;
            }
          });
        }
        for (const g of [500, 1000, 2000, 3000, 4000, 5000]) {
          const x = xOf(g).toFixed(1);
          out += `<text x="${x}" y="${H - 12}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">€${g}</text>`;
        }
        tmSvg.innerHTML = out;
        tmSvg.querySelectorAll("[data-tm-idx]").forEach((c) => {
          c.addEventListener("mouseenter", () => {
            const p = pts[Number(c.getAttribute("data-tm-idx"))];
            if (p && tmReadout) {
              tmReadout.innerHTML =
                `<strong>Gross €${p.gross_eur.toLocaleString()}</strong> → Net <span class="mono">${fmtEurCents(p.net_cents)}</span> · ` +
                `EMTR: <span class="${p.emtr_pct >= 100 ? "danger" : "pass"} mono">${p.emtr_pct}%</span> · ` +
                `KiZ: ${fmtEurCents(p.kiz_cents)} · WoGG: ${fmtEurCents(p.wogg_cents)} · SGB II: ${fmtEurCents(p.sgb2_cents)} · ESt: ${fmtEurCents(p.est_cents)}`;
            }
          });
        });
      }
      document.querySelectorAll("[data-tm-profile]").forEach((b) => {
        b.addEventListener("click", () => {
          document.querySelectorAll("[data-tm-profile]").forEach((x) => x.classList.remove("active"));
          b.classList.add("active");
          tmProfileId = b.getAttribute("data-tm-profile");
          renderTransferMountain();
        });
      });
      document.querySelectorAll("[data-tm-metric]").forEach((b) => {
        b.addEventListener("click", () => {
          document.querySelectorAll("[data-tm-metric]").forEach((x) => x.classList.remove("active"));
          b.classList.add("active");
          tmMetric = b.getAttribute("data-tm-metric");
          renderTransferMountain();
        });
      });
      renderTransferMountain();
    }

    // =========================================================================
    // 8 Proved Statutory Traps (Master-Detail)
    // =========================================================================
    const trapsList = document.getElementById("trapsList");
    const trapDetail = document.getElementById("trapDetail");
    function renderTrap(idx, skipHash) {
      const t = D.traps[idx];
      if (!t || !trapDetail) return;
      window.NORMVM_STATE.trap = t;
      if (!skipHash && Share.setHashParam) Share.setHashParam("trap", t.id);
      trapsList?.querySelectorAll("button").forEach((b, i) => b.classList.toggle("active", i === idx));
      const jumpBtn = t.lab_target && t.lab_target !== "none"
        ? `<button type="button" class="pill-btn cta" id="trapJumpBtn">Load in Interactive Lab →</button>`
        : "";
      trapDetail.innerHTML = `
        <p class="kicker">${esc(t.tag)}</p>
        <h3>${esc(t.headline)}</h3>
        <p class="prose">${esc(t.summary)}</p>
        <blockquote class="statute-quote">${esc(t.statute_quote)}</blockquote>
        <div style="margin-top:14px">
          <div class="mute" style="font-size:0.75rem;text-transform:uppercase;letter-spacing:0.08em">Lean 4 Theorem</div>
          <div class="mono" style="font-size:0.85rem;color:var(--cobalt);margin-top:2px">${esc(t.lean_theorem)}</div>
        </div>
        <div style="margin-top:12px">
          <div class="mute" style="font-size:0.75rem;text-transform:uppercase;letter-spacing:0.08em">Verified Failure Trace</div>
          <div class="mono" style="font-size:0.84rem;color:var(--crimson);margin-top:2px">${esc(t.trace)}</div>
        </div>
        <div style="margin-top:12px">
          <div class="mute" style="font-size:0.75rem;text-transform:uppercase;letter-spacing:0.08em">Synthesized Cure</div>
          <div style="font-size:0.9rem;color:var(--emerald);margin-top:2px">${esc(t.cure)}</div>
        </div>
        <div style="margin-top:14px;display:flex;flex-wrap:wrap;gap:8px;align-items:center">
          ${jumpBtn}
          <button type="button" class="share-btn" data-share-action="card" data-share-ctx="trap">Share Trap Card (1200×630)</button>
        </div>
      `;
      document.getElementById("trapJumpBtn")?.addEventListener("click", () => {
        if (t.lab_target === "lab1") {
          if (t.preset_id === "day22_trap") loadLab1Preset("day22");
          else if (t.preset_id === "one_cent_cliff") loadLab1Preset("cliff");
          else if (t.preset_id === "bavaria_berlin") loadLab1Preset("holiday");
          document.getElementById("lab1Block")?.scrollIntoView({ behavior: "smooth" });
        } else if (t.lab_target === "lab2") {
          if (t.preset_id === "valid_yet_forbidden") loadLab2Preset("valid_forbidden");
          else if (t.preset_id === "stimmverbot_cliff") loadLab2Preset("stimmverbot");
          document.getElementById("lab2Block")?.scrollIntoView({ behavior: "smooth" });
        } else if (t.lab_target === "lab3") {
          loadLab3Preset("cliff");
          document.getElementById("lab3Block")?.scrollIntoView({ behavior: "smooth" });
        } else if (t.lab_target === "bugs") {
          document.getElementById("act2")?.scrollIntoView({ behavior: "smooth" });
        }
      });
    }
    if (trapsList && D.traps?.length) {
      trapsList.innerHTML = D.traps.map((t, i) => `
        <button type="button" class="trap-list-item ${i === 0 ? "active" : ""}" data-trap-idx="${i}">
          <span class="trap-num">${esc(t.num)}</span>
          <span>
            <strong style="display:block;font-size:0.92rem">${esc(t.headline)}</strong>
            <span class="mute" style="font-size:0.78rem">${esc(t.tag)}</span>
          </span>
        </button>
      `).join("");
      trapsList.querySelectorAll("button").forEach((b) => {
        b.addEventListener("click", () => renderTrap(Number(b.getAttribute("data-trap-idx"))));
      });
      renderTrap(0, true);
    }

    // =========================================================================
    // Lab 1: Insolvency Double Bind + Catch-22 Buttons + Minimax δ Gauge (#11 + #12)
    // =========================================================================
    const lab1State = {
      due_obligations_cents: 10000000,
      liquid_assets_3w_cents: 9000000,
      liquidity_gap_duration_days: 25,
      assets_cents: 50000000,
      liabilities_cents: 40000000,
      subordinated_loans_19_2_cents: 0,
      fortfuehrungsprognose_positive: true,
      share_capital_cents: 2500000,
      equity_cents: 10000000,
      upstream_payment_cents: 0,
      upstream_adequate_consideration: false,
      charter_authorizes_upstream: false,
      trigger_year: 2026,
      trigger_month: 5,
      trigger_day: 14,
      days_since_insolvency: 22,
      holiday_mask: 0,
      petition_filed: false,
      provisional_admin_appointed: false,
      provisional_admin_consent: false,
      restructuring_measures_viable: true,
      restructuring_plan_certified: false,
      sv_contribution_due_cents: 2000000,
      sv_due_date_contested: false,
      tax_claim_due_cents: 1500000,
      self_disclosure_266a6_filed: false,
      insolvency_opened_or_non_fault_rejection: true,
      as_of_ymd: 20261209,
      epistemic_mode: 1,
      enable_layer_b: true,
      enable_layer_c: true,
      sorgfalt_epistemic: 3,
      disclosure_266a6_epistemic: 3,
      upstream_consideration_epistemic: 0,
      creditor_deferral_epistemic: 0,
    };

    function syncLab1Inputs() {
      const setV = (id, val) => { const el = document.getElementById(id); if (el) el.value = String(val); };
      const setC = (id, chk) => { const el = document.getElementById(id); if (el) el.checked = chk; };
      setV("l1Days", lab1State.days_since_insolvency);
      setV("l1Liq", lab1State.liquid_assets_3w_cents);
      setV("l1State", lab1State.holiday_mask === 1 ? "DE-BY" : "DE-BE");
      setV("l1Regime", lab1State.as_of_ymd < 20210101 ? "pre" : "post");
      setV("l1Epistemic", lab1State.epistemic_mode);
      setC("l1Petition", lab1State.petition_filed);
      setC("l1Disclosure", lab1State.self_disclosure_266a6_filed);
      setC("l1Admin", lab1State.provisional_admin_consent);
    }

    function renderLab1(synthNote, catch22Msg) {
      const res = evalDirectorInsolvency2026(lab1State);
      const l1DaysVal = document.getElementById("l1DaysVal");
      const l1LiqVal = document.getElementById("l1LiqVal");
      if (l1DaysVal) l1DaysVal.textContent = `${lab1State.days_since_insolvency} d`;
      if (l1LiqVal) l1LiqVal.textContent = fmtEurCents(lab1State.liquid_assets_3w_cents);

      const readout = document.getElementById("l1Readout");
      if (readout) {
        const dbTxt = res.sv_double_bind_strict ? "STRICT DOUBLE BIND (32/32)" : (res.sv_double_bind_possible ? `POSSIBLE (${res.double_bind_corners_count}/32)` : "CLEAR (0/32)");
        const dbCls = res.sv_double_bind_strict ? "danger" : (res.sv_double_bind_possible ? "caution" : "pass");
        const safeCls = res.universally_safe_all_32_corners ? "pass" : (res.safe_corners_sv_count > 0n ? "caution" : "danger");
        readout.innerHTML = `
          <div class="metric-sm"><div class="lbl">Liquidity Gap (InsO § 17)</div><div class="val ${res.gap_ge_10pct ? "danger" : "pass"}">${fmtEurCents(res.liquidity_gap_cents)} (${fmtBpsPct(res.liquidity_gap_bps)})</div></div>
          <div class="metric-sm"><div class="lbl">10.00% Illiquidity Cliff</div><div class="val ${res.illiquid_17 ? "danger" : "pass"}">${res.illiquid_17 ? "ILLIQUID" : "SOLVENT"} (margin ${fmtEurCents(res.liquidity_margin_cents)})</div></div>
          <div class="metric-sm"><div class="lbl">BGB § 193 Filing Deadline</div><div class="val">${fmtYmd(res.shifted_deadline_ymd)} <span class="mute" style="font-size:0.78rem">(shift +${res.bgb193_shift_days}d)</span></div></div>
          <div class="metric-sm"><div class="lbl">StGB § 266a Double Bind</div><div class="val ${dbCls}">${dbTxt}</div></div>
          <div class="metric-sm"><div class="lbl">Tax Shield (InsO § 15b(8))</div><div class="val ${res.tax_shield_corners_count > 0n ? "pass" : "danger"}">${res.tax_shield_corners_count}/32 corners</div></div>
          <div class="metric-sm"><div class="lbl">Universally Safe Corners</div><div class="val ${safeCls}">${res.safe_corners_sv_count}/32</div></div>
        `;
      }

      // Adversarial Minimax Distance-to-Ruin δ Gauge
      const mmEl = document.getElementById("l1MinimaxGauge");
      if (mmEl) {
        const safeRatio = (Number(res.safe_corners_sv_count) * 100) / 32;
        const barCol = res.universally_safe_all_32_corners ? "var(--emerald)" : (res.safe_corners_sv_count > 0n ? "var(--amber)" : "var(--crimson)");
        const deltaNote = `δ_liq = ${fmtEurCents(res.liquidity_margin_cents)} from 10.00% cliff · δ_days = ${res.filing_margin_days_shifted}d to ${fmtYmd(res.shifted_deadline_ymd)} · ${res.safe_corners_sv_count}/32 corners safe`;
        mmEl.innerHTML = `
          <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;font-size:0.83rem">
            <strong>Adversarial Minimax Distance-to-Ruin (δ)</strong>
            <span class="mono">${esc(deltaNote)}</span>
          </div>
          <div class="gauge-track"><div class="gauge-fill" style="width:${Math.max(4, safeRatio)}%;background:${barCol}"></div></div>
          <div class="mute" style="font-size:0.78rem">${res.universally_safe_all_32_corners ? "Minimax Safe Action a* holds across all 32 adversarial judicial worlds." : "Worst-case adversary forces liability/criminal collision — click 'Snap to Safe Action a*' to synthesize minimal-cost cure."}</div>
        `;
        window.NORMVM_STATE.lab1 = {
          days: lab1State.days_since_insolvency,
          liqFormatted: fmtEurCents(lab1State.liquid_assets_3w_cents),
          safeCorners: Number(res.safe_corners_sv_count),
          dbCorners: Number(res.double_bind_corners_count),
          minimaxNote: deltaNote,
          corners: res.corners,
        };
      }

      const strip = document.getElementById("l1Corners");
      if (strip) {
        strip.innerHTML = res.corners.map((c, m) => {
          const cls = c.safe ? "" : (c.doubleBind ? "fail" : "warn");
          return `<div class="corner-cell ${cls}" title="Corner ${m}: safe=${c.safe}, doubleBind=${c.doubleBind}, taxShield=${c.taxShield}"></div>`;
        }).join("");
      }

      const gut = document.getElementById("l1Gutachten");
      if (gut) {
        gut.className = "gutachten-box" + (res.universally_safe_all_32_corners ? "" : " danger");
        const stName = lab1State.holiday_mask === 1 ? "Bayern (DE-BY, Fronleichnam +1d)" : "Berlin (DE-BE, no Fronleichnam)";
        const regName = res.pre_saninsfog_regime ? "Pre-SanInsFoG (GmbHG § 64 a.F., zero tax shield)" : "Post-SanInsFoG (InsO § 15b Abs. 8 active)";
        gut.innerHTML =
          `<strong>Gutachtenstil Trace (${esc(stName)} · ${esc(regName)}):</strong> ` +
          (res.illiquid_17
            ? `Due obligations ${fmtEurCents(lab1State.due_obligations_cents)} vs. liquid cash ${fmtEurCents(lab1State.liquid_assets_3w_cents)} yields a ${fmtBpsPct(res.liquidity_gap_bps)} gap (&ge; 10.00% under BGH IX ZR 123/04), triggering InsO § 17 and a 21-day § 15a window ending ${fmtYmd(res.shifted_deadline_ymd)}. `
            : `Liquid cash ${fmtEurCents(lab1State.liquid_assets_3w_cents)} keeps the gap at ${fmtBpsPct(res.liquidity_gap_bps)} (&lt; 10.00%, margin ${fmtEurCents(res.liquidity_margin_cents)}). No InsO § 17 trigger. `) +
          (res.sv_double_bind_possible
            ? `Unfiled/overdue SV withholding collides with InsO § 15b payment ban across ${res.double_bind_corners_count}/32 worlds. `
            : `No § 266a/§ 15b double bind across 32 doctrinal corners. `) +
          (catch22Msg ? `<br><strong class="danger">${esc(catch22Msg)}</strong>` : "") +
          (synthNote ? `<br><strong class="pass">${esc(synthNote)}</strong>` : "");
      }
    }

    function loadLab1Preset(kind) {
      lab1State.petition_filed = false;
      lab1State.provisional_admin_appointed = false;
      lab1State.provisional_admin_consent = false;
      lab1State.self_disclosure_266a6_filed = false;
      lab1State.restructuring_plan_certified = false;
      lab1State.as_of_ymd = 20261209;
      lab1State.holiday_mask = 0;
      if (kind === "day22") {
        lab1State.liquid_assets_3w_cents = 8500000;
        lab1State.days_since_insolvency = 22;
      } else if (kind === "cliff") {
        lab1State.liquid_assets_3w_cents = 9000000;
        lab1State.days_since_insolvency = 10;
      } else if (kind === "holiday") {
        lab1State.liquid_assets_3w_cents = 8500000;
        lab1State.days_since_insolvency = 22;
        lab1State.holiday_mask = 1;
      }
      syncLab1Inputs();
      renderLab1();
    }

    document.getElementById("l1Days")?.addEventListener("input", (e) => { lab1State.days_since_insolvency = Number(e.target.value); renderLab1(); });
    document.getElementById("l1Liq")?.addEventListener("input", (e) => { lab1State.liquid_assets_3w_cents = Number(e.target.value); renderLab1(); });
    document.getElementById("l1Minus1c")?.addEventListener("click", () => { lab1State.liquid_assets_3w_cents = Math.max(8999000, lab1State.liquid_assets_3w_cents - 1); syncLab1Inputs(); renderLab1(); });
    document.getElementById("l1Plus1c")?.addEventListener("click", () => { lab1State.liquid_assets_3w_cents = Math.min(9001000, lab1State.liquid_assets_3w_cents + 1); syncLab1Inputs(); renderLab1(); });
    document.getElementById("l1CliffJump")?.addEventListener("click", () => {
      lab1State.liquid_assets_3w_cents = lab1State.liquid_assets_3w_cents === 9000000 ? 9000001 : 9000000;
      lab1State.days_since_insolvency = 10;
      syncLab1Inputs();
      renderLab1();
    });
    document.getElementById("l1State")?.addEventListener("change", (e) => { lab1State.holiday_mask = e.target.value === "DE-BY" ? 1 : 0; renderLab1(); });
    document.getElementById("l1Regime")?.addEventListener("change", (e) => { lab1State.as_of_ymd = e.target.value === "pre" ? 20200601 : 20261209; renderLab1(); });
    document.getElementById("l1Epistemic")?.addEventListener("change", (e) => { lab1State.epistemic_mode = Number(e.target.value); renderLab1(); });
    document.getElementById("l1Petition")?.addEventListener("change", (e) => { lab1State.petition_filed = e.target.checked; renderLab1(); });
    document.getElementById("l1Disclosure")?.addEventListener("change", (e) => { lab1State.self_disclosure_266a6_filed = e.target.checked; renderLab1(); });
    document.getElementById("l1Admin")?.addEventListener("change", (e) => {
      lab1State.provisional_admin_consent = e.target.checked;
      lab1State.provisional_admin_appointed = e.target.checked;
      renderLab1();
    });
    document.getElementById("l1PaySvBtn")?.addEventListener("click", () => {
      lab1State.days_since_insolvency = 22;
      lab1State.liquid_assets_3w_cents = 9000000;
      lab1State.petition_filed = false;
      lab1State.provisional_admin_consent = false;
      lab1State.self_disclosure_266a6_filed = false;
      syncLab1Inputs();
      renderLab1("", "CATCH-22 PAY BRANCH: Paying employee SV contributions on Day 22 without § 15a filing/admin consent triggers personal InsO § 15b(4) civil reimbursement liability (€20,000 SV + €15,000 Tax).");
    });
    document.getElementById("l1WithholdSvBtn")?.addEventListener("click", () => {
      lab1State.days_since_insolvency = 22;
      lab1State.liquid_assets_3w_cents = 9000000;
      lab1State.petition_filed = false;
      lab1State.provisional_admin_consent = false;
      lab1State.self_disclosure_266a6_filed = false;
      syncLab1Inputs();
      renderLab1("", "CATCH-22 WITHHOLD BRANCH: Withholding employee SV contributions on Day 22 without § 266a(6) self-disclosure exposes the managing director to criminal prosecution under StGB § 266a(1) (up to 5 years imprisonment).");
    });
    document.getElementById("l1MakeSafeBtn")?.addEventListener("click", () => {
      const plan = synthesizeSurvivalPlanC1(lab1State);
      if (plan.found) {
        const m = Number(plan.action_mask);
        if (m & 1) lab1State.petition_filed = true;
        if (m & 2) { lab1State.provisional_admin_appointed = true; lab1State.provisional_admin_consent = true; }
        if (m & 4) { lab1State.self_disclosure_266a6_filed = true; lab1State.disclosure_266a6_epistemic = 3; }
        if (m & 8) lab1State.upstream_payment_cents = 0;
        if (m & 16) { lab1State.restructuring_measures_viable = true; lab1State.restructuring_plan_certified = true; lab1State.sorgfalt_epistemic = 3; }
        syncLab1Inputs();
        const actions = [];
        if (m & 1) actions.push("File § 15a petition (€5,000)");
        if (m & 2) actions.push("Admin consent § 15b(2) S.3 (€3,000)");
        if (m & 4) actions.push("§ 266a(6) self-disclosure (€1,000)");
        if (m & 8) actions.push("Halt upstream transfer (€500)");
        if (m & 16) actions.push("Certify restructuring plan (€15,000)");
        renderLab1(`Minimax Safe Action a* (mask=${m}, ${fmtEurCents(plan.total_cost_cents)}): ${actions.join(" + ") || "Already 32/32 safe!"} -> 32/32 corners safe.`);
      }
    });
    syncLab1Inputs();
    renderLab1();

    // =========================================================================
    // Lab 2: Corporate M&A Power, Stimmverbot & Clause Rewrite
    // =========================================================================
    const lab2State = {
      transaction_value_cents: 50000000,
      approval_threshold_cents: 10000000,
      has_internal_approval: false,
      is_real_estate_deal: false,
      rep_kind: 0,
      joint_co_signer_present: false,
      self_dealing_181_present: false,
      self_dealing_181_exempted: false,
      einheits_kg_mode: false,
      kommanditist_voted_approval: false,
      counterparty_bad_faith_epistemic: 0,
      share_transfer_deal: true,
      notarial_deed_present: true,
      informal_earnout_side_letter: false,
      charter_waives_notarial_or_mandatory: false,
      umwg_kind: 0,
      vote_yes_bps: 8500,
      conflicted_shares_bps: 4000,
      sonderrechte_impaired: false,
      sonderrechte_consented: true,
      anlagegesellschaft_asset_split: false,
      operates_business_only_transferor: false,
      pension_obligation_claim: false,
      spaltung_operating_unit_cents: 0,
      claim_arose_year: 2026,
      claim_arose_month: 5,
      claim_arose_day: 4,
      knowledge_year: 2026,
      knowledge_month: 5,
      knowledge_day: 4,
      tolling_start_days: 0,
      tolling_days_negotiation_203: 0,
      neg_end_year: 2026,
      neg_end_month: 5,
      neg_end_day: 4,
      litigation_tolling_days_204: 0,
      restarted_neubeginn_212: false,
      restarted_year: 2026,
      restarted_month: 5,
      restarted_day: 4,
      action_year: 2026,
      action_month: 6,
      action_day: 5,
      holiday_mask: 0,
      as_of_ymd: 20261209,
      epistemic_mode: 1,
      enable_layer_b: true,
      enable_layer_c: true,
    };

    function syncLab2Inputs() {
      const setV = (id, v) => { const el = document.getElementById(id); if (el) el.value = String(v); };
      const setC = (id, c) => { const el = document.getElementById(id); if (el) el.checked = c; };
      setV("l2VoteYes", lab2State.vote_yes_bps);
      setV("l2Conflicted", lab2State.conflicted_shares_bps);
      setV("l2RepKind", lab2State.rep_kind);
      setV("l2UmwgKind", lab2State.umwg_kind);
      setV("l2Regime", lab2State.as_of_ymd < 20240101 ? "pre" : "post");
      setV("l2State", lab2State.holiday_mask === 1 ? "DE-BY" : "DE-BE");
      setC("l2Approval", lab2State.has_internal_approval);
      setC("l2Deed", lab2State.notarial_deed_present);
      setC("l2SideLetter", lab2State.informal_earnout_side_letter);
      setC("l2RealEstate", lab2State.is_real_estate_deal);
      setC("l2Einheits", lab2State.einheits_kg_mode);
    }

    function renderLab2(synthNote) {
      const res = evalCorporateDeal2026(lab2State);
      const yv = document.getElementById("l2VoteYesVal");
      const cv = document.getElementById("l2ConflictedVal");
      if (yv) yv.textContent = `${lab2State.vote_yes_bps} bps (${fmtBpsPct(lab2State.vote_yes_bps)})`;
      if (cv) cv.textContent = `${lab2State.conflicted_shares_bps} bps (${fmtBpsPct(lab2State.conflicted_shares_bps)})`;
      const readout = document.getElementById("l2Readout");
      if (readout) {
        const trapTxt = res.valid_yet_forbidden_trap ? "VALID-YET-FORBIDDEN" : (res.external_power_valid ? "EXTERNAL POWER VALID" : "EXTERNAL POWER VOID");
        const trapCls = res.valid_yet_forbidden_trap ? "caution" : (res.external_power_valid ? "pass" : "danger");
        const safeCls = res.universally_safe_all_32_corners ? "pass" : (res.safe_corners_count > 0n ? "caution" : "danger");
        const umwg14Txt = lab2State.umwg_kind > 0 ? `${fmtYmd(res.umwg_14_shifted_deadline_ymd)} (${res.umwg_14_time_barred ? "BARRED" : "TIMELY"})` : "N/A (Share Deal)";
        readout.innerHTML = `
          <div class="metric-sm"><div class="lbl">Hohfeldian Power / Duty</div><div class="val ${trapCls}">${trapTxt}</div></div>
          <div class="metric-sm"><div class="lbl">GmbHG § 47(4) Effective Vote</div><div class="val ${res.umwg_supermajority_failed ? "danger" : "pass"}">${fmtBpsPct(res.effective_vote_bps)} <span class="mute" style="font-size:0.75rem">(den ${res.effective_vote_denominator_bps})</span></div></div>
          <div class="metric-sm"><div class="lbl">Form / BGB § 139 Contagion</div><div class="val ${(res.form_defect_15_3 || res.side_letter_defect_15_4_139 || res.umwg_notarial_failed) ? "danger" : "pass"}">${res.deal_valid_strict ? "FORM VALID" : "VOID / DEFECT"}</div></div>
          <div class="metric-sm"><div class="lbl">UmwG § 14 + BGB § 193</div><div class="val ${res.umwg_14_time_barred ? "danger" : "pass"}">${umwg14Txt}</div></div>
          <div class="metric-sm"><div class="lbl">MoPeG / HGB § 170</div><div class="val ${res.einheits_kg_170_blocked ? "danger" : "pass"}">${res.pre_mopeg_regime ? "Pre-MoPeG (2023)" : "Post-MoPeG (2026)"}</div></div>
          <div class="metric-sm"><div class="lbl">Universally Safe Corners</div><div class="val ${safeCls}">${res.safe_corners_count}/32</div></div>
        `;
      }
      const strip = document.getElementById("l2Corners");
      if (strip) {
        strip.innerHTML = res.corners.map((c, m) => {
          const cls = c.safe ? "" : (c.dealValid ? "warn" : "fail");
          return `<div class="corner-cell ${cls}" title="Corner ${m}: safe=${c.safe}, power=${c.powerValid}, deal=${c.dealValid}"></div>`;
        }).join("");
      }
      const gut = document.getElementById("l2Gutachten");
      if (gut) {
        gut.className = "gutachten-box" + (res.universally_safe_all_32_corners ? "" : " danger");
        let msg = "";
        if (res.prokura_49_2_real_estate_blocked) msg += "HGB § 49(2) statutory disability: Prokurist cannot convey real estate (UNSAT without Geschäftsführer or Immobiliarklausel). ";
        if (res.valid_yet_forbidden_trap) msg += "GmbHG § 37(2) grants external agency power (32/32) while § 37(1)/§ 43(2) forbids the €500k deal internally without approval. ";
        if (res.side_letter_defect_15_4_139) msg += "Unnotarized earn-out side letter triggers GmbHG § 15(4) + BGB § 139 whole-deal nullity contagion. ";
        if (!msg) msg = "All representation, form, § 47(4) voting, and statutory deadline checks evaluated across 32 doctrinal corners. ";
        if (synthNote) msg += `<br><strong class="pass">${esc(synthNote)}</strong>`;
        gut.innerHTML = `<strong>Corporate Deal Trace:</strong> ${msg}`;
      }
    }

    function loadLab2Preset(kind) {
      lab2State.is_real_estate_deal = false;
      lab2State.rep_kind = 0;
      lab2State.umwg_kind = 0;
      lab2State.share_transfer_deal = true;
      lab2State.notarial_deed_present = true;
      lab2State.informal_earnout_side_letter = false;
      lab2State.einheits_kg_mode = false;
      lab2State.kommanditist_voted_approval = false;
      lab2State.as_of_ymd = 20261209;
      lab2State.holiday_mask = 0;
      if (kind === "valid_forbidden") {
        lab2State.has_internal_approval = false;
        lab2State.vote_yes_bps = 10000;
        lab2State.conflicted_shares_bps = 0;
      } else if (kind === "stimmverbot") {
        lab2State.umwg_kind = 1;
        lab2State.has_internal_approval = true;
        lab2State.vote_yes_bps = 8500;
        lab2State.conflicted_shares_bps = 4000;
      }
      syncLab2Inputs();
      renderLab2();
    }

    document.getElementById("l2VoteYes")?.addEventListener("input", (e) => { lab2State.vote_yes_bps = Number(e.target.value); renderLab2(); });
    document.getElementById("l2Conflicted")?.addEventListener("input", (e) => { lab2State.conflicted_shares_bps = Number(e.target.value); renderLab2(); });
    document.getElementById("l2RepKind")?.addEventListener("change", (e) => { lab2State.rep_kind = Number(e.target.value); renderLab2(); });
    document.getElementById("l2UmwgKind")?.addEventListener("change", (e) => { lab2State.umwg_kind = Number(e.target.value); renderLab2(); });
    document.getElementById("l2Regime")?.addEventListener("change", (e) => { lab2State.as_of_ymd = e.target.value === "pre" ? 20231201 : 20261209; renderLab2(); });
    document.getElementById("l2State")?.addEventListener("change", (e) => { lab2State.holiday_mask = e.target.value === "DE-BY" ? 1 : 0; renderLab2(); });
    document.getElementById("l2Approval")?.addEventListener("change", (e) => { lab2State.has_internal_approval = e.target.checked; renderLab2(); });
    document.getElementById("l2Deed")?.addEventListener("change", (e) => { lab2State.notarial_deed_present = e.target.checked; renderLab2(); });
    document.getElementById("l2SideLetter")?.addEventListener("change", (e) => { lab2State.informal_earnout_side_letter = e.target.checked; renderLab2(); });
    document.getElementById("l2RealEstate")?.addEventListener("change", (e) => { lab2State.is_real_estate_deal = e.target.checked; renderLab2(); });
    document.getElementById("l2Einheits")?.addEventListener("change", (e) => {
      lab2State.einheits_kg_mode = e.target.checked;
      lab2State.kommanditist_voted_approval = e.target.checked;
      renderLab2();
    });
    document.getElementById("l2MakeSafeBtn")?.addEventListener("click", () => {
      const plan = synthesizeClauseRewriteC2(lab2State);
      if (plan.found) {
        const m = Number(plan.action_mask);
        if (m & 1) lab2State.notarial_deed_present = true;
        if (m & 2) { lab2State.has_internal_approval = true; lab2State.joint_co_signer_present = true; lab2State.vote_yes_bps = 10000; lab2State.sonderrechte_consented = true; }
        if (m & 4) lab2State.informal_earnout_side_letter = false;
        if (m & 8) { lab2State.self_dealing_181_exempted = true; lab2State.pension_obligation_claim = false; }
        if (m & 16) { lab2State.anlagegesellschaft_asset_split = false; lab2State.operates_business_only_transferor = false; }
        syncLab2Inputs();
        const acts = [];
        if (m & 1) acts.push("Notarial deed (§ 15(3), €4,000)");
        if (m & 2) acts.push("Shareholder approval / supermajority (€2,500)");
        if (m & 4) acts.push("Integrate earn-out into deed (§ 15(4), €1,500)");
        if (m & 8) acts.push("§ 181 exemption (€6,000)");
        if (m & 16) acts.push("Drop Anlagegesellschaft split (€9,000)");
        renderLab2(`Synthesized Deal Rewrite (mask=${m}, ${fmtEurCents(plan.total_cost_cents)}): ${acts.join(" + ") || "Already 32/32 safe!"} -> 32/32 corners safe.`);
      } else {
        renderLab2("UNSAT: Mandatory statutory bar (e.g., HGB § 49(2) real-estate Prokura or expired UmwG § 14 deadline) cannot be cured by private clause rewrites.");
      }
    });
    syncLab2Inputs();
    renderLab2();

    // =========================================================================
    // Lab 3: Karlsruhe 2027 ErbStG +€1 Cliff
    // =========================================================================
    const lab3State = {
      gemeiner_wert_eur: 89999999,
      optionsverschonung: true,
      steuerklasse: 1,
      personal_exemption_kind: 1,
      reform_scenario: 0,
    };
    function buildErbInp(eur, scen) {
      return {
        gemeiner_wert_cents: BigInt(eur) * 100n,
        optionsverschonung: lab3State.optionsverschonung,
        steuerklasse: lab3State.steuerklasse,
        personal_exemption_kind: lab3State.personal_exemption_kind,
        reform_scenario: scen !== undefined ? scen : lab3State.reform_scenario,
      };
    }
    function drawTaxCurve() {
      const svg = document.getElementById("l3ChartSvg");
      if (!svg) return;
      const W = 900, H = 220, padL = 62, padR = 24, padT = 18, padB = 34;
      const minM = 26, maxM = 95;
      const xOf = (m) => padL + ((m - minM) / (maxM - minM)) * (W - padL - padR);
      const maxTaxEur = 30000000;
      const yOf = (eur) => H - padB - (Math.min(maxTaxEur, Math.max(0, eur)) / maxTaxEur) * (H - padT - padB);

      const pts = [];
      for (let m = 26; m <= 95; m += 1) {
        if (m === 90) {
          const rPre = evalErbStG2026(buildErbInp(89999999));
          pts.push([89.999999, Number(rPre.final_tax_cents / 100n)]);
        }
        const r = evalErbStG2026(buildErbInp(m * 1000000));
        pts.push([m, Number(r.final_tax_cents / 100n)]);
      }

      let grid = "";
      for (const m of [26, 40, 60, 75, 90, 95]) {
        const x = xOf(m).toFixed(1);
        grid += `<line x1="${x}" y1="${padT}" x2="${x}" y2="${H - padB}" stroke="${m === 90 ? "var(--crimson)" : "var(--rule)"}" stroke-dasharray="${m === 90 ? "4,3" : "none"}" />`;
        grid += `<text x="${x}" y="${H - 12}" fill="${m === 90 ? "var(--crimson)" : "var(--mute)"}" font-size="11" text-anchor="middle" font-family="var(--mono)">€${m}M</text>`;
      }
      for (const tx of [0, 10, 20, 30]) {
        const y = yOf(tx * 1000000).toFixed(1);
        grid += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" />`;
        grid += `<text x="${padL - 8}" y="${Number(y) + 4}" fill="var(--mute)" font-size="11" text-anchor="end" font-family="var(--mono)">€${tx}M</text>`;
      }

      const dPath = pts.map(([m, tx], i) => `${i === 0 ? "M" : "L"}${xOf(m).toFixed(1)},${yOf(tx).toFixed(1)}`).join(" ");
      const curRes = evalErbStG2026(buildErbInp(lab3State.gemeiner_wert_eur));
      const cx = xOf(lab3State.gemeiner_wert_eur / 1000000).toFixed(1);
      const cy = yOf(Number(curRes.final_tax_cents / 100n)).toFixed(1);
      svg.innerHTML = grid +
        `<path d="${dPath}" fill="none" stroke="var(--cobalt)" stroke-width="2.4" />` +
        `<circle cx="${cx}" cy="${cy}" r="5.5" fill="var(--crimson)" stroke="var(--bg)" stroke-width="1.5" />`;
    }
    drawTaxCurveFn = drawTaxCurve;

    function renderLab3() {
      const r = evalErbStG2026(buildErbInp(lab3State.gemeiner_wert_eur));
      const prev = evalErbStG2026(buildErbInp(Math.max(26000000, lab3State.gemeiner_wert_eur - 1)));
      const delta1 = r.final_tax_cents - prev.final_tax_cents;

      const valLbl = document.getElementById("l3ValLabel");
      const slider = document.getElementById("l3Slider");
      if (valLbl) valLbl.textContent = "€" + lab3State.gemeiner_wert_eur.toLocaleString();
      if (slider) slider.value = String(lab3State.gemeiner_wert_eur);

      const readout = document.getElementById("l3Readout");
      if (readout) {
        const cliffCls = delta1 > 1000000n ? "danger" : "pass";
        readout.innerHTML = `
          <div class="metric-sm"><div class="lbl">Acquisition Value</div><div class="val">${fmtEurInt(BigInt(lab3State.gemeiner_wert_eur) * 100n)}</div></div>
          <div class="metric-sm"><div class="lbl">Verschonung (§ 13c)</div><div class="val ${r.verschonung_bps === 0n ? "danger" : "pass"}">${fmtBpsPct(r.verschonung_bps)}</div></div>
          <div class="metric-sm"><div class="lbl">Final ErbStG Tax</div><div class="val danger">${fmtEurCents(r.final_tax_cents)}</div></div>
          <div class="metric-sm"><div class="lbl">Effective Tax Rate</div><div class="val">${fmtBpsPct(r.effective_tax_rate_bps)}</div></div>
          <div class="metric-sm"><div class="lbl">Marginal +€1 Tax Jump</div><div class="val ${cliffCls}">+${fmtEurCents(delta1)}</div></div>
          <div class="metric-sm"><div class="lbl">Art. 3 GG Privilege Delta</div><div class="val">${fmtEurCents(r.tax_privilege_delta_cents)}</div></div>
        `;
      }
      window.NORMVM_STATE.erbstg = {
        mode: "erbstg",
        valFormatted: "€" + lab3State.gemeiner_wert_eur.toLocaleString(),
        taxFormatted: fmtEurCents(r.final_tax_cents),
        verschonung: fmtBpsPct(r.verschonung_bps),
      };
      drawTaxCurve();
    }

    function loadLab3Preset(kind) {
      lab3State.optionsverschonung = true;
      lab3State.reform_scenario = 0;
      const optEl = document.getElementById("l3Opt");
      if (optEl) optEl.checked = true;
      document.querySelectorAll("[data-l3-scen]").forEach((b) => b.classList.toggle("active", b.getAttribute("data-l3-scen") === "0"));
      if (kind === "cliff") lab3State.gemeiner_wert_eur = 89999999;
      renderLab3();
    }

    document.getElementById("l3Slider")?.addEventListener("input", (e) => { lab3State.gemeiner_wert_eur = Number(e.target.value); renderLab3(); });
    document.getElementById("l3Opt")?.addEventListener("change", (e) => { lab3State.optionsverschonung = e.target.checked; renderLab3(); });
    document.getElementById("l3PreCliffBtn")?.addEventListener("click", () => { lab3State.gemeiner_wert_eur = 89999999; renderLab3(); });
    document.getElementById("l3Plus1EurBtn")?.addEventListener("click", () => {
      if (lab3State.gemeiner_wert_eur < 90000000) lab3State.gemeiner_wert_eur = 90000000;
      else lab3State.gemeiner_wert_eur = Math.min(95000000, lab3State.gemeiner_wert_eur + 1);
      renderLab3();
    });
    document.getElementById("l3Jump90M1Btn")?.addEventListener("click", () => {
      lab3State.gemeiner_wert_eur = lab3State.gemeiner_wert_eur === 90000000 ? 90000001 : 90000000;
      renderLab3();
    });
    document.querySelectorAll("[data-l3-scen]").forEach((btn) => {
      btn.addEventListener("click", () => {
        document.querySelectorAll("[data-l3-scen]").forEach((b) => b.classList.remove("active"));
        btn.classList.add("active");
        lab3State.reform_scenario = Number(btn.getAttribute("data-l3-scen"));
        renderLab3();
      });
    });
    renderLab3();

    // =========================================================================
    // ACT IV — YOUR LIFE IN 6,153 LAWS (Personal Constellation Spotlight)
    // =========================================================================
    let activeLifeMask = 1 | 4 | 64; // Default: Employee + Renter + Taxpayer
    const constCanvas = document.getElementById("constellationCanvas");
    const constMetrics = document.getElementById("constellationMetrics");
    const constTopList = document.getElementById("constellationTopList");

    function drawConstellation() {
      if (!F || !constCanvas) return;
      const rows = F.compact_6153.rows;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      const rect = constCanvas.getBoundingClientRect();
      const W = Math.max(320, Math.floor(rect.width));
      const H = 290;
      constCanvas.width = W * dpr;
      constCanvas.height = H * dpr;
      const ctx = constCanvas.getContext("2d");
      ctx.scale(dpr, dpr);
      ctx.clearRect(0, 0, W, H);

      const cCobalt = getCssVar("--cobalt");
      const cEmerald = getCssVar("--emerald");
      const cGold = getCssVar("--gold");
      const cRule = getCssVar("--rule");

      const matched = [];
      let matchedNorms = 0;

      // Deterministic pseudo-polar spiral layout across 6,153 statutes
      for (let i = 0; i < rows.length; i++) {
        const r = rows[i];
        const hit = activeLifeMask > 0 && ((r[9] & activeLifeMask) !== 0);
        const angle = i * 2.3999632; // Golden angle spiral
        const rad = Math.sqrt((i + 1) / rows.length);
        const px = W * 0.5 + Math.cos(angle) * rad * (W * 0.45);
        const py = H * 0.5 + Math.sin(angle) * rad * (H * 0.43);

        if (hit) {
          matched.push(r);
          matchedNorms += r[2];
          ctx.fillStyle = r[3] === "D4" ? cGold : r[3] === "D3" ? cEmerald : cCobalt;
          const sz = r[2] > 200 ? 3.2 : 1.9;
          ctx.fillRect(px - sz / 2, py - sz / 2, sz, sz);
        } else {
          ctx.fillStyle = cRule;
          ctx.globalAlpha = 0.5;
          ctx.fillRect(px, py, 1.3, 1.3);
          ctx.globalAlpha = 1;
        }
      }

      if (constMetrics) {
        const pctStat = ((matched.length * 100) / rows.length).toFixed(1);
        const pctNorm = ((matchedNorms * 100) / 102333).toFixed(1);
        const d43 = matched.filter((x) => x[3] === "D4" || x[3] === "D3").length;
        const avgWstf = matched.length ? (matched.reduce((a, x) => a + x[10], 0) / matched.length).toFixed(2) : "—";
        constMetrics.innerHTML = `
          <div class="metric-sm"><div class="lbl">Governing Federal Laws</div><div class="val pass">${matched.length.toLocaleString()} / 6,153 (${pctStat}%)</div></div>
          <div class="metric-sm"><div class="lbl">Active Norms Governing You</div><div class="val">${matchedNorms.toLocaleString()} / 102,333 (${pctNorm}%)</div></div>
          <div class="metric-sm"><div class="lbl">Mean Readability (WSTF)</div><div class="val caution">${avgWstf}</div></div>
          <div class="metric-sm"><div class="lbl">Lean-Verified D4/D3 Anchors</div><div class="val">${d43} core statutes</div></div>
        `;
      }
      if (constTopList) {
        const top = matched.slice().sort((a, b) => b[2] - a[2]).slice(0, 10);
        const rowsHtml = top.map((r) =>
          `<tr><td><strong>${esc(r[1])}</strong> <span class="mute mono">${esc(r[0])}</span></td><td class="num">${r[4]}</td><td class="num">${r[2].toLocaleString()}</td><td class="num">${r[10]}</td><td><span class="badge ${r[3] === "D4" ? "d4" : r[3] === "D3" ? "d3" : ""}">${esc(r[3])}</span></td></tr>`
        ).join("") || `<tr><td colspan="5" class="mute">Toggle at least one life domain above to spotlight your governing laws.</td></tr>`;
        constTopList.innerHTML = `<div class="table-wrap"><table class="broadsheet"><thead><tr><th>Statute</th><th class="num">Year</th><th class="num">Norms</th><th class="num">WSTF</th><th>Impact Tier</th></tr></thead><tbody>${rowsHtml}</tbody></table></div>`;
      }
    }

    document.querySelectorAll("[data-life-bit]").forEach((btn) => {
      const bit = Number(btn.getAttribute("data-life-bit"));
      btn.classList.toggle("active", (activeLifeMask & bit) !== 0);
      btn.addEventListener("click", () => {
        activeLifeMask ^= bit;
        btn.classList.toggle("active", (activeLifeMask & bit) !== 0);
        drawConstellation();
      });
    });
    drawConstellationFn = drawConstellation;
    drawConstellation();

    // =========================================================================
    // ACT V — CI/CD FOR DEMOCRACY (Bundestag PR + Phrase Radar)
    // =========================================================================
    if (F) {
      // Viz 14: Bundestag PR Simulator (#16)
      const prTabs = document.getElementById("prTabs");
      const prView = document.getElementById("prDiffView");
      const prSlider = document.getElementById("prSlider");
      const prSliderLbl = document.getElementById("prSliderLabel");
      const prSliderVal = document.getElementById("prSliderVal");
      const prChecks = document.getElementById("prChecksList");
      let activePrIdx = 0;
      let prThresholdVal = F.bundestag_prs?.[0]?.default_param ?? 21;

      function evaluatePrChecks(pr, val) {
        if (pr.id === "pr_saninsfog_15b") {
          const ok = val >= 21;
          return {
            passed: ok,
            checks: [
              { name: "Art. 79 Abs. 3 GG Eternity Clause", ok: true, msg: "PASS" },
              { name: "Day-22 InsO § 15b × StGB § 266a Deadlock", ok, msg: ok ? `FIXED (window ${val}d >= 21d baseline)` : `FAIL (${val}d < 21d § 15a minimum -> reopens criminal double bind)` },
              { name: "Dangling Citation Check (304,929 Edges)", ok: true, msg: "PASS (0 broken)" },
              { name: "BGB § 193 × 16-State Alignment", ok: true, msg: "PASS (DE-BY vs DE-BE consistent)" },
            ],
          };
        }
        if (pr.id === "pr_gwg_55_3b") {
          const ok = val === 0;
          return {
            passed: ok,
            checks: [
              { name: "Art. 79 Abs. 3 GG Eternity Clause", ok: true, msg: "PASS" },
              { name: "Dangling Internal Citation Lint", ok, msg: ok ? "FIXED (519 -> 518 audited hits)" : `FAIL (+${val} unexecutable target references introduced)` },
              { name: "EU AMLD Transposition Check", ok: true, msg: "PASS" },
            ],
          };
        }
        // pr_erbstg_13c
        const ok = val >= 90;
        return {
          passed: ok,
          checks: [
            { name: "Art. 3 Abs. 1 GG Marginal Monotonicity", ok, msg: ok ? "FIXED (Linear phase-out removes +€4,050,030 binary cliff)" : `FAIL (Hard cliff at €${val}M re-introduces Art. 3 GG discontinuity)` },
            { name: "BVerfG 1 BvR 804/22 / 1 BvF 1/23 Trigger", ok, msg: ok ? "ADDRESSED" : "UNRESOLVED" },
            { name: "Eternity Clause (Art. 79 Abs. 3 GG)", ok: true, msg: "PASS" },
          ],
        };
      }

      function renderBundestagPr(skipHash) {
        const prs = F.bundestag_prs || [];
        const pr = prs[activePrIdx];
        if (!pr) return;
        prTabs?.querySelectorAll("button").forEach((b, i) => b.classList.toggle("active", i === activePrIdx));
        if (prSlider) {
          prSlider.min = String(pr.min_val);
          prSlider.max = String(pr.max_val);
          prSlider.value = String(prThresholdVal);
        }
        if (prSliderLbl) prSliderLbl.textContent = pr.param_label;
        if (prSliderVal) prSliderVal.textContent = String(prThresholdVal);

        const ev = evaluatePrChecks(pr, prThresholdVal);
        if (prView) {
          prView.innerHTML = `
            <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;margin-bottom:8px">
              <div><strong>${esc(pr.bill)}</strong> · <span class="badge info">${esc(pr.law)}</span></div>
              <span class="badge ${ev.passed ? "ok" : "warn"}">${ev.passed ? "CI GATE PASS" : "CI GATE BLOCKED"} · ${pr.upstream_affected} downstream callers</span>
            </div>
            <div style="font-weight:600;margin-bottom:6px">${esc(pr.title)}</div>
            <div class="pr-diff">
              <div class="pr-diff-line del">${esc(pr.before_line)}</div>
              <div class="pr-diff-line add">${esc(pr.after_line)}</div>
            </div>
          `;
        }
        if (prChecks) {
          prChecks.innerHTML = ev.checks.map((c) => `
            <div class="pr-check-row">
              <span>${esc(c.name)}</span>
              <span class="badge ${c.ok ? "ok" : "warn"}">${esc(c.msg)}</span>
            </div>
          `).join("");
        }
        window.NORMVM_STATE.pr = {
          id: pr.id,
          bill: pr.bill,
          law: pr.law,
          title: pr.title,
          beforeLine: pr.before_line,
          afterLine: pr.after_line,
          passed: ev.passed,
          paramLabel: pr.param_label,
          paramVal: prThresholdVal,
          upstream: pr.upstream_affected,
        };
        if (!skipHash && Share.setHashParam) Share.setHashParam("pr", pr.id);
      }

      if (prTabs && F.bundestag_prs) {
        prTabs.innerHTML = F.bundestag_prs.map((p, i) =>
          `<button type="button" class="pill-btn ${i === 0 ? "active" : ""}" data-pr-idx="${i}">${esc(p.law)}</button>`
        ).join("");
        prTabs.querySelectorAll("button").forEach((b) => {
          b.addEventListener("click", () => {
            activePrIdx = Number(b.getAttribute("data-pr-idx"));
            prThresholdVal = F.bundestag_prs[activePrIdx].default_param;
            renderBundestagPr();
          });
        });
      }
      prSlider?.addEventListener("input", (e) => { prThresholdVal = Number(e.target.value); renderBundestagPr(); });
      renderBundestagPr(true);

      // Viz 15: Phrase & Zeitgeist Search + Fax-Machine Counter (#17)
      const phraseChips = document.getElementById("phraseChips");
      const phraseSearch = document.getElementById("phraseSearchInput");
      const phraseTimelineSvg = document.getElementById("phraseTimelineSvg");
      const phraseExamplesEl = document.getElementById("phraseExamples");
      const phraseKeys = Object.keys(F.phrase_index || {});
      let activePhrase = "Telefax";

      function renderPhrase(term, skipHash) {
        const idx = F.phrase_index || {};
        const key = phraseKeys.find((k) => k.toLowerCase() === String(term).toLowerCase())
          || phraseKeys.find((k) => k.toLowerCase().includes(String(term).toLowerCase()))
          || "Telefax";
        activePhrase = key;
        const info = idx[key];
        if (!info) return;

        phraseChips?.querySelectorAll("button").forEach((b) =>
          b.classList.toggle("active", b.getAttribute("data-phrase") === key)
        );
        if (phraseSearch && phraseSearch.value !== key && document.activeElement !== phraseSearch) {
          phraseSearch.value = key;
        }

        if (phraseTimelineSvg) {
          const decs = ["1860s","1870s","1880s","1890s","1900s","1910s","1920s","1930s","1940s","1950s","1960s","1970s","1980s","1990s","2000s","2010s","2020s"];
          const vals = decs.map((d) => info.decade_hits?.[d] || 0);
          const maxV = Math.max(1, ...vals);
          const W = 900, H = 170, padL = 44, padR = 18, padT = 18, padB = 30;
          const bw = (W - padL - padR) / decs.length - 4;
          let out = `<line x1="${padL}" y1="${H - padB}" x2="${W - padR}" y2="${H - padB}" stroke="var(--rule)" />`;
          decs.forEach((d, i) => {
            const v = vals[i];
            const bh = (v / maxV) * (H - padT - padB);
            const x = padL + i * (bw + 4);
            const y = H - padB - bh;
            out += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${bw.toFixed(1)}" height="${Math.max(1, bh).toFixed(1)}" fill="${v > 0 ? "var(--amber)" : "var(--rule)"}" opacity="${v > 0 ? 0.9 : 0.3}" />`;
            if (v > 0) {
              out += `<text x="${(x + bw / 2).toFixed(1)}" y="${(y - 4).toFixed(1)}" text-anchor="middle" fill="var(--ink)" font-size="9.5" font-family="var(--mono)">${v}</text>`;
            }
            if (i % 2 === 0 || i === decs.length - 1) {
              out += `<text x="${(x + bw / 2).toFixed(1)}" y="${H - 10}" text-anchor="middle" fill="var(--mute)" font-size="9.5" font-family="var(--mono)">${d.slice(0, 4)}</text>`;
            }
          });
          phraseTimelineSvg.innerHTML = out;
        }

        if (phraseExamplesEl) {
          const exHtml = (info.examples || []).slice(0, 5).map((ex) => {
            const safeSnip = esc(ex.snippet);
            return `<div style="padding:10px 0;border-bottom:1px solid var(--rule)">
              <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:6px">
                <strong>${esc(ex.jurabk)} ${esc(ex.enbez)} (${ex.year})</strong>
                <span class="badge">${esc(ex.sha)}</span>
              </div>
              <div class="mute" style="font-size:0.85rem;margin-top:4px">…${safeSnip}…</div>
            </div>`;
          }).join("");
          phraseExamplesEl.innerHTML =
            `<div style="margin-bottom:8px"><strong>"${esc(key)}"</strong> appears in <span class="mono caution">${info.statute_count.toLocaleString()}</span> active federal statutes.</div>` +
            exHtml;
        }

        const firstEx = info.examples?.[0];
        window.NORMVM_STATE.phrase = {
          term: key,
          statuteCount: info.statute_count,
          decadeHits: info.decade_hits,
          exampleCite: firstEx ? `${firstEx.jurabk} ${firstEx.enbez} (${firstEx.year})` : "",
          exampleSnippet: firstEx ? firstEx.snippet : "",
        };
        if (!skipHash && Share.setHashParam) Share.setHashParam("phrase", key);
      }

      if (phraseChips && phraseKeys.length) {
        phraseChips.innerHTML = phraseKeys.map((k) =>
          `<button type="button" class="pill-btn ${k === "Telefax" ? "active" : ""}" data-phrase="${esc(k)}">${esc(k)} (${F.phrase_index[k].statute_count})</button>`
        ).join("");
        phraseChips.querySelectorAll("button").forEach((b) => {
          b.addEventListener("click", () => renderPhrase(b.getAttribute("data-phrase")));
        });
      }
      phraseSearch?.addEventListener("input", () => {
        const q = phraseSearch.value.trim();
        if (q) renderPhrase(q);
      });
      renderPhrase("Telefax", true);

      // =========================================================================
      // ACT VI — DEEP TEXTUAL FORENSICS
      // =========================================================================
      // Viz 17: Cultural & Gender Drift + Fossil Word Finder (#23)
      const genderSvg = document.getElementById("genderDriftSvg");
      const fossilCards = document.getElementById("fossilCards");
      const fossilOut = document.getElementById("fossilOut");
      if (genderSvg && F.decade_series) {
        const rows = F.decade_series;
        const W = 940, H = 230, padL = 54, padR = 24, padT = 22, padB = 34;
        const maxV = Math.max(10, ...rows.flatMap((r) => [r.masculine_per_10k, r.paired_per_10k, r.neutral_per_10k])) * 1.1;
        const xOf = (i) => padL + (i / Math.max(1, rows.length - 1)) * (W - padL - padR);
        const yOf = (v) => H - padB - (v / maxV) * (H - padT - padB);
        let out = "";
        for (let g = 0; g <= 4; g++) {
          const val = (maxV * g) / 4;
          const y = yOf(val).toFixed(1);
          out += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" />`;
          out += `<text x="${padL - 8}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">${val.toFixed(1)}</text>`;
        }
        rows.forEach((r, i) => {
          if (i % 2 === 0 || i === rows.length - 1) {
            out += `<text x="${xOf(i).toFixed(1)}" y="${H - 12}" text-anchor="middle" fill="var(--mute)" font-size="10" font-family="var(--mono)">${esc(r.decade)}</text>`;
          }
        });
        [
          { k: "masculine_per_10k", c: "var(--crimson)" },
          { k: "paired_per_10k", c: "var(--cobalt)" },
          { k: "neutral_per_10k", c: "var(--emerald)" },
        ].forEach((s) => {
          const dPath = rows.map((r, i) => `${i === 0 ? "M" : "L"}${xOf(i).toFixed(1)},${yOf(r[s.k] || 0).toFixed(1)}`).join(" ");
          out += `<path d="${dPath}" fill="none" stroke="${s.c}" stroke-width="2.4" />`;
        });
        genderSvg.innerHTML = out;
      }

      if (fossilCards && F.phrase_index) {
        const fossils = ["Fräulein", "Telegramm", "Reichsmark", "Sittlichkeit"];
        const showFossil = (fw) => {
          const info = F.phrase_index[fw];
          fossilCards.querySelectorAll("button").forEach((b) => b.classList.toggle("active", b.getAttribute("data-fossil") === fw));
          if (info && fossilOut) {
            const ex = info.examples?.[0];
            fossilOut.innerHTML = `<strong>Fossil Term "${esc(fw)}"</strong> (${info.statute_count} federal laws) — ` +
              (ex ? `<strong>${esc(ex.jurabk)} ${esc(ex.enbez)} (${ex.year})</strong>: "${esc(ex.snippet)}"` : "");
          }
        };
        fossilCards.innerHTML = fossils.map((fw, idx) => {
          const info = F.phrase_index[fw];
          return `<button type="button" class="fossil-card ${idx === 0 ? "active" : ""}" data-fossil="${esc(fw)}">
            <div class="kicker amber" style="margin-bottom:4px">${info ? info.statute_count : 0} Laws</div>
            <strong>${esc(fw)}</strong>
            <div class="mute" style="font-size:0.78rem;margin-top:4px">${esc(info?.examples?.[0]?.jurabk || "")} ${esc(info?.examples?.[0]?.enbez || "")}</div>
          </button>`;
        }).join("");
        fossilCards.querySelectorAll("button").forEach((b) => {
          b.addEventListener("click", () => showFossil(b.getAttribute("data-fossil")));
        });
        showFossil("Fräulein");
      }

      // Viz 18: Contradictory Legaldefinitionen Collision Matrix (#24)
      const defTabs = document.getElementById("defTabs");
      const defGrid = document.getElementById("defCardsGrid");
      const defSearch = document.getElementById("defSearch");
      const defKeys = Object.keys(F.legal_definitions || {});
      let activeDefTerm = defKeys.includes("Unternehmer") ? "Unternehmer" : defKeys[0];

      function renderDefs(term, skipHash) {
        const map = F.legal_definitions || {};
        const key = defKeys.find((k) => k.toLowerCase() === String(term).toLowerCase()) || activeDefTerm;
        activeDefTerm = key;
        defTabs?.querySelectorAll("button").forEach((b) => b.classList.toggle("active", b.getAttribute("data-def") === key));
        const q = (defSearch?.value || "").trim().toLowerCase();
        const items = (map[key] || []).filter((x) => !q || x.jurabk.toLowerCase().includes(q) || x.quote.toLowerCase().includes(q));
        if (defGrid) {
          defGrid.innerHTML = items.map((d) => `
            <div class="def-card">
              <div style="display:flex;justify-content:space-between;align-items:center;gap:6px;margin-bottom:6px">
                <strong>${esc(d.jurabk)} ${esc(d.enbez)} (${d.year})</strong>
                <span class="badge info">${esc(d.sha)}</span>
              </div>
              <div class="mute" style="font-size:0.84rem;line-height:1.5">${esc(d.quote)}</div>
            </div>
          `).join("") || `<div class="mute">No matching statutory definitions.</div>`;
        }
        if (!skipHash && Share.setHashParam && key) Share.setHashParam("def", key);
      }
      if (defTabs && defKeys.length) {
        defTabs.innerHTML = defKeys.map((k) =>
          `<button type="button" class="pill-btn ${k === activeDefTerm ? "active" : ""}" data-def="${esc(k)}">${esc(k)} (${F.legal_definitions[k].length})</button>`
        ).join("");
        defTabs.querySelectorAll("button").forEach((b) => {
          b.addEventListener("click", () => renderDefs(b.getAttribute("data-def")));
        });
      }
      defSearch?.addEventListener("input", () => renderDefs(activeDefTerm));
      renderDefs(activeDefTerm, true);

      // Viz 19: Stealth Inflation Tracker Dumbbell Chart (#26)
      const infSvg = document.getElementById("inflationDumbbellSvg");
      const infOut = document.getElementById("inflationReadout");
      let infSort = "erosion";
      function renderInflationChart() {
        if (!infSvg || !F.stealth_inflation) return;
        const rows = F.stealth_inflation.slice();
        if (infSort === "erosion") rows.sort((a, b) => b.erosion_pct - a.erosion_pct || b.cpi_adjusted_2026_eur - a.cpi_adjusted_2026_eur);
        else rows.sort((a, b) => b.cpi_adjusted_2026_eur - a.cpi_adjusted_2026_eur);
        const top = rows.slice(0, 14);
        const W = 940, padL = 170, padR = 96, padT = 20, padB = 26, rowH = 22;
        const H = padT + padB + top.length * rowH;
        infSvg.setAttribute("viewBox", `0 0 ${W} ${H}`);

        const maxLog = Math.log10(Math.max(10, ...top.map((x) => x.cpi_adjusted_2026_eur)) * 1.3);
        const minLog = 0;
        const xOf = (val) => padL + ((Math.log10(Math.max(1, val)) - minLog) / (maxLog - minLog)) * (W - padL - padR);

        let out = "";
        for (const v of [1, 10, 100, 1000, 10000, 100000]) {
          const lx = xOf(v);
          if (lx >= padL && lx <= W - padR) {
            out += `<line x1="${lx.toFixed(1)}" y1="${padT}" x2="${lx.toFixed(1)}" y2="${H - padB}" stroke="var(--rule)" />`;
            out += `<text x="${lx.toFixed(1)}" y="${H - 8}" text-anchor="middle" fill="var(--mute)" font-size="10" font-family="var(--mono)">€${v >= 1000 ? (v / 1000) + "k" : v}</text>`;
          }
        }
        top.forEach((r, idx) => {
          const y = padT + idx * rowH + 11;
          const x1 = xOf(r.nominal_eur);
          const x2 = xOf(r.cpi_adjusted_2026_eur);
          out += `<g class="inf-row" data-inf-idx="${idx}" style="cursor:pointer">`;
          out += `<text x="${padL - 8}" y="${y + 4}" text-anchor="end" fill="var(--ink)" font-size="10.5" font-family="var(--mono)">${esc(r.jurabk)} ${esc(r.enbez)} (${r.year})</text>`;
          out += `<line x1="${x1.toFixed(1)}" y1="${y}" x2="${x2.toFixed(1)}" y2="${y}" stroke="var(--amber)" stroke-width="2.5" />`;
          out += `<circle cx="${x1.toFixed(1)}" cy="${y}" r="4.2" fill="var(--cobalt)" />`;
          out += `<circle cx="${x2.toFixed(1)}" cy="${y}" r="4.8" fill="var(--crimson)" />`;
          out += `<text x="${(x2 + 8).toFixed(1)}" y="${y + 4}" fill="var(--crimson)" font-size="10" font-family="var(--mono)">−${r.erosion_pct}%</text>`;
          out += `</g>`;
        });
        infSvg.innerHTML = out;
        infSvg.querySelectorAll(".inf-row").forEach((g) => {
          g.addEventListener("click", () => {
            const r = top[Number(g.getAttribute("data-inf-idx"))];
            if (r && infOut) {
              infOut.innerHTML =
                `<strong>${esc(r.jurabk)} ${esc(r.enbez)} (${r.year})</strong> — Raw: <span class="mono">${esc(r.raw)}</span> ` +
                `(${r.nominal_eur.toLocaleString()} € nominal → <span class="danger mono">${r.cpi_adjusted_2026_eur.toLocaleString()} €</span> in 2026 purchasing power, −${r.erosion_pct}% real erosion). ` +
                `<br><span class="mute">${esc(r.snippet)}…</span>`;
            }
          });
        });
      }
      document.querySelectorAll("[data-inf-sort]").forEach((b) => {
        b.addEventListener("click", () => {
          document.querySelectorAll("[data-inf-sort]").forEach((x) => x.classList.remove("active"));
          b.classList.add("active");
          infSort = b.getAttribute("data-inf-sort");
          renderInflationChart();
        });
      });
      renderInflationChart();

      // Viz 20: Human Readability Beeswarm (WSTF) + Hardest Sentence (#27)
      const beeSvg = document.getElementById("readabilityBeeswarmSvg");
      const beeOut = document.getElementById("readabilityReadout");
      const hardestEl = document.getElementById("hardestSentenceBox");
      if (beeSvg && F.readability_beeswarm) {
        const pts = F.readability_beeswarm;
        const iconic = new Set(["gg", "bgb", "stgb", "hgb", "inso", "ao_1977", "estg", "sgb_2"]);
        const W = 940, H = 260, padL = 54, padR = 24, padT = 22, padB = 34;
        const xOf = (w) => padL + ((Math.min(20, Math.max(4, w)) - 4) / 16) * (W - padL - padR);
        const yOf = (sl) => H - padB - (Math.min(45, Math.max(5, sl)) / 45) * (H - padT - padB);

        let out = "";
        for (const w of [4, 6, 8, 10, 12, 14, 16, 18, 20]) {
          const x = xOf(w).toFixed(1);
          out += `<line x1="${x}" y1="${padT}" x2="${x}" y2="${H - padB}" stroke="var(--rule)" />`;
          out += `<text x="${x}" y="${H - 12}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">WSTF ${w}</text>`;
        }
        for (const sl of [10, 20, 30, 40]) {
          const y = yOf(sl).toFixed(1);
          out += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" />`;
          out += `<text x="${padL - 8}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="10.5" font-family="var(--mono)">${sl}w</text>`;
        }
        const iconLabels = [];
        const calloutCfg = {
          stgb: { dx: -16, dy: -22 },
          bgb: { dx: -18, dy: 20 },
          gg: { dx: 18, dy: 20 },
          sgb_2: { dx: -26, dy: -22 },
          ao_1977: { dx: -32, dy: 4 },
          inso: { dx: -22, dy: 24 },
          estg: { dx: 18, dy: 8 },
          hgb: { dx: -24, dy: 26 },
        };
        pts.forEach((p, i) => {
          const isIcon = iconic.has(p.slug);
          const cx = Number(xOf(p.wstf));
          const cy = Number(yOf(p.avg_sl));
          const col = isIcon ? "var(--gold)" : (p.wstf >= 13 ? "var(--crimson)" : p.wstf >= 11 ? "var(--amber)" : "var(--cobalt)");
          const r = isIcon ? 6.2 : 3.6;
          out += `<g class="bee-pt" data-bee-idx="${i}" style="cursor:pointer"><circle cx="${cx.toFixed(1)}" cy="${cy.toFixed(1)}" r="${r}" fill="${col}" stroke="var(--bg)" stroke-width="1" opacity="${isIcon ? 1 : 0.78}" /></g>`;
          if (isIcon) {
            const txt = `${p.jurabk} (${p.wstf})`;
            const w = Math.max(58, txt.length * 6.3 + 10);
            const h = 16;
            const cfg = calloutCfg[p.slug] || { dx: 14, dy: -16 };
            let bx = cfg.dx < 0 ? cx + cfg.dx - w : cx + cfg.dx;
            let by = cy + cfg.dy - h / 2;
            bx = Math.max(54, Math.min(896 - w, bx));
            by = Math.max(16, Math.min(218 - h, by));
            iconLabels.push({ idx: i, cx, cy, txt, w, h, bx, by });
          }
        });
        for (let pass = 0; pass < 36; pass++) {
          for (let a = 0; a < iconLabels.length; a++) {
            for (let b = a + 1; b < iconLabels.length; b++) {
              const A = iconLabels[a], B = iconLabels[b];
              const overlapX = Math.min(A.bx + A.w + 4, B.bx + B.w + 4) - Math.max(A.bx - 4, B.bx - 4);
              const overlapY = Math.min(A.by + A.h + 4, B.by + B.h + 4) - Math.max(A.by - 4, B.by - 4);
              if (overlapX > 0 && overlapY > 0) {
                const midYA = A.by + A.h / 2, midYB = B.by + B.h / 2;
                const push = midYA <= midYB ? -3 : 3;
                A.by = Math.max(16, Math.min(218 - A.h, A.by + push));
                B.by = Math.max(16, Math.min(218 - B.h, B.by - push));
              }
            }
          }
        }
        iconLabels.forEach((lbl) => {
          const lx = lbl.cx < lbl.bx ? lbl.bx : (lbl.cx > lbl.bx + lbl.w ? lbl.bx + lbl.w : lbl.bx + lbl.w / 2);
          const ly = lbl.by + lbl.h / 2;
          out += `<g class="bee-pt" data-bee-idx="${lbl.idx}" style="cursor:pointer">`;
          out += `<line x1="${lbl.cx.toFixed(1)}" y1="${lbl.cy.toFixed(1)}" x2="${lx.toFixed(1)}" y2="${ly.toFixed(1)}" stroke="var(--gold)" stroke-width="1" stroke-dasharray="2,2" opacity="0.88" />`;
          out += `<rect x="${lbl.bx.toFixed(1)}" y="${lbl.by.toFixed(1)}" width="${lbl.w.toFixed(1)}" height="${lbl.h}" rx="3" fill="var(--bg)" fill-opacity="0.94" stroke="var(--gold)" stroke-width="0.8" />`;
          out += `<text x="${(lbl.bx + lbl.w / 2).toFixed(1)}" y="${(lbl.by + 11.5).toFixed(1)}" text-anchor="middle" fill="var(--ink)" font-size="10" font-weight="700" font-family="var(--mono)">${esc(lbl.txt)}</text>`;
          out += `</g>`;
        });
        beeSvg.innerHTML = out;
        beeSvg.querySelectorAll(".bee-pt").forEach((g) => {
          g.addEventListener("click", () => {
            const p = pts[Number(g.getAttribute("data-bee-idx"))];
            if (p && beeOut) {
              beeOut.innerHTML = `<strong>${esc(p.jurabk)} (${p.year})</strong> — ${esc(p.title)} · WSTF: <span class="mono">${p.wstf}</span> · Avg Sentence: <span class="mono">${p.avg_sl} words</span> · Polysyllables: <span class="mono">${p.poly_pct}%</span>`;
            }
          });
        });
      }
      if (hardestEl && F.hardest_sentence) {
        const hs = F.hardest_sentence;
        hardestEl.innerHTML = `
          <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:8px;margin-bottom:6px">
            <strong>Hardest Sentence Spotlight: ${esc(hs.jurabk)} ${esc(hs.enbez)}</strong>
            <span class="badge warn">${hs.words} words in 1 single sentence</span>
          </div>
          <blockquote class="statute-quote">${esc(hs.text)}</blockquote>
        `;
      }

      // Viz 21: Ghost Code Cemetery + git rm --dry-run Preview (#28)
      const ghostBody = document.getElementById("ghostBody");
      const ghostDryRunOut = document.getElementById("ghostDryRunOut");
      const ghostToggleAll = document.getElementById("ghostSelectAllBtn");
      const ghosts = F.ghost_cemetery || [];
      const selectedGhosts = new Set(ghosts.slice(0, 5).map((g) => g.slug));

      function renderGhosts() {
        if (!ghostBody) return;
        ghostBody.innerHTML = ghosts.map((g) => {
          const chk = selectedGhosts.has(g.slug) ? "checked" : "";
          return `<tr>
            <td><input type="checkbox" class="ghost-chk" data-gslug="${esc(g.slug)}" ${chk}></td>
            <td><strong>${esc(g.jurabk)}</strong><br><span class="mute mono" style="font-size:0.72rem">${esc(g.slug)} · ${esc(g.sha)}</span></td>
            <td style="font-size:0.84rem">${esc(g.title)}</td>
            <td class="num">${g.year}</td>
            <td class="num">${g.active_norms}</td>
            <td class="num">${g.words.toLocaleString()}</td>
          </tr>`;
        }).join("");

        ghostBody.querySelectorAll(".ghost-chk").forEach((cb) => {
          cb.addEventListener("change", () => {
            const sl = cb.getAttribute("data-gslug");
            if (cb.checked) selectedGhosts.add(sl);
            else selectedGhosts.delete(sl);
            updateGhostDryRun();
          });
        });
        updateGhostDryRun();
      }
      function updateGhostDryRun() {
        if (!ghostDryRunOut) return;
        const picked = ghosts.filter((g) => selectedGhosts.has(g.slug));
        const pNorms = picked.reduce((a, g) => a + g.active_norms, 0);
        const pWords = picked.reduce((a, g) => a + g.words, 0);
        const cmdFiles = picked.slice(0, 6).map((g) => `${g.slug}.xml`).join(" ") + (picked.length > 6 ? ` ... (+${picked.length - 6} more)` : "");
        ghostDryRunOut.innerHTML =
          `<code>$ git rm --dry-run ${esc(cmdFiles || "(select laws below)")}</code><br>` +
          `<span class="pass mono">0 broken inter-statute edges (in_deg = 0, out_deg = 0, 0 text cross-mentions)</span> · ` +
          `Staged repeal: <strong>${picked.length} statutes</strong> · <span class="mono">${pNorms.toLocaleString()}</span> active norms · <span class="mono">${pWords.toLocaleString()}</span> words.`;
      }
      ghostToggleAll?.addEventListener("click", () => {
        if (selectedGhosts.size === ghosts.length) selectedGhosts.clear();
        else ghosts.forEach((g) => selectedGhosts.add(g.slug));
        renderGhosts();
      });
      renderGhosts();

      // =========================================================================
      // Hash Deep-Linking Handlers
      // =========================================================================
      // repeal & cliff handlers registered inside their respective scopes above
      window.NORMVM_HASH_HANDLERS.trap = (trapId, scroll) => {
        const ti = D.traps.findIndex((t) => t.id === trapId);
        if (ti >= 0) renderTrap(ti, true);
        if (scroll) document.getElementById("traps")?.scrollIntoView({ behavior: "smooth" });
      };
      window.NORMVM_HASH_HANDLERS.phrase = (term, scroll) => {
        renderPhrase(term, true);
        if (scroll) document.getElementById("act5-phrases")?.scrollIntoView({ behavior: "smooth" });
      };
      window.NORMVM_HASH_HANDLERS.def = (term, scroll) => {
        renderDefs(term, true);
        if (scroll) document.getElementById("act6-defs")?.scrollIntoView({ behavior: "smooth" });
      };
      window.NORMVM_HASH_HANDLERS.pr = (prId, scroll) => {
        const pi = (F.bundestag_prs || []).findIndex((p) => p.id === prId);
        if (pi >= 0) {
          activePrIdx = pi;
          prThresholdVal = F.bundestag_prs[pi].default_param;
          renderBundestagPr(true);
        }
        if (scroll) document.getElementById("act5-pr")?.scrollIntoView({ behavior: "smooth" });
      };
      if (Share.applyCurrentHash) Share.applyCurrentHash();
    }

    // =========================================================================
    // Global Search Modal ('/' shortcut across ALL 6,153 statutes + 8 Traps)
    // =========================================================================
    const modal = document.getElementById("searchModal");
    const modalInput = document.getElementById("modalSearchInput");
    const modalResults = document.getElementById("modalSearchResults");
    function openModal() {
      if (!modal) return;
      modal.removeAttribute("hidden");
      if (modalInput) { modalInput.value = ""; modalInput.focus(); renderModalResults(""); }
    }
    function closeModal() { modal?.setAttribute("hidden", ""); }
    function renderModalResults(q) {
      if (!modalResults) return;
      const ql = q.trim().toLowerCase();
      const tHits = (D.traps || []).filter((t) => !ql || t.headline.toLowerCase().includes(ql) || t.tag.toLowerCase().includes(ql)).slice(0, 4);
      const sRows = F?.compact_6153?.rows || [];
      const sHits = sRows.filter((r) => !ql || r[0].toLowerCase().includes(ql) || r[1].toLowerCase().includes(ql)).slice(0, 10);

      modalResults.innerHTML =
        `<div class="mute" style="font-size:0.75rem;text-transform:uppercase;margin:8px 0">Statutory Traps</div>` +
        tHits.map((t) => `<div style="padding:6px 0;border-bottom:1px solid var(--rule)"><a href="#trap=${esc(t.id)}" class="modal-jump-trap" data-tid="${esc(t.id)}">${esc(t.num)} — ${esc(t.headline)}</a> <span class="mute">(${esc(t.tag)})</span></div>`).join("") +
        `<div class="mute" style="font-size:0.75rem;text-transform:uppercase;margin:12px 0 6px 0">All 6,153 Federal Statutes (Click to Inspect Jenga Blast Radius)</div>` +
        sHits.map((r) => `<div style="padding:6px 0;border-bottom:1px solid var(--rule)"><a href="#repeal=${esc(r[0])}" class="modal-jump-jenga" data-jslug="${esc(r[0])}"><strong>${esc(r[1])}</strong></a> <span class="mono mute">${esc(r[0])}</span> · ${r[2].toLocaleString()} norms · ${r[6]} callers <span class="badge">${esc(r[3])}</span></div>`).join("");

      modalResults.querySelectorAll(".modal-jump-trap").forEach((a) => {
        a.addEventListener("click", (e) => {
          e.preventDefault();
          closeModal();
          window.NORMVM_HASH_HANDLERS.trap?.(a.getAttribute("data-tid"), true);
        });
      });
      modalResults.querySelectorAll(".modal-jump-jenga").forEach((a) => {
        a.addEventListener("click", (e) => {
          e.preventDefault();
          closeModal();
          window.NORMVM_HASH_HANDLERS.repeal?.(a.getAttribute("data-jslug"), true);
        });
      });
    }
    document.getElementById("searchOpenBtn")?.addEventListener("click", openModal);
    document.getElementById("modalCloseBtn")?.addEventListener("click", closeModal);
    modal?.addEventListener("click", (e) => { if (e.target === modal) closeModal(); });
    modalInput?.addEventListener("input", () => renderModalResults(modalInput.value));
    document.addEventListener("keydown", (e) => {
      if (e.key === "/" && !["INPUT", "TEXTAREA", "SELECT"].includes(document.activeElement?.tagName)) {
        e.preventDefault();
        openModal();
      } else if (e.key === "Escape") {
        closeModal();
        aboutModal?.setAttribute("hidden", "");
      }
    });

    window.addEventListener("resize", redrawDynamicCanvases);
  });
})();
