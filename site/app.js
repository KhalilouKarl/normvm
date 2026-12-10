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

    let currentLang = (document.documentElement.lang || "en").toLowerCase().startsWith("de") ? "de" : "en";
    try {
      const savedL = localStorage.getItem("normvm_lang");
      if (document.documentElement.getAttribute("data-lock-lang") !== "1" && (savedL === "en" || savedL === "de")) {
        if (!document.documentElement.getAttribute("data-default-lang")) currentLang = savedL;
      }
    } catch (_) {}

    const I18N = {
      en: {
        brand_sub: "Federal Law Audit",
        nav_prog: "Progress", nav_def: "Defects", nav_cliff: "Cliffs", nav_dil: "Dilemmas", nav_corp: "Corpus", nav_meth: "Methods", nav_about: "About",
        hero_kicker: "EMPIRICAL LEGAL METRICS & FORMAL VERIFICATION · PINNED XML CORPUS",
        hero_h1: "How Much of German Federal Law Can Be Formally Verified?",
        idx_1: "Formalization Progress: Verified vs. Open Law",
        idx_2: "Complete Ledger of 990 Defects, Relics & Collisions",
        idx_3: 'Step Discontinuities: <span class="nowrap">−€99.64</span> and <span class="nowrap">+€4,050,030</span> on <span class="nowrap">+€1</span>',
        idx_4: "Normative Collisions & Burden of Proof in Court",
        idx_5: "Seven Decades of Statutes, Decrees & Complexity",
        idx_6: "Methodology, Limits & Open-Core Verification",
        art1_kicker: "ARTICLE I · SCOPE & TRANSPARENCY",
        art1_h2: "Formalization Progress: What Is Actually Proved and What Remains Open",
        fig1_lbl: "FIGURE 1 · 3-LEVEL PROGRESS & BOUNTY ATLAS",
        fig1_title: "Three-Level Verification Progress: EU, Federal (6,153 Statutes), and 16 Bundesländer",
        fig1_sub: "Upper chart: verified vs. formalizable laws across EU, Bund, and Länder (replay Waves W0→W5). Below: 9 federal domains, 4×4 State Grid, EU track, and 25 contributor bounties.",
        fig1_src: "Source: QuantLaw/gesetze-im-internet XML snapshot (commit 72ad895b8df3), pre-compiler v2 counts, and lean/NormVM/ + clusters/ theorems.",
        fig2_lbl: "FIGURE 2 · STATUTE-BY-STATUTE PROGRESS LEDGER",
        fig2_title: "Verified Core Clauses vs. Open Statutory Backlog (All 6,153 Statutes)",
        fig2_sub: "Switch tabs to audit every verified federal provision, inspect the highest-impact open codes ranked by citation centrality, or search any of the 6,153 federal laws.",
        prog_tab_open: "High-Priority Open (Top 40)", prog_tab_all: "Search All 6,153 Statutes", prog_tab_eu: "EU Regulations Tracked",
        prog_search_ph: "Search statute, title, or slug (ZPO, BGB, AI Act)…",
        prog_detail_init: "Select any row above to inspect its verified clause scope, open norm count, and XML provenance.",
        fig3_lbl: "FIGURE 3 · NATIONAL CORPUS TAPESTRY",
        fig3_title: "All 6,153 Federal Statutes Grouped by Enactment Decade (1871–2026)",
        fig3_sub: "Toggle between verified statutes vs. structural formalizability. Hover any vertical thread to inspect the underlying federal law.",
        tap_progress: "Verification Progress (Verified Core)", tap_v2: "Structural Estimate (71.13% Frontier)", tap_v1: "Arithmetic Only (10.19% Ceiling)",
        art2_kicker: "ARTICLE II · COMPLETE EMPIRICAL AUDIT",
        art2_h2: "Every Bug, Contradiction, and Statutory Relic Found (990 Entries)",
        fig4_lbl: "FIGURE 4 · AUDIT TAXONOMY BY VERIFICATION KIND",
        fig4_title: "Distribution of All 990 Cataloged Findings Across Six Categories",
        fig4_sub: "Click any bar below to open its full searchable ledger in Figure 5.",
        fig5_lbl: "FIGURE 5 · COMPLETE DEFECT & ANOMALY EXPLORER (990/990)",
        fig5_title: "Inspect Every Broken Reference, Active D-Mark Clause, Expired Sunset & Proved Trap",
        fig5_sub: "All 519 broken internal pointers and all 365 active DM clauses are loaded in full—never capped at a top-10 sample.",
        def_tab_traps: "Proved Collisions & Cliffs (8)", def_tab_dang: "Broken Citations (519)", def_tab_dm: "Active D-Mark Clauses (365)",
        def_tab_zomb: "Expired Sunsets (57)", def_tab_ghost: "Ghost Statutes (40)", def_tab_cyc: "Definitional Loops (1)",
        def_search_ph: "Filter statute, §, or amount…",
        def_distinct: "Compact view (max 2 entries per statute on empty search)",
        def_detail_init: "Click any entry to view the verbatim German statutory passage, SHA-256 hash prefix, and citation summary.",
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
        l2_rep_lbl: "Authority Kind", l2_umwg_lbl: "Transformation Kind", l2_mopeg_lbl: "MoPeG Regime",
        l2_app: "Internal Approval Present", l2_deed: "Notarial Deed (§ 15(3) GmbHG)", l2_side: "Informal Earn-Out Side Letter", l2_re: "Real Estate (§ 49(2) HGB)", l2_ekg: "Einheits-KG Mode",
        corners_lbl: "32 Doctrinal & Evidentiary Corners", share_proof_lbl: "Export proof card:", share_lbl: "Export chart card:",
        art5_kicker: "ARTICLE V · LONG-RUN LEGISLATIVE STRUCTURE",
        art5_h2: "Seven Decades of Federal Lawmaking: Decrees, Dependencies & Readability",
        fig8_lbl: "FIGURE 8 · ENACTMENT ERAS & DECREE SHARE",
        fig8_title: "Surviving 2026 Federal Law by Government Era (Gesetz vs. Rechtsverordnung)",
        fig8_sub: "Click any horizontal bar to inspect the five largest surviving laws enacted during that era.",
        era_t1: "Statute Count (6,153)", era_t2: "Active Norms (102,333)", era_t3: "Word Count (20.5M)",
        fig9_lbl: "FIGURE 9 · CONSTITUTIONAL STABILITY (1949–2026)",
        fig9_title: "Grundgesetz Amendment Ring: 136 of 201 Constitutional Provisions Unchanged Since 1949",
        fig9_sub: "Art. 1 (Human Dignity) and Art. 20 rest inside the Art. 79 Abs. 3 Eternity Clause dashed boundary. Scrub the year or click any spoke.",
        gg_yr_lbl: "Year:",
        fig10_lbl: "FIGURE 10 · INTER-STATUTE DEPENDENCY GRAPH (304,929 CITATIONS)",
        fig10_title: "Repeal Blast Radius Across 6,153 Federal Laws",
        fig10_sub: "Pull any stone directly from the isometric 54-code tower (or search any of the 6,153 laws) to watch its 1st-order dependents shear and 2nd-order cascade tilt.",
        jenga_reset: "Rebuild Tower",
        fig11_lbl: "FIGURE 11 · READABILITY, DEFINITIONS & FEDERAL DIVERGENCE",
        fig11_title: "Why Older Codes Read Like Prose While Modern Tax Law Clusters Near 13+ Grade Complexity",
        fig11_sub: "Ranked Wiener Sachtextformel (WSTF) scores across eight core German codes, code complexity bars, conflicting statutory definitions, and 16-state variation.",
        corp_t_read: "Readability Ranking (WSTF)", corp_t_dna: "Norm Complexity DNA", corp_t_defs: "Conflicting Definitions", corp_t_states: "16 Bundesländer", corp_t_vocab: "Historical Terms (Telefax vs. AI)",
        st_hol: "2026 Feiertagsgesetze (BGB § 193)", st_grest: "2026 Real-Estate Transfer Tax (GrESt)",
        art6_kicker: "ARTICLE VI · METHODS, BOUNDARIES & OPEN VERIFICATION",
        art6_h2: "Verification Discipline, Explicit Non-Claims & Reproducibility",
        fig6_open_lbl: "REPRODUCIBILITY, LICENSING & STANDALONE EXPLORERS",
        lic_1_k: "Track 1 · Open Source", lic_1_d: "Full core Lean 4 proofs, Rust evaluators, golden fixtures, and datasets open for inspection, academic study, and journalism.",
        lic_2_k: "Track 2 · Open Schema", lic_2_d: "Permissive grant for schemas/ so courts, banks, and counterparties can verify certificate envelopes independently.",
        lic_3_k: "Track 3 · Commercial", lic_3_d: "Proprietary SaaS, ERP/treasury hooks, and custom compliance modules via COMMERCIAL_LICENSE.md.",
        export_card_lbl: "Export archival summary card:", brief_btn: "2-Page Print Brief (PDF)",
        rdg_title: "Mandatory Legal Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):",
      },
      de: {
        brand_sub: "Bundesrechtsanalyse",
        nav_prog: "Fortschritt", nav_def: "Fehler", nav_cliff: "Sprünge", nav_dil: "Kollisionen", nav_corp: "Korpus", nav_meth: "Methodik", nav_about: "Über",
        hero_kicker: "EMPIRISCHE RECHTSANALYSE & FORMALE VERIFIKATION · HASH-VERANKERTER XML-BESTAND",
        hero_h1: "Wie viel vom deutschen Bundesrecht lässt sich formal verifizieren?",
        idx_1: "Stand der Formalisierung: Verifiziert vs. Offen",
        idx_2: "Vollständiges Register aller 990 Defekte & Altlasten",
        idx_3: 'Tarifsprünge: <span class="nowrap">−99,64\u00A0€</span> netto und <span class="nowrap">+4.050.030\u00A0€</span> Steuer auf <span class="nowrap">+1\u00A0€</span>',
        idx_4: "Normenkollisionen & Darlegungs- und Beweislast",
        idx_5: "Sieben Jahrzehnte Gesetzgebung, Verordnungen & Lesbarkeit",
        idx_6: "Methodik, Grenzen & offene Reproduzierbarkeit",
        art1_kicker: "TEIL I · REICHWEITE & EHRLICHE BILANZ",
        art1_h2: "Stand der Formalisierung: Was bewiesen ist — und was offen bleibt",
        fig1_lbl: "ABBILDUNG 1 · DREISTUFIGER FORTSCHRITTS- & BOUNTY-ATLAS",
        fig1_title: "Verifikationsstand über EU, Bund (6.153 Gesetze) & 16 Bundesländer",
        fig1_sub: "Oben: Geprüfter vs. formalisierbarer Bestand in EU, Bund und Ländern (Wellen W0→W5 abspielbar). Unten: 9 Fachgebiete als 50er-Kachelatlas, 16-Länder-Raster, EU-Track und 25 Agenten-Aufgaben.",
        fig1_src: "Quelle: QuantLaw/gesetze-im-internet XML-Stand (Commit 72ad895b8df3), Rechtsbereichs-Vorkompilierung, sowie lean/NormVM/ und clusters/.",
        fig2_lbl: "ABBILDUNG 2 · GESETZESWEISES FORTSCHRITTSREGISTER",
        fig2_title: "Geprüfte Kernnormen vs. offener Bestand (Alle 6.153 Bundesgesetze)",
        fig2_sub: "Prüfen Sie jede bewiesene Vorschrift im Detail, sichten Sie priorisierte offene Gesetze nach Verweishäufigkeit oder durchsuchen Sie alle 6.153 Gesetze.",
        prog_tab_open: "Priorisierte offene Gesetze (Top 40)", prog_tab_all: "Alle 6.153 Gesetze durchsuchen", prog_tab_eu: "Verfolgte EU-Verordnungen",
        prog_search_ph: "Gesetz oder Titel suchen (ZPO, BGB, AI Act)…",
        prog_detail_init: "Klicken Sie auf eine Zeile, um bewiesene Paragraphen, offene Normen und XML-Herkunft einzusehen.",
        fig3_lbl: "ABBILDUNG 3 · KORPUS-GESAMTBILD",
        fig3_title: "Alle 6.153 Bundesgesetze nach Ausfertigungsjahrzehnt (1871–2026)",
        fig3_sub: "Wechseln Sie zwischen aktuellem Verifikationsstand und struktureller Modellierbarkeit. Zeigen Sie auf einzelne Fäden für Details.",
        tap_progress: "Verifikationsstand (Geprüfter Kern)", tap_v2: "Strukturschätzung (71,13 % Grenze)", tap_v1: "Nur Arithmetik (10,19 %)",
        art2_kicker: "TEIL II · VOLLSTÄNDIGE FEHLER- UND ALTLASTENANALYSE",
        art2_h2: "Alle 990 gefundenen Fehler, Altlasten und Normwidersprüche",
        fig4_lbl: "ABBILDUNG 4 · KATEGORIEN ALLER 990 BEFUNDE",
        fig4_title: "Verteilung der dokumentierten Normfehler, Altlasten und Widersprüche",
        fig4_sub: "Klicken Sie auf einen Balken, um direkt das vollständige Einzelregister in Abbildung 5 zu öffnen.",
        fig5_lbl: "ABBILDUNG 5 · VOLLSTÄNDIGES DEFEKTREGISTER (990 VON 990)",
        fig5_title: "Alle 519 Verweisfehler, 365 D-Mark-Reste, 57 Fristabläufe & 8 bewiesene Fallen",
        fig5_sub: "Sämtliche 519 defekten Querverweise und sämtliche 365 DM-Werte sind vollständig geladen — ohne versteckte Begrenzung.",
        def_tab_traps: "Bewiesene Kollisionen & Sprünge (8)", def_tab_dang: "Defekte Verweise (519)", def_tab_dm: "Aktive D-Mark-Klauseln (365)",
        def_tab_zomb: "Abgelaufene Fristen (57)", def_tab_ghost: "Isolierte Gesetze (40)", def_tab_cyc: "Zirkelschlüsse (1)",
        def_search_ph: "Gesetz, § oder Betrag filtern…",
        def_distinct: "Kompaktansicht (max. 2 Treffer je Gesetz bei leerer Suche)",
        def_detail_init: "Klicken Sie auf einen Befund, um das wörtliche XML-Zitat und die Prüfsumme zu laden.",
        art3_kicker: "TEIL III · GRENZBELASTUNGS-SPRÜNGE",
        art3_h2: "Wenn ein zusätzlicher Euro 99,64\u00A0€ kostet — oder 4.050.030\u00A0€ Erbschaftsteuer auslöst",
        fig6_lbl: "ABBILDUNG 6 · GANZZAHLEXAKTE SPRUNGSTELLEN",
        fig6_title: "Drei formal bewiesene Kipppunkte (Familientransfer, Erbschaftsteuer, VC-Wasserfall)",
        fig6_sub: "Wählen Sie ein Modell und testen Sie den genauen +1-€-Übergang unmittelbar am Schwellenwert.",
        cliff_a: "A. Familientransfer (−99,64\u00A0€)", cliff_b: "B. Erbschaftsteuer (+4.050.030\u00A0€)", cliff_c: "C. VC-Wasserfall (−2,20\u00A0Mio.\u00A0€)",
        cliff_pre: "Vor die Klippe setzen", cliff_plus1: "+1\u00A0€ über die Klippe",
        art4_kicker: "TEIL IV · NORMATIVE KOLLISIONEN & BEWEISLAST",
        art4_h2: "Wenn zwei Gesetze dieselbe Zahlung gleichzeitig gebieten und verbieten",
        fig7_lbl: "ABBILDUNG 7 · 32-WELTEN-KOLLISIONS- UND SANIERUNGSRECHNER",
        fig7_title: "Geschäftsführer-Insolvenzkollision & Gesellschaftsrechtliche Vertretungsmacht",
        fig7_sub: "Wechseln Sie zwischen Insolvenzhaftung (InsO × StGB × AO) und M&A-/Vertretungsrecht (GmbHG × UmwG × HGB × BGB).",
        dil_a: "A. Insolvenzkollision (InsO § 15b × StGB § 266a)", dil_b: "B. Gesellschaftsrecht & UmwG (GmbHG § 37 × § 47 Abs. 4)",
        l1_pay: "Sozialabgaben abführen", l1_withhold: "Zahlung zurückhalten", l1_safe: "Sicherheitsminimum berechnen",
        l1_days_lbl: "Tage seit Zahlungsunfähigkeit", l1_liq_lbl: "Liquide Mittel (ggü. 100.000 € fällig)",
        l1_state_lbl: "Bundesland-Feiertagsrecht (§ 193 BGB)", l1_reg_lbl: "Gesetzesstand", l1_ep_lbl: "Beweislast-Regel",
        l1_filed: "Insolvenzantrag gestellt (§ 15a InsO)", l1_disc: "Selbstanzeige (§ 266a Abs. 6 StGB)", l1_admin: "Zustimmung vorl. Verwalter (§ 15b Abs. 2 S. 3)",
        l2_p1: "Beispiel: § 37 GmbHG Außen-/Innenverhältnis", l2_p2: "Beispiel: § 47 Abs. 4 Stimmverbot", l2_safe: "Minimale Absicherung berechnen",
        l2_yes_lbl: "Ja-Stimmen", l2_conf_lbl: "Stimmverbot (§ 47 Abs. 4)",
        l2_rep_lbl: "Vertretungsmacht", l2_umwg_lbl: "Umwandlung (UmwG)", l2_mopeg_lbl: "MoPeG-Stichtag",
        l2_app: "Gesellschafterbeschluss liegt vor", l2_deed: "Notarielle Beurkundung (§ 15 Abs. 3 GmbHG)", l2_side: "Unbeurkundeter Side-Letter", l2_re: "Grundstücksgeschäft (§ 49 Abs. 2 HGB)", l2_ekg: "Einheits-KG",
        corners_lbl: "32 Auslegungs- und Beweislast-Konstellationen", share_proof_lbl: "Nachweiskarte exportieren:", share_lbl: "Grafik exportieren:",
        art5_kicker: "TEIL V · HISTORISCHE ENTWICKLUNG DES BUNDESRECHTS",
        art5_h2: "Sieben Jahrzehnte Bundesgesetzgebung: Verordnungsanteil, Zitationsnetz & Lesbarkeit",
        fig8_lbl: "ABBILDUNG 8 · BUNDESREGIERUNGEN IM VERGLEICH",
        fig8_title: "Überlebender Normbestand 2026 nach Kanzlerschaften (Gesetz vs. Rechtsverordnung)",
        fig8_sub: "Klicken Sie auf eine Ära, um die fünf umfangreichsten damals entstandenen Rechtsakte einzusehen.",
        era_t1: "Gesetzesanzahl (6.153)", era_t2: "Aktive Normen (102.333)", era_t3: "Wortumfang (20,5 Mio.)",
        fig9_lbl: "ABBILDUNG 9 · VERFASSUNGSSTABILITÄT SEIT 1949",
        fig9_title: "Änderungsring des Grundgesetzes: 136 von 201 Normen seit 1949 unverändert",
        fig9_sub: "Art. 1 (Menschenwürde) und Art. 20 stehen unter dem Schutz der Ewigkeitsklausel (Art. 79 Abs. 3 GG). Nutzen Sie den Zeitregler.",
        gg_yr_lbl: "Jahr:",
        fig10_lbl: "ABBILDUNG 10 · ZITATIONS- UND ABHÄNGIGKEITSNETZ",
        fig10_title: "Auswirkungsradius bei Aufhebung eines Bundesgesetzes (6.153 Gesetze)",
        fig10_sub: "Ziehen Sie einen Stein direkt aus dem isometrischen 54-Gesetze-Turm (oder wählen Sie eines der 6.153 Gesetze), um direkte Abhängigkeiten kippen zu sehen.",
        jenga_reset: "Turm aufbauen",
        fig11_lbl: "ABBILDUNG 11 · LESBARKEIT, LEGALDEFINITIONEN & FÖDERALISMUS",
        fig11_title: "Warum das BGB von 1900 verständlicher ist als das moderne Steuerrecht",
        fig11_sub: "Rangliste der Wiener Sachtextformel (WSTF) für acht Kernkodifikationen, Komplexitätsstreifen, widersprüchliche Legaldefinitionen und Länderabweichungen.",
        corp_t_read: "Lesbarkeits-Rangliste (WSTF)", corp_t_dna: "Normen-Komplexität", corp_t_defs: "Widersprüchliche Definitionen", corp_t_states: "16 Bundesländer", corp_t_vocab: "Historisches Vokabular",
        st_hol: "Feiertagsgesetze 2026 (§ 193 BGB)", st_grest: "Grunderwerbsteuer 2026",
        art6_kicker: "TEIL VI · METHODIK, GRENZEN & REPRODUZIERBARKEIT",
        art6_h2: "Verifikationsmethodik, bewusste Enthaltung & offener Quellcode",
        fig6_open_lbl: "REPRODUZIERBARKEIT, LIZENZEN & EINZELRECHNER",
        lic_1_k: "Pfad 1 · Open Source", lic_1_d: "Sämtliche Lean-4-Beweise, Rust-Module, Datensätze und Rechner stehen unter AGPL-3.0-or-later für Forschung, Presse und Öffentlichkeit bereit.",
        lic_2_k: "Pfad 2 · Offenes Schema", lic_2_d: "Ausnahmeregelung unter Apache-2.0 für schemas/, damit Gerichte, Behörden und Prüfer Nachweisformate ohne Copyleft validieren können.",
        lic_3_k: "Pfad 3 · Kommerziell", lic_3_d: "Für proprietäre SaaS-, ERP- oder Unternehmensintegrationen gelten die Bedingungen in COMMERCIAL_LICENSE.md.",
        export_card_lbl: "Zusammenfassung exportieren:", brief_btn: "2-Seiten-Druckbericht (PDF)",
        rdg_title: "Pflichthinweis (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):",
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
    let drawTapestryFn = null, drawJengaFn = null, updateGgPlayBtn = null;

    function updateThemeBtnLabel() {
      if (!themeBtn) return;
      const isDark = document.documentElement.getAttribute("data-theme") === "dark";
      themeBtn.textContent = isDark ? (isDe() ? "Warmes Papier" : "Warm Paper") : (isDe() ? "Anthrazit" : "Charcoal Dark");
    }

    function applyTheme(t) {
      if (t === "dark") document.documentElement.setAttribute("data-theme", "dark");
      else document.documentElement.removeAttribute("data-theme");
      updateThemeBtnLabel();
      try { localStorage.setItem("normvm_theme", t); } catch (_) {}
      if (drawTapestryFn) drawTapestryFn();
      if (drawJengaFn) drawJengaFn();
    }

    let savedTheme = "light";
    try { savedTheme = localStorage.getItem("normvm_theme") || "light"; } catch (_) {}
    if (savedTheme === "dark") document.documentElement.setAttribute("data-theme", "dark");
    updateThemeBtnLabel();
    themeBtn?.addEventListener("click", () => {
      const curDark = document.documentElement.getAttribute("data-theme") === "dark";
      applyTheme(curDark ? "light" : "dark");
    });

    // Modal About (standalone)
    const aboutModal = document.getElementById("aboutModal");
    document.querySelectorAll("[data-open-about]").forEach((el) => {
      el.addEventListener("click", (e) => { if (aboutModal) { e.preventDefault(); aboutModal.removeAttribute("hidden"); } });
    });
    document.getElementById("aboutCloseBtn")?.addEventListener("click", () => aboutModal?.setAttribute("hidden", ""));
    aboutModal?.addEventListener("click", (e) => { if (e.target === aboutModal) aboutModal.setAttribute("hidden", ""); });

    if (!D || !F) return;

    const A = window.NORMVM_PROGRESS_ATLAS || null;
    const pyr = A?.pyramid || {};
    const bPyr = pyr.level_1_bund || {};
    const euPyr = pyr.level_0_eu || {};
    const lPyr = pyr.level_2_laender || {};
    const progSum = F.progress_ledger?.summary || {};
    const ft = F.totals || {};
    const vStat = Number(bPyr.statutes_verified ?? progSum.verified_statutes ?? 21);
    const totStat = Number(bPyr.statutes_total ?? ft.statutes ?? 6153);
    const oStat = Number(bPyr.statutes_open ?? progSum.open_statutes ?? Math.max(0, totStat - vStat));
    const provTot = Number(bPyr.norms_proved ?? progSum.proved_sections_total ?? 104);
    const formTot = Number(bPyr.norms_formalizable_total ?? 72792);
    const formOpen = Number(bPyr.norms_formalizable_open ?? Math.max(0, formTot - provTot));
    const thmTot = Number(D.lean?.public_statements || bPyr.lean_public_theorems || progSum.lean_public_theorems || 438);
    const euList = F.progress_ledger?.eu_tracked || [];
    const euVer = Number(euPyr.verified ?? euList.filter((x) => x.status === "verified").length);
    const euTot = Number(euPyr.total ?? euList.length ?? 6);
    const euOpen = Number(euPyr.open ?? Math.max(0, euTot - euVer));

    const HTML_PROSE = {
      en: {
        idx_3: () => I18N.en.idx_3,
        hero_lede: () => `Germany’s active federal statute book comprises <strong>${totStat.toLocaleString("en-US")} statutes</strong>, <strong>${(ft.active_norms || 102333).toLocaleString("en-US")} active norms</strong>, and <strong>${(ft.total_words || 20515364).toLocaleString("en-US")} words</strong>. We audited every file in the repository and formally mechanized <strong>${vStat} core statutes</strong> (${provTot} specific provisions, ${thmTot} Lean 4 theorems) alongside <strong>${euVer}/${euTot} EU acts</strong> and all 16 state holiday acts—while leaving the remaining <strong>${oStat.toLocaleString("en-US")} statutes</strong> transparently open and deliberately abstaining on ${D.corpus.abstention_pct}% of norms reserved for judicial discretion.`,
        art1_p1: () => `Structural analysis of the federal corpus spans all <strong>${totStat.toLocaleString("en-US")} XML documents</strong> and <strong>${(ft.active_norms || 102333).toLocaleString("en-US")} active norms</strong>. Yet honest engineering requires separating automated structural classification from actual mathematical proof. Purely arithmetic rules cover only <strong>10.19%</strong> (10,428 norms). By adding structured obligations, prohibitions, powers, civil burden of proof (<em>Beweislast</em>), and precedent envelopes, our structural pre-compiler identifies <strong>71.13%</strong> (${formTot.toLocaleString("en-US")} norms) as formally modelable in principle—while marking <strong>28.87%</strong> (29,541 norms) as inherently open to judicial balancing.`,
        art1_p2: () => `Inside that modelable frontier, <strong>${vStat} federal statutes</strong> currently have machine-checked Lean 4 proofs and matching integer-only Rust modules covering <strong>${provTot} high-stakes provisions</strong> (${thmTot} public theorems, 0 <code>sorry</code>, 0 floating point) alongside <strong>${euVer} of ${euTot} tracked EU acts</strong> and all 16 state holiday acts (<em>Feiertagsgesetze</em>). Across the remaining <strong>${formOpen.toLocaleString("en-US")} formalizable provisions</strong> in <strong>${oStat.toLocaleString("en-US")} open statutes</strong>—including high-traffic codes such as ZPO, VwVfG, SGB V, and remaining EU rules—formalization proceeds continuously via the 25-bounty open agent queue below.`,
        art2_p1: () => `Auditing all 304,929 citations and 11,110 currency expressions without careful filtering floods analysts with false positives—citing historical transitional clauses, static snapshots, or pre-euro restitution laws. Cross-checking directly against raw XML paragraphs cut spurious hits by <strong>15.10 percentage points</strong> (precision rising from 48/97 to 62/96) and suppressed 13,478 benign internal references.`,
        art2_p2: () => `What remains is an exact, falsifiable catalog of <strong>990 findings</strong>: <strong>8 cross-code collisions and numerical cliffs</strong> proved in Lean 4, <strong>519 dangling internal cross-references</strong> pointing to deleted or non-existent paragraphs, <strong>365 non-historical Deutsche Mark thresholds</strong> still embedded in active 2026 XML, <strong>57 expired sunset provisions</strong> left unrepealed past statutory dates, <strong>40 zero-caller statutes</strong> totaling 778,767 words with zero incoming links, and <strong>1 circular definitional loop</strong>.`,
        art3_p1: () => `Because statutory schedules in German tax, transfer, and corporate law use hard binary cutoffs rather than smooth tapers, single-euro or single-cent transitions can invert marginal incentives. Every curve below runs bit-for-bit client-side using the same 64-bit integer rules verified against our Lean 4 theorems.`,
        art4_p1: () => `Cross-code legal hazards rarely come from simple arithmetic errors. Under the 2021 insolvency reform (<em>SanInsFoG</em>), <code>InsO § 15b Abs. 8</code> protects timely tax payments (<code>AO § 69</code>) after illiquidity occurs, yet omits employee social-security withholding criminalized by <code>StGB § 266a</code>. Paying breaches civil mass-preservation rules; withholding triggers criminal exposure.`,
        art4_p2: () => `Because German appellate courts resolve missing evidence through burden-of-proof rules (<em>Beweislast</em>) and bounded open-textured standards, the simulator below evaluates all 32 adversarial doctrinal combinations simultaneously and computes the lowest-cost sequence proven safe across every world.`,
        art5_p1: () => `Tracking surviving federal codes by original enactment year (<em>Ausfertigungsdatum</em>) reveals two long-term structural shifts: executive ministries now author roughly 60% of surviving federal instruments via <em>Rechtsverordnungen</em>, while statutory cross-references have woven a dense graph of 6,934 inter-law edges.`,
        art6_p1: () => `Every mathematical claim on this site is backed by <strong>${D.lean.total_loc.toLocaleString("en-US")} lines of Lean 4</strong> (${thmTot} public theorems, <code>0 sorry</code>, <code>0 Float</code>, <code>0 native_decide</code>), mirrored in integer-only <code>#![no_std]</code> Rust and checked client-side in offline JavaScript/WebAssembly. Equally important, NormVM explicitly declines to model open constitutional balancing or factual merits evaluations.`,
        rdg_body: () => `NormVM is an open-source formal verification software and academic <em>research artifact</em> (<em>Forschungsartefakt</em>) authored by <strong>Khalil Ounzarni</strong> (Frankfurt am Main). Its outputs constitute <strong>keine Rechtsberatung</strong>, <strong>keine Steuerberatung</strong>, and <strong>no individualized legal or tax advice</strong> under <code>§ 2 RDG</code> or <code>§§ 2, 5 StBerG</code>, create no confidential professional relationship under <code>§ 203 StGB</code>, and never replace qualified German <em>Rechtsanwälte</em>, <em>Notare</em>, <em>Steuerberater</em>, or <em>Insolvenzverwalter</em>. All client explorers execute locally with zero telemetry (<code>connect-src 'none'</code>).`,
      },
      de: {
        idx_3: () => I18N.de.idx_3,
        hero_lede: () => `Das geltende deutsche Bundesrecht umfasst <strong>${totStat.toLocaleString("de-DE")} Stammgesetze und Verordnungen</strong>, <strong>${(ft.active_norms || 102333).toLocaleString("de-DE")} aktive Einzelnormen</strong> und <strong>${(ft.total_words || 20515364).toLocaleString("de-DE")} Wörter</strong>. Diese Arbeit analysiert den gesamten XML-Korpus und formalisiert <strong>${vStat} Kerngesetze</strong> (${provTot} Einzelvorschriften, ${thmTot} Theoreme in Lean 4) sowie <strong>${euVer}/${euTot} EU-Rechtsakte</strong> und alle 16 Landesfeiertagsgesetze — während <strong>${oStat.toLocaleString("de-DE")} Bundesgesetze</strong> offen bleiben und bei ${fmtPct(D.corpus.abstention_pct, 2)} richterlicher Abwägungsnormen bewusst auf eine Formalisierung verzichtet wird.`,
        art1_p1: () => `Die strukturelle Auswertung erfasst sämtliche <strong>${totStat.toLocaleString("de-DE")} Bundesgesetze</strong> und <strong>${(ft.active_norms || 102333).toLocaleString("de-DE")} aktive Normen</strong>. Redliche Wissenschaft verlangt jedoch eine klare Trennung zwischen automatisierter Klassifikation und echten mathematischen Beweisen. Rein rechnerische Vorschriften machen lediglich <strong>10,19\u00A0%</strong> (10.428 Normen) aus. Nimmt man strukturierte Pflichten, Verbote, Befugnisse, zivilprozessuale Beweislast und Präzedenzgrenzen hinzu, gelten rund <strong>71,13\u00A0%</strong> (${formTot.toLocaleString("de-DE")} Normen) als prinzipiell formalisierbar — bei bewusster Ausklammerung von <strong>28,87\u00A0%</strong> (29.541 Abwägungs- und Generalklauseln).`,
        art1_p2: () => `Innerhalb dieses formalisierbaren Bereichs verfügen derzeit <strong>${vStat} Kerngesetze des Bundes</strong> über maschinengeprüfte Lean-4-Beweise und gleitkommafreie Rust-Referenzmodelle für <strong>${provTot} konkrete Einzelnormen</strong> (${thmTot} Theoreme, 0 <code>sorry</code>, 0 Gleitkommazahlen) sowie <strong>${euVer} von ${euTot} verfolgten EU-Rechtsakten</strong> und alle 16 Landesfeiertagsgesetze. Die übrigen <strong>${formOpen.toLocaleString("de-DE")} prinzipiell formalisierbaren Normen</strong> in <strong>${oStat.toLocaleString("de-DE")} offenen Bundesgesetzen</strong> — darunter ZPO, VwVfG, SGB V — stehen über die 25 offenen Agenten-Bounties zur Formalisierung bereit.`,
        art2_p1: () => `Naive Suchläufe über 304.929 Verweise und 11.110 Währungsbeträge erzeugen enorme Scheintreffer durch statische Verweisungen, Übergangsrecht oder historische Entschädigungsgesetze. Ein Abgleich direkt am bereinigten XML-Wortlaut senkte die Fehlalarmquote um <strong>15,10 Prozentpunkte</strong> (Präzision von 48/97 auf 62/96) und filterte 13.478 unkritische Eigenverweise heraus.`,
        art2_p2: () => `Übrig bleibt ein vollständig überprüfbares Verzeichnis von <strong>990 Einzelfunden</strong>: <strong>8 in Lean 4 bewiesene Normkollisionen und Tarifsprünge</strong>, <strong>519 ins Leere laufende interne Verweise</strong> auf nicht existierende oder aufgehobene Paragraphen, <strong>365 aktive D-Mark-Beträge</strong> im geltenden Bundesrecht 2026, <strong>57 abgelaufene Befristungsklauseln</strong>, <strong>40 isolierte Gesetze</strong> (778.767 Wörter) ohne jeden Verweiskontakt sowie <strong>1 zirkuläre Legaldefinition</strong>.`,
        art3_p1: () => `Harte Schwellenwerte statt gleitender Übergänge führen im deutschen Steuer-, Transfer- und Gesellschaftsrecht zu extremen Randverzerrungen. Alle folgenden Berechnungen laufen im Browser bitgenau in 64-Bit-Ganzzahlarithmetik identisch zu den Lean-4-Beweisen.`,
        art4_p1: () => `Schwere Rechtsrisiken entstehen häufig an Schnittstellen zwischen verschiedenen Gesetzbüchern. Seit dem SanInsFoG (2021) privilegiert <code>§ 15b Abs. 8 InsO</code> fristgerechte Steuerzahlungen (<code>§ 69 AO</code>), spart jedoch strafbewehrte Arbeitnehmeranteile zur Sozialversicherung (<code>§ 266a StGB</code>) aus: Wer zahlt, haftet zivilrechtlich; wer einbehält, riskiert Strafverfolgung.`,
        art4_p2: () => `Da gerichtliche Entscheidungen im Ernstfall entlang der Darlegungs- und Beweislast fallen, prüft der Rechner sämtliche 32 doktrinalen Auslegungskombinationen parallel und bestimmt die kostenminimale Handlungskombination, die in allen 32 Welten trägt.`,
        art5_p1: () => `Ordnet man den 2026 geltenden Rechtsbestand nach dem ursprünglichen Ausfertigungsdatum, treten zwei Trends deutlich hervor: Exekutive Rechtsverordnungen überwiegen heute mit rund 60 % die Parlamentsgesetze der neueren Legislaturperioden, während 6.934 gesetzesübergreifende Verweiskanten ein hochgradig verflochtenes Regelwerk bilden.`,
        art6_p1: () => `Sämtliche mathematischen Aussagen stützen sich auf <strong>${D.lean.total_loc.toLocaleString("de-DE")} Zeilen Lean 4</strong> (${thmTot} Theoreme, <code>0 sorry</code>, <code>0 Float</code>, <code>0 native_decide</code>), ein gleitkommafreies <code>#![no_std]</code>-Rust-Modul sowie clientseitige Prüfung ohne Serverkontakt. Auf die Formalisierung offener Wertungs- oder Ermessensnormen wird bewusst verzichtet.`,
        rdg_body: () => `NormVM ist ein quelloffenes Verifikationswerkzeug und wissenschaftliches <em>Forschungsartefakt</em> von <strong>Khalil Ounzarni</strong> (Frankfurt am Main). Alle Ausgaben stellen <strong>keine Rechtsberatung</strong>, <strong>keine Steuerberatung</strong> und keine individuelle Rechts- oder Steuerdienstleistung gemäß <code>§ 2 RDG</code> bzw. <code>§§ 2, 5 StBerG</code> dar, begründen kein Mandats- oder Geheimnisverhältnis nach <code>§ 203 StGB</code> und ersetzen keine Prüfung durch zugelassene <em>Rechtsanwälte</em>, <em>Notare</em>, <em>Steuerberater</em> oder <em>Insolvenzverwalter</em>. Alle Rechner laufen lokal ohne Telemetrie (<code>connect-src 'none'</code>).`,
      },
    };

    function applyStaticTranslations() {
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
          ? `Verifikationsstand (${vStat} Kerngesetze)`
          : `Verification Progress (${vStat} Proved Core)`;
      }
      const rplBtn = document.getElementById("progReplayBtn");
      if (rplBtn) {
        rplBtn.textContent = isDe() ? "▶ Fortschritt abspielen (W0→W5)" : "▶ Replay Progress (W0→W5)";
      }
      const atDom = document.getElementById("atlasTabDomains");
      if (atDom) atDom.textContent = isDe() ? `9 Fachgebiete (Bund · ${fmtInt(totStat)})` : `9 Law Domains (Bund · ${fmtInt(totStat)})`;
      const atLa = document.getElementById("atlasTabLaender");
      if (atLa) atLa.textContent = "16 Bundesländer";
      const atEu = document.getElementById("atlasTabEu");
      if (atEu) atEu.textContent = `EU (${euVer}/${euTot})`;
      const atB = document.getElementById("atlasTabBounties");
      const bCnt = Number(A?.bounties?.total ?? 25);
      if (atB) atB.textContent = isDe() ? `Agenten-Aufgaben (${bCnt} Bounties)` : `Open Agent Bounties (${bCnt})`;

      const progSearchEl = document.getElementById("progressSearch");
      if (progSearchEl) progSearchEl.placeholder = dict.prog_search_ph;
      const defSearchEl = document.getElementById("defectSearch");
      if (defSearchEl) defSearchEl.placeholder = dict.def_search_ph;
      const jengaSearchEl = document.getElementById("jengaSearch");
      if (jengaSearchEl) jengaSearchEl.placeholder = isDe() ? "Gesetz suchen (BGB, AO, StGB…)" : "Search statute (BGB, AO, StGB…)";
      const ggPlayEl = document.getElementById("ggPlayBtn");
      if (ggPlayEl && typeof updateGgPlayBtn === "function") updateGgPlayBtn();

      document.querySelectorAll("[data-set-lang]").forEach((b) => {
        b.classList.toggle("active", b.getAttribute("data-set-lang") === currentLang);
      });
      updateThemeBtnLabel();
    }

    // =========================================================================
    // ARTICLE I: 3-LEVEL PYRAMID CHART, LIVING PROGRESS ATLAS & LEDGER
    // =========================================================================
    const progSvg = document.getElementById("progressStackedSvg");
    const progWaveStatus = document.getElementById("progWaveStatus");
    let progReplayWaveIdx = null;
    let progReplayTimer = null;

    function updateWaveStatusBadge() {
      if (!progWaveStatus) return;
      const waves = A?.waves || [];
      if (progReplayWaveIdx !== null && waves[progReplayWaveIdx]) {
        const w = waves[progReplayWaveIdx];
        progWaveStatus.innerHTML = `<strong>${esc(w.id)}</strong> · ${esc(isDe() ? w.label_de : w.label_en)}`;
      } else {
        const last = waves.length ? waves[waves.length - 1] : null;
        progWaveStatus.innerHTML = last
          ? `<strong>${esc(last.id)}</strong> · ${esc(isDe() ? last.label_de : last.label_en)}`
          : (isDe() ? "<strong>Live</strong> · Aktuell" : "<strong>Live</strong> · Current");
      }
    }

    function renderProgressStackedSvg() {
      if (!progSvg) return;
      updateWaveStatusBadge();
      const waves = A?.waves || [];
      const wSnap = progReplayWaveIdx !== null && waves[progReplayWaveIdx] ? waves[progReplayWaveIdx] : null;

      const curEuVer = wSnap ? Number(wSnap.eu_verified) : euVer;
      const curBundStat = wSnap ? Number(wSnap.bund_statutes) : vStat;
      const curProvedNorms = wSnap ? Number(wSnap.proved_sections) : provTot;
      const curLaenderVer = wSnap ? Number(wSnap.laender_verified) : Number(lPyr.laws_verified ?? 16);
      const curThms = wSnap ? Number(wSnap.theorems) : thmTot;

      const W = 960, padL = 176, padR = 24;
      const barW = W - padL - padR; // 760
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

      const top0 = isDe()
        ? `${curEuVer} / ${euTot} EU-Rechtsakte in Lean 4 geprüft (DSGVO · KI-VO · DORA · CRR III)`
        : `${curEuVer} / ${euTot} EU acts proved in Lean 4 (GDPR · AI Act · DORA · CRR III)`;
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
      // Level 0
      svg += `<text x="${padL - 12}" y="58" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl0)}</text>`;
      svg += `<text x="${padL}" y="35" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top0)}</text>`;
      if (wEuVerPx > 0) svg += `<rect x="${padL}" y="42" width="${wEuVerPx.toFixed(1)}" height="24" fill="var(--verified)" />`;
      svg += `<rect x="${(padL + (wEuVerPx > 0 ? wEuVerPx + capGap : 0)).toFixed(1)}" y="42" width="${wEuOpnPx.toFixed(1)}" height="24" fill="var(--open)" opacity="0.55" />`;
      if (wEuVerPx > 140) {
        svg += `<text x="${(padL + wEuVerPx * 0.5).toFixed(1)}" y="58" text-anchor="middle" fill="#FAF8F3" font-size="11" font-weight="600" font-family="var(--mono)">${curEuVer}/${euTot}</text>`;
      }
      if (wEuOpnPx > 96) {
        svg += `<text x="${(padL + barW - 8).toFixed(1)}" y="58" text-anchor="end" fill="var(--ink)" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in0)}</text>`;
      }

      // Level 1
      svg += `<text x="${padL - 12}" y="120" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl1)}</text>`;
      svg += `<text x="${padL}" y="96" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top1)}</text>`;
      if (wVerNPx > 0) svg += `<rect x="${padL}" y="103" width="${wVerNPx.toFixed(1)}" height="26" fill="var(--verified)" />`;
      const x1Opn = padL + (wVerNPx > 0 ? wVerNPx + capGap : 0);
      svg += `<rect x="${x1Opn.toFixed(1)}" y="103" width="${wOpnNPx.toFixed(1)}" height="26" fill="var(--open)" opacity="0.72" />`;
      svg += `<rect x="${(x1Opn + wOpnNPx).toFixed(1)}" y="103" width="${wAbsNPx.toFixed(1)}" height="26" fill="var(--abstain)" opacity="0.48" />`;
      svg += `<text x="${(x1Opn + wOpnNPx * 0.5).toFixed(1)}" y="120" text-anchor="middle" fill="#FAF8F3" font-size="11" font-weight="600" font-family="var(--mono)">${esc(in1Opn)}</text>`;
      svg += `<text x="${(x1Opn + wOpnNPx + wAbsNPx * 0.5).toFixed(1)}" y="120" text-anchor="middle" fill="var(--ink)" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in1Abs)}</text>`;

      // Level 2
      svg += `<text x="${padL - 12}" y="182" text-anchor="end" fill="var(--ink)" font-size="12" font-weight="600" font-family="var(--sans)">${esc(lbl2)}</text>`;
      svg += `<text x="${padL}" y="158" text-anchor="start" fill="var(--verified)" font-size="11.2" font-weight="600" font-family="var(--mono)">${esc(top2)}</text>`;
      if (wLaVerPx > 0) svg += `<rect x="${padL}" y="165" width="${wLaVerPx.toFixed(1)}" height="24" fill="var(--verified)" />`;
      const x2Opn = padL + (wLaVerPx > 0 ? wLaVerPx + capGap : 0);
      svg += `<rect x="${x2Opn.toFixed(1)}" y="165" width="${wLaOpnPx.toFixed(1)}" height="24" fill="var(--open)" opacity="0.58" />`;
      if (wLaVerPx > 72) {
        svg += `<text x="${(padL + wLaVerPx * 0.5).toFixed(1)}" y="181" text-anchor="middle" fill="#FAF8F3" font-size="10.8" font-weight="600" font-family="var(--mono)">${curLaenderVer}/${totLaenderLaws}</text>`;
      }
      if (wLaOpnPx > 240) {
        svg += `<text x="${(x2Opn + wLaOpnPx * 0.5).toFixed(1)}" y="181" text-anchor="middle" fill="#FAF8F3" font-size="10.8" font-weight="600" font-family="var(--mono)">${esc(in2Opn)}</text>`;
      }

      // Legend Row (y=220, cleanly inside 250 height)
      const legItems = isDe()
        ? [["var(--verified)", "In Lean 4 bewiesen"], ["var(--open)", "Formalisierbar (offen)"], ["var(--abstain)", "Richterliche Abwägung / Verzicht"]]
        : [["var(--verified)", "Proved in Lean 4"], ["var(--open)", "Formalizable (open)"], ["var(--abstain)", "Judicial balancing (abstained)"]];
      const lxStarts = [padL, padL + 195, padL + 435];
      legItems.forEach((it, idx) => {
        const lx = lxStarts[idx];
        svg += `<rect x="${lx}" y="216" width="11" height="11" fill="${it[0]}" opacity="${idx === 0 ? 1 : idx === 1 ? 0.72 : 0.48}" />`;
        svg += `<text x="${lx + 16}" y="225.5" fill="var(--mute)" font-size="11" font-family="var(--sans)">${esc(it[1])}</text>`;
      });

      progSvg.innerHTML = svg;
    }

    document.getElementById("progReplayBtn")?.addEventListener("click", () => {
      const waves = A?.waves || [];
      if (!waves.length) return;
      if (progReplayTimer) {
        clearInterval(progReplayTimer);
        progReplayTimer = null;
      }
      progReplayWaveIdx = 0;
      renderProgressStackedSvg();
      progReplayTimer = setInterval(() => {
        if (progReplayWaveIdx + 1 >= waves.length) {
          clearInterval(progReplayTimer);
          progReplayTimer = null;
          progReplayWaveIdx = null;
          renderProgressStackedSvg();
          return;
        }
        progReplayWaveIdx += 1;
        renderProgressStackedSvg();
      }, 650);
    });

    // Living 3-Level Progress & Bounty Atlas (#progressAtlasStage)
    let atlasTab = "domains";
    let atlasDomainIdx = 0;
    let atlasSelectedBook = null;
    let atlasBountyFilter = "all";
    let atlasSelectedPrompt = null;

    function fallbackAgentPrompt(jurabk, targetDir, packPath) {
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
      return `<div class="agent-prompt-box">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">
          <strong style="font-size:0.82rem">${esc(title)}</strong>
          <button type="button" class="ed-btn" data-copy-prompt="1">${isDe() ? "Agenten-Auftrag kopieren" : "Send Your Agent Here (Copy)"}</button>
        </div>
        <pre class="agent-prompt-pre">${esc(promptStr)}</pre>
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

      document.querySelectorAll("[data-atlas-tab]").forEach((b) =>
        b.classList.toggle("active", b.getAttribute("data-atlas-tab") === atlasTab)
      );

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
          return `<button type="button" class="domain-card ${vCount > 0 ? "has-verified" : ""} ${idx === atlasDomainIdx ? "selected" : ""}" data-domain-idx="${idx}">
            <div class="domain-card-top">
              <span class="domain-card-title">${esc(isDe() ? d.de : d.en)}</span>
              <span class="verdict-pill ${badgeCls}">${esc(badgeTxt)}</span>
            </div>
            <div class="waffle-50" aria-hidden="true">${cells}</div>
            <div class="domain-card-meta">
              <span>${fmtInt(d.statutes_total)} ${isDe() ? "Gesetze" : "statutes"} · ${fmtInt(d.active_norms)} ${isDe() ? "Normen" : "norms"}</span>
              <span>${d.open_bounties_count} ${isDe() ? (d.open_bounties_count === 1 ? "Bounty" : "Bounties") : (d.open_bounties_count === 1 ? "bounty" : "bounties")}</span>
            </div>
          </button>`;
        }).join("");

        gridEl.querySelectorAll("[data-domain-idx]").forEach((btn) => {
          btn.addEventListener("click", () => {
            atlasDomainIdx = Number(btn.getAttribute("data-domain-idx"));
            atlasSelectedBook = null;
            atlasSelectedPrompt = null;
            renderProgressAtlas();
          });
        });

        const d = doms[atlasDomainIdx];
        if (d) {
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
            return `<div class="book-bar-row ${isSel ? "selected" : ""}" data-book-key="${esc(bkKey)}" data-book-stat="${esc(bk.jurabk)}" data-book-slug="${esc(bk.slug)}">
              <span style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap"><strong>${esc(bk.jurabk)}</strong> · ${esc(bk.name)}</span>
              <span class="book-bar-track"><span class="book-bar-fill-ver" style="width:${verPct}%"></span><span class="book-bar-fill-form" style="width:${Math.max(0, sharePct - verPct)}%"></span></span>
              <span class="mono mute" style="font-size:0.74rem">${fmtInt(bk.active_norms)} §§</span>
            </div>`;
          }).join("") || `<p class="mute" style="font-size:0.84rem">${isDe() ? "Keine Einzelbücher ausgewiesen." : "Single-part statutes in this domain."}</p>`;

          const verHtml = verList.length
            ? verList.map((v) => `<span class="statute-chip verified" title="${esc(v.lean_module)}">${esc(v.jurabk)} (${v.proved_sections_count} §§)</span>`).join("")
            : `<span class="mute" style="font-size:0.84rem">${isDe() ? "Noch kein Kerngesetz in Lean 4 bewiesen — idealer Einstieg für Agenten-Bounties." : "No core federal statute proved here yet — open for contributor agents."}</span>`;

          const bItem = dBounties[0] || (A.bounties?.items || []).find((b) => b.good_first_agent_task) || null;
          const promptTitle = atlasSelectedPrompt?.title || (bItem ? `${bItem.jurabk} (${bItem.bounty_id})` : `${d.en} Contribution Target`);
          const promptStr = atlasSelectedPrompt?.prompt || (bItem ? bItem.agent_prompt_3line : fallbackAgentPrompt(flags[0]?.jurabk || d.short_en, `clusters/${flags[0]?.slug || "bounty"}/`, "bounties/BOUNTY_PACKS.json"));

          const clustersHtml = (d.seeded_clusters || []).length
            ? `<div style="margin-top:8px;font-size:0.8rem"><strong>${isDe() ? "Vollständige Cluster-Pakete (HG1 SSH-signiert):" : "Seeded Clusters (HG1 SSH-signed):"}</strong> ${(d.seeded_clusters || []).map((c) => `<code>${esc(c.target_dir)}</code>`).join(" · ")}</div>`
            : "";

          drillEl.innerHTML = `
            <div class="drill-head">
              <h4>${esc(isDe() ? d.de : d.en)} — ${fmtInt(d.statutes_total)} ${isDe() ? "Gesetze" : "statutes"} · ${fmtInt(d.proved_norms)} / ${fmtInt(d.formalizable_norms)} ${isDe() ? "formalisierbare Normen bewiesen" : "formalizable norms proved"}</h4>
              <span class="mono mute" style="font-size:0.78rem">${fmtInt(d.active_norms)} ${isDe() ? "Normen gesamt" : "total norms"} · ${fmtInt(d.abstained_norms)} ${isDe() ? "Ermessen" : "discretion"}</span>
            </div>
            <div class="drill-cols">
              <div>
                <p class="fig-label" style="margin-bottom:6px">${isDe() ? "GLIEDERUNG & BÜCHER (XML-HAUPTKAPITEL)" : "STATUTORY BOOKS & SECTIONS (FROM XML GLIEDERUNG)"}</p>
                ${bookBarsHtml}
              </div>
              <div>
                <p class="fig-label" style="margin-bottom:6px">${isDe() ? "VERIFIZIERTE MODULE & OFFENE BOUNTIES" : "VERIFIED STATUTES & AGENT BOUNTIES"}</p>
                <div class="statute-pill-list">${verHtml}</div>
                ${dBounties.length ? `<div class="statute-pill-list">${dBounties.slice(0, 6).map((b) => `<button type="button" class="statute-chip" data-bounty-pick="${esc(b.bounty_id)}">${esc(b.jurabk)} · ${esc(b.sinneinheit)}</button>`).join("")}</div>` : ""}
                ${clustersHtml}
                ${renderPromptBox(promptTitle, promptStr)}
              </div>
            </div>`;

          drillEl.querySelectorAll("[data-book-key]").forEach((row) => {
            row.addEventListener("click", () => {
              atlasSelectedBook = row.getAttribute("data-book-key");
              const st = row.getAttribute("data-book-stat") || "Statute";
              const sl = row.getAttribute("data-book-slug") || "leaf";
              const matchB = dBounties.find((b) => b.jurabk === st || b.slug === sl);
              atlasSelectedPrompt = {
                title: `${st} · ${atlasSelectedBook.split("::")[1] || "Book"}`,
                prompt: matchB ? matchB.agent_prompt_3line : fallbackAgentPrompt(st, `clusters/${sl}/leaf_01/`, `bounties/BOUNTY_PACKS.json`),
              };
              renderProgressAtlas();
            });
          });
          drillEl.querySelectorAll("[data-bounty-pick]").forEach((chip) => {
            chip.addEventListener("click", () => {
              const bid = chip.getAttribute("data-bounty-pick");
              const found = (A.bounties?.items || []).find((b) => b.bounty_id === bid);
              if (found) {
                atlasSelectedPrompt = { title: `${found.jurabk} (${found.sinneinheit})`, prompt: found.agent_prompt_3line };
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
        gridEl.querySelectorAll("[data-state-code]").forEach((c) => {
          c.addEventListener("click", () => {
            const sc = c.getAttribute("data-state-code");
            const stObj = states.find((x) => x.state_code === sc);
            if (stObj) {
              atlasSelectedPrompt = { title: `${stObj.state_name} (${stObj.statute_short})`, prompt: stObj.agent_prompt_3line || fallbackAgentPrompt(stObj.statute_short, `clusters/laender/${sc.toLowerCase()}/`, `bounties/BOUNTY_PACKS.json`) };
              renderProgressAtlas();
            }
          });
        });
        const selState = states.find((x) => atlasSelectedPrompt?.title?.includes(x.state_name)) || states[0];
        drillEl.innerHTML = renderPromptBox(
          atlasSelectedPrompt?.title || `${selState?.state_name || "Bayern"} (${selState?.statute_short || "FTG"})`,
          atlasSelectedPrompt?.prompt || selState?.agent_prompt_3line || fallbackAgentPrompt("Landesrecht", "clusters/laender/", "bounties/BOUNTY_PACKS.json")
        );
        wirePromptCopyButtons(drillEl);
      } else if (atlasTab === "eu") {
        const inst = A.pyramid?.level_0_eu?.instruments || [];
        subCtrl.innerHTML = `<span class="mute" style="font-size:0.86rem">${isDe() ? "Ebene 0 · Unmittelbar geltendes Unionsrecht genießt Anwendungsvorrang vor dem Bundes- und Landesrecht (Priority 3000..3999)." : "Level 0 · Directly applicable EU regulations take priority over Bund & Länder rules in DeonticCore (Priority 3000..3999)."}</span>
          <span class="verdict-pill emerald">${euVer} / ${euTot} ${isDe() ? "geprüft" : "Verified"}</span>`;
        gridEl.className = "eu-grid";
        gridEl.innerHTML = inst.map((x) => {
          const isV = x.status === "verified";
          return `<button type="button" class="eu-card" style="text-align:left;cursor:pointer;font:inherit" data-eu-id="${esc(x.id)}">
            <div class="eu-card-head">
              <strong>${esc(x.short_title)}</strong>
              <span class="verdict-pill ${isV ? "emerald" : "amber"}">${isV ? (isDe() ? "Geprüft (Kern)" : "Verified Core") : (isDe() ? "Offen" : "Open")}</span>
            </div>
            <div style="font-size:0.82rem;color:var(--ink-2)">${esc(x.title)}</div>
            <div class="mono mute" style="font-size:0.74rem">${esc(x.citation)} · CELEX ${esc(x.celex)} · Rank ${x.priority_rank}</div>
          </button>`;
        }).join("");
        gridEl.querySelectorAll("[data-eu-id]").forEach((card) => {
          card.addEventListener("click", () => {
            const obj = inst.find((z) => z.id === card.getAttribute("data-eu-id"));
            if (obj) {
              atlasSelectedPrompt = { title: `${obj.short_title} (${obj.citation})`, prompt: obj.agent_prompt_3line || fallbackAgentPrompt(obj.short_title, `clusters/eu/${obj.id}/`, "bounties/BOUNTY_PACKS.json") };
              renderProgressAtlas();
            }
          });
        });
        const firstOpenEu = inst.find((x) => x.status !== "verified") || inst[0];
        drillEl.innerHTML = renderPromptBox(
          atlasSelectedPrompt?.title || `${firstOpenEu.short_title} (${firstOpenEu.citation})`,
          atlasSelectedPrompt?.prompt || firstOpenEu.agent_prompt_3line || fallbackAgentPrompt(firstOpenEu.short_title, `clusters/eu/${firstOpenEu.id}/`, "bounties/BOUNTY_PACKS.json")
        );
        wirePromptCopyButtons(drillEl);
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
            <button type="button" class="ed-btn ${atlasBountyFilter === "all" ? "primary" : ""}" data-bf="all">${isDe() ? `Alle (${allB.length})` : `All (${allB.length})`}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "good_first" ? "primary" : ""}" data-bf="good_first">${isDe() ? `Einstieg (${gfCount})` : `Good First Tasks (${gfCount})`}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "bund" ? "primary" : ""}" data-bf="bund">${isDe() ? "Bund-Blätter" : "Federal Leaves"}</button>
            <button type="button" class="ed-btn ${atlasBountyFilter === "other" ? "primary" : ""}" data-bf="other">${isDe() ? "Länder & Kollisionen" : "State & Bridges"}</button>
          </div>
          <span class="mono mute" style="font-size:0.78rem">${filtered.length} ${isDe() ? "gezeigt · 1 Sinneinheit = 1 Verzeichnis" : "shown · 1 unit = 1 isolated folder"}</span>`;
        subCtrl.querySelectorAll("[data-bf]").forEach((fb) => {
          fb.addEventListener("click", () => { atlasBountyFilter = fb.getAttribute("data-bf"); renderProgressAtlas(); });
        });
        gridEl.className = "bounty-grid";
        gridEl.innerHTML = filtered.slice(0, 12).map((b) => `
          <div class="bounty-card">
            <div class="bounty-card-head">
              <strong>${esc(b.jurabk)} · ${esc(b.sinneinheit)}</strong>
              <span class="verdict-pill ${b.good_first_agent_task ? "emerald" : "open"}">${b.good_first_agent_task ? "good-first-agent-task" : esc(b.jurisdiction)}</span>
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
              atlasSelectedPrompt = { title: `${item.jurabk} (${item.bounty_id})`, prompt: item.agent_prompt_3line };
              renderProgressAtlas();
            }
          });
        });
        const activeB = (atlasSelectedPrompt ? null : (filtered[0] || allB[0]));
        drillEl.innerHTML = renderPromptBox(
          atlasSelectedPrompt?.title || (activeB ? `${activeB.jurabk} (${activeB.bounty_id})` : "Bounty Queue"),
          atlasSelectedPrompt?.prompt || activeB?.agent_prompt_3line || fallbackAgentPrompt("BGB", "clusters/bgb/", "bounties/BOUNTY_PACKS.json")
        );
        wirePromptCopyButtons(drillEl);
      }
    }

    document.querySelectorAll("[data-atlas-tab]").forEach((b) => {
      b.addEventListener("click", () => {
        atlasTab = b.getAttribute("data-atlas-tab");
        atlasSelectedPrompt = null;
        renderProgressAtlas();
      });
    });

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

    const verifiedSlugSet = new Set((F.progress_ledger?.verified_statutes || []).map((x) => x.slug));
    const verifiedBySlug = Object.fromEntries((F.progress_ledger?.verified_statutes || []).map((x) => [x.slug, x]));
    const fullStatRows = (F.compact_6153?.rows || []).map((r) => ({
      slug: r[0], jurabk: r[1], active_norms: r[2], depth: r[3], year: r[4],
      in_deg: r[6], words: r[8], wstf: r[10],
    }));
    const titleLookup = {};
    (D.statutes || []).forEach((s) => { titleLookup[s.slug] = s.title || s.jurabk; });
    (F.progress_ledger?.verified_statutes || []).forEach((s) => { titleLookup[s.slug] = s.title || s.jurabk; });
    (F.progress_ledger?.open_priority_statutes || []).forEach((s) => { titleLookup[s.slug] = s.title || s.jurabk; });

    function renderProgressLedger() {
      if (!progBody || !progHead) return;
      document.querySelectorAll("[data-prog-tab]").forEach((b) =>
        b.classList.toggle("active", b.getAttribute("data-prog-tab") === progTab)
      );
      const q = (progSearch?.value || "").trim().toLowerCase();

      if (progTab === "verified") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Bewiesene Vorschriften</th><th>Tiefe</th><th class="num">Bewiesen / Formalisierbar</th><th>Abdeckung</th></tr>`
          : `<tr><th>Statute</th><th>Verified Provisions</th><th>Depth</th><th class="num">Proved / Formalizable</th><th>Share</th></tr>`;
        const allVerRows = F.progress_ledger?.verified_statutes || [];
        const rows = allVerRows.filter((x) =>
          !q || x.jurabk.toLowerCase().includes(q) || x.slug.toLowerCase().includes(q) || x.proved_sections_list.toLowerCase().includes(q) || (x.scope_de || "").toLowerCase().includes(q) || (x.scope_en || "").toLowerCase().includes(q)
        );
        if (progNote) progNote.textContent = isDe() ? `${rows.length} von ${allVerRows.length} Kerngesetzen` : `${rows.length} of ${allVerRows.length} verified statutes`;
        progBody.innerHTML = rows.map((x) => {
          const pct = x.formalizable_norms > 0 ? Math.min(100, Math.max(1, (100 * x.proved_sections_count / x.formalizable_norms))).toFixed(1) : "0.0";
          const lvlLbl = x.verification_level === "court_checked"
            ? (isDe() ? "Gerichtsfest (Rechtsprechung)" : "Precedent-checked")
            : (isDe() ? "Gesetzestext (Lean 4)" : "Statutory Lean 4");
          return `<tr class="clickable" data-prog-ver="${esc(x.slug)}">
            <td><strong>${esc(x.jurabk)}</strong> <span class="mono mute">${esc(x.slug)}</span></td>
            <td class="mono" style="font-size:0.79rem">${esc(x.proved_sections_list)}</td>
            <td><span class="tag ver">${esc(lvlLbl)}</span></td>
            <td class="num"><span class="ver-ink">${x.proved_sections_count}</span> / ${fmtInt(x.formalizable_norms)}</td>
            <td><span class="prog-track"><span class="prog-fill-ver" style="width:${pct}%"></span></span> <span class="mono mute" style="font-size:0.74rem">${fmtPct(pct, 1)}</span></td>
          </tr>`;
        }).join("") || `<tr><td colspan="5" class="mute">${isDe() ? "Keine Treffer." : "No matching verified statutes."}</td></tr>`;
        if (progPager) progPager.innerHTML = "";
        progBody.querySelectorAll("[data-prog-ver]").forEach((tr) => {
          tr.addEventListener("click", () => {
            const x = verifiedBySlug[tr.getAttribute("data-prog-ver")];
            if (!x || !progDetail) return;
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
          });
        });
      } else if (progTab === "open") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Rang</th><th>Gesetz</th><th>Status</th><th class="num">Aktive Normen</th><th class="num">Formalisierbar</th><th class="num">Rückverweise</th></tr>`
          : `<tr><th>Rank</th><th>Statute</th><th>Status</th><th class="num">Active Norms</th><th class="num">Formalizable</th><th class="num">Incoming Citations</th></tr>`;
        const rows = (F.progress_ledger?.open_priority_statutes || []).filter((x) =>
          !q || x.jurabk.toLowerCase().includes(q) || x.slug.toLowerCase().includes(q) || (x.title || "").toLowerCase().includes(q)
        );
        const pages = Math.max(1, Math.ceil(rows.length / PROG_PAGE_SIZE));
        if (progPage >= pages) progPage = 0;
        const slice = rows.slice(progPage * PROG_PAGE_SIZE, (progPage + 1) * PROG_PAGE_SIZE);
        if (progNote) progNote.textContent = isDe() ? `${rows.length} priorisierte offene Gesetze` : `${rows.length} high-priority open statutes`;
        progBody.innerHTML = slice.map((x) => `
          <tr class="clickable" data-prog-open="${esc(x.slug)}">
            <td class="num">#${x.rank}</td>
            <td><strong>${esc(x.jurabk)}</strong> <span class="mono mute">${esc(x.slug)}</span><br><span class="mute" style="font-size:0.78rem">${esc((x.title || "").slice(0, 72))}</span></td>
            <td><span class="tag opn">${isDe() ? "Offen (0 %)" : "Open (0%)"}</span></td>
            <td class="num">${fmtInt(x.active_norms)}</td>
            <td class="num">${fmtInt(x.formalizable_norms)}</td>
            <td class="num">${fmtInt(x.cites_in)}</td>
          </tr>`).join("");
        renderSimplePager(progPager, progPage, pages, (np) => { progPage = np; renderProgressLedger(); });
        progBody.querySelectorAll("[data-prog-open]").forEach((tr) => {
          tr.addEventListener("click", () => {
            const x = rows.find((r) => r.slug === tr.getAttribute("data-prog-open"));
            if (!x || !progDetail) return;
            progDetail.innerHTML = isDe()
              ? `<strong>${esc(x.jurabk)} (${esc(x.slug)}) — Noch nicht formalisiert</strong><br>` +
                `<span>${esc(x.title)}</span><br>` +
                `<span class="mono mute" style="font-size:0.78rem">Prioritätsrang #${x.rank} · ${fmtInt(x.cites_in)} eingehende Gesetzesverweise · ${fmtInt(x.formalizable_norms)} strukturell formalisierbare Normen warten auf Lean-4-Umsetzung.</span>`
              : `<strong>${esc(x.jurabk)} (${esc(x.slug)}) — Not Yet Formalized</strong><br>` +
                `<span>${esc(x.title)}</span><br>` +
                `<span class="mono mute" style="font-size:0.78rem">Priority rank #${x.rank} · ${fmtInt(x.cites_in)} incoming statutory callers · ${fmtInt(x.formalizable_norms)} formalizable norms awaiting Lean 4 mechanization.</span>`;
          });
        });
      } else if (progTab === "all") {
        progHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Jahr</th><th>Verifikationsstatus</th><th class="num">Normen</th><th class="num">Wörter</th><th class="num">Verweise</th></tr>`
          : `<tr><th>Statute</th><th>Year</th><th>Verification Status</th><th class="num">Norms</th><th class="num">Words</th><th class="num">In-Links</th></tr>`;
        const matched = fullStatRows.filter((x) => {
          if (!q) return true;
          const t = (titleLookup[x.slug] || "").toLowerCase();
          return x.jurabk.toLowerCase().includes(q) || x.slug.toLowerCase().includes(q) || t.includes(q);
        });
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
            <td><strong>${esc(x.jurabk)}</strong> <span class="mono mute">${esc(x.slug)}</span></td>
            <td class="mono">${x.year}</td>
            <td>${badge}</td>
            <td class="num">${fmtInt(x.active_norms)}</td>
            <td class="num">${fmtInt(x.words)}</td>
            <td class="num">${fmtInt(x.in_deg)}</td>
          </tr>`;
        }).join("");
        renderSimplePager(progPager, progPage, pages, (np) => { progPage = np; renderProgressLedger(); });
        progBody.querySelectorAll("[data-prog-any]").forEach((tr) => {
          tr.addEventListener("click", () => {
            const sl = tr.getAttribute("data-prog-any");
            const r = fullStatRows.find((x) => x.slug === sl);
            const v = verifiedBySlug[sl];
            if (!r || !progDetail) return;
            progDetail.innerHTML = v
              ? `<strong>${esc(r.jurabk)} (${r.year})</strong> — <span class="ver-ink">${esc(v.proved_sections_list)}</span><br><span class="mute">${esc(isDe() ? v.scope_de : v.scope_en)}</span>`
              : `<strong>${esc(r.jurabk)} (${r.year})</strong> — ${esc(titleLookup[sl] || r.jurabk)}<br><span class="mono mute">${r.active_norms} ${isDe() ? "Normen" : "norms"} · ${fmtInt(r.words)} ${isDe() ? "Wörter" : "words"} · WSTF ${r.wstf} · ${isDe() ? "Noch offen für formale Beweise." : "Open for Lean 4 mechanization."}</span>`;
          });
        });
      } else {
        progHead.innerHTML = isDe()
          ? `<tr><th>EU-Rechtsakt</th><th>Titel</th><th>Fundstelle</th><th>Status</th></tr>`
          : `<tr><th>EU Instrument</th><th>Title</th><th>Citation</th><th>Status</th></tr>`;
        const rows = (F.progress_ledger?.eu_tracked || []).filter((x) =>
          !q || x.short_title.toLowerCase().includes(q) || x.title.toLowerCase().includes(q) || x.citation.toLowerCase().includes(q)
        );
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

    function renderSimplePager(container, curPage, totalPages, onPage) {
      if (!container) return;
      if (totalPages <= 1) { container.innerHTML = ""; return; }
      container.innerHTML = `
        <span>${isDe() ? "Seite" : "Page"} ${curPage + 1} / ${totalPages}</span>
        <div class="btn-group">
          <button type="button" class="ed-btn" id="tmpPrevBtn" ${curPage === 0 ? "disabled" : ""}>← ${isDe() ? "Zurück" : "Prev"}</button>
          <button type="button" class="ed-btn" id="tmpNextBtn" ${curPage + 1 >= totalPages ? "disabled" : ""}>${isDe() ? "Weiter" : "Next"} →</button>
        </div>`;
      container.querySelector("#tmpPrevBtn")?.addEventListener("click", () => { if (curPage > 0) onPage(curPage - 1); });
      container.querySelector("#tmpNextBtn")?.addEventListener("click", () => { if (curPage + 1 < totalPages) onPage(curPage + 1); });
    }

    document.querySelectorAll("[data-prog-tab]").forEach((b) => {
      b.addEventListener("click", () => { progTab = b.getAttribute("data-prog-tab"); progPage = 0; renderProgressLedger(); });
    });
    progSearch?.addEventListener("input", () => { progPage = 0; renderProgressLedger(); });

    // Figure 3: Compact 6,153-Statute Logarithmic Architectural Skyline
    const tapCanvas = document.getElementById("tapestryCanvas");
    const tapHover = document.getElementById("tapestryHover");
    let tapMode = "progress";
    let tapBoxes = [];
    let tapHoverSlug = null;
    const decKeys = ["1871-1948", "1949-1969", "1970-1989", "1990-1999", "2000-2009", "2010-2019", "2020-2026"];
    function decOf(y) {
      if (y < 1949) return 0; if (y < 1970) return 1; if (y < 1990) return 2;
      if (y < 2000) return 3; if (y < 2010) return 4; if (y < 2020) return 5;
      return 6;
    }
    const tapBuckets = decKeys.map(() => []);
    const maxLogNorms = Math.max(4, Math.log2(1 + Math.max(100, ...fullStatRows.map((r) => r.active_norms || 1))));
    fullStatRows.forEach((r) => {
      const pc = verifiedSlugSet.has(r.slug) ? 2 : (r.depth === "D2" ? 1 : 0);
      tapBuckets[decOf(r.year)].push({ ...r, tier: pc });
    });
    tapBuckets.forEach((b) => b.sort((a, b2) => b2.active_norms - a.active_norms || b2.tier - a.tier));

    function drawTapestry() {
      if (!tapCanvas) return;
      const rect = tapCanvas.getBoundingClientRect();
      const cssW = Math.max(320, Math.round(rect.width || 1000));
      const cssH = 230;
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

      const padX = 16, topY = 34, botY = 202, maxH = botY - topY, plotW = cssW - 2 * padX;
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

      const gapTot = (decKeys.length - 1) * 10;
      const minW = Math.min(72, Math.floor((plotW - gapTot) / decKeys.length));
      const flexW = Math.max(0, (plotW - gapTot) - minW * decKeys.length);
      let curX = padX;
      tapBoxes = [];
      let hoverRect = null;
      ctx.font = "600 10px ui-monospace, monospace";
      ctx.textAlign = "left";
      tapBuckets.forEach((b, di) => {
        const w = minW + (b.length / total) * flexW;
        ctx.fillStyle = cMute;
        ctx.fillText(decKeys[di], curX + 2, 16);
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
        curX += w + 10;
      });

      if (hoverRect) {
        ctx.save();
        ctx.strokeStyle = cInk;
        ctx.lineWidth = 1;
        ctx.setLineDash([3, 3]);
        ctx.beginPath();
        ctx.moveTo(hoverRect.x, topY - 8);
        ctx.lineTo(hoverRect.x, botY);
        ctx.stroke();
        ctx.restore();
        ctx.beginPath();
        ctx.arc(hoverRect.x, hoverRect.yTop, 3.5, 0, Math.PI * 2);
        ctx.fillStyle = cInk;
        ctx.fill();
      }

      // Bottom scale & crisp right-aligned 3-swatch legend
      ctx.font = "500 10px ui-monospace, monospace";
      ctx.textAlign = "left";
      ctx.fillStyle = cMute;
      ctx.fillText(isDe() ? "Höhe = log₂(1 + aktive Normen)" : "Spire height = log₂(1 + active norms)", padX, 220);
      const tapLeg = isDe()
        ? [[cVer, "Lean 4"], [cOpn, "Formalisierbar"], [cAbs, "Ermessen"]]
        : [[cVer, "Lean 4"], [cOpn, "Formalizable"], [cAbs, "Abstained"]];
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
    drawTapestryFn = drawTapestry;
    document.querySelectorAll("[data-tap-mode]").forEach((b) => {
      b.addEventListener("click", () => {
        tapMode = b.getAttribute("data-tap-mode");
        document.querySelectorAll("[data-tap-mode]").forEach((x) => x.classList.toggle("active", x === b));
        drawTapestry();
      });
    });
    if (tapCanvas && tapHover) {
      tapHover.textContent = isDe()
        ? "Bewegen Sie den Mauszeiger über eine Spitze oder klicken Sie, um das Gesetz im Jenga-Turm zu ziehen."
        : "Move across any vertical spire to inspect one of the 6,153 laws, or click to pull it in the Jenga Tower.";
      tapCanvas.addEventListener("mousemove", (e) => {
        const rect = tapCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left;
        const hit = tapBoxes.find((b) => mx >= b.x0 && mx <= b.x1);
        if (!hit) return;
        const r = hit.item;
        if (tapHoverSlug !== r.slug) {
          tapHoverSlug = r.slug;
          drawTapestry();
        }
        const stLbl = verifiedSlugSet.has(r.slug) ? (isDe() ? "In Lean 4 verifiziert" : "Verified in Lean 4") : (isDe() ? "Offen (" + r.depth + ")" : "Open (" + r.depth + ")");
        tapHover.innerHTML = `<strong>${esc(r.jurabk)} (${r.year})</strong> — ${fmtInt(r.active_norms)} ${isDe() ? "Normen" : "norms"} · ${fmtInt(r.words)} ${isDe() ? "Wörter" : "words"} · <span class="mono">${esc(stLbl)}</span>`;
      });
      tapCanvas.addEventListener("mouseleave", () => {
        if (tapHoverSlug !== null) { tapHoverSlug = null; drawTapestry(); }
      });
      tapCanvas.addEventListener("click", (e) => {
        const rect = tapCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left;
        const hit = tapBoxes.find((b) => mx >= b.x0 && mx <= b.x1);
        if (!hit) return;
        if (typeof selectJengaStatute === "function") {
          selectJengaStatute(hit.item.slug, true);
          document.getElementById("jengaCanvas")?.closest(".figure-stage")?.scrollIntoView({ behavior: prefersReduced() ? "auto" : "smooth", block: "start" });
        }
      });
    }

    // =========================================================================
    // ARTICLE II: COMPLETE 990-FINDING DEFECT SUMMARY & EXPLORER
    // =========================================================================
    const defSummarySvg = document.getElementById("defectSummarySvg");
    function renderDefectSummarySvg() {
      if (!defSummarySvg) return;
      const items = [
        { key: "dangling", cnt: (F.dangling_findings || []).length, color: "var(--defect)", en: "Broken Internal References (Dangling / Repealed)", de: "Defekte interne Querverweise" },
        { key: "dm", cnt: (F.dm_residues || []).length, color: "var(--caution)", en: "Active D-Mark Clauses (2026 Federal XML)", de: "Aktive D-Mark-Beträge im Bundesrecht 2026" },
        { key: "zombies", cnt: (F.zombie_sunsets || []).length, color: "var(--open)", en: "Expired Sunset Provisions Unrepealed", de: "Abgelaufene Befristungsklauseln" },
        { key: "ghosts", cnt: (F.ghost_cemetery || []).length, color: "var(--abstain)", en: "Zero-Caller Ghost Statutes (778,767 words)", de: "Isolierte Gesetze ohne jeden Verweis (778.767 Wörter)" },
        { key: "traps", cnt: (D.traps || []).length, color: "var(--verified)", en: "Machine-Proved Cross-Code Collisions & Cliffs", de: "In Lean 4 bewiesene Normkollisionen & Sprünge" },
        { key: "cycles", cnt: (F.definitional_cycles || []).length, color: "var(--ink)", en: "Circular Definitional Loop (InvZulG 1991)", de: "Zirkuläre Legaldefinition (InvZulG 1991)" },
      ];
      const W = 940, padL = 395, padR = 65, rowH = 34, topY = 20;
      const plotW = W - padL - padR;
      const maxC = 550;
      let svg = "";
      items.forEach((it, idx) => {
        const y = topY + idx * rowH;
        const bw = Math.max(4, (it.cnt / maxC) * plotW);
        const lbl = isDe() ? it.de : it.en;
        svg += `<g class="def-sum-row" data-jump-def="${it.key}" style="cursor:pointer">`;
        svg += `<text x="${padL - 12}" y="${y + 18}" text-anchor="end" fill="var(--ink-2)" font-size="12.5" font-family="var(--sans)">${esc(lbl)}</text>`;
        svg += `<rect x="${padL}" y="${y + 5}" width="${bw.toFixed(1)}" height="18" fill="${it.color}" opacity="0.88" rx="1" />`;
        svg += `<text x="${(padL + bw + 8).toFixed(1)}" y="${y + 18}" fill="var(--ink)" font-size="12.5" font-weight="600" font-family="var(--mono)">${fmtInt(it.cnt)}</text>`;
        svg += `</g>`;
      });
      defSummarySvg.innerHTML = svg;
      defSummarySvg.querySelectorAll("[data-jump-def]").forEach((g) => {
        g.addEventListener("click", () => {
          defTab = g.getAttribute("data-jump-def");
          defPage = 0;
          renderDefectExplorer();
          document.getElementById("defectLedgerStage")?.scrollIntoView({ behavior: "smooth", block: "start" });
        });
      });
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

    const TRAP_LOCALE = {
      day22_double_bind: {
        en: {
          headline: "Day-22 Insolvency vs. Social Security Double Bind",
          trace: "Day 22 past § 17 InsO onset: § 15b(8) shields § 69 AO taxes, leaving § 266a StGB unshielded (0/32 safe corners).",
        },
        de: {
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
          headline: "+1\u00A0Cent überschreitet die 10,00\u00A0%-Zahlungsunfähigkeitsschwelle",
          trace: "Bei 100.000\u00A0€ Fälligkeiten: 90.000,00\u00A0€ liquide = 10,00\u00A0% Lücke (illiquide, 24/32 Eckfälle) vs. 90.000,01\u00A0€ = 9,9999\u00A0% (32/32 sicher).",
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
          headline: "1 US-Dollar = 1,70 DM & Verweis auf fehlenden § 50c GwG (Bundesrecht 2026)",
          trace: "GwG § 55 Abs. 3b → fehlender § 50c; BörsG § 50 → aufgehobener § 26e; SachenR-DV § 12 normiert noch 1,70 DM.",
          summary: "Die Volltextprüfung aller 6.153 XML-Dateien dokumentiert 365 aktive D-Mark-Werte (u. a. SachenR-DV § 12) sowie 519 geprüfte defekte interne Querverweise wie § 55 Abs. 3b GwG auf den nicht existierenden § 50c.",
          cure: "Bereinigung historischer Verweisungen senkte Scheintreffer um 15,10 Prozentpunkte vor der Katalogisierung.",
        },
      },
    };

    function renderDefectExplorer() {
      if (!defBody || !defHead) return;
      document.querySelectorAll("[data-def-tab]").forEach((b) =>
        b.classList.toggle("active", b.getAttribute("data-def-tab") === defTab)
      );
      const q = (defSearch?.value || "").trim().toLowerCase();
      const useDistinct = Boolean(defDistinct?.checked) && !q;

      const traps = (D.traps || []);
      const dang = (F.dangling_findings || []);
      const dms = (F.dm_residues || []);
      const zombs = (F.zombie_sunsets || []);
      const ghosts = (F.ghost_cemetery || []);
      const cycs = (F.definitional_cycles || []);

      const locTrap = (x) => {
        const ov = (TRAP_LOCALE[x.id] && TRAP_LOCALE[x.id][isDe() ? "de" : "en"]) || {};
        return {
          ...x,
          headline: ov.headline || x.headline,
          trace: ov.trace || x.trace,
          summary: ov.summary || x.summary,
          cure: ov.cure || x.cure,
        };
      };

      if (defTab === "traps") {
        defHead.innerHTML = isDe()
          ? `<tr><th>#</th><th>Vorschriften</th><th>Befund</th><th>Lean-4-Beweis / Ergebnis</th></tr>`
          : `<tr><th>#</th><th>Statutes</th><th>Finding</th><th>Proof / Measured Effect</th></tr>`;
        const rows = traps.map(locTrap).filter((x) => !q || x.tag.toLowerCase().includes(q) || x.headline.toLowerCase().includes(q) || x.summary.toLowerCase().includes(q));
        if (defNote) defNote.textContent = `${rows.length} / ${traps.length}`;
        defBody.innerHTML = rows.map((x) => `
          <tr class="clickable" data-def-kind="trap" data-def-id="${esc(x.id)}">
            <td class="mono">${esc(x.num)}</td>
            <td class="mono" style="font-size:0.79rem">${esc(x.tag)}</td>
            <td><strong>${esc(x.headline)}</strong></td>
            <td style="font-size:0.81rem">${esc(x.trace)}</td>
          </tr>`).join("");
        if (defPager) defPager.innerHTML = "";
        defBody.querySelectorAll("[data-def-kind='trap']").forEach((tr) => {
          tr.addEventListener("click", () => {
            const raw = traps.find((t) => t.id === tr.getAttribute("data-def-id"));
            if (!raw || !defDetail) return;
            const x = locTrap(raw);
            defDetail.innerHTML = `<strong>${esc(x.headline)}</strong> (${esc(x.tag)})<br>${esc(x.summary)}<blockquote class="statute-quote">${esc(x.statute_quote)}</blockquote><span class="mono mute">${esc(x.lean_theorem)} · ${esc(x.cure)}</span>`;
          });
        });
      } else if (defTab === "dangling") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Fundstelle</th><th>Zielverweis</th><th>Typ</th><th>Wortlaut</th></tr>`
          : `<tr><th>Source</th><th>Broken Target</th><th>Kind</th><th>Statutory Snippet</th></tr>`;
        let rows = dang.filter((x) => !q || x.jurabk.toLowerCase().includes(q) || x.slug.toLowerCase().includes(q) || x.src.toLowerCase().includes(q) || x.tgt.toLowerCase().includes(q) || x.snippet.toLowerCase().includes(q));
        if (useDistinct) {
          const seen = {};
          rows = rows.filter((x) => { seen[x.jurabk] = (seen[x.jurabk] || 0) + 1; return seen[x.jurabk] <= 2; });
        }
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
              <td><strong>${esc(x.jurabk)}</strong> <span class="mono">${esc(x.src)}</span></td>
              <td class="mono def-ink">→ ${esc(x.tgt)}</td>
              <td><span class="tag def">${kindLbl}</span></td>
              <td style="font-size:0.81rem">${esc(x.snippet.slice(0, 110))}…</td>
            </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
        defBody.querySelectorAll("[data-def-kind='dang']").forEach((tr) => {
          tr.addEventListener("click", () => {
            const x = rows[Number(tr.getAttribute("data-def-idx"))];
            if (!x || !defDetail) return;
            defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.src)} → ${esc(x.tgt)}</strong> (<span class="mono">${esc(x.type)}</span>)<blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">${esc(x.reason)} · XML SHA-256: ${esc(x.sha)}</span>`;
          });
        });
      } else if (defTab === "dm") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Norm</th><th>DM-Betrag</th><th>Kategorie</th><th>Jahr</th></tr>`
          : `<tr><th>Statute</th><th>Provision</th><th>D-Mark Amount</th><th>Category</th><th>Year</th></tr>`;
        let rows = dms.filter((x) => !q || x.jurabk.toLowerCase().includes(q) || x.slug.toLowerCase().includes(q) || x.raw.toLowerCase().includes(q) || x.snippet.toLowerCase().includes(q));
        if (useDistinct) {
          const seen = {};
          rows = rows.filter((x) => { seen[x.jurabk] = (seen[x.jurabk] || 0) + 1; return seen[x.jurabk] <= 2; });
        }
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
              <td><strong>${esc(x.jurabk)}</strong> <span class="mono mute">${esc(x.slug)}</span></td>
              <td class="mono">${esc(x.enbez)}</td>
              <td class="mono cau-ink"><strong>${esc(x.raw)}</strong></td>
              <td><span class="tag cau">${catLbl}</span></td>
              <td class="mono">${x.year || "—"}</td>
            </tr>`;
        }).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
        defBody.querySelectorAll("[data-def-kind='dm']").forEach((tr) => {
          tr.addEventListener("click", () => {
            const x = rows[Number(tr.getAttribute("data-def-idx"))];
            if (!x || !defDetail) return;
            defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.enbez)} — ${esc(x.raw)}</strong><blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">${esc(x.cat)} · XML SHA-256: ${esc(x.sha)}</span>`;
          });
        });
      } else if (defTab === "zombies") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Fristdatum</th><th class="num">Überfällig</th><th>Wortlaut</th></tr>`
          : `<tr><th>Statute</th><th>Sunset Date</th><th class="num">Overdue</th><th>Context Excerpt</th></tr>`;
        const rows = zombs.filter((x) => !q || x.jurabk.toLowerCase().includes(q) || x.enbez.toLowerCase().includes(q) || x.snippet.toLowerCase().includes(q));
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = `${rows.length} / ${zombs.length}`;
        defBody.innerHTML = slice.map((x, idx) => `
          <tr class="clickable" data-def-kind="zomb" data-def-idx="${defPage * DEF_PAGE_SIZE + idx}">
            <td><strong>${esc(x.jurabk)}</strong> <span class="mono">${esc(x.enbez)}</span></td>
            <td class="mono">${esc(x.date)}</td>
            <td class="num def-ink">${x.years_overdue} ${isDe() ? "J." : "yrs"}</td>
            <td style="font-size:0.81rem">${esc(x.snippet.slice(0, 120))}…</td>
          </tr>`).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
        defBody.querySelectorAll("[data-def-kind='zomb']").forEach((tr) => {
          tr.addEventListener("click", () => {
            const x = rows[Number(tr.getAttribute("data-def-idx"))];
            if (x && defDetail) defDetail.innerHTML = `<strong>${esc(x.jurabk)} ${esc(x.enbez)}</strong> (${isDe() ? "abgelaufen am" : "expired"} ${esc(x.date)})<blockquote class="statute-quote">${esc(x.snippet)}</blockquote><span class="mono mute">XML SHA-256: ${esc(x.sha)}</span>`;
          });
        });
      } else if (defTab === "ghosts") {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Titel</th><th class="num">Jahr</th><th class="num">Normen</th><th class="num">Wörter</th></tr>`
          : `<tr><th>Statute</th><th>Title</th><th class="num">Year</th><th class="num">Norms</th><th class="num">Words</th></tr>`;
        const rows = ghosts.filter((x) => !q || x.jurabk.toLowerCase().includes(q) || x.title.toLowerCase().includes(q));
        const pages = Math.max(1, Math.ceil(rows.length / DEF_PAGE_SIZE));
        if (defPage >= pages) defPage = 0;
        const slice = rows.slice(defPage * DEF_PAGE_SIZE, (defPage + 1) * DEF_PAGE_SIZE);
        if (defNote) defNote.textContent = `${rows.length} / ${ghosts.length}`;
        defBody.innerHTML = slice.map((x) => `
          <tr>
            <td><strong>${esc(x.jurabk)}</strong><br><span class="mono mute" style="font-size:0.74rem">${esc(x.slug)} · ${esc(x.sha)}</span></td>
            <td>${esc(x.title)}</td>
            <td class="num">${x.year}</td>
            <td class="num">${x.active_norms}</td>
            <td class="num">${fmtInt(x.words)}</td>
          </tr>`).join("");
        renderSimplePager(defPager, defPage, pages, (np) => { defPage = np; renderDefectExplorer(); });
      } else {
        defHead.innerHTML = isDe()
          ? `<tr><th>Gesetz</th><th>Beteiligte Normen</th><th>Typ</th><th>Auszug</th></tr>`
          : `<tr><th>Statute</th><th>Cycle Nodes</th><th>Type</th><th>Excerpt</th></tr>`;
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
    document.querySelectorAll("[data-def-tab]").forEach((b) => {
      b.addEventListener("click", () => { defTab = b.getAttribute("data-def-tab"); defPage = 0; renderDefectExplorer(); });
    });
    defSearch?.addEventListener("input", () => { defPage = 0; renderDefectExplorer(); });
    defDistinct?.addEventListener("change", () => { defPage = 0; renderDefectExplorer(); });
    window.NORMVM_HASH_HANDLERS.defect = (tab) => {
      if (["traps", "dangling", "dm", "zombies", "ghosts", "cycles"].includes(tab)) { defTab = tab; defPage = 0; renderDefectExplorer(); }
      document.getElementById("defects")?.scrollIntoView({ behavior: "smooth" });
    };

    // =========================================================================
    // ARTICLE III: INTERACTIVE +€1 CLIFF EXPLORER
    // =========================================================================
    let cliffTab = "bkgg";
    let bkggGross = 2007;
    let erbstgVal = 89999999;
    let erbOpt = true;
    let erbScen = 0;
    let wfExitM = 45;
    let cliffPulseAnim = false;
    const cliffSvg = document.getElementById("cliffChartSvg");
    const cliffControls = document.getElementById("cliffControlsGroup");
    const cliffSliderRow = document.getElementById("cliffSliderRow");
    const cliffMetrics = document.getElementById("cliffMetrics");
    const cliffDetail = document.getElementById("cliffDetail");

    function renderCliffSection() {
      document.querySelectorAll("[data-cliff-tab]").forEach((b) =>
        b.classList.toggle("active", b.getAttribute("data-cliff-tab") === cliffTab)
      );
      if (!cliffSvg) return;
      const W = 940, H = 300, padL = 94, padR = 48, padT = 36, padB = 46;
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

      if (cliffTab === "bkgg") {
        if (cliffControls) cliffControls.innerHTML = "";
        if (cliffSliderRow) {
          cliffSliderRow.innerHTML = `<div class="ctrl-group" style="grid-column:1 / -1"><label><span>${isDe() ? "Monatliches Bruttoeinkommen (Paar + 1 Kind)" : "Monthly Gross Wage (Couple + 1 Child)"}</span><strong id="bkggWageVal">${fmtEurWhole(bkggGross)}</strong></label><input type="range" id="bkggSlider" min="1500" max="2500" step="1" value="${bkggGross}"></div>`;
          document.getElementById("bkggSlider")?.addEventListener("input", (e) => { bkggGross = Number(e.target.value); renderCliffSection(); });
        }
        const pts = (F.transfer_mountains?.[0]?.points || []).filter((p) => p.gross_eur >= 1500 && p.gross_eur <= 2600);
        const xOf = (g) => padL + ((g - 1500) / 1100) * plotW;
        const ys = pts.map((p) => p.net_cents / 100);
        const yMin = Math.floor(Math.min(...ys) / 100) * 100 - 100;
        const yMax = Math.ceil(Math.max(...ys) / 100) * 100 + 80;
        const yOf = (y) => padT + plotH - ((y - yMin) / Math.max(1, yMax - yMin)) * plotH;

        let svg = areaDefs;
        for (let t = 0; t <= 4; t++) {
          const val = Math.round(yMin + (t / 4) * (yMax - yMin));
          const y = yOf(val).toFixed(1);
          svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
          svg += `<text x="${padL - 10}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(fmtEurWhole(val))}</text>`;
        }
        [1500, 1800, 2008, 2200, 2500].forEach((gx) => {
          const x = xOf(gx).toFixed(1);
          svg += `<text x="${x}" y="${H - 12}" text-anchor="middle" fill="${gx === 2008 ? "var(--defect)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">${esc(fmtEurWhole(gx))}</text>`;
        });

        const cx = xOf(2008);
        svg += `<rect x="${(cx - 3).toFixed(1)}" y="${padT}" width="6" height="${plotH}" fill="var(--defect)" opacity="0.11" />`;

        if (pts.length > 1) {
          const firstX = xOf(pts[0].gross_eur).toFixed(1), lastX = xOf(pts[pts.length - 1].gross_eur).toFixed(1);
          const baseY = (padT + plotH).toFixed(1);
          const polyD = `M${firstX},${baseY} ` + pts.map((p) => `L${xOf(p.gross_eur).toFixed(1)},${yOf(p.net_cents / 100).toFixed(1)}`).join(" ") + ` L${lastX},${baseY} Z`;
          svg += `<path d="${polyD}" fill="url(#cliffAreaGrad)" />`;
          const pathD = pts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.gross_eur).toFixed(1)},${yOf(p.net_cents / 100).toFixed(1)}`).join(" ");
          svg += `<path d="${pathD}" fill="none" stroke="var(--open)" stroke-width="2.5" />`;
        }

        // Discontinuity bracket at €2,007 -> €2,008
        const p2007 = pts.find((p) => p.gross_eur === 2007);
        const p2008 = pts.find((p) => p.gross_eur === 2008);
        if (p2007 && p2008) {
          const yA = yOf(p2007.net_cents / 100), yB = yOf(p2008.net_cents / 100);
          const bx = cx - 9;
          svg += `<path d="M${(bx + 5).toFixed(1)},${yA.toFixed(1)} H${bx.toFixed(1)} V${yB.toFixed(1)} H${(bx + 5).toFixed(1)}" fill="none" stroke="var(--defect)" stroke-width="1.5" />`;
        }
        svg += `<line x1="${cx.toFixed(1)}" y1="${padT}" x2="${cx.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
        svg += `<text x="${(cx + 12).toFixed(1)}" y="${padT + 14}" text-anchor="start" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Δ −99,64\u00A0€ (−9.964\u00A0% auf +1\u00A0€)" : "Δ −€99.64 (−9,964% on +€1)"}</text>`;

        const pCur = pts.find((p) => p.gross_eur === bkggGross) || pts.reduce((a, b) => Math.abs(b.gross_eur - bkggGross) < Math.abs(a.gross_eur - bkggGross) ? b : a, pts[0]);
        if (pCur) {
          const dotX = xOf(bkggGross).toFixed(1), dotY = yOf(pCur.net_cents / 100).toFixed(1);
          if (doPulse) svg += `<circle cx="${dotX}" cy="${dotY}" r="6" fill="none" stroke="var(--defect)" stroke-width="2" class="cliff-pulse" />`;
          svg += `<circle cx="${dotX}" cy="${dotY}" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
          if (cliffMetrics) {
            cliffMetrics.innerHTML = `
              <div class="metric-cell"><div class="lbl">${isDe() ? "Bruttolohn" : "Gross Wage"}</div><div class="val">${esc(fmtEurWhole(bkggGross))}</div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Verfügbares Netto" : "Net Disposable"}</div><div class="val ${bkggGross >= 2008 ? "def" : "ver"}">${esc(fmtEurLoc(pCur.net_cents))}</div></div>
              <div class="metric-cell"><div class="lbl">Kinderzuschlag (KiZ)</div><div class="val">${esc(fmtEurLoc(pCur.kiz_cents))}</div></div>
              <div class="metric-cell"><div class="lbl">Wohngeld (WoGG)</div><div class="val">${esc(fmtEurLoc(pCur.wogg_cents))}</div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "+1-€-Schwellenwert" : "+€1 Edge Delta"}</div><div class="val def">${bkggGross >= 2008 ? (isDe() ? "−99,64\u00A0€" : "−€99.64") : (isDe() ? "Vor Klippe (2.007\u00A0€)" : "Pre-cliff (€2,007)")}</div></div>`;
          }
        }
        cliffSvg.innerHTML = svg;
        if (cliffDetail) {
          cliffDetail.textContent = isDe()
            ? "BKGG § 6a + SGB II + WoGG: Steigt das Monatsbrutto von 2.007\u00A0€ auf 2.008\u00A0€, entfällt der Kinderzuschlag vollständig (−99,64\u00A0€ netto für +1\u00A0€ brutto). Ziehen Sie direkt im Diagramm."
            : "BKGG § 6a + SGB II + WoGG: Moving from €2,007 to €2,008 monthly gross triggers binary Kinderzuschlag disqualification (−€99.64 net loss on +€1 gross wage). Drag directly along the chart to scrub.";
        }
        window.NORMVM_STATE.cliff = { mode: "bkgg" };
      } else if (cliffTab === "erbstg") {
        if (cliffControls) {
          const scens = isDe()
            ? ["Geltendes Recht (§ 13c)", "5-Mio.-Deckel + 30\u00A0%", "10\u00A0% Einheitssteuer", "26-Mio.-Kappung"]
            : ["Current Law (§ 13c)", "€5M Cap + 30%", "10% Flat", "€26M Hard Cap"];
          cliffControls.innerHTML = scens.map((lbl, idx) => `<button type="button" class="ed-btn ${erbScen === idx ? "active" : ""}" data-erb-s="${idx}">${esc(lbl)}</button>`).join("");
          cliffControls.querySelectorAll("[data-erb-s]").forEach((b) => {
            b.addEventListener("click", () => { erbScen = Number(b.getAttribute("data-erb-s")); renderCliffSection(); });
          });
        }
        if (cliffSliderRow) {
          cliffSliderRow.innerHTML = `
            <div class="ctrl-group"><label><span>${isDe() ? "Begünstigtes Betriebsvermögen" : "Eligible Business Value"}</span><strong>${esc(fmtEurWhole(erbstgVal))}</strong></label><input type="range" id="erbSlider" min="26000000" max="95000000" step="500000" value="${erbstgVal}"></div>
            <div class="ctrl-group" style="display:flex;align-items:flex-end"><label><input type="checkbox" id="erbOptChk" ${erbOpt ? "checked" : ""}> Optionsverschonung (§ 13a Abs. 10)</label></div>`;
          document.getElementById("erbSlider")?.addEventListener("input", (e) => { erbstgVal = Number(e.target.value); renderCliffSection(); });
          document.getElementById("erbOptChk")?.addEventListener("change", (e) => { erbOpt = Boolean(e.target.checked); renderCliffSection(); });
        }
        const grid = [];
        const baseGrid = [];
        for (let m = 26; m <= 95; m += 2) {
          const r = evalErbStG2026({ gemeiner_wert_cents: BigInt(m) * 1000000n * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
          grid.push({ m, taxM: Number(r.final_tax_cents) / 1e8 });
          if (erbScen > 0) {
            const rb = evalErbStG2026({ gemeiner_wert_cents: BigInt(m) * 1000000n * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: 0 });
            baseGrid.push({ m, taxM: Number(rb.final_tax_cents) / 1e8 });
          }
          if (m === 88) {
            const rPre = evalErbStG2026({ gemeiner_wert_cents: 8999999900n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
            grid.push({ m: 89.9999, taxM: Number(rPre.final_tax_cents) / 1e8 });
            if (erbScen > 0) {
              const rbPre = evalErbStG2026({ gemeiner_wert_cents: 8999999900n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: 0 });
              baseGrid.push({ m: 89.9999, taxM: Number(rbPre.final_tax_cents) / 1e8 });
            }
          }
        }
        const xOf = (m) => padL + ((m - 26) / 70) * plotW;
        const yMax = 30;
        const yOf = (ym) => padT + plotH - (Math.min(yMax, ym) / yMax) * plotH;
        let svg = areaDefs;
        [0, 10, 20, 30].forEach((ym) => {
          const y = yOf(ym).toFixed(1);
          svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
          svg += `<text x="${padL - 10}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(fmtMio(ym))}</text>`;
        });
        [26, 45, 60, 75, 90].forEach((mx) => {
          svg += `<text x="${xOf(mx).toFixed(1)}" y="${H - 12}" text-anchor="middle" fill="${mx === 90 ? "var(--defect)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">${esc(fmtMio(mx))}</text>`;
        });
        const c90 = xOf(90);
        svg += `<rect x="${(c90 - 3).toFixed(1)}" y="${padT}" width="6" height="${plotH}" fill="var(--defect)" opacity="0.11" />`;

        if (erbScen > 0 && baseGrid.length === grid.length) {
          const diffPoly = baseGrid.map((g, i) => `${i === 0 ? "M" : "L"}${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") +
            " " + [...grid].reverse().map((g) => `L${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") + " Z";
          svg += `<path d="${diffPoly}" fill="var(--open)" opacity="0.11" />`;
          const ghostD = baseGrid.map((g, i) => `${i === 0 ? "M" : "L"}${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ");
          svg += `<path d="${ghostD}" fill="none" stroke="var(--mute)" stroke-width="1.6" stroke-dasharray="4,3" />`;
          svg += `<line x1="${padL + 12}" y1="${padT + 11}" x2="${padL + 38}" y2="${padT + 11}" stroke="var(--mute)" stroke-width="1.8" stroke-dasharray="4,3" />`;
          svg += `<text x="${padL + 44}" y="${padT + 15}" text-anchor="start" fill="var(--mute)" font-size="11" font-family="var(--sans)">${isDe() ? "Geltendes Recht (§ 13c)" : "Current Law (§ 13c)"}</text>`;
        } else if (grid.length > 1) {
          const baseY = yOf(0).toFixed(1);
          const areaD = `M${xOf(grid[0].m).toFixed(1)},${baseY} ` + grid.map((g) => `L${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ") + ` L${xOf(grid[grid.length - 1].m).toFixed(1)},${baseY} Z`;
          svg += `<path d="${areaD}" fill="url(#cliffAreaGrad)" />`;
        }
        const pathD = grid.map((g, i) => `${i === 0 ? "M" : "L"}${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ");
        svg += `<path d="${pathD}" fill="none" stroke="var(--open)" stroke-width="2.5" />`;
        svg += `<line x1="${c90.toFixed(1)}" y1="${padT}" x2="${c90.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
        svg += `<text x="${(c90 - 10).toFixed(1)}" y="${padT + 15}" text-anchor="end" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "90-Mio.-€-Klippe (+4,05 Mio.\u00A0€)" : "€90M Cutoff (+€4.05M)"}</text>`;
        const cur = evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgVal) * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
        const prev = evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgVal - 1) * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
        const d1 = cur.final_tax_cents - prev.final_tax_cents;
        const dotX = xOf(erbstgVal / 1e6).toFixed(1), dotY = yOf(Number(cur.final_tax_cents) / 1e8).toFixed(1);
        if (doPulse) svg += `<circle cx="${dotX}" cy="${dotY}" r="6" fill="none" stroke="var(--defect)" stroke-width="2" class="cliff-pulse" />`;
        svg += `<circle cx="${dotX}" cy="${dotY}" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
        cliffSvg.innerHTML = svg;
        if (cliffMetrics) {
          cliffMetrics.innerHTML = `
            <div class="metric-cell"><div class="lbl">${isDe() ? "Erwerbswert" : "Asset Value"}</div><div class="val">${esc(fmtEurWhole(erbstgVal))}</div></div>
            <div class="metric-cell"><div class="lbl">Verschonung</div><div class="val ${cur.verschonung_bps === 0n ? "def" : "ver"}">${esc(fmtBpsLoc(cur.verschonung_bps))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "Erbschaftsteuer" : "Final Tax"}</div><div class="val def">${esc(fmtEurLoc(cur.final_tax_cents))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "Effektivsatz" : "Effective Rate"}</div><div class="val">${esc(fmtBpsLoc(cur.effective_tax_rate_bps))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "+1-€-Grenzdifferenz" : "+€1 Marginal Delta"}</div><div class="val ${d1 > 1000000n ? "def" : "ver"}">+${esc(fmtEurLoc(d1))}</div></div>`;
        }
        if (cliffDetail) {
          cliffDetail.textContent = isDe()
            ? "ErbStG § 13c Abs. 1 S. 2 (BVerfG 1 BvR 804/22): Bei 90.000.000\u00A0€ fällt der Restabschlag von 15\u00A0% schlagartig auf 0\u00A0% (+4.050.030\u00A0€). Reformmodelle zeigen die Differenz zum geltenden Recht als Schattenfläche."
            : "ErbStG § 13c(1) S. 2 (pending BVerfG 1 BvR 804/22): Crossing €90,000,000 cuts Optionsverschonung relief from 15% to 0%, jumping tax by +€4,050,030. Reform tabs overlay Current Law as a dashed comparison curve.";
        }
        window.NORMVM_STATE.cliff = { mode: "erbstg", valFormatted: fmtEurWhole(erbstgVal), taxFormatted: fmtEurLoc(cur.final_tax_cents) };
      } else {
        if (cliffControls) cliffControls.innerHTML = "";
        if (cliffSliderRow) {
          cliffSliderRow.innerHTML = `<div class="ctrl-group" style="grid-column:1 / -1"><label><span>${isDe() ? "Exit-Bewertung (Liquidationswasserfall)" : "Exit Valuation (Liquidation Waterfall)"}</span><strong id="wfExitVal">${esc(fmtMio(wfExitM))}</strong></label><input type="range" id="wfExitSlider" min="36" max="50" step="1" value="${wfExitM}"></div>`;
          document.getElementById("wfExitSlider")?.addEventListener("input", (e) => { wfExitM = Number(e.target.value); renderCliffSection(); });
        }
        const cPts = F.waterfall_curves?.cliff || [];
        const gPts = F.waterfall_curves?.gessi || [];
        const xOf = (e) => padL + ((e - 36) / 14) * plotW;
        const yOf = (m) => padT + plotH - ((m - 27) / 14) * plotH;
        let svg = areaDefs;
        [28, 32, 36, 40].forEach((ym) => {
          const y = yOf(ym).toFixed(1);
          svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
          svg += `<text x="${padL - 10}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(fmtMio(ym))}</text>`;
        });
        [36, 38, 40, 42, 44, 46, 48, 50].forEach((em) => {
          svg += `<text x="${xOf(em).toFixed(1)}" y="${H - 12}" text-anchor="middle" fill="${em === 44 ? "var(--defect)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">${esc(fmtMio(em))}</text>`;
        });

        // Shade Founder Loss Gap between GESSI and Binary VSOP beyond €44M hurdle
        const gGap = gPts.filter((p) => p.exit_m >= 44);
        const cGap = cPts.filter((p) => p.exit_m >= 44);
        if (gGap.length && cGap.length) {
          const polyGap = gGap.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ") +
            " " + [...cGap].reverse().map((p) => `L${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ") + " Z";
          svg += `<path d="${polyGap}" fill="url(#wfGapGrad)" />`;
        }
        const c44 = xOf(44);
        svg += `<line x1="${c44.toFixed(1)}" y1="${padT}" x2="${c44.toFixed(1)}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;

        const dG = gPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ");
        const dC = cPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 100000000).toFixed(1)}`).join(" ");
        svg += `<path d="${dG}" fill="none" stroke="var(--verified)" stroke-width="2.3" stroke-dasharray="5,3" />`;
        svg += `<path d="${dC}" fill="none" stroke="var(--defect)" stroke-width="2.5" />`;

        const nearPoint = (arr, targetM) => arr.reduce((a, b) => Math.abs(b.exit_m - targetM) < Math.abs(a.exit_m - targetM) ? b : a, arr[0] || { exit_m: targetM, common_cents: 0 });
        const curG = nearPoint(gPts, wfExitM);
        const curC = nearPoint(cPts, wfExitM);
        const mx = xOf(wfExitM).toFixed(1);
        svg += `<line x1="${mx}" y1="${padT}" x2="${mx}" y2="${padT + plotH}" stroke="var(--ink)" stroke-width="1" opacity="0.32" />`;
        if (doPulse) svg += `<circle cx="${mx}" cy="${yOf(curC.common_cents / 1e8).toFixed(1)}" r="6" fill="none" stroke="var(--defect)" stroke-width="2" class="cliff-pulse" />`;
        svg += `<circle cx="${mx}" cy="${yOf(curG.common_cents / 1e8).toFixed(1)}" r="5" fill="var(--verified)" stroke="var(--bg)" stroke-width="1.5" />`;
        svg += `<circle cx="${mx}" cy="${yOf(curC.common_cents / 1e8).toFixed(1)}" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;

        svg += `<text x="${xOf(49.6).toFixed(1)}" y="${padT + 14}" text-anchor="end" fill="var(--verified)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "GESSI stetig (schattierte Lücke)" : "GESSI Continuous"}</text>`;
        svg += `<text x="${xOf(49.6).toFixed(1)}" y="${yOf(28.9).toFixed(1)}" text-anchor="end" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Binäres VSOP (−2,20 Mio.\u00A0€ bei 45 Mio.)" : "Binary VSOP (−€2.20M at €45M)"}</text>`;
        cliffSvg.innerHTML = svg;

        const gapCents = BigInt(Math.round(curC.common_cents)) - BigInt(Math.round(curG.common_cents));
        if (cliffMetrics) {
          cliffMetrics.innerHTML = `
            <div class="metric-cell"><div class="lbl">${isDe() ? "Exit-Bewertung" : "Selected Exit"}</div><div class="val">${esc(fmtMio(wfExitM))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "Stammanteil (Binär)" : "Common Equity (Binary)"}</div><div class="val ${wfExitM >= 44 ? "def" : "ver"}">${esc(fmtEurLoc(BigInt(Math.round(curC.common_cents))))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "Stammanteil (GESSI)" : "Common Equity (GESSI)"}</div><div class="val ver">${esc(fmtEurLoc(BigInt(Math.round(curG.common_cents))))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "VSOP-Klippenverlust" : "Gap vs. GESSI"}</div><div class="val ${gapCents < 0n ? "def" : "ver"}">${esc(fmtEurLoc(gapCents))}</div></div>`;
        }
        if (cliffDetail) {
          cliffDetail.textContent = isDe()
            ? "Eine diskrete 15-%-VSOP-Schwelle bei 44 Mio.\u00A0€ mindert den Gründeranteil bei 45 Mio.\u00A0€ Exit um 2,20 Mio.\u00A0€ gegenüber einem 41-Mio.-\u00A0€-Exit."
            : "A binary 15% VSOP bonus hurdle at €44M causes founder common equity to fall by −€2,200,000 when exit valuation grows from €41M to €45M; GESSI monotonic tapering eliminates the dip.";
        }
        window.NORMVM_STATE.cliff = { mode: "waterfall", exitM: wfExitM };
      }
    }

    // Direct pointer scrubbing on #cliffChartSvg plot coordinates
    if (cliffSvg) {
      let cliffDragging = false;
      const scrubCliffAt = (clientX) => {
        const rect = cliffSvg.getBoundingClientRect();
        if (!rect.width) return;
        const svgX = ((clientX - rect.left) / rect.width) * 940;
        const t = Math.max(0, Math.min(1, (svgX - 94) / (940 - 94 - 48)));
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

    document.querySelectorAll("[data-cliff-tab]").forEach((b) => {
      b.addEventListener("click", () => { cliffTab = b.getAttribute("data-cliff-tab"); renderCliffSection(); });
    });
    document.getElementById("cliffPreBtn")?.addEventListener("click", () => {
      if (cliffTab === "bkgg") bkggGross = 2007;
      else if (cliffTab === "erbstg") erbstgVal = 89999999;
      else wfExitM = 41;
      renderCliffSection();
    });
    document.getElementById("cliffPlus1Btn")?.addEventListener("click", () => {
      cliffPulseAnim = true;
      if (cliffTab === "bkgg") bkggGross = 2008;
      else if (cliffTab === "erbstg") erbstgVal = 90000000;
      else wfExitM = 45;
      renderCliffSection();
    });
    window.NORMVM_HASH_HANDLERS.cliff = (mode) => {
      cliffTab = ["bkgg", "erbstg", "waterfall"].includes(mode) ? mode : "bkgg";
      if (cliffTab === "bkgg") bkggGross = 2008;
      if (cliffTab === "erbstg") erbstgVal = 90000000;
      renderCliffSection();
      document.getElementById("cliffs")?.scrollIntoView({ behavior: "smooth" });
    };

    // =========================================================================
    // ARTICLE IV: DILEMMAS (LAB 1 INSOLVENCY & LAB 2 CORPORATE)
    // =========================================================================
    let dilTab = "insolvency";
    const dilInsoPanel = document.getElementById("dilInsolvencyPanel");
    const dilCorpPanel = document.getElementById("dilCorporatePanel");
    document.querySelectorAll("[data-dil-tab]").forEach((b) => {
      b.addEventListener("click", () => {
        dilTab = b.getAttribute("data-dil-tab");
        document.querySelectorAll("[data-dil-tab]").forEach((x) => x.classList.toggle("active", x === b));
        if (dilInsoPanel) dilInsoPanel.hidden = dilTab !== "insolvency";
        if (dilCorpPanel) dilCorpPanel.hidden = dilTab !== "corporate";
      });
    });

    const holLookup = Object.fromEntries((D.holidays_2026 || []).map((h) => [h.state_code, h]));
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

    function gatherL1Input() {
      const st = l1State?.value || "DE-BY";
      const hInfo = holLookup[st] || { fronleichnam_mask_8d: 0 };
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
        holiday_mask: hInfo.fronleichnam_mask_8d || 0,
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

    function cornerLabelText(idx) {
      const b0 = Boolean(idx & 1), b1 = Boolean(idx & 2), b2 = Boolean(idx & 4), b3 = Boolean(idx & 8), b4 = Boolean(idx & 16);
      if (isDe()) {
        return `Welt #${idx + 1}/32 — Sorgfalt § 15b: ${b0 ? "erfüllt" : "offen"} · SV-Fälligkeit: ${b1 ? "bestritten" : "fällig"} · Verwalterzustimmung: ${b2 ? "erteilt" : "fehlt"} · § 266a(6) rechtzeitig: ${b3 ? "ja" : "nein"} · ZPO-Beweis: ${b4 ? "erbracht" : "non liquet"}`;
      }
      return `World #${idx + 1}/32 — § 15b Sorgfalt: ${b0 ? "met" : "contested"} · SV Due: ${b1 ? "disputed" : "due"} · Admin Consent: ${b2 ? "granted" : "absent"} · § 266a(6) Cure: ${b3 ? "timely" : "absent"} · ZPO Proof: ${b4 ? "proven" : "non liquet"}`;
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
      renderLab1();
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
            ? (plan.found ? `Antrag § 15a + Verwalter + § 266a(6) (${fmtEurLoc(plan.total_cost_cents)})` : "Verletzung nicht mehr heilbar")
            : (plan.found ? `§ 15a filing + admin consent + § 266a(6) cure (${fmtEurLoc(plan.total_cost_cents)})` : "UNSAT across remaining deadlines"),
        },
      ];

      let out = `<rect x="12" y="62" width="196" height="80" rx="4" fill="var(--bg-elev)" stroke="var(--rule-strong)" stroke-width="1.3" />`;
      out += `<text x="110" y="86" text-anchor="middle" fill="var(--ink)" font-size="11.5" font-weight="700" font-family="var(--mono)">${isDe() ? `Tag ${inp.days_since_insolvency} · Lücke ${esc(gapStr)}` : `Day ${inp.days_since_insolvency} · Gap ${esc(gapStr)}`}</text>`;
      out += `<text x="110" y="106" text-anchor="middle" fill="${past21 ? "var(--defect)" : "var(--open)"}" font-size="10.8" font-weight="600" font-family="var(--sans)">${isDe() ? (past21 ? "21-Tage-Frist überschritten" : "Innerhalb 21-Tage-Frist") : (past21 ? "Past 21d Filing Limit" : "Inside 21d Window")}</text>`;
      out += `<text x="110" y="126" text-anchor="middle" fill="var(--mute)" font-size="10.2" font-family="var(--sans)">${isDe() ? "Pfad wählen oder klicken →" : "Select or click path →"}</text>`;

      branches.forEach((br) => {
        const dPath = `M208,102 C300,102 312,${br.y} 392,${br.y}`;
        out += `<g class="fork-branch" data-fork-choice="${br.id}" style="cursor:pointer">`;
        out += `<path d="${dPath}" fill="none" stroke="${br.stroke}" stroke-width="${br.isActive ? 2.6 : 1.5}" opacity="${br.isActive ? 0.95 : 0.42}" class="${br.isActive ? "fork-flow" : ""}" />`;
        out += `<rect x="392" y="${br.by}" width="536" height="48" rx="4" fill="var(--bg-elev)" stroke="${br.stroke}" stroke-width="${br.isActive ? 2.0 : 1.0}" opacity="${br.isActive ? 1.0 : 0.72}" />`;
        out += `<text x="408" y="${br.by + 20}" text-anchor="start" fill="${br.isActive ? br.stroke : "var(--ink)"}" font-size="12" font-weight="700" font-family="var(--sans)">${esc(br.title)}</text>`;
        out += `<text x="408" y="${br.by + 37}" text-anchor="start" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(br.sub)}</text>`;
        out += `</g>`;
      });

      l1ForkSvg.innerHTML = out;
      l1ForkSvg.querySelectorAll("[data-fork-choice]").forEach((g) => {
        g.addEventListener("click", () => applyL1Choice(g.getAttribute("data-fork-choice")));
      });
    }

    function renderLab1() {
      const inp = gatherL1Input();
      const ev = evalDirectorInsolvency2026(inp);
      const plan = synthesizeSurvivalPlanC1(inp);
      const dEl = document.getElementById("l1DaysVal");
      const lEl = document.getElementById("l1LiqVal");
      if (dEl) dEl.textContent = `${inp.days_since_insolvency} ${isDe() ? "T." : "d"}`;
      if (lEl) lEl.textContent = fmtEurLoc(inp.liquid_assets_3w_cents);

      const effChoice = ev.universally_safe_all_32_corners ? "cure" : (l1Choice === "cure" ? "pay" : l1Choice);
      document.getElementById("l1PaySvBtn")?.classList.toggle("active", effChoice === "pay");
      document.getElementById("l1WithholdBtn")?.classList.toggle("active", effChoice === "withhold");
      document.getElementById("l1MakeSafeBtn")?.classList.toggle("active", effChoice === "cure");

      renderDilemmaForkSvg(inp, ev, plan);

      if (l1Metrics) {
        l1Metrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Liquiditätslücke (§ 17)" : "Liquidity Gap (§ 17)"}</div><div class="val ${ev.illiquid_17 ? "def" : "ver"}">${esc(fmtEurLoc(ev.liquidity_gap_cents))} (${esc(fmtBpsLoc(ev.liquidity_gap_bps))})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Frist § 193 BGB" : "BGB § 193 Deadline"}</div><div class="val">${fmtYmd(ev.shifted_deadline_ymd)} (+${ev.bgb193_shift_days}${isDe() ? " T." : "d"})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "§ 266a StGB Konflikt" : "StGB § 266a Double Bind"}</div><div class="val ${ev.sv_double_bind_possible ? "def" : "ver"}">${ev.double_bind_corners_count}/32</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Steuerschild (§ 15b(8))" : "Tax Shield (§ 15b(8))"}</div><div class="val ${ev.tax_shield_corners_count === 32n ? "ver" : "def"}">${ev.tax_shield_corners_count}/32</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Sichere Welten" : "Universally Safe Corners"}</div><div class="val ${ev.universally_safe_all_32_corners ? "ver" : "def"}">${ev.safe_corners_sv_count} / 32</div></div>`;
      }
      if (l1Corners) {
        l1Corners.innerHTML = ev.corners.map((c, idx) => `<div class="corner-cell ${c.safe ? "" : "fail"}" data-cidx="${idx}" title="${esc(cornerLabelText(idx))}"></div>`).join("");
        l1Corners.querySelectorAll("[data-cidx]").forEach((cell) => {
          cell.addEventListener("mouseenter", () => {
            if (l1CornerHint) l1CornerHint.textContent = cornerLabelText(Number(cell.getAttribute("data-cidx")));
          });
        });
      }
      if (l1CornerHint) {
        l1CornerHint.textContent = isDe()
          ? `Zeigen Sie auf eines der 32 Felder (${ev.safe_corners_sv_count}/32 grün = sicher, rot = Pflichtverletzung), um die 5 Beweislast-Dimensionen anzuzeigen.`
          : `Hover any of the 32 world cells (${ev.safe_corners_sv_count}/32 green = compliant, red = breach) to inspect its 5 contested judicial & evidentiary assumptions.`;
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
    }
    [l1Days, l1Liq].forEach((x) => x?.addEventListener("input", renderLab1));
    [l1State, l1Regime, l1Ep, l1Filed, l1Disc, l1Admin].forEach((x) => x?.addEventListener("change", renderLab1));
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
    const l2Gut = document.getElementById("l2Gutachten");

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

    function renderLab2() {
      const inp = gatherL2Input();
      const ev = evalCorporateDeal2026(inp);
      const rew = synthesizeClauseRewriteC2(inp);
      const yEl = document.getElementById("l2VoteYesVal");
      const cEl = document.getElementById("l2ConflictedVal");
      if (yEl) yEl.textContent = `${fmtInt(inp.vote_yes_bps)} bps`;
      if (cEl) cEl.textContent = `${fmtInt(inp.conflicted_shares_bps)} bps`;

      if (l2Metrics) {
        const extLbl = ev.external_power_valid ? (isDe() ? "WIRKSAM" : "VALID") : (isDe() ? "UNWIRKSAM" : "VOID");
        const intLbl = ev.internal_duty_forbidden ? (isDe() ? "VERLETZT" : "BREACH") : (isDe() ? "FREI" : "CLEAN");
        l2Metrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Außenwirkung (§ 37(2))" : "External Power"}</div><div class="val ${ev.external_power_valid ? "ver" : "def"}">${extLbl}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Innenpflicht" : "Internal Duty"}</div><div class="val ${ev.internal_duty_forbidden ? "def" : "ver"}">${intLbl}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Stimmquote (§ 47(4))" : "§ 47(4) Net Ratio"}</div><div class="val">${esc(fmtBpsLoc(ev.effective_vote_bps))}</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Sichere Welten" : "Safe Corners"}</div><div class="val ${ev.universally_safe_all_32_corners ? "ver" : "def"}">${ev.safe_corners_count} / 32</div></div>`;
      }
      if (l2Corners) l2Corners.innerHTML = ev.corners.map((c) => `<div class="corner-cell ${c.safe ? "" : "fail"}"></div>`).join("");
      if (l2Gut) {
        l2Gut.innerHTML = (ev.valid_yet_forbidden_trap
          ? `<span class="def-ink">${isDe() ? "Außenwirksam aber innenpflichtwidrig (§ 37 GmbHG)." : "Valid externally (§ 37(2)) yet forbidden internally (§ 43 GmbHG)."}</span> `
          : `<span class="ver-ink">${ev.safe_corners_count}/32 ${isDe() ? "Auslegungswelten geprüft." : "corners evaluated."}</span> `) +
          (rew.found ? `${isDe() ? "Geringste Abhilfekosten" : "Minimal cure cost"}: ${esc(fmtEurLoc(rew.total_cost_cents))}` : (isDe() ? "Unter aktuellen Annahmen nicht heilbar." : "UNSAT under current authority/form constraints."));
      }
    }
    [l2Vote, l2Conf].forEach((x) => x?.addEventListener("input", renderLab2));
    [l2Rep, l2Umwg, l2Reg, l2App, l2Deed, l2Side, l2Re, l2Ekg].forEach((x) => x?.addEventListener("change", renderLab2));
    document.getElementById("l2TrapAgencyBtn")?.addEventListener("click", () => { if (l2App) l2App.checked = false; if (l2Re) l2Re.checked = false; if (l2Rep) l2Rep.value = "0"; renderLab2(); });
    document.getElementById("l2TrapVoteBtn")?.addEventListener("click", () => { if (l2Umwg) l2Umwg.value = "1"; if (l2Vote) l2Vote.value = "7500"; if (l2Conf) l2Conf.value = "2000"; if (l2App) l2App.checked = true; renderLab2(); });
    document.getElementById("l2MakeSafeBtn")?.addEventListener("click", () => {
      const rew = synthesizeClauseRewriteC2(gatherL2Input());
      const m = Number(rew.action_mask);
      if (m & 1 && l2Deed) l2Deed.checked = true;
      if (m & 2 && l2App) l2App.checked = true;
      if (m & 4 && l2Side) l2Side.checked = false;
      renderLab2();
    });

    // =========================================================================
    // ARTICLE V: ERAS, GRUNDGESETZ RING, DEPENDENCY JENGA, LOLLIPOP READABILITY
    // =========================================================================
    let eraMetric = "statutes";
    let selEraId = "merkel";
    const eraSvg = document.getElementById("eraChartSvg");
    const eraDetail = document.getElementById("eraDetail");

    function renderEraChart() {
      if (!eraSvg || !F.era_scorecard) return;
      const rows = F.era_scorecard;
      const key = eraMetric === "norms" ? "active_norms" : (eraMetric === "words" ? "words" : "statutes");
      const maxVal = Math.max(1, ...rows.map((r) => r[key]));
      const W = 960, padL = 215, padR = 175, rowH = 32, topY = 24;
      const plotW = W - padL - padR;
      let svg = `<text x="${W - 16}" y="15" text-anchor="end" fill="var(--caution)" font-size="11" font-weight="600" font-family="var(--mono)">${isDe() ? "Verordnungsanteil: 21,2\u00A0% (Vor 1949) → 59,7\u00A0% (Merkel)" : "Decree share: 21.2% (Pre-1949) → 59.7% (Merkel)"}</text>`;
      rows.forEach((r, idx) => {
        const y = topY + idx * rowH;
        const totW = Math.max(4, (r[key] / maxVal) * plotW);
        const gFrac = (r.gesetze || 0) / Math.max(1, r.statutes);
        const wG = totW * gFrac;
        const wV = totW - wG;
        const isSel = r.id === selEraId;
        svg += `<g class="era-row" data-era-id="${esc(r.id)}" style="cursor:pointer">`;
        svg += `<text x="${padL - 12}" y="${y + 16}" text-anchor="end" fill="${isSel ? "var(--ink)" : "var(--mute)"}" font-weight="${isSel ? "700" : "500"}" font-size="12" font-family="var(--sans)">${esc(r.label)}</text>`;
        svg += `<rect x="${padL}" y="${y + 4}" width="${wG.toFixed(1)}" height="16" fill="var(--open)" opacity="0.88" />`;
        svg += `<rect x="${(padL + wG).toFixed(1)}" y="${y + 4}" width="${wV.toFixed(1)}" height="16" fill="var(--caution)" opacity="0.82" />`;
        const lblVal = eraMetric === "words"
          ? (isDe() ? `${(r.words / 1e6).toFixed(1).replace(".", ",")} Mio.` : `${(r.words / 1e6).toFixed(1)}M`)
          : fmtInt(r[key]);
        svg += `<text x="${(padL + totW + 8).toFixed(1)}" y="${y + 16}" fill="var(--ink-2)" font-size="11.5" font-family="var(--mono)">${lblVal} (${fmtPct(r.verordnung_pct, 1)} VO)</text>`;
        svg += `</g>`;
      });
      // Legend bottom cleanly placed inside viewBox
      svg += `<rect x="${padL}" y="290" width="11" height="10" fill="var(--open)" opacity="0.88" />`;
      svg += `<text x="${padL + 16}" y="299" fill="var(--mute)" font-size="11" font-family="var(--sans)">Gesetze</text>`;
      svg += `<rect x="${padL + 110}" y="290" width="11" height="10" fill="var(--caution)" opacity="0.82" />`;
      svg += `<text x="${padL + 126}" y="299" fill="var(--mute)" font-size="11" font-family="var(--sans)">${isDe() ? "Rechtsverordnungen" : "Rechtsverordnungen (Executive Decrees)"}</text>`;
      eraSvg.innerHTML = svg;
      eraSvg.querySelectorAll("[data-era-id]").forEach((g) => {
        g.addEventListener("click", () => { selEraId = g.getAttribute("data-era-id"); renderEraChart(); });
      });
      const sel = rows.find((r) => r.id === selEraId) || rows[0];
      if (eraDetail && sel) {
        const normLbl = isDe() ? "Normen" : "norms";
        const wordLbl = isDe() ? "Wörter" : "words";
        const t5 = (sel.top5 || []).map((t) => `<li class="mono" style="font-size:0.79rem"><strong>${esc(t.jurabk)}</strong> (${t.year}) — ${fmtInt(t.norms)} ${normLbl} · ${fmtInt(t.words)} ${wordLbl}</li>`).join("");
        eraDetail.innerHTML = `<strong>${esc(sel.label)}</strong><br><span class="mute">${fmtInt(sel.gesetze)} Gesetze · ${fmtInt(sel.verordnungen)} Verordnungen (${fmtPct(sel.verordnung_pct, 1)} VO)</span><ul style="margin:8px 0 0 0;padding-left:18px">${t5}</ul>`;
      }
    }
    document.querySelectorAll("[data-era-metric]").forEach((b) => {
      b.addEventListener("click", () => {
        eraMetric = b.getAttribute("data-era-metric");
        document.querySelectorAll("[data-era-metric]").forEach((x) => x.classList.toggle("active", x === b));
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

    updateGgPlayBtn = () => {
      if (!ggPlayBtn) return;
      if (ggPlayTimer) {
        ggPlayBtn.textContent = isDe() ? "⏸ Pause" : "⏸ Pause";
        ggPlayBtn.classList.add("active");
      } else {
        ggPlayBtn.textContent = isDe() ? "▶ 1949–2026 abspielen" : "▶ Play 1949–2026";
        ggPlayBtn.classList.remove("active");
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

    function renderGgRing() {
      const ring = F.grundgesetz_ring;
      if (!ggSvg || !ring) return;
      const arts = ring.articles || [];
      const N = arts.length || 201;
      const cx = 240, cy = 236, rIn = 78, rOutMax = 148, rArc = 158;
      let untouched = 0, amended = 0;
      let arcs = "";
      let spokes = "";
      let hits = "";
      let leaders = "";

      // Subtle outer constitutional chapter brackets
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

      arts.forEach((a, i) => {
        const ang = -Math.PI / 2 + (i / N) * 2 * Math.PI;
        const modBy = a.mod_years && a.mod_years.some((y) => y <= ggYear);
        const modExact = ggPlayTimer && ((a.mod_years && a.mod_years.includes(ggYear)) || a.first_mod_year === ggYear);
        const touched = !a.untouched && (a.first_mod_year ? a.first_mod_year <= ggYear : (ggYear >= 1990 && a.rev_count > 0));
        if (touched || modBy) amended++; else untouched++;
        const len = rIn + 28 + Math.min(40, (a.rev_count || 0) * 6);
        const x1 = cx + Math.cos(ang) * rIn, y1 = cy + Math.sin(ang) * rIn;
        const x2 = cx + Math.cos(ang) * len, y2 = cy + Math.sin(ang) * len;
        const stroke = modExact ? "var(--caution)" : (a.eternity ? "var(--verified)" : (touched || modBy ? "var(--open)" : "var(--abstain)"));
        const sw = a.code === ggSel ? 3.4 : (modExact ? 2.8 : (a.eternity ? 2.4 : 1.35));
        spokes += `<line x1="${x1.toFixed(1)}" y1="${y1.toFixed(1)}" x2="${x2.toFixed(1)}" y2="${y2.toFixed(1)}" stroke="${stroke}" stroke-width="${sw}" opacity="${a.eternity || a.code === ggSel || modExact ? 1 : 0.82}" />`;
        const hx2 = cx + Math.cos(ang) * (rOutMax + 6), hy2 = cy + Math.sin(ang) * (rOutMax + 6);
        hits += `<line x1="${x1.toFixed(1)}" y1="${y1.toFixed(1)}" x2="${hx2.toFixed(1)}" y2="${hy2.toFixed(1)}" stroke="transparent" stroke-width="6" data-gg="${esc(a.code)}" style="cursor:pointer" />`;

        if (a.code === "1" || a.code === "20" || a.code === "79" || a.code === "146") {
          let lx = cx + Math.cos(ang) * (rArc + 18);
          let ly = cy + Math.sin(ang) * (rArc + 18);
          let anc = "middle";
          if (a.code === "1") { lx = 278; ly = 34; anc = "start"; }
          else if (a.code === "146") { lx = 202; ly = 34; anc = "end"; }
          else if (a.code === "20") { lx += 10; anc = "start"; }
          else if (a.code === "79") {
            lx = cx + Math.cos(ang) * (rArc + 18) - 8;
            ly = Math.min(432, cy + Math.sin(ang) * (rArc + 18) + 6);
            anc = "end";
          }
          const txEdge = anc === "start" ? lx - 4 : (anc === "end" ? lx + 4 : lx);
          const tyEdge = ly - 3;
          leaders += `<line x1="${x2.toFixed(1)}" y1="${y2.toFixed(1)}" x2="${txEdge.toFixed(1)}" y2="${tyEdge.toFixed(1)}" stroke="${a.eternity ? "var(--verified)" : "var(--rule-strong)"}" stroke-width="1" />`;
          leaders += `<text x="${lx.toFixed(1)}" y="${ly.toFixed(1)}" text-anchor="${anc}" fill="${a.eternity ? "var(--verified)" : "var(--ink-2)"}" font-size="10.5" font-weight="700" font-family="var(--mono)">${esc(a.art)}</text>`;
        }
      });
      const selArt = arts.find((x) => x.code === ggSel) || arts[0];
      const secShort = selArt ? String(selArt.section || "").slice(0, 26) : "";
      const center = `<circle cx="${cx}" cy="${cy}" r="${rIn - 8}" fill="none" stroke="var(--verified)" stroke-width="1.6" stroke-dasharray="4,3" />` +
        `<circle cx="${cx}" cy="${cy}" r="${rIn}" fill="var(--bg-elev)" stroke="var(--rule)" />` +
        `<text x="${cx}" y="${cy - 22}" text-anchor="middle" fill="var(--verified)" font-size="9.8" font-weight="700" font-family="var(--mono)">ART. 79 ABS. 3 GG</text>` +
        `<text x="${cx}" y="${cy + 5}" text-anchor="middle" fill="var(--ink)" font-size="21" font-weight="700" font-family="var(--serif)">${untouched} / ${N}</text>` +
        `<text x="${cx}" y="${cy + 24}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-family="var(--sans)">${isDe() ? "Unverändert" : "Untouched"} (${ggYear})</text>` +
        `<text x="${cx}" y="${cy + 40}" text-anchor="middle" fill="var(--open)" font-size="9.5" font-weight="600" font-family="var(--mono)">${esc(selArt ? selArt.art : "Art 1")}: ${esc(secShort)}</text>`;

      let legend = `<line x1="20" y1="444" x2="460" y2="444" stroke="var(--rule)" stroke-width="1" />`;
      const lgItems = isDe()
        ? [[22, "var(--verified)", "Ewigkeitsklausel (79 III)"], [204, "var(--open)", "Geändert (1949–2026)"], [366, "var(--abstain)", "Unverändert"]]
        : [[22, "var(--verified)", "Eternity Clause (Art. 79 III)"], [224, "var(--open)", "Amended (1949–2026)"], [374, "var(--abstain)", "Unchanged"]];
      lgItems.forEach(([lx, col, lbl]) => {
        legend += `<rect x="${lx}" y="456" width="9" height="9" fill="${col}" />`;
        legend += `<text x="${lx + 13}" y="464" fill="var(--mute)" font-size="10" font-family="var(--sans)">${esc(lbl)}</text>`;
      });
      legend += `<text x="${cx}" y="486" text-anchor="middle" fill="var(--mute)" font-size="10" font-family="var(--mono)">${isDe() ? "Strichlänge = Änderungshäufigkeit je Vorschrift" : "Spoke height = revision count per constitutional provision"}</text>`;

      ggSvg.innerHTML = center + arcs + spokes + leaders + hits + legend;
      ggSvg.querySelectorAll("[data-gg]").forEach((el) => {
        el.addEventListener("click", () => { ggSel = el.getAttribute("data-gg"); renderGgRing(); });
      });
      if (ggYearLbl) ggYearLbl.textContent = String(ggYear);
      if (ggSlider) ggSlider.value = String(ggYear);
      if (ggMiles) {
        ggMiles.querySelectorAll("[data-ggy]").forEach((b) => b.classList.toggle("active", Number(b.getAttribute("data-ggy")) === ggYear));
      }
      if (ggMBox && ring.milestones) {
        const ms = [...ring.milestones].reverse().find((m) => m.year <= ggYear) || ring.milestones[0];
        const dePair = isDe() ? GG_MILESTONE_DE[ms.year] : null;
        const mLbl = dePair ? dePair[0] : ms.label;
        const mNote = dePair ? dePair[1] : ms.note;
        ggMBox.innerHTML = `<strong>${ms.year} · ${esc(mLbl)}</strong><br><span class="mute">${esc(mNote)}</span>`;
      }
      if (selArt && ggDetail) {
        const cleanBody = String(selArt.excerpt || "").replace(/([.!?:;])\((\d+)\)/g, "$1 ($2)");
        const trail = cleanBody.length >= 990 ? "…" : "";
        ggDetail.innerHTML = `<strong>${esc(selArt.art)} GG</strong> (${esc(selArt.section)}) · <span class="mono">${selArt.words} ${isDe() ? "Wörter" : "words"}</span><blockquote class="statute-quote">${esc(cleanBody)}${trail}</blockquote>`;
      }
      updateGgPlayBtn();
    }
    if (ggMiles && F.grundgesetz_ring?.milestones) {
      ggMiles.innerHTML = F.grundgesetz_ring.milestones.map((m) => `<button type="button" class="ed-btn ${m.year === 2025 ? "active" : ""}" data-ggy="${m.year}">${m.year}</button>`).join("");
      ggMiles.querySelectorAll("[data-ggy]").forEach((b) => {
        b.addEventListener("click", () => { stopGgPlay(); ggYear = Number(b.getAttribute("data-ggy")); renderGgRing(); });
      });
    }
    ggSlider?.addEventListener("input", (e) => { stopGgPlay(); ggYear = Number(e.target.value); renderGgRing(); });
    ggPlayBtn?.addEventListener("click", () => {
      if (ggPlayTimer) { stopGgPlay(); renderGgRing(); return; }
      if (prefersReduced()) {
        const ys = (F.grundgesetz_ring?.milestones || []).map((m) => m.year).concat([2026]);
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

    // Fig 10: 2.5D Isometric Architectural Legal Jenga Tower (54 Core Stones + 6,153-Law Constellation)
    const jengaCanvas = document.getElementById("jengaCanvas");
    const jengaPresets = document.getElementById("jengaPresets");
    const jengaSearch = document.getElementById("jengaSearch");
    const jengaResetBtn = document.getElementById("jengaResetBtn");
    const jengaLegendLine = document.getElementById("jengaLegendLine");
    const jengaMetrics = document.getElementById("jengaMetrics");
    const jengaCallersLbl = document.getElementById("jengaCallersLbl");
    const jengaTopCallers = document.getElementById("jengaTopCallers");
    const revAdj = {};
    (F.compact_6153?.edges || []).forEach(([src, tgt]) => {
      if (!revAdj[tgt]) revAdj[tgt] = [];
      revAdj[tgt].push(src);
    });
    let jengaSelIdx = fullStatRows.findIndex((r) => r.slug === "bgb");
    if (jengaSelIdx < 0) jengaSelIdx = 0;

    // Precompute descending in-degree index list for 54-stone architectural tower
    const inDegRanked = fullStatRows
      .map((r, i) => ({ i, in_deg: r.in_deg || 0, active_norms: r.active_norms || 0 }))
      .sort((a, b) => b.in_deg - a.in_deg || b.active_norms - a.active_norms)
      .map((x) => x.i);

    let jengaAnimT = 1.0;
    let jengaIsIntact = false;
    let jengaAnimRaf = 0;
    let jengaHoverSlot = -1;
    let jengaHitPolys = [];
    let jengaLastBlast = { h1: new Set(), h2: new Set() };

    function computeBlast(rootIdx) {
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

    function buildTowerSlots(targetIdx) {
      const top54 = inDegRanked.slice(0, 54);
      if (!top54.includes(targetIdx)) {
        const targetDeg = fullStatRows[targetIdx]?.in_deg || 0;
        let insertPos = top54.findIndex((idx) => (fullStatRows[idx]?.in_deg || 0) <= targetDeg);
        if (insertPos < 0) insertPos = 53;
        top54[insertPos] = targetIdx;
      }
      // Within tier 0 put rank 0 (BGB) in exposed front lane 2 for crisp visual clarity
      if (top54.length >= 3) {
        const b0 = top54[0], b2 = top54[2];
        top54[0] = b2;
        top54[2] = b0;
      }
      return top54;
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

    function drawJengaCanvas(h1, h2) {
      if (!jengaCanvas) return;
      jengaLastBlast = { h1, h2 };
      const rect = jengaCanvas.getBoundingClientRect();
      const cssW = Math.max(320, Math.round(rect.width || 1000));
      const isNarrow = cssW < 700;
      const cssH = isNarrow ? 580 : 440;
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
      const cBase = getCssVar("--bg-inset");

      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, cssW, cssH);

      const towerW = isNarrow ? cssW : Math.round(cssW * 0.56);
      const panelX = isNarrow ? 16 : towerW + 18;
      const panelY = isNarrow ? 356 : 22;
      const panelW = isNarrow ? cssW - 32 : cssW - panelX - 16;
      const panelH = isNarrow ? 210 : cssH - 44;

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
        ctx.moveTo(16, 344);
        ctx.lineTo(cssW - 16, 344);
        ctx.stroke();
      }

      // Tower isometric projection constants (carefully bounded inside canvas margins)
      const cx = isNarrow ? cssW * 0.47 : towerW * 0.45;
      const U = isNarrow ? Math.min(31, (cssW - 56) / 8.8) : Math.min(35, (towerW - 80) / 8.6);
      const tierH = isNarrow ? 10.6 : 12.8;
      const baseY = isNarrow ? 248 : 326;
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

      const towerSlots = buildTowerSlots(jengaSelIdx);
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

      // Build physics state per stone and sort strictly back-to-front per tier
      const blocks = [];
      for (let slot = 0; slot < towerSlots.length; slot++) {
        const statIdx = towerSlots[slot];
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

        const isPulled = !jengaIsIntact && statIdx === jengaSelIdx;
        const isH1 = !jengaIsIntact && h1.has(statIdx);
        const isH2 = !jengaIsIntact && h2.has(statIdx);
        const isHov = jengaHoverSlot === slot;

        let du = 0, dv = 0, dz = 0, tiltRad = 0;
        if (isPulled) {
          const slide = 2.22 * pPull;
          if (alongU) du += slide; else dv += slide;
          dz += 0.14 * Math.sin(Math.min(1, tGlobal * 2.2) * Math.PI);
        } else if (isH1) {
          const delay = 0.12 + (tier / 18) * 0.28;
          const q = easeOutBack(Math.max(0, Math.min(1, (tGlobal - delay) / 0.56)));
          const dir = lane === 0 ? -1 : 1;
          tiltRad = dir * (0.09 + (tier % 3) * 0.045) * q;
          if (alongU) dv += dir * 0.22 * q; else du += dir * 0.22 * q;
          dz -= 0.06 * q;
        } else if (isH2) {
          const delay = 0.24 + (tier / 18) * 0.32;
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

        blocks.push({
          slot, statIdx, tier, lane, alongU, isPulled, isH1, isH2, isHov,
          depthKey: tier * 100 + uc + vc + (isPulled ? 12 : 0),
          topPoly: [p001, p101, p111, p011],
          rightPoly: [p101, p111, p110, p100],
          leftPoly: [p011, p111, p110, p010],
          u0, u1, v0, v1, z0, z1,
          center2d: proj(uc + du, vc + dv, zc + dz),
          jurabk: fullStatRows[statIdx]?.jurabk || "",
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

        // Print concise statute code strictly upright on wide front long faces
        if (b.isPulled || b.isHov || (b.lane === 2 && b.tier % 2 === 0) || b.tier === 17) {
          const longFace = b.alongU ? b.leftPoly : b.rightPoly;
          const mx = (longFace[0].x + longFace[2].x) * 0.5;
          const my = (longFace[0].y + longFace[2].y) * 0.5;
          const dx = longFace[1].x - longFace[0].x, dy = longFace[1].y - longFace[0].y;
          const segLen = Math.hypot(dx, dy);
          let ang = Math.atan2(dy, dx);
          if (ang > Math.PI / 2) ang -= Math.PI;
          else if (ang < -Math.PI / 2) ang += Math.PI;
          ctx.save();
          ctx.font = b.isPulled ? "700 10px ui-monospace, monospace" : "600 8.5px ui-monospace, monospace";
          const lbl = b.jurabk.slice(0, 7);
          const lblW = ctx.measureText(lbl).width;
          if (segLen > 24 && lblW <= segLen - 14) {
            ctx.translate(mx, my);
            ctx.rotate(ang);
            ctx.fillStyle = b.isPulled ? pal.pulledText : ((b.isH1 || b.isH2) ? pal.faceText : pal.stoneText);
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";
            ctx.fillText(lbl, 0, 0.5);
          }
          ctx.restore();
        }

        // Combined screen polygon for pointer hit-testing
        jengaHitPolys.unshift({
          slot: b.slot,
          statIdx: b.statIdx,
          polys: [b.topPoly, b.rightPoly, b.leftPoly],
        });
      });

      // Draw upward curved dependency arcs from hovered stone to visible 1st-order dependent blocks above
      if (jengaHoverSlot >= 0) {
        const hb = blocks.find((b) => b.slot === jengaHoverSlot);
        if (hb) {
          const h1Hov = new Set(revAdj[hb.statIdx] || []);
          const deps = blocks.filter((b) => h1Hov.has(b.statIdx) && b.tier > hb.tier).slice(0, 7);
          ctx.save();
          ctx.strokeStyle = cDef;
          ctx.lineWidth = 1.4;
          ctx.globalAlpha = 0.72;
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

      // Architectural callout pill next to pulled stone
      const pulledB = blocks.find((b) => b.isPulled);
      if (pulledB && pPull > 0.15) {
        const px = Math.min(towerW - 115, Math.max(12, pulledB.center2d.x + 28));
        const py = Math.min(isNarrow ? 326 : cssH - 22, pulledB.center2d.y + 18);
        const tag = `${isDe() ? "GEZOGEN" : "PULLED"}: ${pulledB.jurabk}`;
        ctx.font = "700 10.5px ui-monospace, monospace";
        const tw = ctx.measureText(tag).width + 14;
        ctx.fillStyle = isDark ? "#EAE5DB" : "#1C1B18";
        ctx.fillRect(px, py - 11, tw, 20);
        ctx.fillStyle = isDark ? "#161513" : "#FAF8F3";
        ctx.fillText(tag, px + 7, py + 2.5);
      }

      // Hover tooltip near upper-left corner of tower stage
      if (jengaHoverSlot >= 0) {
        const hb = blocks.find((b) => b.slot === jengaHoverSlot);
        const hr = hb ? fullStatRows[hb.statIdx] : null;
        if (hr) {
          const tip = isDe()
            ? `${hr.jurabk} · ${fmtInt(hr.in_deg)} Aufrufer · Klicken zum Ziehen`
            : `${hr.jurabk} · ${fmtInt(hr.in_deg)} direct callers · Click to pull`;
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

      // Right Panel: Impact Summary + Animated Proportion Bars + 6,153-Law Ripple Constellation
      const row = fullStatRows[jengaSelIdx] || fullStatRows[0];
      const totalLaws = fullStatRows.length || 6153;
      const totAffected = h1.size + h2.size;
      const intactCnt = Math.max(0, totalLaws - 1 - totAffected);
      const fracAnim = jengaIsIntact ? 0 : easeOutCubic(jengaAnimT);

      ctx.font = "700 10px ui-monospace, monospace";
      ctx.fillStyle = cMute;
      ctx.fillText(
        jengaIsIntact
          ? (isDe() ? "TURM INTAKT · STEIN ANKLICKEN" : "TOWER INTACT · CLICK ANY BLOCK TO PULL")
          : (isDe() ? "EINSTURZ-WIRKUNG (ALLE 6.153 GESETZE)" : "COLLAPSE RIPPLE ACROSS 6,153 LAWS"),
        panelX, panelY + 8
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
        const bw = Math.max(2, (br.cnt / totalLaws) * panelW * (jengaIsIntact && br.col !== cMute ? 0 : (br.col === cMute && jengaIsIntact ? 1 : fracAnim)));
        ctx.fillStyle = br.col;
        ctx.fillRect(panelX, by + 16, bw, 8);
        by += 34;
      });

      // Micro-constellation covering every single one of the 6,153 federal statutes
      const gTop = by + 10;
      const gH = Math.max(48, panelY + panelH - gTop - 16);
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

    function selectJengaStatute(slugOrQuery, shouldAnimate = false) {
      const q = String(slugOrQuery || "").trim().toLowerCase();
      let idx = fullStatRows.findIndex((r) => r.slug === q || r.jurabk.toLowerCase() === q);
      if (idx < 0 && q) idx = fullStatRows.findIndex((r) => r.jurabk.toLowerCase().includes(q) || r.slug.includes(q));
      if (idx < 0) return;
      jengaSelIdx = idx;
      jengaIsIntact = false;
      const row = fullStatRows[idx];
      const { h1, h2 } = computeBlast(idx);
      const totalBroken = h1.size + h2.size;
      const pctNum = (100 * totalBroken) / Math.max(1, fullStatRows.length);
      const pct = fmtPct(pctNum, 1);
      let normsImpacted = row.active_norms;
      h1.forEach((i) => { normsImpacted += fullStatRows[i].active_norms; });
      h2.forEach((i) => { normsImpacted += fullStatRows[i].active_norms; });

      jengaLastBlast = { h1, h2 };
      drawJengaFn = () => drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
      if (shouldAnimate && !prefersReduced()) {
        jengaAnimT = 0.05;
        animateJenga(false);
      } else {
        jengaAnimT = 1.0;
        drawJengaCanvas(h1, h2);
      }

      if (jengaLegendLine) {
        jengaLegendLine.textContent = isDe()
          ? `${row.jurabk}: ${fmtInt(h1.size)} direkte Aufrufer (rot) · ${fmtInt(h2.size)} transitive Kaskade (ocker) · ${fmtInt(totalBroken)} gesamt (${pct}) · Klicken Sie direkt auf einen Stein im Turm.`
          : `${row.jurabk}: ${fmtInt(h1.size)} direct callers (oxblood) · ${fmtInt(h2.size)} transitive cascade (ochre) · ${fmtInt(totalBroken)} total (${pct}) · Click any stone directly in the tower to pull it.`;
      }
      if (jengaPresets) {
        const picks = ["bgb", "gg", "ao_1977", "zpo", "stgb", "hgb", "inso"];
        jengaPresets.innerHTML = picks.map((sl) => {
          const r2 = fullStatRows.find((x) => x.slug === sl);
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
    }
    if (jengaCanvas) {
      jengaCanvas.addEventListener("mousemove", (e) => {
        const rect = jengaCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left, my = e.clientY - rect.top;
        const hit = jengaHitPolys.find((hp) => hp.polys.some((pl) => pointInPoly(mx, my, pl)));
        const nextSlot = hit ? hit.slot : -1;
        if (nextSlot !== jengaHoverSlot) {
          jengaHoverSlot = nextSlot;
          drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2);
        }
      });
      jengaCanvas.addEventListener("mouseleave", () => {
        if (jengaHoverSlot !== -1) { jengaHoverSlot = -1; drawJengaCanvas(jengaLastBlast.h1, jengaLastBlast.h2); }
      });
      jengaCanvas.addEventListener("click", (e) => {
        const rect = jengaCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left, my = e.clientY - rect.top;
        const hit = jengaHitPolys.find((hp) => hp.polys.some((pl) => pointInPoly(mx, my, pl)));
        if (hit && fullStatRows[hit.statIdx]) {
          selectJengaStatute(fullStatRows[hit.statIdx].slug, true);
        }
      });
    }
    jengaResetBtn?.addEventListener("click", () => animateJenga(true));
    jengaSearch?.addEventListener("keydown", (e) => { if (e.key === "Enter") selectJengaStatute(jengaSearch.value, true); });
    window.NORMVM_HASH_HANDLERS.repeal = (slug) => { selectJengaStatute(slug, true); document.getElementById("corpus")?.scrollIntoView({ behavior: "smooth" }); };

    // Fig 11: Ranked Horizontal Lollipop Readability + DNA + Defs + 16 States + Vocabulary
    let corpTab = "read";
    let selReadSlug = "hgb";
    function switchCorpTab(t) {
      corpTab = t;
      document.querySelectorAll("[data-corp-tab]").forEach((b) => b.classList.toggle("active", b.getAttribute("data-corp-tab") === t));
      ["read", "dna", "defs", "states", "vocab"].forEach((k) => {
        const panel = document.getElementById("corpPanel" + k.charAt(0).toUpperCase() + k.slice(1));
        if (panel) panel.hidden = k !== t;
      });
    }
    document.querySelectorAll("[data-corp-tab]").forEach((b) => b.addEventListener("click", () => switchCorpTab(b.getAttribute("data-corp-tab"))));

    const readSvg = document.getElementById("readabilitySvg");
    const readDetail = document.getElementById("readabilityDetail");
    function renderReadabilityLollipop() {
      if (!readSvg || !F.dna_barcodes) return;
      const codes = ["gg", "bgb", "stgb", "hgb", "inso", "ao_1977", "estg", "sgb_2"];
      const items = codes.map((c) => ({ slug: c, ...F.dna_barcodes[c] })).filter((x) => x.jurabk).sort((a, b) => a.wstf - b.wstf);
      const W = 920, padL = 140, padR = 175, rowH = 27.5, topY = 38;
      const plotW = W - padL - padR;
      const xMin = 8, xMax = 15;
      const xOf = (w) => padL + ((w - xMin) / (xMax - xMin)) * plotW;

      let svg = "";
      // Subtle readability complexity zones cleanly separated from ticks & median
      const zBot = topY + items.length * rowH - 2;
      svg += `<rect x="${xOf(8).toFixed(1)}" y="${topY - 6}" width="${(xOf(10) - xOf(8)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--verified)" opacity="0.045" />`;
      svg += `<rect x="${xOf(10).toFixed(1)}" y="${topY - 6}" width="${(xOf(12) - xOf(10)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--open)" opacity="0.035" />`;
      svg += `<rect x="${xOf(12).toFixed(1)}" y="${topY - 6}" width="${(xOf(15) - xOf(12)).toFixed(1)}" height="${(zBot - topY + 6).toFixed(1)}" fill="var(--defect)" opacity="0.045" />`;
      svg += `<text x="${xOf(9).toFixed(1)}" y="26" text-anchor="middle" fill="var(--verified)" font-size="10" font-weight="600" font-family="var(--mono)">${isDe() ? "Verständlich (8–10)" : "Plain Prose (8–10)"}</text>`;
      svg += `<text x="${xOf(13.6).toFixed(1)}" y="26" text-anchor="middle" fill="var(--defect)" font-size="10" font-weight="600" font-family="var(--mono)">${isDe() ? "Hochkomplex (12–15)" : "Complex Tax/Comm (12–15)"}</text>`;

      [8, 10, 12, 14].forEach((tick) => {
        const tx = xOf(tick).toFixed(1);
        svg += `<line x1="${tx}" y1="${topY - 6}" x2="${tx}" y2="${zBot}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
        svg += `<text x="${tx}" y="276" text-anchor="middle" fill="var(--mute)" font-size="11" font-family="var(--mono)">WSTF ${tick}</text>`;
      });
      const mx = xOf(11.4).toFixed(1);
      svg += `<line x1="${mx}" y1="${topY - 10}" x2="${mx}" y2="${zBot}" stroke="var(--caution)" stroke-dasharray="4,2" />`;
      svg += `<text x="${mx}" y="13" text-anchor="middle" fill="var(--caution)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Korpus-Median (11,4)" : "Corpus Median (11.4)"}</text>`;

      items.forEach((it, idx) => {
        const y = topY + idx * rowH + 10;
        const cx = xOf(it.wstf).toFixed(1);
        const col = it.wstf >= 13 ? "var(--defect)" : (it.wstf >= 12 ? "var(--caution)" : "var(--verified)");
        const isSel = it.slug === selReadSlug;
        svg += `<g class="lol-row" data-lol-slug="${esc(it.slug)}" style="cursor:pointer">`;
        svg += `<text x="${padL - 12}" y="${y + 4}" text-anchor="end" fill="${isSel ? "var(--ink)" : "var(--ink-2)"}" font-size="12.5" font-weight="${isSel ? "700" : "600"}" font-family="var(--sans)">${esc(it.jurabk)} (${it.year})</text>`;
        svg += `<line x1="${padL}" y1="${y}" x2="${cx}" y2="${y}" stroke="${col}" stroke-width="${isSel ? 2.8 : 2}" />`;
        if (isSel) svg += `<circle cx="${cx}" cy="${y}" r="9.5" fill="none" stroke="${col}" stroke-width="1.3" opacity="0.55" />`;
        svg += `<circle cx="${cx}" cy="${y}" r="${isSel ? 6.5 : 5}" fill="${col}" />`;
        svg += `<text x="${Number(cx) + 12}" y="${y + 4}" text-anchor="start" fill="var(--ink-2)" font-size="11.5" font-weight="${isSel ? "700" : "400"}" font-family="var(--mono)">${it.wstf} · ${fmtInt(it.norm_count)} ${isDe() ? "Normen" : "norms"}</text>`;
        svg += `</g>`;
      });
      readSvg.innerHTML = svg;
      readSvg.querySelectorAll("[data-lol-slug]").forEach((g) => {
        g.addEventListener("click", () => { selReadSlug = g.getAttribute("data-lol-slug"); renderReadabilityLollipop(); });
      });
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
      if (!el || !F.dna_barcodes) return;
      el.innerHTML = Object.entries(F.dna_barcodes).map(([slug, d]) => {
        const segs = (d.bars || []).map((b, bi) => {
          const sc = b[1];
          const col = sc >= 55 ? "var(--defect)" : (sc >= 38 ? "var(--caution)" : (sc >= 24 ? "var(--open)" : "var(--verified)"));
          return `<div class="dna-seg" data-dslug="${esc(slug)}" data-didx="${bi}" style="background:${col};opacity:${sc >= 38 ? 0.92 : 0.72}"></div>`;
        }).join("");
        return `<div class="dna-row"><div><strong>${esc(d.jurabk)}</strong> <span class="mono mute">${d.year}</span></div><div class="dna-strip">${segs}</div><div class="mono mute" style="text-align:right;font-size:0.78rem">avg ${d.avg_score}</div></div>`;
      }).join("");
      if (insp) insp.textContent = isDe() ? "Bewegen Sie den Mauszeiger über ein Segment für den genauen Paragraphen." : "Hover or click any segment to inspect the specific statutory clause.";
      el.querySelectorAll(".dna-seg").forEach((s) => {
        s.addEventListener("mouseenter", () => {
          const b = F.dna_barcodes[s.getAttribute("data-dslug")]?.bars?.[Number(s.getAttribute("data-didx"))];
          if (b && insp) insp.innerHTML = `<strong>${esc(b[0])}</strong> — Score ${b[1]} · ${b[2]} words · ${b[3]} Absätze · ${b[4]} citations<br><span class="mute">${esc(b[5])}</span>`;
        });
      });
      if (hardBox && F.hardest_sentence) {
        const hs = F.hardest_sentence;
        hardBox.innerHTML = `<strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${hs.words} words):</strong><blockquote class="statute-quote">${esc(hs.text)}</blockquote>`;
      }
    }

    let selDef = "Unternehmer";
    function renderDefsPanel() {
      const tabsEl = document.getElementById("defTabs");
      const gridEl = document.getElementById("defCardsGrid");
      if (!tabsEl || !gridEl || !F.legal_definitions) return;
      const keys = Object.keys(F.legal_definitions);
      tabsEl.innerHTML = keys.map((k) => `<button type="button" class="tab-btn ${k === selDef ? "active" : ""}" data-def="${esc(k)}">${esc(k)} (${F.legal_definitions[k].length})</button>`).join("");
      tabsEl.querySelectorAll("[data-def]").forEach((b) => b.addEventListener("click", () => { selDef = b.getAttribute("data-def"); renderDefsPanel(); }));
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
      if (!grid || !F.laender_matrix) return;
      document.querySelectorAll("[data-laender-mode]").forEach((b) => b.classList.toggle("active", b.getAttribute("data-laender-mode") === laenderMode));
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
      if (!grid || !F.phrase_index) return;
      const q = (inp?.value || "").trim().toLowerCase();
      const keys = Object.keys(F.phrase_index).filter((k) => !q || k.toLowerCase().includes(q));
      if (!keys.includes(selPhrase) && keys.length) selPhrase = keys[0];
      grid.innerHTML = keys.map((k) => `<button type="button" class="phrase-tile ${k === selPhrase ? "active" : ""}" data-ph="${esc(k)}"><strong>${esc(k)}</strong><div class="mono mute" style="font-size:0.78rem">${fmtInt(F.phrase_index[k].statute_count)} ${isDe() ? "Gesetze" : "statutes"}</div></button>`).join("");
      grid.querySelectorAll("[data-ph]").forEach((b) => b.addEventListener("click", () => { selPhrase = b.getAttribute("data-ph"); renderVocabPanel(); }));
      const p = F.phrase_index[selPhrase];
      if (svg && p) {
        const decs = Object.keys(p.decade_hits || {}).sort();
        const maxH = Math.max(1, ...decs.map((d) => p.decade_hits[d]));
        const W = 920, padL = 46, padR = 24, barW = (W - padL - padR) / Math.max(1, decs.length);
        let out = "";
        decs.forEach((d, i) => {
          const v = p.decade_hits[d];
          const bh = Math.max(2, (v / maxH) * 140);
          const x = padL + i * barW + barW * 0.15;
          const bw = barW * 0.7;
          const y = 165 - bh;
          out += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${bw.toFixed(1)}" height="${bh.toFixed(1)}" fill="var(--open)" opacity="0.82" />`;
          out += `<text x="${(x + bw / 2).toFixed(1)}" y="${Math.max(14, y - 5).toFixed(1)}" text-anchor="middle" fill="var(--ink)" font-size="10.5" font-family="var(--mono)">${v}</text>`;
          out += `<text x="${(x + bw / 2).toFixed(1)}" y="185" text-anchor="middle" fill="var(--mute)" font-size="10" font-family="var(--mono)">${esc(d)}</text>`;
        });
        svg.innerHTML = out;
      }
      if (exOut && p) {
        exOut.innerHTML = (p.examples || []).slice(0, 4).map((e) => `<div class="inset-note" style="margin-bottom:8px"><strong>${esc(e.jurabk)} ${esc(e.enbez)} (${e.year})</strong> — ${esc(e.snippet)}</div>`).join("");
      }
    }
    document.getElementById("phraseSearchInput")?.addEventListener("input", renderVocabPanel);

    function renderAll() {
      applyStaticTranslations();
      renderProgressStackedSvg();
      renderProgressAtlas();
      renderProgressLedger();
      drawTapestry();
      renderDefectSummarySvg();
      renderDefectExplorer();
      renderCliffSection();
      renderLab1();
      renderLab2();
      renderEraChart();
      renderGgRing();
      selectJengaStatute(fullStatRows[jengaSelIdx]?.slug || "bgb");
      renderReadabilityLollipop();
      renderDnaStrips();
      renderDefsPanel();
      renderStatesPanel();
      renderVocabPanel();
    }

    document.querySelectorAll("[data-set-lang]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const nextL = btn.getAttribute("data-set-lang");
        if (nextL === currentLang) return;
        currentLang = nextL;
        try { localStorage.setItem("normvm_lang", currentLang); } catch (_) {}
        renderAll();
      });
    });

    renderAll();
    if (Share.applyCurrentHash) Share.applyCurrentHash();
    window.addEventListener("resize", () => { if (drawTapestryFn) drawTapestryFn(); if (drawJengaFn) drawJengaFn(); });
  });
})();
