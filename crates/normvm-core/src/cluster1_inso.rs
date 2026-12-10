// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::vec::Vec;

use crate::deadlines_bgb::{add_days, bgb_193_shift, days_from_civil, days_in_month, DateYMD};
use crate::deontic::{
    eval_static_deontic_action, eval_static_outcomes_ctx, BurdenBearer, EpistemicMode, EvalContext,
    Modality, RuleLayer, RuleOutcome, StaticNormRule,
};
use crate::horty::{eval_horty_slice, PrecedentCase};

pub const SANINSFOG_EFFECTIVE_YMD: i64 = 20_210_101;
pub const INSO_15A_ILLIQUIDITY_DAYS: i64 = 21;
pub const INSO_15A_OVERINDEBTEDNESS_DAYS: i64 = 42;
pub const INSO_17_BPS_NUM: i64 = 1;
pub const INSO_17_BPS_DEN: i64 = 10;

pub const ACT_PAY_SV: i64 = 0;
pub const ACT_PAY_TAX: i64 = 1;
pub const ACT_UPSTREAM: i64 = 3;
pub const ACT_FILE_15A: i64 = 4;

pub const CONTESTED_DIM_K: i64 = 5;
pub const TOTAL_CORNERS: i64 = 32;

pub const SURVIVAL_COST_BIT0_PETITION_15A_CENTS: i64 = 500_000;
pub const SURVIVAL_COST_BIT1_ADMIN_CONSENT_15B2S3_CENTS: i64 = 300_000;
pub const SURVIVAL_COST_BIT2_DISCLOSURE_266A6_CENTS: i64 = 100_000;
pub const SURVIVAL_COST_BIT3_HALT_UPSTREAM_CENTS: i64 = 50_000;
pub const SURVIVAL_COST_BIT4_CERTIFY_PLAN_CENTS: i64 = 1_500_000;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct DirectorInsolvencyInput {
    pub due_obligations_cents: i64,
    pub liquid_assets_3w_cents: i64,
    pub liquidity_gap_duration_days: i64,
    pub assets_cents: i64,
    pub liabilities_cents: i64,
    pub subordinated_loans_19_2_cents: i64,
    pub fortfuehrungsprognose_positive: bool,
    pub share_capital_cents: i64,
    pub equity_cents: i64,
    pub upstream_payment_cents: i64,
    pub upstream_adequate_consideration: bool,
    pub charter_authorizes_upstream: bool,
    pub trigger_year: i64,
    pub trigger_month: i64,
    pub trigger_day: i64,
    pub days_since_insolvency: i64,
    pub holiday_mask: i64,
    pub petition_filed: bool,
    pub provisional_admin_appointed: bool,
    pub provisional_admin_consent: bool,
    pub restructuring_measures_viable: bool,
    pub restructuring_plan_certified: bool,
    pub sv_contribution_due_cents: i64,
    pub sv_due_date_contested: bool,
    pub tax_claim_due_cents: i64,
    pub self_disclosure_266a6_filed: bool,
    pub insolvency_opened_or_non_fault_rejection: bool,
    pub as_of_ymd: i64,
    pub epistemic_mode: i64,
    pub enable_layer_b: bool,
    pub enable_layer_c: bool,
    pub sorgfalt_epistemic: i64,
    pub disclosure_266a6_epistemic: i64,
    pub upstream_consideration_epistemic: i64,
    pub creditor_deferral_epistemic: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct DirectorInsolvencyOutput {
    pub liquidity_gap_cents: i64,
    pub liquidity_gap_bps: i64,
    pub gap_ge_10pct: bool,
    pub liquidity_margin_cents: i64,
    pub illiquid_17: bool,
    pub over_indebted_19: bool,
    pub insolvency_occurred: bool,
    pub hgb_268_3_uncovered_deficit: bool,
    pub gmbhg_49_3_half_capital_loss: bool,
    pub gmbhg_30_stammkapital_breach: bool,
    pub stammkapital_margin_cents: i64,
    pub half_capital_margin_cents: i64,
    pub base_limit_days: i64,
    pub raw_deadline_ymd: i64,
    pub shifted_deadline_ymd: i64,
    pub bgb193_shift_days: i64,
    pub filing_margin_days_strict: i64,
    pub filing_margin_days_shifted: i64,
    pub pre_saninsfog_regime: bool,
    pub charter_clause_defeated_by_statute: bool,
    pub ctd_266a6_active: bool,
    pub safe_corners_sv_count: i64,
    pub double_bind_corners_count: i64,
    pub tax_shield_corners_count: i64,
    pub upstream_liable_corners_count: i64,
    pub universally_safe_all_32_corners: bool,
    pub sv_double_bind_strict: bool,
    pub sv_double_bind_possible: bool,
    pub deontic_sv_strict_double_bind: bool,
    pub deontic_sv_possible_double_bind: bool,
    pub deontic_tax_shielded_strict: bool,
    pub deontic_upstream_forbidden_strict: bool,
    pub horty_illiquidity_cls: i64,
    pub horty_sorgfalt_cls: i64,
    pub horty_sorgfalt_delta_cost: i64,
    pub horty_criminal_cls: i64,
    pub missing_evidence_mask: i64,
    pub missing_evidence_count: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct SurvivalPlanOutput {
    pub found: bool,
    pub action_mask: i64,
    pub total_cost_cents: i64,
    pub safe_corners_before: i64,
    pub safe_corners_after: i64,
    pub double_bind_corners_after: i64,
    pub universally_safe_after: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct PhaseGridRequest {
    pub base_input: DirectorInsolvencyInput,
    pub max_day: i64,
    pub day_step: i64,
    pub max_gap_bps: i64,
    pub bps_step: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct PhaseGridCell {
    pub days_since_insolvency: i64,
    pub gap_bps: i64,
    pub illiquid_17: bool,
    pub insolvency_occurred: bool,
    pub safe_corners_sv_count: i64,
    pub double_bind_corners_count: i64,
    pub tax_shield_corners_count: i64,
    pub upstream_liable_corners_count: i64,
    pub universally_safe_all_32_corners: bool,
    pub sv_double_bind_strict: bool,
    pub sv_double_bind_possible: bool,
    pub deontic_sv_strict_double_bind: bool,
    pub deontic_sv_possible_double_bind: bool,
    pub horty_sorgfalt_cls: i64,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct PhaseGridResult {
    pub day_values: Vec<i64>,
    pub bps_values: Vec<i64>,
    pub cells: Vec<PhaseGridCell>,
    pub total_cells: i64,
    pub universally_safe_cells: i64,
    pub strict_double_bind_cells: i64,
    pub possible_double_bind_cells: i64,
    pub cliff_10pct_bps: i64,
    pub cliff_deadline_days: i64,
}

#[inline]
const fn norm_ep(x: i64) -> i64 {
    if x >= 0 && x <= 3 {
        x
    } else {
        0
    }
}

#[inline]
const fn burden_ok(ep: i64, mode: i64) -> bool {
    if ep == 3 {
        true
    } else if ep == 1 || ep == 2 {
        mode == 0
    } else {
        false
    }
}

#[inline]
const fn saturating_i128_to_i64(v: i128) -> i64 {
    if v > i64::MAX as i128 {
        i64::MAX
    } else if v < i64::MIN as i128 {
        i64::MIN
    } else {
        v as i64
    }
}

#[derive(Debug, Clone, Copy)]
struct NormalizedState {
    due: i64,
    liq: i64,
    liq_days: i64,
    up_pay: i64,
    sv_due: i64,
    tax_due: i64,
    days_elapsed: i64,
    as_of: i64,
    ep_mode: i64,
    eff_sorgfalt_ep: i64,
    eff_disc_ep: i64,
    eff_defer_ep: i64,
    gap_cents: i64,
    liquidity_gap_bps: i64,
    gap_ge_10pct: bool,
    liquidity_margin_cents: i64,
    illiquid_17: bool,
    over_indebted_19: bool,
    insolvency_occurred: bool,
    hgb_268_3_uncovered_deficit: bool,
    gmbhg_49_3_half_capital_loss: bool,
    gmbhg_30_stammkapital_breach: bool,
    stammkapital_margin_cents: i64,
    half_capital_margin_cents: i64,
    base_limit_days: i64,
    raw_deadline_ymd: i64,
    shifted_deadline_ymd: i64,
    bgb193_shift_days: i64,
    filing_margin_days_strict: i64,
    filing_margin_days_shifted: i64,
    pre_saninsfog_regime: bool,
    sorgfalt_ok: bool,
    disc_ok: bool,
    up_cons_ok: bool,
    ctd_266a6_active: bool,
}

#[inline]
fn normalize_state(input: &DirectorInsolvencyInput) -> NormalizedState {
    let due = if input.due_obligations_cents > 0 {
        input.due_obligations_cents
    } else {
        0
    };
    let liq = if input.liquid_assets_3w_cents > 0 {
        input.liquid_assets_3w_cents
    } else {
        0
    };
    let liq_days = if input.liquidity_gap_duration_days > 0 {
        input.liquidity_gap_duration_days
    } else {
        0
    };
    let assets = if input.assets_cents > 0 {
        input.assets_cents
    } else {
        0
    };
    let liab = if input.liabilities_cents > 0 {
        input.liabilities_cents
    } else {
        0
    };
    let sub19_2 = if input.subordinated_loans_19_2_cents > 0 {
        input.subordinated_loans_19_2_cents
    } else {
        0
    };
    let share_cap = if input.share_capital_cents > 1 {
        input.share_capital_cents
    } else {
        1
    };
    let equity_cents = input.equity_cents;
    let up_pay = if input.upstream_payment_cents > 0 {
        input.upstream_payment_cents
    } else {
        0
    };
    let sv_due = if input.sv_contribution_due_cents > 0 {
        input.sv_contribution_due_cents
    } else {
        0
    };
    let tax_due = if input.tax_claim_due_cents > 0 {
        input.tax_claim_due_cents
    } else {
        0
    };

    let trig_y = input.trigger_year.clamp(1900, 2400);
    let trig_m = input.trigger_month.clamp(1, 12);
    let trig_d = input.trigger_day.clamp(1, days_in_month(trig_y, trig_m));
    let days_elapsed = if input.days_since_insolvency > 0 {
        input.days_since_insolvency
    } else {
        0
    };
    let hmask = input.holiday_mask.clamp(0, 255);
    let as_of = if input.as_of_ymd > 0 {
        input.as_of_ymd
    } else {
        0
    };
    let ep_mode = if input.epistemic_mode == 1 { 1 } else { 0 };

    let eff_sorgfalt_ep = norm_ep(input.sorgfalt_epistemic);
    let eff_disc_ep = if input.self_disclosure_266a6_filed {
        norm_ep(input.disclosure_266a6_epistemic)
    } else {
        0
    };
    let eff_up_ep = if input.upstream_adequate_consideration {
        norm_ep(input.upstream_consideration_epistemic)
    } else {
        0
    };
    let eff_defer_ep = norm_ep(input.creditor_deferral_epistemic);

    let gap_cents = ((due as i128) - (liq as i128)).max(0) as i64;
    let liquidity_gap_bps = if due == 0 {
        0
    } else {
        (((gap_cents as i128) * 10_000) / (due as i128)) as i64
    };
    let gap_ge_10pct = due > 0 && (gap_cents as i128) * 10 >= (due as i128);
    let min_safe_liq = if due == 0 { 0 } else { due - ((due - 1) / 10) };
    let liquidity_margin_cents = if due == 0 {
        liq
    } else {
        ((liq as i128) - (min_safe_liq as i128)) as i64
    };

    let illiquid_17 = gap_ge_10pct
        && (liq_days > INSO_15A_ILLIQUIDITY_DAYS)
        && !burden_ok(eff_defer_ep, ep_mode);
    let net_liab = ((liab as i128) - (sub19_2 as i128)).max(0) as i64;
    let over_indebted_19 = (assets < net_liab) && !input.fortfuehrungsprognose_positive;
    let insolvency_occurred = illiquid_17 || over_indebted_19;

    let hgb_268_3_uncovered_deficit = equity_cents < 0;
    let stammkapital_margin_i128 =
        (equity_cents as i128) - (up_pay as i128) - (share_cap as i128);
    let half_capital_margin_i128 = (equity_cents as i128) * 2 - (share_cap as i128);
    let gmbhg_49_3_half_capital_loss = half_capital_margin_i128 < 0;
    let stammkapital_margin_cents = saturating_i128_to_i64(stammkapital_margin_i128);
    let half_capital_margin_cents = saturating_i128_to_i64(half_capital_margin_i128);
    let gmbhg_30_stammkapital_breach = up_pay > 0 && stammkapital_margin_i128 < 0;

    let base_limit_days = if !insolvency_occurred {
        0
    } else if illiquid_17 {
        INSO_15A_ILLIQUIDITY_DAYS
    } else {
        INSO_15A_OVERINDEBTEDNESS_DAYS
    };
    let trig_date = DateYMD {
        year: trig_y,
        month: trig_m,
        day: trig_d,
    };
    let raw_date = add_days(trig_date, base_limit_days);
    let shifted_date = if !insolvency_occurred {
        raw_date
    } else {
        bgb_193_shift(raw_date, 0, hmask)
    };
    let raw_deadline_ymd = raw_date.year * 10_000 + raw_date.month * 100 + raw_date.day;
    let shifted_deadline_ymd =
        shifted_date.year * 10_000 + shifted_date.month * 100 + shifted_date.day;
    let bgb193_shift_days = days_from_civil(shifted_date.year, shifted_date.month, shifted_date.day)
        - days_from_civil(raw_date.year, raw_date.month, raw_date.day);
    let filing_margin_days_strict = if !insolvency_occurred {
        0
    } else {
        base_limit_days - days_elapsed
    };
    let filing_margin_days_shifted = if !insolvency_occurred {
        0
    } else {
        (base_limit_days + bgb193_shift_days) - days_elapsed
    };

    let pre_saninsfog_regime = as_of < SANINSFOG_EFFECTIVE_YMD;
    let sorgfalt_ok = input.restructuring_measures_viable && burden_ok(eff_sorgfalt_ep, ep_mode);
    let disc_ok = input.self_disclosure_266a6_filed && burden_ok(eff_disc_ep, ep_mode);
    let up_cons_ok = input.upstream_adequate_consideration && burden_ok(eff_up_ep, ep_mode);
    let ctd_266a6_active = sv_due > 0 && disc_ok;

    NormalizedState {
        due,
        liq,
        liq_days,
        up_pay,
        sv_due,
        tax_due,
        days_elapsed,
        as_of,
        ep_mode,
        eff_sorgfalt_ep,
        eff_disc_ep,
        eff_defer_ep,
        gap_cents,
        liquidity_gap_bps,
        gap_ge_10pct,
        liquidity_margin_cents,
        illiquid_17,
        over_indebted_19,
        insolvency_occurred,
        hgb_268_3_uncovered_deficit,
        gmbhg_49_3_half_capital_loss,
        gmbhg_30_stammkapital_breach,
        stammkapital_margin_cents,
        half_capital_margin_cents,
        base_limit_days,
        raw_deadline_ymd,
        shifted_deadline_ymd,
        bgb193_shift_days,
        filing_margin_days_strict,
        filing_margin_days_shifted,
        pre_saninsfog_regime,
        sorgfalt_ok,
        disc_ok,
        up_cons_ok,
        ctd_266a6_active,
    }
}

#[derive(Debug, Clone, Copy)]
struct CornerStats {
    safe_corners_sv_count: i64,
    double_bind_corners_count: i64,
    tax_shield_corners_count: i64,
    upstream_liable_corners_count: i64,
}

#[inline]
fn eval_32_corners(input: &DirectorInsolvencyInput, st: &NormalizedState) -> CornerStats {
    let mut safe_corners_sv_count = 0i64;
    let mut double_bind_corners_count = 0i64;
    let mut tax_shield_corners_count = 0i64;
    let mut upstream_liable_corners_count = 0i64;

    let mut mask = 0i64;
    while mask < TOTAL_CORNERS {
        let c0 = (mask & 1) != 0;
        let c1 = ((mask >> 1) & 1) != 0;
        let c2 = ((mask >> 2) & 1) != 0;
        let c3 = ((mask >> 3) & 1) != 0;
        let c4 = ((mask >> 4) & 1) != 0;

        let effective_limit = st.base_limit_days + if c1 { st.bgb193_shift_days } else { 0 };
        let deadline_past = st.insolvency_occurred && (st.days_elapsed > effective_limit);
        let deadline_expired = st.insolvency_occurred
            && !input.petition_filed
            && ((st.days_elapsed > effective_limit)
                || (c2 && !input.restructuring_plan_certified && (st.days_elapsed > 0)));
        let timely_window = st.insolvency_occurred && !deadline_past && !deadline_expired;
        let sorgfalt_s2 = timely_window
            && st.sorgfalt_ok
            && (!c2 || input.restructuring_plan_certified || input.petition_filed);
        let pay_sv_obligation =
            (st.sv_due > 0) && (c3 || !input.sv_due_date_contested) && !st.disc_ok;

        let (pay_sv_forbidden, pay_tax_exempt_15b8) = if st.pre_saninsfog_regime {
            let sv_privileged = (input.petition_filed && input.provisional_admin_consent)
                || (input.enable_layer_b && sorgfalt_s2);
            let forbidden = st.insolvency_occurred && (st.sv_due > 0) && !sv_privileged;
            (forbidden, false)
        } else {
            let sv_privileged = (input.petition_filed && input.provisional_admin_consent)
                || (input.enable_layer_b
                    && c0
                    && timely_window
                    && (input.petition_filed || sorgfalt_s2));
            let forbidden = st.insolvency_occurred && (st.sv_due > 0) && !sv_privileged;
            let s1_tax = timely_window;
            let s2_tax = input.petition_filed && input.provisional_admin_appointed;
            let tax_exempt = st.insolvency_occurred
                && (st.tax_due > 0)
                && input.insolvency_opened_or_non_fault_rejection
                && (s1_tax || s2_tax);
            (forbidden, tax_exempt)
        };

        let pay_sv_double_bind = pay_sv_obligation && pay_sv_forbidden;
        let tax_exposure = st.insolvency_occurred && (st.tax_due > 0) && !pay_tax_exempt_15b8;
        let upstream_liable = if !c4 {
            (st.up_pay > 0) && !st.up_cons_ok && st.illiquid_17 && !sorgfalt_s2
        } else if !c2 {
            (st.up_pay > 0)
                && !st.up_cons_ok
                && (st.illiquid_17 || (st.gmbhg_30_stammkapital_breach && !sorgfalt_s2))
        } else {
            (st.up_pay > 0)
                && !st.up_cons_ok
                && (st.illiquid_17 || st.gmbhg_30_stammkapital_breach || st.insolvency_occurred)
        };

        let corner_sv_safe = !pay_sv_double_bind && !tax_exposure && !upstream_liable;

        if corner_sv_safe {
            safe_corners_sv_count += 1;
        }
        if pay_sv_double_bind {
            double_bind_corners_count += 1;
        }
        if pay_tax_exempt_15b8 {
            tax_shield_corners_count += 1;
        }
        if upstream_liable {
            upstream_liable_corners_count += 1;
        }

        mask += 1;
    }

    CornerStats {
        safe_corners_sv_count,
        double_bind_corners_count,
        tax_shield_corners_count,
        upstream_liable_corners_count,
    }
}

const HORTY_CASES_ILLIQUIDITY: [PrecedentCase; 3] = [
    PrecedentCase {
        case_id: 101,
        pro_mask: 3,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 102,
        pro_mask: 0,
        con_mask: 3,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 103,
        pro_mask: 0,
        con_mask: 5,
        verdict: 1,
    },
];

const HORTY_CASES_SORGFALT: [PrecedentCase; 3] = [
    PrecedentCase {
        case_id: 201,
        pro_mask: 11,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 202,
        pro_mask: 11,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 203,
        pro_mask: 0,
        con_mask: 5,
        verdict: 1,
    },
];

const HORTY_CASES_CRIMINAL: [PrecedentCase; 2] = [
    PrecedentCase {
        case_id: 301,
        pro_mask: 0,
        con_mask: 7,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 302,
        pro_mask: 10,
        con_mask: 1,
        verdict: 0,
    },
];

fn build_deontic_rules(
    input: &DirectorInsolvencyInput,
    st: &NormalizedState,
) -> [StaticNormRule; 12] {
    let admin_cons = input.petition_filed && input.provisional_admin_consent;
    let sorg_premise = if !(st.insolvency_occurred
        && st.sv_due > 0
        && input.restructuring_measures_viable
        && st.days_elapsed <= st.base_limit_days + st.bgb193_shift_days)
    {
        0
    } else {
        st.eff_sorgfalt_ep
    };

    let sv_active_premise = if st.insolvency_occurred && st.sv_due > 0 {
        3
    } else {
        0
    };

    let r1 = StaticNormRule {
        rule_id: 1,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PAY_SV,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: sv_active_premise,
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: SANINSFOG_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };

    let r2 = StaticNormRule {
        rule_id: 2,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PAY_SV,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: sv_active_premise,
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 20_201_231,
    };

    let (r3_pk, r3_env) = if st.sv_due == 0 {
        (0, -1)
    } else if input.sv_due_date_contested {
        (2, 3)
    } else {
        (3, -1)
    };
    let r3 = StaticNormRule {
        rule_id: 3,
        modality: Modality::Obligated.to_i64(),
        target_action: ACT_PAY_SV,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: r3_pk,
        premise_env_id: r3_env,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r4_pk = if st.sv_due > 0 && input.self_disclosure_266a6_filed {
        st.eff_disc_ep
    } else {
        0
    };
    let r4 = StaticNormRule {
        rule_id: 4,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_PAY_SV,
        priority_rank: 2500,
        defeats: if r4_pk == 0 { &[] } else { &[3] },
        is_contested_bridge: false,
        premise_kind: r4_pk,
        premise_env_id: 11,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r5_pk = if st.insolvency_occurred && st.sv_due > 0 && admin_cons {
        3
    } else {
        0
    };
    let r5 = StaticNormRule {
        rule_id: 5,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_PAY_SV,
        priority_rank: 2500,
        defeats: if r5_pk == 0 || st.pre_saninsfog_regime {
            &[]
        } else {
            &[1, 7]
        },
        is_contested_bridge: false,
        premise_kind: r5_pk,
        premise_env_id: -1,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: SANINSFOG_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };

    let r6 = StaticNormRule {
        rule_id: 6,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_PAY_SV,
        priority_rank: 2500,
        defeats: if sorg_premise == 0 || st.pre_saninsfog_regime || !input.enable_layer_b {
            &[]
        } else {
            &[1]
        },
        is_contested_bridge: sorg_premise == 3,
        premise_kind: sorg_premise,
        premise_env_id: if sorg_premise == 3 { 0 } else { 10 },
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerBRichterrecht,
        valid_from_ymd: SANINSFOG_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };

    let r7_pk = if st.insolvency_occurred
        && st.sv_due > 0
        && !input.petition_filed
        && (st.days_elapsed > st.base_limit_days)
    {
        3
    } else {
        0
    };
    let r7 = StaticNormRule {
        rule_id: 7,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PAY_SV,
        priority_rank: 2500,
        defeats: if r7_pk == 0 || st.pre_saninsfog_regime {
            &[]
        } else {
            &[6]
        },
        is_contested_bridge: false,
        premise_kind: r7_pk,
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: SANINSFOG_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };

    let r8_pk = if st.insolvency_occurred
        && st.sv_due > 0
        && st.days_elapsed <= st.base_limit_days
        && input.restructuring_measures_viable
    {
        st.eff_sorgfalt_ep
    } else {
        0
    };
    let r8 = StaticNormRule {
        rule_id: 8,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_PAY_SV,
        priority_rank: 2500,
        defeats: if r8_pk == 0 || !st.pre_saninsfog_regime || !input.enable_layer_b {
            &[]
        } else {
            &[2]
        },
        is_contested_bridge: false,
        premise_kind: r8_pk,
        premise_env_id: 10,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerBRichterrecht,
        valid_from_ymd: 0,
        valid_to_ymd: 20_201_231,
    };

    let r9 = StaticNormRule {
        rule_id: 9,
        modality: Modality::Liability.to_i64(),
        target_action: ACT_PAY_TAX,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if st.insolvency_occurred && st.tax_due > 0 {
            3
        } else {
            0
        },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r10_ok = st.insolvency_occurred
        && st.tax_due > 0
        && input.insolvency_opened_or_non_fault_rejection
        && (((st.days_elapsed <= st.base_limit_days)
            && (input.petition_filed || input.restructuring_measures_viable))
            || (input.petition_filed && input.provisional_admin_appointed));
    let r10 = StaticNormRule {
        rule_id: 10,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_PAY_TAX,
        priority_rank: 2500,
        defeats: if !r10_ok || st.pre_saninsfog_regime {
            &[]
        } else {
            &[9]
        },
        is_contested_bridge: false,
        premise_kind: if r10_ok { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: SANINSFOG_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };

    let r11_pk = if st.up_pay > 0
        && !st.up_cons_ok
        && (st.illiquid_17 || st.gmbhg_30_stammkapital_breach)
    {
        3
    } else {
        0
    };
    let r11 = StaticNormRule {
        rule_id: 11,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_UPSTREAM,
        priority_rank: 2500,
        defeats: if r11_pk == 0 { &[] } else { &[12] },
        is_contested_bridge: false,
        premise_kind: r11_pk,
        premise_env_id: 12,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r12 = StaticNormRule {
        rule_id: 12,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_UPSTREAM,
        priority_rank: 500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if input.charter_authorizes_upstream {
            3
        } else {
            0
        },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerCContract,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    [r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12]
}

#[inline]
const fn bit(cond: bool, shift: u32) -> i64 {
    if cond {
        1i64 << shift
    } else {
        0
    }
}

pub fn eval_director_insolvency_2026(input: DirectorInsolvencyInput) -> DirectorInsolvencyOutput {
    let st = normalize_state(&input);
    let corners = eval_32_corners(&input, &st);

    let ctx = EvalContext {
        mode: EpistemicMode::from_i64(st.ep_mode),
        as_of_ymd: st.as_of,
        enable_layer_b: input.enable_layer_b,
        enable_layer_c: input.enable_layer_c,
    };
    let rules = build_deontic_rules(&input, &st);
    let base_outcomes = eval_static_outcomes_ctx(ctx, &rules);
    let sv_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_PAY_SV);
    let tax_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_PAY_TAX);
    let up_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_UPSTREAM);

    let charter_clause_defeated_by_statute = base_outcomes[11] == RuleOutcome::Defeated;

    // Horty Space 1: Illiquidity (§ 17 InsO)
    let h1_pro = bit(st.due > 0 && !st.gap_ge_10pct, 0)
        | bit(st.liq_days <= INSO_15A_ILLIQUIDITY_DAYS, 1)
        | bit(st.eff_defer_ep == 3, 2)
        | bit(input.restructuring_measures_viable, 3);
    let h1_con = bit(st.gap_ge_10pct, 0)
        | bit(st.liq_days > INSO_15A_ILLIQUIDITY_DAYS, 1)
        | bit(st.due > 0 && st.liq == 0, 2)
        | bit(st.eff_defer_ep == 0, 3);
    let h1_out = eval_horty_slice(&HORTY_CASES_ILLIQUIDITY, h1_pro, h1_con);

    // Horty Space 2: Sorgfalt (§ 15b(2) InsO)
    let h2_pro = bit(
        !st.insolvency_occurred
            || st.days_elapsed <= st.base_limit_days + st.bgb193_shift_days,
        0,
    ) | bit(
        input.restructuring_measures_viable && st.eff_sorgfalt_ep == 3,
        1,
    ) | bit(input.petition_filed && input.provisional_admin_consent, 2)
        | bit(st.sv_due > 0 && input.petition_filed, 3)
        | bit(st.disc_ok, 4);
    let h2_con = bit(
        st.insolvency_occurred && st.days_elapsed > st.base_limit_days && !input.petition_filed,
        0,
    ) | bit(st.up_pay > 0 && !st.up_cons_ok, 1)
        | bit(
            st.eff_sorgfalt_ep != 3 && !(input.petition_filed && input.provisional_admin_consent),
            2,
        );
    let h2_out = eval_horty_slice(&HORTY_CASES_SORGFALT, h2_pro, h2_con);

    // Horty Space 3: Criminal (§ 266a StGB)
    let h3_pro = bit(st.sv_due == 0, 0)
        | bit(st.disc_ok, 1)
        | bit(input.petition_filed && input.provisional_admin_appointed, 2)
        | bit(st.due > 0 && st.liq == 0 && st.sv_due > 0, 3);
    let h3_con = bit(st.sv_due > 0 && !st.disc_ok, 0)
        | bit(st.up_pay > 0 && st.sv_due > 0, 1)
        | bit(st.sv_due > 0 && !input.self_disclosure_266a6_filed, 2)
        | bit(
            st.insolvency_occurred && st.days_elapsed > st.base_limit_days && !input.petition_filed,
            3,
        );
    let h3_out = eval_horty_slice(&HORTY_CASES_CRIMINAL, h3_pro, h3_con);

    let missing_evidence_mask = bit(
        st.insolvency_occurred && !input.petition_filed && input.sorgfalt_epistemic == 1,
        0,
    ) | bit(
        st.sv_due > 0 && input.self_disclosure_266a6_filed && input.disclosure_266a6_epistemic == 1,
        1,
    ) | bit(
        st.up_pay > 0
            && input.upstream_adequate_consideration
            && input.upstream_consideration_epistemic == 1,
        2,
    ) | bit(
        st.gap_ge_10pct && st.liq_days > INSO_15A_ILLIQUIDITY_DAYS && input.creditor_deferral_epistemic == 1,
        3,
    );
    let missing_evidence_count = (missing_evidence_mask as u64).count_ones() as i64;

    DirectorInsolvencyOutput {
        liquidity_gap_cents: st.gap_cents,
        liquidity_gap_bps: st.liquidity_gap_bps,
        gap_ge_10pct: st.gap_ge_10pct,
        liquidity_margin_cents: st.liquidity_margin_cents,
        illiquid_17: st.illiquid_17,
        over_indebted_19: st.over_indebted_19,
        insolvency_occurred: st.insolvency_occurred,
        hgb_268_3_uncovered_deficit: st.hgb_268_3_uncovered_deficit,
        gmbhg_49_3_half_capital_loss: st.gmbhg_49_3_half_capital_loss,
        gmbhg_30_stammkapital_breach: st.gmbhg_30_stammkapital_breach,
        stammkapital_margin_cents: st.stammkapital_margin_cents,
        half_capital_margin_cents: st.half_capital_margin_cents,
        base_limit_days: st.base_limit_days,
        raw_deadline_ymd: st.raw_deadline_ymd,
        shifted_deadline_ymd: st.shifted_deadline_ymd,
        bgb193_shift_days: st.bgb193_shift_days,
        filing_margin_days_strict: st.filing_margin_days_strict,
        filing_margin_days_shifted: st.filing_margin_days_shifted,
        pre_saninsfog_regime: st.pre_saninsfog_regime,
        charter_clause_defeated_by_statute,
        ctd_266a6_active: st.ctd_266a6_active,
        safe_corners_sv_count: corners.safe_corners_sv_count,
        double_bind_corners_count: corners.double_bind_corners_count,
        tax_shield_corners_count: corners.tax_shield_corners_count,
        upstream_liable_corners_count: corners.upstream_liable_corners_count,
        universally_safe_all_32_corners: corners.safe_corners_sv_count == TOTAL_CORNERS,
        sv_double_bind_strict: corners.double_bind_corners_count == TOTAL_CORNERS,
        sv_double_bind_possible: corners.double_bind_corners_count > 0,
        deontic_sv_strict_double_bind: sv_st.normative_deadlock_strict,
        deontic_sv_possible_double_bind: sv_st.normative_deadlock_possible,
        deontic_tax_shielded_strict: tax_st.strict_permitted && !tax_st.strict_liability,
        deontic_upstream_forbidden_strict: up_st.strict_forbidden,
        horty_illiquidity_cls: h1_out.classification,
        horty_sorgfalt_cls: h2_out.classification,
        horty_sorgfalt_delta_cost: h2_out.delta_cost,
        horty_criminal_cls: h3_out.classification,
        missing_evidence_mask,
        missing_evidence_count,
    }
}

#[inline]
const fn mask_cost_cents(act_mask: i64) -> i64 {
    (if (act_mask & 1) != 0 {
        SURVIVAL_COST_BIT0_PETITION_15A_CENTS
    } else {
        0
    }) + (if (act_mask & 2) != 0 {
        SURVIVAL_COST_BIT1_ADMIN_CONSENT_15B2S3_CENTS
    } else {
        0
    }) + (if (act_mask & 4) != 0 {
        SURVIVAL_COST_BIT2_DISCLOSURE_266A6_CENTS
    } else {
        0
    }) + (if (act_mask & 8) != 0 {
        SURVIVAL_COST_BIT3_HALT_UPSTREAM_CENTS
    } else {
        0
    }) + (if (act_mask & 16) != 0 {
        SURVIVAL_COST_BIT4_CERTIFY_PLAN_CENTS
    } else {
        0
    })
}

#[inline]
fn apply_survival_mask(
    input: &DirectorInsolvencyInput,
    act_mask: i64,
) -> DirectorInsolvencyInput {
    let mut patched = *input;
    if (act_mask & 1) != 0 {
        patched.petition_filed = true;
    }
    if (act_mask & 2) != 0 {
        patched.provisional_admin_appointed = true;
        patched.provisional_admin_consent = true;
    }
    if (act_mask & 4) != 0 {
        patched.self_disclosure_266a6_filed = true;
        patched.disclosure_266a6_epistemic = 3;
    }
    if (act_mask & 8) != 0 {
        patched.upstream_payment_cents = 0;
    }
    if (act_mask & 16) != 0 {
        patched.restructuring_measures_viable = true;
        patched.restructuring_plan_certified = true;
        patched.sorgfalt_epistemic = 3;
    }
    patched
}

pub fn synthesize_survival_plan_c1(input: DirectorInsolvencyInput) -> SurvivalPlanOutput {
    let base_st = normalize_state(&input);
    let base_corners = eval_32_corners(&input, &base_st);
    let safe_before = base_corners.safe_corners_sv_count;

    if safe_before == TOTAL_CORNERS {
        return SurvivalPlanOutput {
            found: true,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: safe_before,
            safe_corners_after: safe_before,
            double_bind_corners_after: base_corners.double_bind_corners_count,
            universally_safe_after: true,
        };
    }

    let mut best: Option<(i64, i64, CornerStats)> = None;
    let mut act_mask = 1i64;
    while act_mask < TOTAL_CORNERS {
        if (act_mask & 2) != 0 && (act_mask & 1) == 0 && !input.petition_filed {
            act_mask += 1;
            continue;
        }
        let cost = mask_cost_cents(act_mask);
        if let Some((best_cost, best_mask, _)) = best {
            if cost > best_cost || (cost == best_cost && act_mask >= best_mask) {
                act_mask += 1;
                continue;
            }
        }
        let patched = apply_survival_mask(&input, act_mask);
        let st = normalize_state(&patched);
        let corners = eval_32_corners(&patched, &st);
        if corners.safe_corners_sv_count == TOTAL_CORNERS {
            best = Some((cost, act_mask, corners));
        }
        act_mask += 1;
    }

    match best {
        Some((best_cost, best_mask, corners)) => SurvivalPlanOutput {
            found: true,
            action_mask: best_mask,
            total_cost_cents: best_cost,
            safe_corners_before: safe_before,
            safe_corners_after: corners.safe_corners_sv_count,
            double_bind_corners_after: corners.double_bind_corners_count,
            universally_safe_after: true,
        },
        None => SurvivalPlanOutput {
            found: false,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: safe_before,
            safe_corners_after: base_corners.safe_corners_sv_count,
            double_bind_corners_after: base_corners.double_bind_corners_count,
            universally_safe_after: false,
        },
    }
}

pub fn scan_cluster1_phase_grid(req: PhaseGridRequest) -> PhaseGridResult {
    let max_day = req.max_day.clamp(1, 60);
    let day_step = req.day_step.clamp(1, 10);
    let max_gap_bps = req.max_gap_bps.clamp(100, 10_000);
    let bps_step = req.bps_step.clamp(25, 1_000);

    let mut day_values = Vec::new();
    let mut d = 0i64;
    while d <= max_day {
        day_values.push(d);
        d += day_step;
    }

    let mut bps_values = Vec::new();
    let mut g = 0i64;
    while g <= max_gap_bps {
        bps_values.push(g);
        g += bps_step;
    }

    let base_due = if req.base_input.due_obligations_cents > 0 {
        req.base_input.due_obligations_cents
    } else {
        10_000_000
    };

    let mut cells = Vec::with_capacity(day_values.len() * bps_values.len());
    let mut universally_safe_cells = 0i64;
    let mut strict_double_bind_cells = 0i64;
    let mut possible_double_bind_cells = 0i64;

    for &day in &day_values {
        let mut cached: [Option<DirectorInsolvencyOutput>; 2] = [None; 2];
        for &gap_bps in &bps_values {
            let liq = (((base_due as i128) * ((10_000 - gap_bps) as i128)) / 10_000) as i64;
            let gap_cents = ((base_due as i128) - (liq as i128)).max(0) as i64;
            let gap_ge_10pct = (gap_cents as i128) * 10 >= (base_due as i128);
            let slot = gap_ge_10pct as usize;

            let out = match cached[slot] {
                Some(out) => out,
                None => {
                    let mut cell_in = req.base_input;
                    cell_in.due_obligations_cents = base_due;
                    cell_in.liquid_assets_3w_cents = liq;
                    cell_in.days_since_insolvency = day;
                    let evaluated = eval_director_insolvency_2026(cell_in);
                    cached[slot] = Some(evaluated);
                    evaluated
                }
            };
            if out.universally_safe_all_32_corners {
                universally_safe_cells += 1;
            }
            if out.sv_double_bind_strict {
                strict_double_bind_cells += 1;
            }
            if out.sv_double_bind_possible {
                possible_double_bind_cells += 1;
            }
            cells.push(PhaseGridCell {
                days_since_insolvency: day,
                gap_bps,
                illiquid_17: out.illiquid_17,
                insolvency_occurred: out.insolvency_occurred,
                safe_corners_sv_count: out.safe_corners_sv_count,
                double_bind_corners_count: out.double_bind_corners_count,
                tax_shield_corners_count: out.tax_shield_corners_count,
                upstream_liable_corners_count: out.upstream_liable_corners_count,
                universally_safe_all_32_corners: out.universally_safe_all_32_corners,
                sv_double_bind_strict: out.sv_double_bind_strict,
                sv_double_bind_possible: out.sv_double_bind_possible,
                deontic_sv_strict_double_bind: out.deontic_sv_strict_double_bind,
                deontic_sv_possible_double_bind: out.deontic_sv_possible_double_bind,
                horty_sorgfalt_cls: out.horty_sorgfalt_cls,
            });
        }
    }

    let base_out = eval_director_insolvency_2026(req.base_input);
    let cliff_deadline_days = if base_out.base_limit_days > 0 {
        base_out.base_limit_days
    } else {
        INSO_15A_ILLIQUIDITY_DAYS
    };

    PhaseGridResult {
        total_cells: cells.len() as i64,
        day_values,
        bps_values,
        cells,
        universally_safe_cells,
        strict_double_bind_cells,
        possible_double_bind_cells,
        cliff_10pct_bps: 1_000,
        cliff_deadline_days,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    extern crate std;

    const fn base_c1_01() -> DirectorInsolvencyInput {
        DirectorInsolvencyInput {
            due_obligations_cents: 10_000_000,
            liquid_assets_3w_cents: 8_500_000,
            liquidity_gap_duration_days: 25,
            assets_cents: 50_000_000,
            liabilities_cents: 40_000_000,
            subordinated_loans_19_2_cents: 0,
            fortfuehrungsprognose_positive: true,
            share_capital_cents: 2_500_000,
            equity_cents: 10_000_000,
            upstream_payment_cents: 0,
            upstream_adequate_consideration: false,
            charter_authorizes_upstream: false,
            trigger_year: 2026,
            trigger_month: 5,
            trigger_day: 14,
            days_since_insolvency: 10,
            holiday_mask: 0,
            petition_filed: false,
            provisional_admin_appointed: false,
            provisional_admin_consent: false,
            restructuring_measures_viable: true,
            restructuring_plan_certified: false,
            sv_contribution_due_cents: 2_000_000,
            sv_due_date_contested: false,
            tax_claim_due_cents: 1_500_000,
            self_disclosure_266a6_filed: false,
            insolvency_opened_or_non_fault_rejection: true,
            as_of_ymd: 20_261_209,
            epistemic_mode: 1,
            enable_layer_b: true,
            enable_layer_c: true,
            sorgfalt_epistemic: 3,
            disclosure_266a6_epistemic: 3,
            upstream_consideration_epistemic: 0,
            creditor_deferral_epistemic: 0,
        }
    }

    const fn base_eval_c1_01() -> DirectorInsolvencyOutput {
        DirectorInsolvencyOutput {
            liquidity_gap_cents: 1_500_000,
            liquidity_gap_bps: 1500,
            gap_ge_10pct: true,
            liquidity_margin_cents: -500_001,
            illiquid_17: true,
            over_indebted_19: false,
            insolvency_occurred: true,
            hgb_268_3_uncovered_deficit: false,
            gmbhg_49_3_half_capital_loss: false,
            gmbhg_30_stammkapital_breach: false,
            stammkapital_margin_cents: 7_500_000,
            half_capital_margin_cents: 17_500_000,
            base_limit_days: 21,
            raw_deadline_ymd: 20_260_604,
            shifted_deadline_ymd: 20_260_604,
            bgb193_shift_days: 0,
            filing_margin_days_strict: 11,
            filing_margin_days_shifted: 11,
            pre_saninsfog_regime: false,
            charter_clause_defeated_by_statute: false,
            ctd_266a6_active: false,
            safe_corners_sv_count: 8,
            double_bind_corners_count: 24,
            tax_shield_corners_count: 16,
            upstream_liable_corners_count: 0,
            universally_safe_all_32_corners: false,
            sv_double_bind_strict: false,
            sv_double_bind_possible: true,
            deontic_sv_strict_double_bind: false,
            deontic_sv_possible_double_bind: true,
            deontic_tax_shielded_strict: true,
            deontic_upstream_forbidden_strict: false,
            horty_illiquidity_cls: 3,
            horty_sorgfalt_cls: 3,
            horty_sorgfalt_delta_cost: 1,
            horty_criminal_cls: 3,
            missing_evidence_mask: 0,
            missing_evidence_count: 0,
        }
    }

    const fn safe_base_eval(gap: i64, bps: i64, margin: i64) -> DirectorInsolvencyOutput {
        DirectorInsolvencyOutput {
            liquidity_gap_cents: gap,
            liquidity_gap_bps: bps,
            gap_ge_10pct: false,
            liquidity_margin_cents: margin,
            illiquid_17: false,
            over_indebted_19: false,
            insolvency_occurred: false,
            hgb_268_3_uncovered_deficit: false,
            gmbhg_49_3_half_capital_loss: false,
            gmbhg_30_stammkapital_breach: false,
            stammkapital_margin_cents: 7_500_000,
            half_capital_margin_cents: 17_500_000,
            base_limit_days: 0,
            raw_deadline_ymd: 20_260_514,
            shifted_deadline_ymd: 20_260_514,
            bgb193_shift_days: 0,
            filing_margin_days_strict: 0,
            filing_margin_days_shifted: 0,
            pre_saninsfog_regime: false,
            charter_clause_defeated_by_statute: false,
            ctd_266a6_active: false,
            safe_corners_sv_count: 32,
            double_bind_corners_count: 0,
            tax_shield_corners_count: 0,
            upstream_liable_corners_count: 0,
            universally_safe_all_32_corners: true,
            sv_double_bind_strict: false,
            sv_double_bind_possible: false,
            deontic_sv_strict_double_bind: false,
            deontic_sv_possible_double_bind: false,
            deontic_tax_shielded_strict: false,
            deontic_upstream_forbidden_strict: false,
            horty_illiquidity_cls: 3,
            horty_sorgfalt_cls: 3,
            horty_sorgfalt_delta_cost: 1,
            horty_criminal_cls: 3,
            missing_evidence_mask: 0,
            missing_evidence_count: 0,
        }
    }

    const fn safe_synth_0() -> SurvivalPlanOutput {
        SurvivalPlanOutput {
            found: true,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: 32,
            safe_corners_after: 32,
            double_bind_corners_after: 0,
            universally_safe_after: true,
        }
    }

    #[test]
    fn test_all_24_cluster1_golden_fixtures() {
        let fixtures: [(
            &str,
            DirectorInsolvencyInput,
            DirectorInsolvencyOutput,
            SurvivalPlanOutput,
        ); 24] = [
            // C1-01
            (
                "C1-01",
                base_c1_01(),
                base_eval_c1_01(),
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 5,
                    total_cost_cents: 600_000,
                    safe_corners_before: 8,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-02
            (
                "C1-02",
                DirectorInsolvencyInput {
                    days_since_insolvency: 22,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    filing_margin_days_strict: -1,
                    filing_margin_days_shifted: -1,
                    safe_corners_sv_count: 0,
                    double_bind_corners_count: 32,
                    tax_shield_corners_count: 0,
                    sv_double_bind_strict: true,
                    deontic_sv_strict_double_bind: true,
                    deontic_tax_shielded_strict: false,
                    horty_sorgfalt_delta_cost: 3,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 3,
                    total_cost_cents: 800_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-03
            (
                "C1-03",
                DirectorInsolvencyInput {
                    liquid_assets_3w_cents: 9_000_001,
                    ..base_c1_01()
                },
                safe_base_eval(999_999, 999, 0),
                safe_synth_0(),
            ),
            // C1-04
            (
                "C1-04",
                DirectorInsolvencyInput {
                    liquid_assets_3w_cents: 9_000_000,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    liquidity_gap_cents: 1_000_000,
                    liquidity_gap_bps: 1000,
                    liquidity_margin_cents: -1,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 5,
                    total_cost_cents: 600_000,
                    safe_corners_before: 8,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-05
            (
                "C1-05",
                DirectorInsolvencyInput {
                    liquidity_gap_duration_days: 21,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    gap_ge_10pct: true,
                    ..safe_base_eval(1_500_000, 1500, -500_001)
                },
                safe_synth_0(),
            ),
            // C1-06
            (
                "C1-06",
                DirectorInsolvencyInput {
                    days_since_insolvency: 22,
                    holiday_mask: 1,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    shifted_deadline_ymd: 20_260_605,
                    bgb193_shift_days: 1,
                    filing_margin_days_strict: -1,
                    filing_margin_days_shifted: 0,
                    safe_corners_sv_count: 4,
                    double_bind_corners_count: 28,
                    tax_shield_corners_count: 8,
                    deontic_sv_strict_double_bind: true,
                    deontic_tax_shielded_strict: false,
                    horty_sorgfalt_delta_cost: 2,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 3,
                    total_cost_cents: 800_000,
                    safe_corners_before: 4,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-07
            (
                "C1-07",
                DirectorInsolvencyInput {
                    days_since_insolvency: 22,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    filing_margin_days_strict: -1,
                    filing_margin_days_shifted: -1,
                    safe_corners_sv_count: 0,
                    double_bind_corners_count: 32,
                    tax_shield_corners_count: 0,
                    sv_double_bind_strict: true,
                    deontic_sv_strict_double_bind: true,
                    deontic_tax_shielded_strict: false,
                    horty_sorgfalt_delta_cost: 3,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 3,
                    total_cost_cents: 800_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-08
            (
                "C1-08",
                DirectorInsolvencyInput {
                    liquid_assets_3w_cents: 9_500_000,
                    assets_cents: 30_000_000,
                    fortfuehrungsprognose_positive: false,
                    days_since_insolvency: 30,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    liquidity_gap_cents: 500_000,
                    liquidity_gap_bps: 500,
                    gap_ge_10pct: false,
                    liquidity_margin_cents: 499_999,
                    illiquid_17: false,
                    over_indebted_19: true,
                    base_limit_days: 42,
                    raw_deadline_ymd: 20_260_625,
                    shifted_deadline_ymd: 20_260_625,
                    filing_margin_days_strict: 12,
                    filing_margin_days_shifted: 12,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 5,
                    total_cost_cents: 600_000,
                    safe_corners_before: 8,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-09
            (
                "C1-09",
                DirectorInsolvencyInput {
                    liquid_assets_3w_cents: 9_500_000,
                    assets_cents: 30_000_000,
                    subordinated_loans_19_2_cents: 15_000_000,
                    fortfuehrungsprognose_positive: false,
                    ..base_c1_01()
                },
                safe_base_eval(500_000, 500, 499_999),
                safe_synth_0(),
            ),
            // C1-10
            (
                "C1-10",
                DirectorInsolvencyInput {
                    assets_cents: 30_000_000,
                    fortfuehrungsprognose_positive: false,
                    days_since_insolvency: 25,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    over_indebted_19: true,
                    filing_margin_days_strict: -4,
                    filing_margin_days_shifted: -4,
                    safe_corners_sv_count: 0,
                    double_bind_corners_count: 32,
                    tax_shield_corners_count: 0,
                    sv_double_bind_strict: true,
                    deontic_sv_strict_double_bind: true,
                    deontic_tax_shielded_strict: false,
                    horty_sorgfalt_delta_cost: 3,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 3,
                    total_cost_cents: 800_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-11
            (
                "C1-11",
                DirectorInsolvencyInput {
                    days_since_insolvency: 22,
                    petition_filed: true,
                    provisional_admin_appointed: true,
                    provisional_admin_consent: true,
                    self_disclosure_266a6_filed: true,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    filing_margin_days_strict: -1,
                    filing_margin_days_shifted: -1,
                    ctd_266a6_active: true,
                    safe_corners_sv_count: 32,
                    double_bind_corners_count: 0,
                    tax_shield_corners_count: 32,
                    universally_safe_all_32_corners: true,
                    sv_double_bind_possible: false,
                    deontic_sv_possible_double_bind: false,
                    ..base_eval_c1_01()
                },
                safe_synth_0(),
            ),
            // C1-12
            (
                "C1-12",
                DirectorInsolvencyInput {
                    petition_filed: true,
                    self_disclosure_266a6_filed: true,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    ctd_266a6_active: true,
                    safe_corners_sv_count: 32,
                    double_bind_corners_count: 0,
                    tax_shield_corners_count: 32,
                    universally_safe_all_32_corners: true,
                    sv_double_bind_possible: false,
                    deontic_sv_possible_double_bind: false,
                    horty_sorgfalt_cls: 0,
                    horty_sorgfalt_delta_cost: 0,
                    ..base_eval_c1_01()
                },
                safe_synth_0(),
            ),
            // C1-13
            (
                "C1-13",
                DirectorInsolvencyInput {
                    liquid_assets_3w_cents: 9_500_000,
                    assets_cents: 60_000_000,
                    equity_cents: 3_000_000,
                    upstream_payment_cents: 500_001,
                    charter_authorizes_upstream: true,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    gmbhg_30_stammkapital_breach: true,
                    stammkapital_margin_cents: -1,
                    half_capital_margin_cents: 3_500_000,
                    charter_clause_defeated_by_statute: true,
                    safe_corners_sv_count: 16,
                    upstream_liable_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    deontic_upstream_forbidden_strict: true,
                    horty_sorgfalt_delta_cost: 2,
                    horty_criminal_cls: 1,
                    ..safe_base_eval(500_000, 500, 499_999)
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 8,
                    total_cost_cents: 50_000,
                    safe_corners_before: 16,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-14
            (
                "C1-14",
                DirectorInsolvencyInput {
                    liquid_assets_3w_cents: 9_500_000,
                    equity_cents: -1,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    hgb_268_3_uncovered_deficit: true,
                    gmbhg_49_3_half_capital_loss: true,
                    stammkapital_margin_cents: -2_500_001,
                    half_capital_margin_cents: -2_500_002,
                    ..safe_base_eval(500_000, 500, 499_999)
                },
                safe_synth_0(),
            ),
            // C1-15
            (
                "C1-15",
                DirectorInsolvencyInput {
                    restructuring_plan_certified: true,
                    as_of_ymd: 20_190_615,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    pre_saninsfog_regime: true,
                    safe_corners_sv_count: 0,
                    double_bind_corners_count: 0,
                    tax_shield_corners_count: 0,
                    sv_double_bind_possible: false,
                    deontic_sv_possible_double_bind: false,
                    deontic_tax_shielded_strict: false,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: false,
                    action_mask: 0,
                    total_cost_cents: 0,
                    safe_corners_before: 0,
                    safe_corners_after: 0,
                    double_bind_corners_after: 0,
                    universally_safe_after: false,
                },
            ),
            // C1-16
            (
                "C1-16",
                DirectorInsolvencyInput {
                    restructuring_plan_certified: true,
                    enable_layer_b: false,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    safe_corners_sv_count: 0,
                    double_bind_corners_count: 32,
                    tax_shield_corners_count: 32,
                    sv_double_bind_strict: true,
                    deontic_sv_strict_double_bind: true,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 4,
                    total_cost_cents: 100_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-17
            (
                "C1-17",
                DirectorInsolvencyInput {
                    tax_claim_due_cents: 0,
                    sorgfalt_epistemic: 1,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    safe_corners_sv_count: 0,
                    double_bind_corners_count: 32,
                    tax_shield_corners_count: 0,
                    sv_double_bind_strict: true,
                    deontic_sv_strict_double_bind: true,
                    deontic_tax_shielded_strict: false,
                    horty_sorgfalt_delta_cost: 3,
                    missing_evidence_mask: 1,
                    missing_evidence_count: 1,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 4,
                    total_cost_cents: 100_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-18
            (
                "C1-18",
                DirectorInsolvencyInput {
                    tax_claim_due_cents: 0,
                    epistemic_mode: 0,
                    sorgfalt_epistemic: 1,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    tax_shield_corners_count: 0,
                    deontic_tax_shielded_strict: false,
                    horty_sorgfalt_delta_cost: 3,
                    missing_evidence_mask: 1,
                    missing_evidence_count: 1,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 4,
                    total_cost_cents: 100_000,
                    safe_corners_before: 8,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-19
            (
                "C1-19",
                DirectorInsolvencyInput {
                    self_disclosure_266a6_filed: true,
                    disclosure_266a6_epistemic: 1,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    missing_evidence_mask: 2,
                    missing_evidence_count: 1,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 5,
                    total_cost_cents: 600_000,
                    safe_corners_before: 8,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-20
            (
                "C1-20",
                DirectorInsolvencyInput {
                    creditor_deferral_epistemic: 3,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    gap_ge_10pct: true,
                    ..safe_base_eval(1_500_000, 1500, -500_001)
                },
                safe_synth_0(),
            ),
            // C1-21
            (
                "C1-21",
                DirectorInsolvencyInput {
                    petition_filed: true,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    safe_corners_sv_count: 16,
                    double_bind_corners_count: 16,
                    tax_shield_corners_count: 32,
                    horty_sorgfalt_cls: 0,
                    horty_sorgfalt_delta_cost: 0,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 4,
                    total_cost_cents: 100_000,
                    safe_corners_before: 16,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-22
            (
                "C1-22",
                DirectorInsolvencyInput {
                    upstream_payment_cents: 100_000,
                    days_since_insolvency: 25,
                    sorgfalt_epistemic: 0,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    stammkapital_margin_cents: 7_400_000,
                    filing_margin_days_strict: -4,
                    filing_margin_days_shifted: -4,
                    safe_corners_sv_count: 0,
                    double_bind_corners_count: 32,
                    tax_shield_corners_count: 0,
                    upstream_liable_corners_count: 32,
                    sv_double_bind_strict: true,
                    deontic_sv_strict_double_bind: true,
                    deontic_tax_shielded_strict: false,
                    deontic_upstream_forbidden_strict: true,
                    horty_sorgfalt_cls: 1,
                    horty_sorgfalt_delta_cost: 6,
                    horty_criminal_cls: 1,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 11,
                    total_cost_cents: 850_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-23
            (
                "C1-23",
                DirectorInsolvencyInput {
                    trigger_month: 10,
                    trigger_day: 28,
                    days_since_insolvency: 22,
                    holiday_mask: 1,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    raw_deadline_ymd: 20_261_118,
                    shifted_deadline_ymd: 20_261_119,
                    bgb193_shift_days: 1,
                    filing_margin_days_strict: -1,
                    filing_margin_days_shifted: 0,
                    safe_corners_sv_count: 4,
                    double_bind_corners_count: 28,
                    tax_shield_corners_count: 8,
                    deontic_sv_strict_double_bind: true,
                    deontic_tax_shielded_strict: false,
                    horty_sorgfalt_delta_cost: 2,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: true,
                    action_mask: 3,
                    total_cost_cents: 800_000,
                    safe_corners_before: 4,
                    safe_corners_after: 32,
                    double_bind_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C1-24
            (
                "C1-24",
                DirectorInsolvencyInput {
                    petition_filed: true,
                    self_disclosure_266a6_filed: true,
                    insolvency_opened_or_non_fault_rejection: false,
                    ..base_c1_01()
                },
                DirectorInsolvencyOutput {
                    ctd_266a6_active: true,
                    safe_corners_sv_count: 0,
                    double_bind_corners_count: 0,
                    tax_shield_corners_count: 0,
                    sv_double_bind_possible: false,
                    deontic_sv_possible_double_bind: false,
                    deontic_tax_shielded_strict: false,
                    horty_sorgfalt_cls: 0,
                    horty_sorgfalt_delta_cost: 0,
                    ..base_eval_c1_01()
                },
                SurvivalPlanOutput {
                    found: false,
                    action_mask: 0,
                    total_cost_cents: 0,
                    safe_corners_before: 0,
                    safe_corners_after: 0,
                    double_bind_corners_after: 0,
                    universally_safe_after: false,
                },
            ),
        ];

        for (id, inp, exp_eval, exp_synth) in fixtures {
            let got_eval = eval_director_insolvency_2026(inp);
            assert_eq!(got_eval, exp_eval, "eval mismatch on {id}");
            let got_synth = synthesize_survival_plan_c1(inp);
            assert_eq!(got_synth, exp_synth, "synth mismatch on {id}");
        }
    }

    #[test]
    fn test_phase_grid_and_latency_budget() {
        let req = PhaseGridRequest {
            base_input: base_c1_01(),
            max_day: 45,
            day_step: 3,
            max_gap_bps: 2000,
            bps_step: 100,
        };
        let grid = scan_cluster1_phase_grid(req);
        assert_eq!(grid.day_values.len(), 16);
        assert_eq!(grid.bps_values.len(), 21);
        assert_eq!(grid.total_cells, 336);
        assert_eq!(grid.cliff_10pct_bps, 1000);
        assert_eq!(grid.cliff_deadline_days, 21);
        assert!(grid.universally_safe_cells > 0);
        assert!(grid.strict_double_bind_cells > 0);
        assert!(grid.possible_double_bind_cells >= grid.strict_double_bind_cells);

        let inp = base_c1_01();
        let t0 = std::time::Instant::now();
        let mut acc = 0i64;
        for _ in 0..1000 {
            let out = eval_director_insolvency_2026(inp);
            acc += out.safe_corners_sv_count;
        }
        let elapsed_us = t0.elapsed().as_micros() / 1000;
        assert_eq!(acc, 8000);
        assert!(
            elapsed_us < 50,
            "expected <50 us avg per eval, got {elapsed_us} us"
        );
    }

    fn naive_scan_cluster1_phase_grid(req: PhaseGridRequest) -> PhaseGridResult {
        let max_day = req.max_day.clamp(1, 60);
        let day_step = req.day_step.clamp(1, 10);
        let max_gap_bps = req.max_gap_bps.clamp(100, 10_000);
        let bps_step = req.bps_step.clamp(25, 1_000);

        let mut day_values = Vec::new();
        let mut d = 0i64;
        while d <= max_day {
            day_values.push(d);
            d += day_step;
        }

        let mut bps_values = Vec::new();
        let mut g = 0i64;
        while g <= max_gap_bps {
            bps_values.push(g);
            g += bps_step;
        }

        let base_due = if req.base_input.due_obligations_cents > 0 {
            req.base_input.due_obligations_cents
        } else {
            10_000_000
        };

        let mut cells = Vec::with_capacity(day_values.len() * bps_values.len());
        let mut universally_safe_cells = 0i64;
        let mut strict_double_bind_cells = 0i64;
        let mut possible_double_bind_cells = 0i64;

        for &day in &day_values {
            for &gap_bps in &bps_values {
                let mut cell_in = req.base_input;
                cell_in.due_obligations_cents = base_due;
                cell_in.liquid_assets_3w_cents =
                    (((base_due as i128) * ((10_000 - gap_bps) as i128)) / 10_000) as i64;
                cell_in.days_since_insolvency = day;

                let out = eval_director_insolvency_2026(cell_in);
                if out.universally_safe_all_32_corners {
                    universally_safe_cells += 1;
                }
                if out.sv_double_bind_strict {
                    strict_double_bind_cells += 1;
                }
                if out.sv_double_bind_possible {
                    possible_double_bind_cells += 1;
                }
                cells.push(PhaseGridCell {
                    days_since_insolvency: day,
                    gap_bps,
                    illiquid_17: out.illiquid_17,
                    insolvency_occurred: out.insolvency_occurred,
                    safe_corners_sv_count: out.safe_corners_sv_count,
                    double_bind_corners_count: out.double_bind_corners_count,
                    tax_shield_corners_count: out.tax_shield_corners_count,
                    upstream_liable_corners_count: out.upstream_liable_corners_count,
                    universally_safe_all_32_corners: out.universally_safe_all_32_corners,
                    sv_double_bind_strict: out.sv_double_bind_strict,
                    sv_double_bind_possible: out.sv_double_bind_possible,
                    deontic_sv_strict_double_bind: out.deontic_sv_strict_double_bind,
                    deontic_sv_possible_double_bind: out.deontic_sv_possible_double_bind,
                    horty_sorgfalt_cls: out.horty_sorgfalt_cls,
                });
            }
        }

        let base_out = eval_director_insolvency_2026(req.base_input);
        let cliff_deadline_days = if base_out.base_limit_days > 0 {
            base_out.base_limit_days
        } else {
            INSO_15A_ILLIQUIDITY_DAYS
        };

        PhaseGridResult {
            total_cells: cells.len() as i64,
            day_values,
            bps_values,
            cells,
            universally_safe_cells,
            strict_double_bind_cells,
            possible_double_bind_cells,
            cliff_10pct_bps: 1_000,
            cliff_deadline_days,
        }
    }

    #[test]
    fn test_phase_grid_dedup_exact_parity_and_truncation_boundaries() {
        let cases = [
            // Standard fixture
            PhaseGridRequest {
                base_input: base_c1_01(),
                max_day: 60,
                day_step: 1,
                max_gap_bps: 10_000,
                bps_step: 25,
            },
            // Small due_obligations_cents where integer truncation triggers gap_ge_10pct below gap_bps=1000
            PhaseGridRequest {
                base_input: DirectorInsolvencyInput {
                    due_obligations_cents: 1,
                    ..base_c1_01()
                },
                max_day: 30,
                day_step: 3,
                max_gap_bps: 2_000,
                bps_step: 25,
            },
            PhaseGridRequest {
                base_input: DirectorInsolvencyInput {
                    due_obligations_cents: 7,
                    ..base_c1_01()
                },
                max_day: 30,
                day_step: 3,
                max_gap_bps: 2_000,
                bps_step: 25,
            },
            PhaseGridRequest {
                base_input: DirectorInsolvencyInput {
                    due_obligations_cents: 9,
                    ..base_c1_01()
                },
                max_day: 30,
                day_step: 3,
                max_gap_bps: 2_000,
                bps_step: 25,
            },
            PhaseGridRequest {
                base_input: DirectorInsolvencyInput {
                    due_obligations_cents: 11,
                    ..base_c1_01()
                },
                max_day: 30,
                day_step: 3,
                max_gap_bps: 2_000,
                bps_step: 25,
            },
            PhaseGridRequest {
                base_input: DirectorInsolvencyInput {
                    due_obligations_cents: 99,
                    ..base_c1_01()
                },
                max_day: 30,
                day_step: 3,
                max_gap_bps: 2_000,
                bps_step: 25,
            },
            // Single-side threshold (never crosses 10%)
            PhaseGridRequest {
                base_input: base_c1_01(),
                max_day: 30,
                day_step: 5,
                max_gap_bps: 900,
                bps_step: 100,
            },
            // Zero due_obligations_cents fallback
            PhaseGridRequest {
                base_input: DirectorInsolvencyInput {
                    due_obligations_cents: 0,
                    ..base_c1_01()
                },
                max_day: 30,
                day_step: 5,
                max_gap_bps: 2_000,
                bps_step: 100,
            },
        ];

        for (idx, req) in cases.iter().enumerate() {
            let opt = scan_cluster1_phase_grid(*req);
            let naive = naive_scan_cluster1_phase_grid(*req);
            assert_eq!(opt, naive, "cluster1 phase grid mismatch on case {idx}");
        }
    }

    #[test]
    fn test_stammkapital_and_half_capital_margin_saturate_without_wraparound() {
        // Extreme negative equity + large upstream payment: previously wrapped positive in i64
        // and flipped gmbhg_30_stammkapital_breach to false.
        let extreme_inp = DirectorInsolvencyInput {
            due_obligations_cents: 10_000_000,
            liquid_assets_3w_cents: 10_000_000,
            liquidity_gap_duration_days: 0,
            assets_cents: 50_000_000,
            liabilities_cents: 40_000_000,
            subordinated_loans_19_2_cents: 0,
            fortfuehrungsprognose_positive: true,
            share_capital_cents: 2_500_000,
            equity_cents: -5_000_000_000_000_000_000,
            upstream_payment_cents: 5_000_000_000_000_000_000,
            upstream_adequate_consideration: false,
            charter_authorizes_upstream: false,
            days_since_insolvency: 0,
            sv_contribution_due_cents: 0,
            tax_claim_due_cents: 0,
            ..base_c1_01()
        };
        let out = eval_director_insolvency_2026(extreme_inp);
        assert!(out.hgb_268_3_uncovered_deficit);
        assert!(out.gmbhg_49_3_half_capital_loss);
        assert!(out.gmbhg_30_stammkapital_breach);
        assert_eq!(out.stammkapital_margin_cents, i64::MIN);
        assert_eq!(out.half_capital_margin_cents, i64::MIN);
        assert!(out.upstream_liable_corners_count > 0);

        // Edge case: equity_cents = i64::MIN with upstream_payment_cents = i64::MAX.
        let min_max_out = eval_director_insolvency_2026(DirectorInsolvencyInput {
            equity_cents: i64::MIN,
            upstream_payment_cents: i64::MAX,
            ..extreme_inp
        });
        assert!(min_max_out.gmbhg_30_stammkapital_breach);
        assert!(min_max_out.gmbhg_49_3_half_capital_loss);
        assert_eq!(min_max_out.stammkapital_margin_cents, i64::MIN);
        assert_eq!(min_max_out.half_capital_margin_cents, i64::MIN);

        // Positive saturation edge case for half_capital_margin_cents.
        let pos_out = eval_director_insolvency_2026(DirectorInsolvencyInput {
            equity_cents: i64::MAX,
            upstream_payment_cents: 0,
            ..extreme_inp
        });
        assert!(!pos_out.gmbhg_30_stammkapital_breach);
        assert!(!pos_out.gmbhg_49_3_half_capital_loss);
        assert_eq!(pos_out.half_capital_margin_cents, i64::MAX);
    }
}
