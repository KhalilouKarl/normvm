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
        fig1_lbl: "FIGURE 1 · CORPUS COVERAGE VS. MACHINE-CHECKED PROOFS",
        fig1_title: "Structural Modelability vs. Completed Lean 4 Verification",
        fig1_sub: "Upper track: distribution of all 102,333 active norms. Lower track: all 6,153 federal statutes by current verification depth.",
        fig1_src: "Source: QuantLaw/gesetze-im-internet XML snapshot (commit 72ad895b8df3), pre-compiler v2 counts, and lean/NormVM/ theorems.",
        fig2_lbl: "FIGURE 2 · STATUTE-BY-STATUTE PROGRESS LEDGER",
        fig2_title: "Verified Core Clauses (16 Statutes) vs. Open Statutory Backlog (6,137 Statutes)",
        fig2_sub: "Switch tabs to audit every verified federal provision, inspect the highest-impact open codes ranked by citation centrality, or search any of the 6,153 federal laws.",
        prog_tab_open: "High-Priority Open (Top 40)", prog_tab_all: "Search All 6,153 Statutes", prog_tab_eu: "EU Regulations Tracked (6 Open)",
        prog_search_ph: "Search statute, title, or slug (ZPO, BGB, AI Act)…",
        prog_detail_init: "Select any row above to inspect its verified clause scope, open norm count, and XML provenance.",
        fig3_lbl: "FIGURE 3 · NATIONAL CORPUS TAPESTRY",
        fig3_title: "All 6,153 Federal Statutes Grouped by Enactment Decade (1871–2026)",
        fig3_sub: "Toggle between verified statutes vs. structural formalizability. Hover any vertical thread to inspect the underlying federal law.",
        tap_progress: "Verification Progress (16 Proved Core)", tap_v2: "Structural Estimate (71.13% Frontier)", tap_v1: "Arithmetic Only (10.19% Ceiling)",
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
        fig10_sub: "Select any major statute to isolate its 1st-order callers (oxblood) and 2nd-order transitive cascade (ochre).",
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
        fig1_lbl: "ABBILDUNG 1 · VERHÄLTNIS VON MODELLIERBARKEIT UND BEWIESENEM BESTAND",
        fig1_title: "Strukturelle Formalisierbarkeit vs. geprüfte Lean-4-Abdeckung",
        fig1_sub: "Oben: Aufschlüsselung aller 102.333 aktiven Einzelnormen. Unten: Verteilung aller 6.153 Bundesgesetze nach Verifikationstiefe.",
        fig1_src: "Quelle: QuantLaw/gesetze-im-internet XML-Stand (Commit 72ad895b8df3) sowie verifizierte Module unter lean/NormVM/.",
        fig2_lbl: "ABBILDUNG 2 · GESETZESWEISES FORTSCHRITTSREGISTER",
        fig2_title: "Geprüfte Kernnormen (16 Gesetze) im Vergleich zum offenen Bestand (6.137 Gesetze)",
        fig2_sub: "Prüfen Sie jede bewiesene Vorschrift im Detail, sichten Sie priorisierte offene Gesetze nach Verweishäufigkeit oder durchsuchen Sie alle 6.153 Gesetze.",
        prog_tab_open: "Priorisierte offene Gesetze (Top 40)", prog_tab_all: "Alle 6.153 Gesetze durchsuchen", prog_tab_eu: "Verfolgte EU-Verordnungen (6 offen)",
        prog_search_ph: "Gesetz oder Titel suchen (ZPO, BGB, AI Act)…",
        prog_detail_init: "Klicken Sie auf eine Zeile, um bewiesene Paragraphen, offene Normen und XML-Herkunft einzusehen.",
        fig3_lbl: "ABBILDUNG 3 · KORPUS-GESAMTBILD",
        fig3_title: "Alle 6.153 Bundesgesetze nach Ausfertigungsjahrzehnt (1871–2026)",
        fig3_sub: "Wechseln Sie zwischen aktuellem Verifikationsstand und struktureller Modellierbarkeit. Zeigen Sie auf einzelne Fäden für Details.",
        tap_progress: "Verifikationsstand (16 Kerngesetze)", tap_v2: "Strukturschätzung (71,13 % Grenze)", tap_v1: "Nur Arithmetik (10,19 %)",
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
        fig10_sub: "Wählen Sie ein Gesetz, um direkte Rückverweise (dunkelrot) und indirekte Folgekaskaden (ocker) sichtbar zu machen.",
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
    let drawTapestryFn = null, drawJengaFn = null;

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

    const progSum = F.progress_ledger?.summary || {};
    const ft = F.totals || {};

    const HTML_PROSE = {
      en: {
        idx_3: () => I18N.en.idx_3,
        hero_lede: () => `Germany’s active federal statute book comprises <strong>${(ft.statutes || 6153).toLocaleString("en-US")} statutes</strong>, <strong>${(ft.active_norms || 102333).toLocaleString("en-US")} active norms</strong>, and <strong>${(ft.total_words || 20515364).toLocaleString("en-US")} words</strong>. We audited every file in the repository and formally mechanized <strong>${progSum.verified_statutes || 16} core statutes</strong> (${progSum.proved_sections_total || 80} specific provisions, ${D.lean.public_statements} Lean 4 theorems) alongside all 16 state holiday acts—while leaving the remaining <strong>${(progSum.open_statutes || 6137).toLocaleString("en-US")} statutes</strong> transparently open and deliberately abstaining on ${D.corpus.abstention_pct}% of norms reserved for judicial discretion.`,
        art1_p1: () => `Structural analysis of the federal corpus spans all <strong>6,153 XML documents</strong> and <strong>102,333 active norms</strong>. Yet honest engineering requires separating automated structural classification from actual mathematical proof. Purely arithmetic rules cover only <strong>10.19%</strong> (10,428 norms). By adding structured obligations, prohibitions, powers, civil burden of proof (<em>Beweislast</em>), and precedent envelopes, our structural pre-compiler identifies <strong>71.13%</strong> (72,792 norms) as formally modelable in principle—while marking <strong>28.87%</strong> (29,541 norms) as inherently open to judicial balancing.`,
        art1_p2: () => `Inside that modelable frontier, <strong>16 federal statutes</strong> currently have machine-checked Lean 4 proofs and matching integer-only Rust modules covering <strong>${progSum.proved_sections_total || 80} high-stakes provisions</strong> (${D.lean.public_statements} public theorems, 0 <code>sorry</code>, 0 floating point) plus all 16 state holiday acts (<em>Feiertagsgesetze</em>). Across the remaining <strong>72,712 formalizable provisions</strong> in <strong>${(progSum.open_statutes || 6137).toLocaleString("en-US")} open statutes</strong>—including high-traffic codes such as ZPO, VwVfG, SGB V, and directly applicable EU regulations (GDPR, AI Act, DORA, CRR III)—no machine-checked formalization exists yet.`,
        art2_p1: () => `Auditing all 304,929 citations and 11,110 currency expressions without careful filtering floods analysts with false positives—citing historical transitional clauses, static snapshots, or pre-euro restitution laws. Cross-checking directly against raw XML paragraphs cut spurious hits by <strong>15.10 percentage points</strong> (precision rising from 48/97 to 62/96) and suppressed 13,478 benign internal references.`,
        art2_p2: () => `What remains is an exact, falsifiable catalog of <strong>990 findings</strong>: <strong>8 cross-code collisions and numerical cliffs</strong> proved in Lean 4, <strong>519 dangling internal cross-references</strong> pointing to deleted or non-existent paragraphs, <strong>365 non-historical Deutsche Mark thresholds</strong> still embedded in active 2026 XML, <strong>57 expired sunset provisions</strong> left unrepealed past statutory dates, <strong>40 zero-caller statutes</strong> totaling 778,767 words with zero incoming links, and <strong>1 circular definitional loop</strong>.`,
        art3_p1: () => `Because statutory schedules in German tax, transfer, and corporate law use hard binary cutoffs rather than smooth tapers, single-euro or single-cent transitions can invert marginal incentives. Every curve below runs bit-for-bit client-side using the same 64-bit integer rules verified against our Lean 4 theorems.`,
        art4_p1: () => `Cross-code legal hazards rarely come from simple arithmetic errors. Under the 2021 insolvency reform (<em>SanInsFoG</em>), <code>InsO § 15b Abs. 8</code> protects timely tax payments (<code>AO § 69</code>) after illiquidity occurs, yet omits employee social-security withholding criminalized by <code>StGB § 266a</code>. Paying breaches civil mass-preservation rules; withholding triggers criminal exposure.`,
        art4_p2: () => `Because German appellate courts resolve missing evidence through burden-of-proof rules (<em>Beweislast</em>) and bounded open-textured standards, the simulator below evaluates all 32 adversarial doctrinal combinations simultaneously and computes the lowest-cost sequence proven safe across every world.`,
        art5_p1: () => `Tracking surviving federal codes by original enactment year (<em>Ausfertigungsdatum</em>) reveals two long-term structural shifts: executive ministries now author roughly 60% of surviving federal instruments via <em>Rechtsverordnungen</em>, while statutory cross-references have woven a dense graph of 6,934 inter-law edges.`,
        art6_p1: () => `Every mathematical claim on this site is backed by <strong>${D.lean.total_loc.toLocaleString("en-US")} lines of Lean 4</strong> (${D.lean.public_statements} public theorems, <code>0 sorry</code>, <code>0 Float</code>, <code>0 native_decide</code>), mirrored in integer-only <code>#![no_std]</code> Rust and checked client-side in offline JavaScript/WebAssembly. Equally important, NormVM explicitly declines to model open constitutional balancing or factual merits evaluations.`,
        rdg_body: () => `NormVM is an open-source formal verification software and academic <em>research artifact</em> (<em>Forschungsartefakt</em>) authored by <strong>Khalil Ounzarni</strong> (Frankfurt am Main). Its outputs constitute <strong>keine Rechtsberatung</strong>, <strong>keine Steuerberatung</strong>, and <strong>no individualized legal or tax advice</strong> under <code>§ 2 RDG</code> or <code>§§ 2, 5 StBerG</code>, create no confidential professional relationship under <code>§ 203 StGB</code>, and never replace qualified German <em>Rechtsanwälte</em>, <em>Notare</em>, <em>Steuerberater</em>, or <em>Insolvenzverwalter</em>. All client explorers execute locally with zero telemetry (<code>connect-src 'none'</code>).`,
      },
      de: {
        idx_3: () => I18N.de.idx_3,
        hero_lede: () => `Das geltende deutsche Bundesrecht umfasst <strong>${(ft.statutes || 6153).toLocaleString("de-DE")} Stammgesetze und Verordnungen</strong>, <strong>${(ft.active_norms || 102333).toLocaleString("de-DE")} aktive Einzelnormen</strong> und <strong>${(ft.total_words || 20515364).toLocaleString("de-DE")} Wörter</strong>. Diese Arbeit analysiert den gesamten XML-Korpus und formalisiert <strong>${progSum.verified_statutes || 16} Kerngesetze</strong> (${progSum.proved_sections_total || 80} Einzelvorschriften, ${D.lean.public_statements} Theoreme in Lean 4) sowie alle 16 Landesfeiertagsgesetze — während <strong>${(progSum.open_statutes || 6137).toLocaleString("de-DE")} Bundesgesetze</strong> offen bleiben und bei ${fmtPct(D.corpus.abstention_pct, 2)} richterlicher Abwägungsnormen bewusst auf eine Formalisierung verzichtet wird.`,
        art1_p1: () => `Die strukturelle Auswertung erfasst sämtliche <strong>6.153 Bundesgesetze</strong> und <strong>102.333 aktive Normen</strong>. Redliche Wissenschaft verlangt jedoch eine klare Trennung zwischen automatisierter Klassifikation und echten mathematischen Beweisen. Rein rechnerische Vorschriften machen lediglich <strong>10,19\u00A0%</strong> (10.428 Normen) aus. Nimmt man strukturierte Pflichten, Verbote, Befugnisse, zivilprozessuale Beweislast und Präzedenzgrenzen hinzu, gelten rund <strong>71,13\u00A0%</strong> (72.792 Normen) als prinzipiell formalisierbar — bei bewusster Ausklammerung von <strong>28,87\u00A0%</strong> (29.541 Abwägungs- und Generalklauseln).`,
        art1_p2: () => `Innerhalb dieses formalisierbaren Bereichs verfügen derzeit <strong>16 Kerngesetze des Bundes</strong> über maschinengeprüfte Lean-4-Beweise und gleitkommafreie Rust-Referenzmodelle für <strong>${progSum.proved_sections_total || 80} konkrete Einzelnormen</strong> (${D.lean.public_statements} Theoreme, 0 <code>sorry</code>, 0 Gleitkommazahlen) sowie alle 16 Landesfeiertagsgesetze. Die übrigen <strong>72.712 prinzipiell formalisierbaren Normen</strong> in <strong>${(progSum.open_statutes || 6137).toLocaleString("de-DE")} offenen Bundesgesetzen</strong> — darunter ZPO, VwVfG, SGB V und unmittelbar geltende EU-Verordnungen (DSGVO, KI-Verordnung, DORA, CRR III) — sind noch nicht formalisiert.`,
        art2_p1: () => `Naive Suchläufe über 304.929 Verweise und 11.110 Währungsbeträge erzeugen enorme Scheintreffer durch statische Verweisungen, Übergangsrecht oder historische Entschädigungsgesetze. Ein Abgleich direkt am bereinigten XML-Wortlaut senkte die Fehlalarmquote um <strong>15,10 Prozentpunkte</strong> (Präzision von 48/97 auf 62/96) und filterte 13.478 unkritische Eigenverweise heraus.`,
        art2_p2: () => `Übrig bleibt ein vollständig überprüfbares Verzeichnis von <strong>990 Einzelfunden</strong>: <strong>8 in Lean 4 bewiesene Normkollisionen und Tarifsprünge</strong>, <strong>519 ins Leere laufende interne Verweise</strong> auf nicht existierende oder aufgehobene Paragraphen, <strong>365 aktive D-Mark-Beträge</strong> im geltenden Bundesrecht 2026, <strong>57 abgelaufene Befristungsklauseln</strong>, <strong>40 isolierte Gesetze</strong> (778.767 Wörter) ohne jeden Verweiskontakt sowie <strong>1 zirkuläre Legaldefinition</strong>.`,
        art3_p1: () => `Harte Schwellenwerte statt gleitender Übergänge führen im deutschen Steuer-, Transfer- und Gesellschaftsrecht zu extremen Randverzerrungen. Alle folgenden Berechnungen laufen im Browser bitgenau in 64-Bit-Ganzzahlarithmetik identisch zu den Lean-4-Beweisen.`,
        art4_p1: () => `Schwere Rechtsrisiken entstehen häufig an Schnittstellen zwischen verschiedenen Gesetzbüchern. Seit dem SanInsFoG (2021) privilegiert <code>§ 15b Abs. 8 InsO</code> fristgerechte Steuerzahlungen (<code>§ 69 AO</code>), spart jedoch strafbewehrte Arbeitnehmeranteile zur Sozialversicherung (<code>§ 266a StGB</code>) aus: Wer zahlt, haftet zivilrechtlich; wer einbehält, riskiert Strafverfolgung.`,
        art4_p2: () => `Da gerichtliche Entscheidungen im Ernstfall entlang der Darlegungs- und Beweislast fallen, prüft der Rechner sämtliche 32 doktrinalen Auslegungskombinationen parallel und bestimmt die kostenminimale Handlungskombination, die in allen 32 Welten trägt.`,
        art5_p1: () => `Ordnet man den 2026 geltenden Rechtsbestand nach dem ursprünglichen Ausfertigungsdatum, treten zwei Trends deutlich hervor: Exekutive Rechtsverordnungen überwiegen heute mit rund 60 % die Parlamentsgesetze der neueren Legislaturperioden, während 6.934 gesetzesübergreifende Verweiskanten ein hochgradig verflochtenes Regelwerk bilden.`,
        art6_p1: () => `Sämtliche mathematischen Aussagen stützen sich auf <strong>${D.lean.total_loc.toLocaleString("de-DE")} Zeilen Lean 4</strong> (${D.lean.public_statements} Theoreme, <code>0 sorry</code>, <code>0 Float</code>, <code>0 native_decide</code>), ein gleitkommafreies <code>#![no_std]</code>-Rust-Modul sowie clientseitige Prüfung ohne Serverkontakt. Auf die Formalisierung offener Wertungs- oder Ermessensnormen wird bewusst verzichtet.`,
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
          ? `Gesetze mit Lean-4-Beweisen (${progSum.proved_sections_total} Normen, ${D.lean.public_statements} Theoreme)`
          : `Statutes with Lean 4 proofs (${progSum.proved_sections_total} provisions, ${D.lean.public_statements} theorems)`;
      }
      const led4 = document.querySelector('[data-i18n="led4_lbl"]');
      if (led4) {
        led4.textContent = isDe()
          ? `Strukturell formalisierbar (${fmtPct(D.corpus.abstention_pct, 2)} richterliches Ermessen)`
          : `Estimated formalizable frontier (${fmtPct(D.corpus.abstention_pct, 2)} judicial discretion)`;
      }
      const progVerTab = document.getElementById("progTabVerified");
      if (progVerTab) {
        progVerTab.textContent = isDe()
          ? `Verifizierter Kern (16 Gesetze · ${progSum.proved_sections_total} Normen)`
          : `Verified Core (16 Laws · ${progSum.proved_sections_total} Provisions)`;
      }
      const progSearchEl = document.getElementById("progressSearch");
      if (progSearchEl) progSearchEl.placeholder = dict.prog_search_ph;
      const defSearchEl = document.getElementById("defectSearch");
      if (defSearchEl) defSearchEl.placeholder = dict.def_search_ph;
      const jengaSearchEl = document.getElementById("jengaSearch");
      if (jengaSearchEl) jengaSearchEl.placeholder = isDe() ? "Gesetz suchen (BGB, AO, StGB…)" : "Search statute (BGB, AO, StGB…)";

      document.querySelectorAll("[data-set-lang]").forEach((b) => {
        b.classList.toggle("active", b.getAttribute("data-set-lang") === currentLang);
      });
      updateThemeBtnLabel();
    }

    // =========================================================================
    // ARTICLE I: PROGRESS STACKED CHART, 4-TAB PROGRESS LEDGER & TAPESTRY
    // =========================================================================
    const progSvg = document.getElementById("progressStackedSvg");
    function renderProgressStackedSvg() {
      if (!progSvg) return;
      const W = 960, H = 220, padL = 205, padR = 40;
      const barW = W - padL - padR;
      const totNorms = progSum.total_active_norms || 102333;
      const provedNorms = progSum.proved_sections_total || 80;
      const openFormNorms = progSum.formalizable_norms_open || 72712;
      const abstNorms = progSum.abstained_norms || 29541;

      const capGap = 2.0;
      const wVerN = 5.0;
      const remBarN = barW - wVerN - capGap;
      const wOpnN = (openFormNorms / (openFormNorms + abstNorms)) * remBarN;
      const wAbsN = remBarN - wOpnN;

      const totStat = progSum.total_statutes || 6153;
      const verStat = progSum.verified_statutes || 16;
      const preStat = (D.corpus.depth_counts_bund?.DEPTH_2_FORMALIZABLE_PRECOMPILED) || 3022;
      const regStat = totStat - verStat - preStat;

      const wVerS = 5.0;
      const remBarS = barW - wVerS - capGap;
      const wPreS = (preStat / (preStat + regStat)) * remBarS;
      const wRegS = remBarS - wPreS;

      const lblNorm = isDe() ? "Aktive Normen (102.333)" : "Active Norms (102,333)";
      const lblStat = isDe() ? "Bundesgesetze (6.153)" : "Federal Statutes (6,153)";
      const callVerN = isDe() ? `0,08\u00A0% bewiesen (${provedNorms} Normen in Lean 4)` : `0.08% proved (${provedNorms} provisions in Lean 4)`;
      const callOpnN = isDe() ? `71,05\u00A0% offen (${fmtInt(openFormNorms)})` : `71.05% open (${fmtInt(openFormNorms)})`;
      const callAbsN = isDe() ? `28,87\u00A0% Verzicht (${fmtInt(abstNorms)})` : `28.87% abstained (${fmtInt(abstNorms)})`;

      const callVerS = isDe() ? `0,26\u00A0% bewiesen (${verStat} Kerngesetze)` : `0.26% proved (${verStat} core statutes)`;
      const callPreS = isDe() ? `${fmtInt(preStat)} strukturell vor-analysiert` : `${fmtInt(preStat)} pre-compiled`;
      const callRegS = isDe() ? `${fmtInt(regStat)} nur registriert` : `${fmtInt(regStat)} registered only`;

      let svg = "";
      // Top track: Norms (5px emerald cap + 2px warm paper gap + slate + stone)
      svg += `<text x="${padL - 12}" y="68" text-anchor="end" fill="var(--ink)" font-size="12.5" font-weight="600" font-family="var(--sans)">${esc(lblNorm)}</text>`;
      svg += `<rect x="${padL}" y="50" width="${wVerN}" height="28" fill="var(--verified)" />`;
      svg += `<rect x="${(padL + wVerN + capGap).toFixed(1)}" y="50" width="${wOpnN.toFixed(1)}" height="28" fill="var(--open)" opacity="0.72" />`;
      svg += `<rect x="${(padL + wVerN + capGap + wOpnN).toFixed(1)}" y="50" width="${wAbsN.toFixed(1)}" height="28" fill="var(--abstain)" opacity="0.48" />`;
      svg += `<line x1="${padL + 2.5}" y1="48" x2="${padL + 2.5}" y2="26" stroke="var(--verified)" stroke-width="1.3" />`;
      svg += `<text x="${padL + 8}" y="29" text-anchor="start" fill="var(--verified)" font-size="11.5" font-weight="600" font-family="var(--mono)">${esc(callVerN)}</text>`;
      svg += `<text x="${(padL + wVerN + capGap + wOpnN * 0.5).toFixed(1)}" y="68" text-anchor="middle" fill="#FAF8F3" font-size="11.5" font-weight="600" font-family="var(--mono)">${esc(callOpnN)}</text>`;
      svg += `<text x="${(padL + wVerN + capGap + wOpnN + wAbsN * 0.5).toFixed(1)}" y="68" text-anchor="middle" fill="var(--ink)" font-size="11.5" font-weight="600" font-family="var(--mono)">${esc(callAbsN)}</text>`;

      // Bottom track: Statutes
      svg += `<text x="${padL - 12}" y="142" text-anchor="end" fill="var(--ink)" font-size="12.5" font-weight="600" font-family="var(--sans)">${esc(lblStat)}</text>`;
      svg += `<rect x="${padL}" y="124" width="${wVerS}" height="28" fill="var(--verified)" />`;
      svg += `<rect x="${(padL + wVerS + capGap).toFixed(1)}" y="124" width="${wPreS.toFixed(1)}" height="28" fill="var(--open)" opacity="0.55" />`;
      svg += `<rect x="${(padL + wVerS + capGap + wPreS).toFixed(1)}" y="124" width="${wRegS.toFixed(1)}" height="28" fill="var(--abstain)" opacity="0.45" />`;
      svg += `<line x1="${padL + 2.5}" y1="122" x2="${padL + 2.5}" y2="104" stroke="var(--verified)" stroke-width="1.3" />`;
      svg += `<text x="${padL + 8}" y="108" text-anchor="start" fill="var(--verified)" font-size="11.5" font-weight="600" font-family="var(--mono)">${esc(callVerS)}</text>`;
      svg += `<text x="${(padL + wVerS + capGap + wPreS * 0.5).toFixed(1)}" y="142" text-anchor="middle" fill="var(--ink)" font-size="11.5" font-weight="600" font-family="var(--mono)">${esc(callPreS)}</text>`;
      svg += `<text x="${(padL + wVerS + capGap + wPreS + wRegS * 0.5).toFixed(1)}" y="142" text-anchor="middle" fill="var(--ink)" font-size="11.5" font-weight="600" font-family="var(--mono)">${esc(callRegS)}</text>`;

      // Legend Row (strictly inside [padL .. W - padR] on both EN and DE)
      const legItems = isDe()
        ? [["var(--verified)", "In Lean 4 bewiesen"], ["var(--open)", "Formalisierbar / vorkompiliert (offen)"], ["var(--abstain)", "Ermessen (Normen) · nur registriert (Gesetze)"]]
        : [["var(--verified)", "Verified in Lean 4"], ["var(--open)", "Formalizable / pre-compiled (open)"], ["var(--abstain)", "Abstained (norms) · registered only (statutes)"]];
      const lxStarts = isDe() ? [padL, padL + 145, padL + 385] : [padL, padL + 145, padL + 385];
      legItems.forEach((it, idx) => {
        const lx = lxStarts[idx];
        svg += `<rect x="${lx}" y="185" width="11" height="11" fill="${it[0]}" opacity="${idx === 0 ? 1 : idx === 1 ? 0.72 : 0.48}" />`;
        svg += `<text x="${lx + 16}" y="195" fill="var(--mute)" font-size="11" font-family="var(--sans)">${esc(it[1])}</text>`;
      });

      progSvg.innerHTML = svg;
    }

    // Figure 2: Progress Ledger Table (Verified 16 / Top 40 Open / All 6153 / EU Tracked 6)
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
    // Enrich titles from D.statutes & D.remainder if needed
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
        const rows = (F.progress_ledger?.verified_statutes || []).filter((x) =>
          !q || x.jurabk.toLowerCase().includes(q) || x.slug.toLowerCase().includes(q) || x.proved_sections_list.toLowerCase().includes(q) || (x.scope_de || "").toLowerCase().includes(q) || (x.scope_en || "").toLowerCase().includes(q)
        );
        if (progNote) progNote.textContent = isDe() ? `${rows.length} von 16 Kerngesetzen` : `${rows.length} of 16 verified statutes`;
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
        if (progNote) progNote.textContent = isDe() ? `${rows.length} EU-Rechtsakte verfolgt` : `${rows.length} tracked EU instruments`;
        progBody.innerHTML = rows.map((x) => `
          <tr>
            <td><strong>${esc(x.short_title)}</strong></td>
            <td>${esc(x.title)}</td>
            <td class="mono" style="font-size:0.78rem">${esc(x.citation)}</td>
            <td><span class="tag cau">${isDe() ? "Offen (EUR-Lex ausstehend)" : "Open (Awaiting EUR-Lex sync)"}</span></td>
          </tr>`).join("");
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

    // Figure 3: Compact 6,153-Statute Canvas Tapestry
    const tapCanvas = document.getElementById("tapestryCanvas");
    const tapHover = document.getElementById("tapestryHover");
    let tapMode = "progress";
    let tapBoxes = [];
    const decKeys = ["1871-1948", "1949-1969", "1970-1989", "1990-1999", "2000-2009", "2010-2019", "2020-2026"];
    function decOf(y) {
      if (y < 1949) return 0; if (y < 1970) return 1; if (y < 1990) return 2;
      if (y < 2000) return 3; if (y < 2010) return 4; if (y < 2020) return 5;
      return 6;
    }
    const tapBuckets = decKeys.map(() => []);
    fullStatRows.forEach((r) => {
      const m = fullStatRows; // dummy ref avoided below
      const pc = verifiedSlugSet.has(r.slug) ? 2 : (r.depth === "D2" ? 1 : 0);
      tapBuckets[decOf(r.year)].push({ ...r, tier: pc });
    });
    tapBuckets.forEach((b) => b.sort((a, b2) => b2.tier - a.tier || b2.active_norms - a.active_norms));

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
      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, cssW, cssH);

      const padX = 16, topY = 24, botY = 200, plotW = cssW - 2 * padX;
      const total = fullStatRows.length || 6153;
      let curX = padX;
      tapBoxes = [];
      ctx.font = "600 10px ui-monospace, monospace";
      tapBuckets.forEach((b, di) => {
        const w = Math.max(24, (b.length / total) * (plotW - (decKeys.length - 1) * 10));
        ctx.fillStyle = cMute;
        ctx.fillText(decKeys[di], curX + 2, 15);
        const colStep = w / Math.max(1, b.length);
        for (let i = 0; i < b.length; i++) {
          const item = b[i];
          const x = curX + i * colStep;
          const tw = Math.max(1.2, colStep * 0.85);
          if (tapMode === "progress") {
            ctx.fillStyle = verifiedSlugSet.has(item.slug) ? cVer : (item.depth === "D2" ? cOpn : cAbs);
            ctx.globalAlpha = verifiedSlugSet.has(item.slug) ? 1.0 : (item.depth === "D2" ? 0.55 : 0.25);
          } else if (tapMode === "v2") {
            ctx.fillStyle = item.depth === "D4" || item.depth === "D3" || item.depth === "D2" ? cOpn : cAbs;
            ctx.globalAlpha = item.depth === "D4" || item.depth === "D3" ? 0.95 : (item.depth === "D2" ? 0.72 : 0.28);
          } else {
            ctx.fillStyle = item.depth === "D3" ? cOpn : cAbs;
            ctx.globalAlpha = item.depth === "D3" ? 0.9 : 0.28;
          }
          ctx.fillRect(x, topY, tw, botY - topY);
          tapBoxes.push({ x0: x, x1: x + Math.max(tw, 2), item });
        }
        ctx.globalAlpha = 1.0;
        curX += w + 10;
      });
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
      tapHover.textContent = isDe() ? "Bewegen Sie den Mauszeiger über einen Faden für Details zu dem jeweiligen Bundesgesetz." : "Move across any vertical thread to inspect one of the 6,153 federal laws.";
      tapCanvas.addEventListener("mousemove", (e) => {
        const rect = tapCanvas.getBoundingClientRect();
        const mx = e.clientX - rect.left;
        const hit = tapBoxes.find((b) => mx >= b.x0 && mx <= b.x1);
        if (!hit) return;
        const r = hit.item;
        const stLbl = verifiedSlugSet.has(r.slug) ? (isDe() ? "In Lean 4 verifiziert" : "Verified in Lean 4") : (isDe() ? "Offen (" + r.depth + ")" : "Open (" + r.depth + ")");
        tapHover.innerHTML = `<strong>${esc(r.jurabk)} (${r.year})</strong> — ${r.active_norms} ${isDe() ? "Normen" : "norms"} · ${fmtInt(r.words)} ${isDe() ? "Wörter" : "words"} · <span class="mono">${esc(stLbl)}</span>`;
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
      const W = 940, H = 270, padL = 94, padR = 48, padT = 28, padB = 44;
      const plotW = W - padL - padR, plotH = H - padT - padB;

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

        let svg = "";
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
        const pathD = pts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.gross_eur).toFixed(1)},${yOf(p.net_cents / 100).toFixed(1)}`).join(" ");
        svg += `<path d="${pathD}" fill="none" stroke="var(--open)" stroke-width="2.4" />`;
        const cx = xOf(2008).toFixed(1);
        svg += `<line x1="${cx}" y1="${padT}" x2="${cx}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
        svg += `<text x="${Number(cx) + 10}" y="${padT + 14}" text-anchor="start" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "−99,64 € bei 2.008 €" : "−€99.64 at €2,008"}</text>`;
        const pCur = pts.find((p) => p.gross_eur === bkggGross) || pts.reduce((a, b) => Math.abs(b.gross_eur - bkggGross) < Math.abs(a.gross_eur - bkggGross) ? b : a, pts[0]);
        if (pCur) {
          svg += `<circle cx="${xOf(bkggGross).toFixed(1)}" cy="${yOf(pCur.net_cents / 100).toFixed(1)}" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
          if (cliffMetrics) {
            cliffMetrics.innerHTML = `
              <div class="metric-cell"><div class="lbl">${isDe() ? "Bruttolohn" : "Gross Wage"}</div><div class="val">${esc(fmtEurWhole(bkggGross))}</div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "Verfügbares Netto" : "Net Disposable"}</div><div class="val ${bkggGross >= 2008 ? "def" : "ver"}">${esc(fmtEurLoc(pCur.net_cents))}</div></div>
              <div class="metric-cell"><div class="lbl">Kinderzuschlag (KiZ)</div><div class="val">${esc(fmtEurLoc(pCur.kiz_cents))}</div></div>
              <div class="metric-cell"><div class="lbl">Wohngeld (WoGG)</div><div class="val">${esc(fmtEurLoc(pCur.wogg_cents))}</div></div>
              <div class="metric-cell"><div class="lbl">${isDe() ? "+1-€-Schwellenwert" : "+€1 Edge Delta"}</div><div class="val def">${bkggGross >= 2008 ? (isDe() ? "−99,64 €" : "−€99.64") : (isDe() ? "Vor Klippe (2.007 €)" : "Pre-cliff (€2,007)")}</div></div>`;
          }
        }
        cliffSvg.innerHTML = svg;
        if (cliffDetail) {
          cliffDetail.textContent = isDe()
            ? "BKGG § 6a + SGB II + WoGG: Steigt das Monatsbrutto von 2.007 € auf 2.008 €, entfällt der Kinderzuschlag vollständig (−99,64 € netto für +1 € brutto)."
            : "BKGG § 6a + SGB II + WoGG: Moving from €2,007 to €2,008 monthly gross triggers binary Kinderzuschlag disqualification (−€99.64 net loss on +€1 gross wage).";
        }
        window.NORMVM_STATE.cliff = { mode: "bkgg" };
      } else if (cliffTab === "erbstg") {
        if (cliffControls) {
          const scens = isDe()
            ? ["Geltendes Recht (§ 13c)", "5-Mio.-Deckel + 30 %", "10 % Einheitssteuer", "26-Mio.-Kappung"]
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
        for (let m = 26; m <= 95; m += 2) {
          const r = evalErbStG2026({ gemeiner_wert_cents: BigInt(m) * 1000000n * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
          grid.push({ m, taxM: Number(r.final_tax_cents) / 1e8 });
          if (m === 88) {
            const rPre = evalErbStG2026({ gemeiner_wert_cents: 8999999900n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
            grid.push({ m: 89.9999, taxM: Number(rPre.final_tax_cents) / 1e8 });
          }
        }
        const xOf = (m) => padL + ((m - 26) / 70) * plotW;
        const yMax = 30;
        const yOf = (ym) => padT + plotH - (Math.min(yMax, ym) / yMax) * plotH;
        let svg = "";
        [0, 10, 20, 30].forEach((ym) => {
          const y = yOf(ym).toFixed(1);
          svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
          svg += `<text x="${padL - 10}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(fmtMio(ym))}</text>`;
        });
        [26, 45, 60, 75, 90].forEach((mx) => {
          svg += `<text x="${xOf(mx).toFixed(1)}" y="${H - 12}" text-anchor="middle" fill="${mx === 90 ? "var(--defect)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">${esc(fmtMio(mx))}</text>`;
        });
        const pathD = grid.map((g, i) => `${i === 0 ? "M" : "L"}${xOf(g.m).toFixed(1)},${yOf(g.taxM).toFixed(1)}`).join(" ");
        svg += `<path d="${pathD}" fill="none" stroke="var(--open)" stroke-width="2.4" />`;
        const c90 = xOf(90).toFixed(1);
        svg += `<line x1="${c90}" y1="${padT}" x2="${c90}" y2="${padT + plotH}" stroke="var(--defect)" stroke-dasharray="4,3" />`;
        svg += `<text x="${Number(c90) - 10}" y="${padT + 14}" text-anchor="end" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "90-Mio.-€-Klippe (+4,05 Mio. €)" : "€90M Cutoff (+€4.05M)"}</text>`;
        const cur = evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgVal) * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
        const prev = evalErbStG2026({ gemeiner_wert_cents: BigInt(erbstgVal - 1) * 100n, optionsverschonung: erbOpt, steuerklasse: 1, personal_exemption_kind: 1, reform_scenario: erbScen });
        const d1 = cur.final_tax_cents - prev.final_tax_cents;
        svg += `<circle cx="${xOf(erbstgVal / 1e6).toFixed(1)}" cy="${yOf(Number(cur.final_tax_cents) / 1e8).toFixed(1)}" r="5.5" fill="var(--defect)" stroke="var(--bg)" stroke-width="1.5" />`;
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
            ? "ErbStG § 13c Abs. 1 S. 2 (BVerfG 1 BvR 804/22): Bei 90.000.000 € fällt der Restabschlag von 15 % schlagartig auf 0 % (+4.050.030 €)."
            : "ErbStG § 13c(1) S. 2 (pending BVerfG 1 BvR 804/22): Crossing €90,000,000 cuts Optionsverschonung relief from 15% to 0%, jumping tax by +€4,050,030.";
        }
        window.NORMVM_STATE.cliff = { mode: "erbstg", valFormatted: fmtEurWhole(erbstgVal), taxFormatted: fmtEurLoc(cur.final_tax_cents) };
      } else {
        if (cliffControls) cliffControls.innerHTML = "";
        if (cliffSliderRow) cliffSliderRow.innerHTML = "";
        const cPts = F.waterfall_curves?.cliff || [];
        const gPts = F.waterfall_curves?.gessi || [];
        const xOf = (e) => padL + ((e - 36) / 14) * plotW;
        const yOf = (m) => padT + plotH - ((m - 27) / 14) * plotH;
        let svg = "";
        [28, 32, 36, 40].forEach((ym) => {
          const y = yOf(ym).toFixed(1);
          svg += `<line x1="${padL}" y1="${y}" x2="${W - padR}" y2="${y}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
          svg += `<text x="${padL - 10}" y="${Number(y) + 4}" text-anchor="end" fill="var(--mute)" font-size="11" font-family="var(--mono)">${esc(fmtMio(ym))}</text>`;
        });
        [36, 38, 40, 42, 44, 46, 48, 50].forEach((em) => {
          svg += `<text x="${xOf(em).toFixed(1)}" y="${H - 12}" text-anchor="middle" fill="${em === 44 ? "var(--defect)" : "var(--mute)"}" font-size="11" font-family="var(--mono)">${esc(fmtMio(em))}</text>`;
        });
        const dG = gPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ");
        const dC = cPts.map((p, i) => `${i === 0 ? "M" : "L"}${xOf(p.exit_m).toFixed(1)},${yOf(p.common_cents / 1e8).toFixed(1)}`).join(" ");
        svg += `<path d="${dG}" fill="none" stroke="var(--verified)" stroke-width="2.2" stroke-dasharray="5,3" />`;
        svg += `<path d="${dC}" fill="none" stroke="var(--defect)" stroke-width="2.4" />`;
        svg += `<text x="${xOf(49.5).toFixed(1)}" y="${padT + 20}" text-anchor="end" fill="var(--verified)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "GESSI stetig" : "GESSI Continuous"}</text>`;
        svg += `<text x="${xOf(49.5).toFixed(1)}" y="${yOf(30.4).toFixed(1)}" text-anchor="end" fill="var(--defect)" font-size="11.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Binäres VSOP (−2,20 Mio. €)" : "Binary VSOP (−€2.20M)"}</text>`;
        cliffSvg.innerHTML = svg;
        if (cliffMetrics) {
          cliffMetrics.innerHTML = `
            <div class="metric-cell"><div class="lbl">${isDe() ? "Exit 41 Mio. € Stamm" : "Exit €41M Common"}</div><div class="val ver">${esc(fmtEurLoc(3280000000n))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "Exit 45 Mio. € (Binär)" : "Exit €45M (Binary)"}</div><div class="val def">${esc(fmtEurLoc(3060000000n))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "Gründer-Verlust" : "Founder Loss"}</div><div class="val def">${esc(fmtEurLoc(-220000000n))}</div></div>
            <div class="metric-cell"><div class="lbl">${isDe() ? "Exit 45 Mio. € (GESSI)" : "Exit €45M (GESSI Cure)"}</div><div class="val ver">${esc(fmtEurLoc(3586666668n))}</div></div>`;
        }
        if (cliffDetail) {
          cliffDetail.textContent = isDe()
            ? "Eine diskrete 15-%-VSOP-Schwelle bei 44 Mio. € mindert den Gründeranteil bei 45 Mio. € Exit um 2,20 Mio. € gegenüber einem 41-Mio.-€-Exit."
            : "A binary 15% VSOP bonus hurdle at €44M causes founder common equity to fall by −€2,200,000 when exit valuation grows from €41M to €45M.";
        }
        window.NORMVM_STATE.cliff = { mode: "waterfall" };
      }
    }
    document.querySelectorAll("[data-cliff-tab]").forEach((b) => {
      b.addEventListener("click", () => { cliffTab = b.getAttribute("data-cliff-tab"); renderCliffSection(); });
    });
    document.getElementById("cliffPreBtn")?.addEventListener("click", () => {
      if (cliffTab === "bkgg") bkggGross = 2007;
      else if (cliffTab === "erbstg") erbstgVal = 89999999;
      renderCliffSection();
    });
    document.getElementById("cliffPlus1Btn")?.addEventListener("click", () => {
      if (cliffTab === "bkgg") bkggGross = 2008;
      else if (cliffTab === "erbstg") erbstgVal = 90000000;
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
    const l1Metrics = document.getElementById("l1Metrics");
    const l1Corners = document.getElementById("l1Corners");
    const l1Gutachten = document.getElementById("l1Gutachten");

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

    function renderLab1() {
      const inp = gatherL1Input();
      const ev = evalDirectorInsolvency2026(inp);
      const plan = synthesizeSurvivalPlanC1(inp);
      const dEl = document.getElementById("l1DaysVal");
      const lEl = document.getElementById("l1LiqVal");
      if (dEl) dEl.textContent = `${inp.days_since_insolvency} ${isDe() ? "T." : "d"}`;
      if (lEl) lEl.textContent = fmtEurLoc(inp.liquid_assets_3w_cents);

      if (l1Metrics) {
        l1Metrics.innerHTML = `
          <div class="metric-cell"><div class="lbl">${isDe() ? "Liquiditätslücke (§ 17)" : "Liquidity Gap (§ 17)"}</div><div class="val ${ev.illiquid_17 ? "def" : "ver"}">${esc(fmtEurLoc(ev.liquidity_gap_cents))} (${esc(fmtBpsLoc(ev.liquidity_gap_bps))})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Frist § 193 BGB" : "BGB § 193 Deadline"}</div><div class="val">${fmtYmd(ev.shifted_deadline_ymd)} (+${ev.bgb193_shift_days}${isDe() ? " T." : "d"})</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "§ 266a StGB Konflikt" : "StGB § 266a Double Bind"}</div><div class="val ${ev.sv_double_bind_possible ? "def" : "ver"}">${ev.double_bind_corners_count}/32</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Steuerschild (§ 15b(8))" : "Tax Shield (§ 15b(8))"}</div><div class="val ${ev.tax_shield_corners_count === 32n ? "ver" : "def"}">${ev.tax_shield_corners_count}/32</div></div>
          <div class="metric-cell"><div class="lbl">${isDe() ? "Sichere Welten" : "Universally Safe Corners"}</div><div class="val ${ev.universally_safe_all_32_corners ? "ver" : "def"}">${ev.safe_corners_sv_count} / 32</div></div>`;
      }
      if (l1Corners) {
        l1Corners.innerHTML = ev.corners.map((c) => `<div class="corner-cell ${c.safe ? "" : "fail"}"></div>`).join("");
      }
      if (l1Gutachten) {
        const gTxt = isDe()
          ? `<strong>Gutachten-Kurzspur (${esc(l1State?.value || "DE-BY")}):</strong> Bei ${esc(fmtEurLoc(inp.liquid_assets_3w_cents))} Liquidität gegen 100.000,00 € fällige Verbindlichkeiten (${esc(fmtBpsLoc(ev.liquidity_gap_bps))} Lücke) greift nach Tag 21 die Pflichtenkollision zwischen § 15b InsO und § 266a StGB (${ev.safe_corners_sv_count}/32 sichere Konstellationen).`
          : `<strong>Reasoning Trace (${esc(l1State?.value || "DE-BY")}):</strong> With ${esc(fmtEurLoc(inp.liquid_assets_3w_cents))} liquid cash against €100,000.00 due (${esc(fmtBpsLoc(ev.liquidity_gap_bps))} gap), post-Day-21 conflict leaves ${ev.safe_corners_sv_count}/32 corners safe.`;
        const sTxt = plan.found
          ? `<br><span class="ver-ink">${isDe() ? "Minimale sichere Abhilfe" : "Minimum Safe Action"} (${isDe() ? "Maske" : "mask"}=${plan.action_mask}): ${esc(fmtEurLoc(plan.total_cost_cents))} → 32/32</span>`
          : `<br><span class="def-ink">${isDe() ? "KEINE SICHERE ABHILFE" : "UNSAT (no cure)"}</span>`;
        l1Gutachten.innerHTML = gTxt + sTxt;
      }
      window.NORMVM_STATE.inso = { gapLabel: fmtBpsLoc(ev.liquidity_gap_bps), safeCount: String(ev.safe_corners_sv_count) };
    }
    [l1Days, l1Liq].forEach((x) => x?.addEventListener("input", renderLab1));
    [l1State, l1Regime, l1Ep, l1Filed, l1Disc, l1Admin].forEach((x) => x?.addEventListener("change", renderLab1));
    document.getElementById("l1PaySvBtn")?.addEventListener("click", () => { if (l1Filed) l1Filed.checked = false; if (l1Disc) l1Disc.checked = false; renderLab1(); });
    document.getElementById("l1WithholdBtn")?.addEventListener("click", () => { if (l1Filed) l1Filed.checked = false; if (l1Disc) l1Disc.checked = false; renderLab1(); });
    document.getElementById("l1MakeSafeBtn")?.addEventListener("click", () => {
      const plan = synthesizeSurvivalPlanC1(gatherL1Input());
      const m = Number(plan.action_mask);
      if (l1Filed) l1Filed.checked = Boolean(m & 1);
      if (l1Admin) l1Admin.checked = Boolean(m & 2);
      if (l1Disc) l1Disc.checked = Boolean(m & 4);
      renderLab1();
    });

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
      const W = 960, padL = 215, padR = 175, rowH = 34, topY = 18;
      const plotW = W - padL - padR;
      let svg = "";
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

    // Fig 9: Grundgesetz Eternity Ring
    let ggYear = 2026;
    let ggSel = "1";
    const ggSvg = document.getElementById("ggRingSvg");
    const ggSlider = document.getElementById("ggYearSlider");
    const ggYearLbl = document.getElementById("ggYearLabel");
    const ggMiles = document.getElementById("ggMilestones");
    const ggMBox = document.getElementById("ggMilestoneBox");
    const ggDetail = document.getElementById("ggDetail");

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
      const cx = 230, cy = 228, rIn = 80, rOutMax = 148;
      let untouched = 0, amended = 0;
      let spokes = "";
      let leaders = "";
      arts.forEach((a, i) => {
        const ang = -Math.PI / 2 + (i / N) * 2 * Math.PI;
        const modBy = a.mod_years && a.mod_years.some((y) => y <= ggYear);
        const touched = !a.untouched && (a.first_mod_year ? a.first_mod_year <= ggYear : (ggYear >= 1990 && a.rev_count > 0));
        if (touched || modBy) amended++; else untouched++;
        const len = rIn + 28 + Math.min(40, (a.rev_count || 0) * 6);
        const x1 = cx + Math.cos(ang) * rIn, y1 = cy + Math.sin(ang) * rIn;
        const x2 = cx + Math.cos(ang) * len, y2 = cy + Math.sin(ang) * len;
        const stroke = a.eternity ? "var(--verified)" : (touched || modBy ? "var(--open)" : "var(--abstain)");
        const sw = a.code === ggSel ? 3.2 : (a.eternity ? 2.4 : 1.3);
        spokes += `<line x1="${x1.toFixed(1)}" y1="${y1.toFixed(1)}" x2="${x2.toFixed(1)}" y2="${y2.toFixed(1)}" stroke="${stroke}" stroke-width="${sw}" opacity="${a.eternity || a.code === ggSel ? 1 : 0.82}" data-gg="${esc(a.code)}" style="cursor:pointer" />`;
        if (a.code === "1" || a.code === "20" || a.code === "79" || a.code === "146") {
          let lx = cx + Math.cos(ang) * (rOutMax + 18);
          let ly = cy + Math.sin(ang) * (rOutMax + 18);
          let anc = "middle";
          if (a.code === "1") { lx = 262; ly = 36; anc = "start"; }
          else if (a.code === "146") { lx = 198; ly = 36; anc = "end"; }
          else if (a.code === "20") { lx += 10; anc = "start"; }
          else if (a.code === "79") { lx -= 10; anc = "end"; }
          const txEdge = anc === "start" ? lx - 4 : (anc === "end" ? lx + 4 : lx);
          const tyEdge = ly - 3;
          leaders += `<line x1="${x2.toFixed(1)}" y1="${y2.toFixed(1)}" x2="${txEdge.toFixed(1)}" y2="${tyEdge.toFixed(1)}" stroke="${a.eternity ? "var(--verified)" : "var(--rule-strong)"}" stroke-width="1" />`;
          leaders += `<text x="${lx.toFixed(1)}" y="${ly.toFixed(1)}" text-anchor="${anc}" fill="${a.eternity ? "var(--verified)" : "var(--ink-2)"}" font-size="10.5" font-weight="700" font-family="var(--mono)">${esc(a.art)}</text>`;
        }
      });
      const center = `<circle cx="${cx}" cy="${cy}" r="${rIn - 8}" fill="none" stroke="var(--verified)" stroke-width="1.6" stroke-dasharray="4,3" />` +
        `<circle cx="${cx}" cy="${cy}" r="${rIn}" fill="var(--bg-elev)" stroke="var(--rule)" />` +
        `<text x="${cx}" y="${cy - 18}" text-anchor="middle" fill="var(--verified)" font-size="10" font-weight="700" font-family="var(--mono)">ART. 79 ABS. 3 GG</text>` +
        `<text x="${cx}" y="${cy + 7}" text-anchor="middle" fill="var(--ink)" font-size="20" font-weight="700" font-family="var(--serif)">${untouched} / ${N}</text>` +
        `<text x="${cx}" y="${cy + 27}" text-anchor="middle" fill="var(--mute)" font-size="10.5" font-family="var(--sans)">${isDe() ? "Unverändert" : "Untouched"} (${ggYear})</text>`;

      let legend = `<line x1="22" y1="432" x2="438" y2="432" stroke="var(--rule)" stroke-width="1" />`;
      const lgItems = isDe()
        ? [[22, "var(--verified)", "Ewigkeitsklausel (79 III)"], [192, "var(--open)", "Geändert (1949–2026)"], [348, "var(--abstain)", "Unverändert"]]
        : [[26, "var(--verified)", "Eternity Clause (Art. 79 III)"], [214, "var(--open)", "Amended (1949–2026)"], [356, "var(--abstain)", "Unchanged"]];
      lgItems.forEach(([lx, col, lbl]) => {
        legend += `<rect x="${lx}" y="445" width="9" height="9" fill="${col}" />`;
        legend += `<text x="${lx + 13}" y="453" fill="var(--mute)" font-size="10" font-family="var(--sans)">${esc(lbl)}</text>`;
      });
      legend += `<text x="230" y="474" text-anchor="middle" fill="var(--mute)" font-size="10" font-family="var(--mono)">${isDe() ? "Strichlänge = Änderungshäufigkeit je Vorschrift" : "Spoke height = revision count per constitutional provision"}</text>`;

      ggSvg.innerHTML = center + spokes + leaders + legend;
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
      const a = arts.find((x) => x.code === ggSel) || arts[0];
      if (a && ggDetail) {
        const cleanBody = String(a.excerpt || "").replace(/([.!?:;])\((\d+)\)/g, "$1 ($2)");
        const trail = cleanBody.length >= 990 ? "…" : "";
        ggDetail.innerHTML = `<strong>${esc(a.art)} GG</strong> (${esc(a.section)}) · <span class="mono">${a.words} ${isDe() ? "Wörter" : "words"}</span><blockquote class="statute-quote">${esc(cleanBody)}${trail}</blockquote>`;
      }
    }
    if (ggMiles && F.grundgesetz_ring?.milestones) {
      ggMiles.innerHTML = F.grundgesetz_ring.milestones.map((m) => `<button type="button" class="ed-btn ${m.year === 2025 ? "active" : ""}" data-ggy="${m.year}">${m.year}</button>`).join("");
      ggMiles.querySelectorAll("[data-ggy]").forEach((b) => {
        b.addEventListener("click", () => { ggYear = Number(b.getAttribute("data-ggy")); renderGgRing(); });
      });
    }
    ggSlider?.addEventListener("input", (e) => { ggYear = Number(e.target.value); renderGgRing(); });

    // Fig 10: 6,153-Law Dependency Blast Matrix
    const jengaCanvas = document.getElementById("jengaCanvas");
    const jengaPresets = document.getElementById("jengaPresets");
    const jengaSearch = document.getElementById("jengaSearch");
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

    function drawJengaCanvas(h1, h2) {
      if (!jengaCanvas) return;
      const rect = jengaCanvas.getBoundingClientRect();
      const cssW = Math.max(320, Math.round(rect.width || 1000));
      const cssH = 260;
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      jengaCanvas.width = cssW * dpr;
      jengaCanvas.height = cssH * dpr;
      jengaCanvas.style.height = cssH + "px";
      const ctx = jengaCanvas.getContext("2d");
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const bg = getCssVar("--bg-elev");
      const cDef = getCssVar("--defect");
      const cCau = getCssVar("--caution");
      const cBase = getCssVar("--bg-inset");
      const cInk = getCssVar("--ink");
      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, cssW, cssH);

      const cols = 104, rows = Math.ceil(fullStatRows.length / cols);
      const pad = 10;
      const cw = (cssW - 2 * pad) / cols;
      const ch = (cssH - 2 * pad) / rows;
      let selX = 0, selY = 0;
      for (let i = 0; i < fullStatRows.length; i++) {
        const c = i % cols, r = Math.floor(i / cols);
        const x = pad + c * cw, y = pad + r * ch;
        if (i === jengaSelIdx) { selX = x; selY = y; }
        ctx.fillStyle = i === jengaSelIdx ? cInk : (h1.has(i) ? cDef : (h2.has(i) ? cCau : cBase));
        ctx.fillRect(x, y, Math.max(1.5, cw - 1), Math.max(1.5, ch - 1));
      }
      // Crisp double halo around selected tile
      ctx.fillStyle = cInk;
      ctx.fillRect(selX - 2, selY - 2, Math.max(6, cw + 3), Math.max(5, ch + 3));
      ctx.strokeStyle = bg;
      ctx.lineWidth = 1.5;
      ctx.strokeRect(selX - 2.5, selY - 2.5, Math.max(7, cw + 4), Math.max(6, ch + 4));
    }

    function selectJengaStatute(slugOrQuery) {
      const q = String(slugOrQuery || "").trim().toLowerCase();
      let idx = fullStatRows.findIndex((r) => r.slug === q || r.jurabk.toLowerCase() === q);
      if (idx < 0 && q) idx = fullStatRows.findIndex((r) => r.jurabk.toLowerCase().includes(q) || r.slug.includes(q));
      if (idx < 0) return;
      jengaSelIdx = idx;
      const row = fullStatRows[idx];
      const { h1, h2 } = computeBlast(idx);
      const totalBroken = h1.size + h2.size;
      const pctNum = (100 * totalBroken) / Math.max(1, fullStatRows.length);
      const pct = fmtPct(pctNum, 1);
      let normsImpacted = row.active_norms;
      h1.forEach((i) => { normsImpacted += fullStatRows[i].active_norms; });
      h2.forEach((i) => { normsImpacted += fullStatRows[i].active_norms; });
      drawJengaCanvas(h1, h2);
      drawJengaFn = () => drawJengaCanvas(h1, h2);

      if (jengaLegendLine) {
        jengaLegendLine.textContent = isDe()
          ? `${row.jurabk}: ${fmtInt(h1.size)} direkte Aufrufer (rot) · ${fmtInt(h2.size)} transitive Kaskade (ocker) · ${fmtInt(totalBroken)} gesamt (${pct}) · Kacheln nach Verweishäufigkeit geordnet (oben links = meistzitiert).`
          : `${row.jurabk}: ${fmtInt(h1.size)} direct callers (oxblood) · ${fmtInt(h2.size)} transitive cascade (ochre) · ${fmtInt(totalBroken)} total (${pct}) · Tiles ordered by incoming citations (top-left = highest).`;
      }
      if (jengaPresets) {
        const picks = ["bgb", "gg", "ao_1977", "zpo", "stgb", "hgb", "inso"];
        jengaPresets.innerHTML = picks.map((sl) => {
          const r2 = fullStatRows.find((x) => x.slug === sl);
          return r2 ? `<button type="button" class="ed-btn ${r2.slug === row.slug ? "active" : ""}" data-jp="${esc(r2.slug)}">${esc(r2.jurabk)} (${fmtInt(r2.in_deg)})</button>` : "";
        }).join("");
        jengaPresets.querySelectorAll("[data-jp]").forEach((b) => {
          b.addEventListener("click", () => selectJengaStatute(b.getAttribute("data-jp")));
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
        jengaTopCallers.querySelectorAll("[data-jj]").forEach((b) => b.addEventListener("click", () => selectJengaStatute(b.getAttribute("data-jj"))));
      }
    }
    jengaSearch?.addEventListener("keydown", (e) => { if (e.key === "Enter") selectJengaStatute(jengaSearch.value); });
    window.NORMVM_HASH_HANDLERS.repeal = (slug) => { selectJengaStatute(slug); document.getElementById("corpus")?.scrollIntoView({ behavior: "smooth" }); };

    // Fig 11: Ranked Horizontal Lollipop Readability + DNA + Defs + 16 States + Vocabulary
    let corpTab = "read";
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
      const W = 920, padL = 140, padR = 175, rowH = 29, topY = 24;
      const plotW = W - padL - padR;
      const xMin = 8, xMax = 15;
      const xOf = (w) => padL + ((w - xMin) / (xMax - xMin)) * plotW;

      let svg = "";
      [8, 10, 12, 14].forEach((tick) => {
        const tx = xOf(tick).toFixed(1);
        svg += `<line x1="${tx}" y1="${topY - 6}" x2="${tx}" y2="${topY + items.length * rowH - 4}" stroke="var(--rule)" stroke-dasharray="2,3" />`;
        svg += `<text x="${tx}" y="274" text-anchor="middle" fill="var(--mute)" font-size="11" font-family="var(--mono)">WSTF ${tick}</text>`;
      });
      const mx = xOf(11.4).toFixed(1);
      svg += `<line x1="${mx}" y1="${topY - 8}" x2="${mx}" y2="${topY + items.length * rowH - 2}" stroke="var(--caution)" stroke-dasharray="4,2" />`;
      svg += `<text x="${mx}" y="13" text-anchor="middle" fill="var(--caution)" font-size="10.5" font-weight="600" font-family="var(--mono)">${isDe() ? "Korpus-Median (11,4)" : "Corpus Median (11.4)"}</text>`;

      items.forEach((it, idx) => {
        const y = topY + idx * rowH + 10;
        const cx = xOf(it.wstf).toFixed(1);
        const col = it.wstf >= 13 ? "var(--defect)" : (it.wstf >= 12 ? "var(--caution)" : "var(--verified)");
        svg += `<g class="lol-row" data-lol-slug="${esc(it.slug)}" style="cursor:pointer">`;
        svg += `<text x="${padL - 12}" y="${y + 4}" text-anchor="end" fill="var(--ink)" font-size="12.5" font-weight="600" font-family="var(--sans)">${esc(it.jurabk)} (${it.year})</text>`;
        svg += `<line x1="${padL}" y1="${y}" x2="${cx}" y2="${y}" stroke="${col}" stroke-width="2" />`;
        svg += `<circle cx="${cx}" cy="${y}" r="5.5" fill="${col}" />`;
        svg += `<text x="${Number(cx) + 10}" y="${y + 4}" text-anchor="start" fill="var(--ink-2)" font-size="11.5" font-family="var(--mono)">${it.wstf} · ${it.norm_count} norms</text>`;
        svg += `</g>`;
      });
      readSvg.innerHTML = svg;
      if (readDetail) {
        const hs = F.hardest_sentence || {};
        readDetail.innerHTML = isDe()
          ? `<strong>Lesbarkeitsbefund (Wiener Sachtextformel):</strong> Ältere Kodizes (<code>StGB 9,93</code>, <code>BGB 10,15</code>, <code>GG 10,39</code>) entsprechen etwa Klasse 10, während modernes Steuer- und Handelsrecht (<code>EStG 13,02</code>, <code>HGB 13,56</code>) Hochschulebene übersteigt. Längster Einzelsatz: <strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${hs.words} Wörter)</strong>.`
          : `<strong>Finding:</strong> Older codes (<code>StGB 9.93</code>, <code>BGB 10.15</code>, <code>GG 10.39</code>) fall near Grade 10, whereas commercial and tax law (<code>EStG 13.02</code>, <code>HGB 13.56</code>) exceed Grade 13. Longest single sentence: <strong>${esc(hs.jurabk)} ${esc(hs.enbez)} (${hs.words} words)</strong>.`;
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
