// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::vec;

use crate::deadlines_bgb::{
    add_days, bgb_193_shift, checked_add_days, checked_add_months_clamped, checked_bgb_193_shift,
    checked_date_to_ymd, checked_days_from_civil, date_to_ymd as bgb_date_to_ymd, days_from_civil,
    eval_bgb_deadline, BgbInput, DateYMD,
};
use crate::deontic::{
    eval_deontic_query, BurdenBearer, DeonticQueryInput, EpistemicMode, EpistemicVal, Modality,
    NormRule, RuleLayer,
};
use crate::domain::{
    check_range, DomainError, MAX_DATE_DAY, MAX_DATE_MONTH, MAX_DATE_YEAR, MAX_DAY_DELTA,
    MAX_HOLIDAY_MASK, MIN_DATE_DAY, MIN_DATE_MONTH, MIN_DATE_YEAR, MIN_DAY_DELTA,
};
use crate::horty::{eval_horty_query, HortyQueryInput, PrecedentCase};

pub const RANK_EU_CRR3: i64 = 3500;
pub const RANK_KWG_BUND: i64 = 2500;

pub const CRR3_CET1_MIN_BPS: i128 = 450;
pub const CRR3_TIER1_MIN_BPS: i128 = 600;
pub const CRR3_TOTAL_CAP_MIN_BPS: i128 = 800;
pub const CRR3_CONSERVATION_BUFFER_BPS: i128 = 250;
pub const CRR3_SME_THRESHOLD_CENTS: i128 = 250_000_000;
pub const CRR3_SME_FACTOR_LOW_BPS: i128 = 7619;
pub const CRR3_SME_FACTOR_HIGH_BPS: i128 = 8500;
pub const CRR3_LARGE_EXP_CAP_BPS: i128 = 2500;
pub const CRR3_GSII_LARGE_EXP_CAP_BPS: i128 = 1500;

pub const WPHG_120_MIN_CORP_FINE_CENTS: i64 = 1_000_000_000;

pub const KAGB_LEVERAGED_THRESHOLD_CENTS: i64 = 10_000_000_000;
pub const KAGB_UNLEVERAGED_5Y_THRESHOLD_CENTS: i64 = 50_000_000_000;

#[inline]
pub const fn clamp_nonneg(x: i64) -> i64 {
    if x < 0 {
        0
    } else {
        x
    }
}

#[inline]
pub const fn clamp_bps(x: i64) -> i64 {
    if x < 0 {
        0
    } else if x > 10_000 {
        10_000
    } else {
        x
    }
}

#[inline]
pub const fn clamp_i128_to_i64(x: i128) -> i64 {
    if x < (i64::MIN as i128) {
        i64::MIN
    } else if x > (i64::MAX as i128) {
        i64::MAX
    } else {
        x as i64
    }
}

#[inline]
pub const fn nonneg_div_i128(num: i128, den: i128) -> i64 {
    if num <= 0 || den <= 0 {
        0
    } else {
        clamp_i128_to_i64(num / den)
    }
}

#[inline]
pub const fn abs_diff_i64(a: i64, b: i64) -> i64 {
    if a >= b {
        a - b
    } else {
        b - a
    }
}

#[inline]
pub const fn date_to_ymd(d: DateYMD) -> i64 {
    bgb_date_to_ymd(d)
}

// =========================================================================
// 1. EU CRR III (Regulation (EU) 2024/1623) x KWG Primacy
// =========================================================================

#[inline]
pub const fn crr3_output_floor_bps(reporting_year: i64) -> i64 {
    if reporting_year < 2025 {
        0
    } else if reporting_year == 2025 {
        5000
    } else if reporting_year == 2026 {
        5500
    } else if reporting_year == 2027 {
        6000
    } else if reporting_year == 2028 {
        6500
    } else if reporting_year == 2029 {
        7000
    } else {
        7250
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Crr3Input {
    pub reporting_year: i64,
    pub cet1_cents: i64,
    pub at1_cents: i64,
    pub tier2_cents: i64,
    pub modelled_rwa_non_sme_cents: i64,
    pub standardized_rwa_non_sme_cents: i64,
    pub sme_qualifying_exposure_cents: i64,
    pub sme_risk_weight_bps: i64,
    pub sme_eligible_art501: bool,
    pub extra_buffer_bps: i64,
    pub max_single_exposure_cents: i64,
    pub is_gsii_to_gsii_exposure: bool,
    pub kwg_national_waiver_claimed: bool,
    pub epistemic_mode: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Crr3Output {
    pub output_floor_bps: i64,
    pub sme_adj_rwa_cents: i64,
    pub sme_rwa_relief_cents: i64,
    pub floor_trea_cents: i64,
    pub effective_trea_cents: i64,
    pub output_floor_binding: bool,
    pub cet1_ratio_bps: i64,
    pub tier1_ratio_bps: i64,
    pub total_cap_ratio_bps: i64,
    pub pillar1_compliant: bool,
    pub mda_restriction_triggered: bool,
    pub large_exposure_breach: bool,
    pub eu_primacy_preempted_kwg: bool,
    pub deontic_strict_forbidden: bool,
}

pub fn eval_crr3_2026(inp: Crr3Input) -> Crr3Output {
    let cet1 = clamp_nonneg(inp.cet1_cents) as i128;
    let at1 = clamp_nonneg(inp.at1_cents) as i128;
    let t2 = clamp_nonneg(inp.tier2_cents) as i128;
    let tier1 = cet1.saturating_add(at1);
    let total_cap = tier1.saturating_add(t2);

    let sme_exp = clamp_nonneg(inp.sme_qualifying_exposure_cents) as i128;
    let sme_rw = clamp_nonneg(inp.sme_risk_weight_bps) as i128;
    let sme_t1 = if sme_exp < CRR3_SME_THRESHOLD_CENTS {
        sme_exp
    } else {
        CRR3_SME_THRESHOLD_CENTS
    };
    let sme_t2 = if sme_exp > CRR3_SME_THRESHOLD_CENTS {
        sme_exp - CRR3_SME_THRESHOLD_CENTS
    } else {
        0
    };
    let sme_raw_t1 = nonneg_div_i128(sme_t1.saturating_mul(sme_rw), 10_000) as i128;
    let sme_raw_t2 = nonneg_div_i128(sme_t2.saturating_mul(sme_rw), 10_000) as i128;
    let sme_raw_rwa = sme_raw_t1.saturating_add(sme_raw_t2);
    let sme_adj_rwa = if inp.sme_eligible_art501 {
        (nonneg_div_i128(sme_raw_t1.saturating_mul(CRR3_SME_FACTOR_LOW_BPS), 10_000) as i128)
            .saturating_add(
                nonneg_div_i128(sme_raw_t2.saturating_mul(CRR3_SME_FACTOR_HIGH_BPS), 10_000)
                    as i128,
            )
    } else {
        sme_raw_rwa
    };
    let sme_relief = sme_raw_rwa.saturating_sub(sme_adj_rwa);

    let mod_rwa =
        (clamp_nonneg(inp.modelled_rwa_non_sme_cents) as i128).saturating_add(sme_adj_rwa);
    let std_rwa =
        (clamp_nonneg(inp.standardized_rwa_non_sme_cents) as i128).saturating_add(sme_adj_rwa);
    let floor_bps = crr3_output_floor_bps(inp.reporting_year);
    let floor_trea = nonneg_div_i128(std_rwa.saturating_mul(floor_bps as i128), 10_000) as i128;
    let floor_binding = floor_trea > mod_rwa;
    let eff_trea = if floor_trea > mod_rwa {
        floor_trea
    } else {
        mod_rwa
    };

    let cet1_ok = cet1.saturating_mul(10_000) >= eff_trea.saturating_mul(CRR3_CET1_MIN_BPS);
    let tier1_ok = tier1.saturating_mul(10_000) >= eff_trea.saturating_mul(CRR3_TIER1_MIN_BPS);
    let total_cap_ok =
        total_cap.saturating_mul(10_000) >= eff_trea.saturating_mul(CRR3_TOTAL_CAP_MIN_BPS);
    let pillar1_ok = cet1_ok && tier1_ok && total_cap_ok;

    let cbr_req_bps = CRR3_CET1_MIN_BPS
        .saturating_add(CRR3_CONSERVATION_BUFFER_BPS)
        .saturating_add(clamp_nonneg(inp.extra_buffer_bps) as i128);
    let mda_triggered = cet1.saturating_mul(10_000) < eff_trea.saturating_mul(cbr_req_bps);

    let cet1_ratio = if eff_trea == 0 {
        100_000
    } else {
        nonneg_div_i128(cet1.saturating_mul(10_000), eff_trea)
    };
    let tier1_ratio = if eff_trea == 0 {
        100_000
    } else {
        nonneg_div_i128(tier1.saturating_mul(10_000), eff_trea)
    };
    let total_cap_ratio = if eff_trea == 0 {
        100_000
    } else {
        nonneg_div_i128(total_cap.saturating_mul(10_000), eff_trea)
    };

    let le_cap_bps = if inp.is_gsii_to_gsii_exposure {
        CRR3_GSII_LARGE_EXP_CAP_BPS
    } else {
        CRR3_LARGE_EXP_CAP_BPS
    };
    let max_exp = clamp_nonneg(inp.max_single_exposure_cents) as i128;
    let le_breach = max_exp.saturating_mul(10_000) > tier1.saturating_mul(le_cap_bps);

    let crr3_breached = !pillar1_ok || le_breach;
    let dq = eval_deontic_query(&DeonticQueryInput {
        rules: vec![
            NormRule {
                rule_id: 401,
                modality: Modality::Forbidden.to_i64(),
                target_action: 0,
                priority_rank: RANK_EU_CRR3,
                defeats: vec![],
                is_contested_bridge: false,
                premise_kind: if crr3_breached {
                    EpistemicVal::KnownTrue.to_i64()
                } else {
                    EpistemicVal::KnownFalse.to_i64()
                },
                premise_env_id: 0,
                beneficiary: BurdenBearer::Respondent,
                premise_burden: BurdenBearer::Claimant,
                rule_layer: RuleLayer::LayerALiteral,
                valid_from_ymd: 20_250_101,
                valid_to_ymd: 99_991_231,
            },
            NormRule {
                rule_id: 402,
                modality: Modality::Permitted.to_i64(),
                target_action: 0,
                priority_rank: RANK_KWG_BUND,
                defeats: vec![],
                is_contested_bridge: false,
                premise_kind: if inp.kwg_national_waiver_claimed {
                    EpistemicVal::KnownTrue.to_i64()
                } else {
                    EpistemicVal::KnownFalse.to_i64()
                },
                premise_env_id: 0,
                beneficiary: BurdenBearer::Claimant,
                premise_burden: BurdenBearer::Claimant,
                rule_layer: RuleLayer::LayerALiteral,
                valid_from_ymd: 19_610_710,
                valid_to_ymd: 99_991_231,
            },
        ],
        do_action: 0,
        omit_action: 1,
        contested_dim_k: 0,
        epistemic_mode: EpistemicMode::from_i64(inp.epistemic_mode),
        as_of_ymd: 20_261_209,
        enable_layer_b: true,
        enable_layer_c: true,
    });
    let strict_forb = dq.do_status.strict_forbidden;
    let eu_preempted = crr3_breached
        && inp.kwg_national_waiver_claimed
        && strict_forb
        && !dq.do_status.strict_permitted;

    Crr3Output {
        output_floor_bps: floor_bps,
        sme_adj_rwa_cents: clamp_i128_to_i64(sme_adj_rwa),
        sme_rwa_relief_cents: clamp_i128_to_i64(sme_relief),
        floor_trea_cents: clamp_i128_to_i64(floor_trea),
        effective_trea_cents: clamp_i128_to_i64(eff_trea),
        output_floor_binding: floor_binding,
        cet1_ratio_bps: cet1_ratio,
        tier1_ratio_bps: tier1_ratio,
        total_cap_ratio_bps: total_cap_ratio,
        pillar1_compliant: pillar1_ok,
        mda_restriction_triggered: mda_triggered,
        large_exposure_breach: le_breach,
        eu_primacy_preempted_kwg: eu_preempted,
        deontic_strict_forbidden: strict_forb,
    }
}

// =========================================================================
// 2. WpHG (§§ 33, 40, 44, 63, 64, 80, 120)
// =========================================================================

#[inline]
pub const fn wphg33_band(bps: i64) -> i64 {
    if bps < 300 {
        0
    } else if bps < 500 {
        1
    } else if bps < 1000 {
        2
    } else if bps < 1500 {
        3
    } else if bps < 2000 {
        4
    } else if bps < 2500 {
        5
    } else if bps < 3000 {
        6
    } else if bps < 5000 {
        7
    } else if bps < 7500 {
        8
    } else {
        9
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct WphgInput {
    pub prev_voting_bps: i64,
    pub curr_voting_bps: i64,
    pub reported_voting_bps: i64,
    pub is_initial_admission_33_2: bool,
    pub notice_filed: bool,
    pub notice_trading_days_since_knowledge: i64,
    pub issuer_publish_trading_days: i64,
    pub fault_tier: i64,
    pub cured_late: bool,
    pub is_investment_advice_64: bool,
    pub is_retail_client: bool,
    pub conflict_disclosed_63_2: bool,
    pub product_governance_ok_63_4: bool,
    pub suitability_assessed_64_3: bool,
    pub suitability_report_given_64_4: bool,
    pub org_and_dora_ict_ok_80_1: bool,
    pub annual_turnover_cents: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct WphgOutput {
    pub prev_band: i64,
    pub curr_band: i64,
    pub threshold_crossed_33: bool,
    pub notice_timely_33: bool,
    pub issuer_publish_timely_40: bool,
    pub voting_rights_suspended_44: bool,
    pub extended_6m_suspension_44: bool,
    pub dividend_claims_preserved_44_1_s2: bool,
    pub mifid_conduct_breach: bool,
    pub max_corporate_fine_120_cents: i64,
}

pub fn eval_wphg_2026(inp: WphgInput) -> WphgOutput {
    let prev_c = clamp_bps(inp.prev_voting_bps);
    let curr_c = clamp_bps(inp.curr_voting_bps);
    let rep_c = clamp_bps(inp.reported_voting_bps);
    let prev_b = wphg33_band(prev_c);
    let curr_b = wphg33_band(curr_c);
    let crossed = (prev_b != curr_b) || (inp.is_initial_admission_33_2 && curr_c >= 300);
    let notice_timely = !crossed
        || (inp.notice_filed
            && inp.notice_trading_days_since_knowledge >= 0
            && inp.notice_trading_days_since_knowledge <= 4);
    let issuer_timely = !crossed
        || !inp.notice_filed
        || (inp.issuer_publish_trading_days >= 0 && inp.issuer_publish_trading_days <= 3);
    let minor_dev_safe_harbor = inp.notice_filed
        && wphg33_band(rep_c) == curr_b
        && (abs_diff_i64(rep_c, curr_c) as i128) * 10 < (curr_c as i128);
    let suspended = crossed && !notice_timely && !inp.cured_late;
    let ext_6m = crossed && !notice_timely && inp.fault_tier >= 2 && !minor_dev_safe_harbor;
    let div_preserved = !crossed || notice_timely || (inp.cured_late && inp.fault_tier < 3);
    let mifid_breach = !inp.conflict_disclosed_63_2
        || !inp.product_governance_ok_63_4
        || (inp.is_investment_advice_64
            && (!inp.suitability_assessed_64_3
                || (inp.is_retail_client && !inp.suitability_report_given_64_4)))
        || !inp.org_and_dora_ict_ok_80_1;
    let fine_triggered =
        ((crossed && !notice_timely) || !issuer_timely || mifid_breach) && inp.fault_tier >= 2;
    let max_fine = if fine_triggered {
        let pct5 = nonneg_div_i128(clamp_nonneg(inp.annual_turnover_cents) as i128, 20);
        if pct5 > WPHG_120_MIN_CORP_FINE_CENTS {
            pct5
        } else {
            WPHG_120_MIN_CORP_FINE_CENTS
        }
    } else {
        0
    };

    WphgOutput {
        prev_band: prev_b,
        curr_band: curr_b,
        threshold_crossed_33: crossed,
        notice_timely_33: notice_timely,
        issuer_publish_timely_40: issuer_timely,
        voting_rights_suspended_44: suspended,
        extended_6m_suspension_44: ext_6m,
        dividend_claims_preserved_44_1_s2: div_preserved,
        mifid_conduct_breach: mifid_breach,
        max_corporate_fine_120_cents: max_fine,
    }
}

// =========================================================================
// 3. KAGB (§§ 1, 2, 20, 44, 214, 285)
// =========================================================================

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct KagbInput {
    pub is_collective_investment_1_1: bool,
    pub is_ogaw_1_2: bool,
    pub is_spezial_aif_only: bool,
    pub is_open_ended_publikums_aif: bool,
    pub uses_leverage: bool,
    pub redemption_lockup_years: i64,
    pub aum_incl_leverage_cents: i64,
    pub opted_into_full_kagb: bool,
    pub has_kagb20_license: bool,
    pub has_kagb44_registration: bool,
    pub risk_diversified_214: bool,
    pub fair_value_determinable_285: bool,
    pub leverage_bps: i64,
    pub max_permitted_leverage_bps: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct KagbOutput {
    pub kagb_regime_code: i64,
    pub active_threshold_cents: i64,
    pub full_license_20_required: bool,
    pub registration_44_only: bool,
    pub authorization_breach: bool,
    pub risk_diversification_breach_214: bool,
    pub asset_valuation_breach_285: bool,
    pub leverage_limit_breach: bool,
}

pub fn eval_kagb_2026(inp: KagbInput) -> KagbOutput {
    let aum = clamp_nonneg(inp.aum_incl_leverage_cents);
    let unlev_5y = !inp.uses_leverage && inp.redemption_lockup_years >= 5;
    let thresh = if !inp.is_collective_investment_1_1
        || inp.is_ogaw_1_2
        || !inp.is_spezial_aif_only
        || inp.opted_into_full_kagb
    {
        0
    } else if unlev_5y {
        KAGB_UNLEVERAGED_5Y_THRESHOLD_CENTS
    } else {
        KAGB_LEVERAGED_THRESHOLD_CENTS
    };
    let reg44 = inp.is_collective_investment_1_1
        && !inp.is_ogaw_1_2
        && inp.is_spezial_aif_only
        && !inp.opted_into_full_kagb
        && aum <= thresh;
    let full_lic = inp.is_collective_investment_1_1 && !reg44;
    let regime_code = if !inp.is_collective_investment_1_1 {
        0
    } else if reg44 {
        1
    } else {
        2
    };
    let auth_breach = (full_lic && !inp.has_kagb20_license)
        || (reg44 && !inp.has_kagb44_registration && !inp.has_kagb20_license);
    let div_breach =
        inp.is_collective_investment_1_1 && inp.is_open_ended_publikums_aif && !inp.risk_diversified_214;
    let val_breach =
        inp.is_collective_investment_1_1 && !inp.is_ogaw_1_2 && !inp.fair_value_determinable_285;
    let lev_breach = inp.is_collective_investment_1_1
        && inp.uses_leverage
        && clamp_nonneg(inp.leverage_bps) > clamp_nonneg(inp.max_permitted_leverage_bps);

    KagbOutput {
        kagb_regime_code: regime_code,
        active_threshold_cents: thresh,
        full_license_20_required: full_lic,
        registration_44_only: reg44,
        authorization_breach: auth_breach,
        risk_diversification_breach_214: div_breach,
        asset_valuation_breach_285: val_breach,
        leverage_limit_breach: lev_breach,
    }
}

// =========================================================================
// 4. VAG (§§ 89, 122, 134, 135 — Solvency II)
// =========================================================================

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VagInput {
    pub basic_own_funds_cents: i64,
    pub ancillary_own_funds_approved_cents: i64,
    pub scr_cents: i64,
    pub mcr_cents: i64,
    pub threatened_breach_3m: bool,
    pub eiopa_adverse_situation_134_4: bool,
    pub detect_year: i64,
    pub detect_month: i64,
    pub detect_day: i64,
    pub holiday_mask: i64,
    pub bafin_notified_immediately: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VagOutput {
    pub total_own_funds_cents: i64,
    pub scr_ratio_bps: i64,
    pub mcr_ratio_bps: i64,
    pub scr_covered: bool,
    pub mcr_covered: bool,
    pub intervention_level: i64,
    pub plan_submission_months: i64,
    pub restore_deadline_months: i64,
    pub plan_due_ymd: i64,
    pub immediate_notify_breach: bool,
}

#[inline]
pub const fn validate_vag_input(input: &VagInput) -> Result<(), DomainError> {
    if let Err(e) = check_range("detect_year", input.detect_year, MIN_DATE_YEAR, MAX_DATE_YEAR) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "detect_month",
        input.detect_month,
        MIN_DATE_MONTH,
        MAX_DATE_MONTH,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("detect_day", input.detect_day, MIN_DATE_DAY, MAX_DATE_DAY) {
        return Err(e);
    }
    if let Err(e) = check_range("holiday_mask", input.holiday_mask, 0, MAX_HOLIDAY_MASK) {
        return Err(e);
    }
    Ok(())
}

pub fn try_eval_vag_2026(inp: VagInput) -> Result<VagOutput, DomainError> {
    validate_vag_input(&inp)?;
    let bof = clamp_nonneg(inp.basic_own_funds_cents) as i128;
    let aof = clamp_nonneg(inp.ancillary_own_funds_approved_cents) as i128;
    let total_of = bof + aof;
    let scr = clamp_nonneg(inp.scr_cents) as i128;
    let mcr = clamp_nonneg(inp.mcr_cents) as i128;
    let scr_cov = total_of >= scr;
    let mcr_cov = bof >= mcr;
    let scr_ratio = if scr == 0 {
        100_000
    } else {
        nonneg_div_i128(total_of * 10_000, scr)
    };
    let mcr_ratio = if mcr == 0 {
        100_000
    } else {
        nonneg_div_i128(bof * 10_000, mcr)
    };
    let level = if !mcr_cov {
        3
    } else if !scr_cov {
        2
    } else if inp.threatened_breach_3m {
        1
    } else {
        0
    };
    let plan_months = if level == 3 {
        1
    } else if level == 2 {
        2
    } else {
        0
    };
    let restore_months = if level == 3 {
        3
    } else if level == 2 {
        if inp.eiopa_adverse_situation_134_4 {
            84
        } else {
            6
        }
    } else {
        0
    };
    let plan_base = checked_add_months_clamped(
        DateYMD {
            year: inp.detect_year,
            month: inp.detect_month,
            day: inp.detect_day,
        },
        plan_months,
    )?;
    let plan_due = checked_bgb_193_shift(plan_base, 0, inp.holiday_mask)?;
    let notify_breach = level >= 1 && !inp.bafin_notified_immediately;

    Ok(VagOutput {
        total_own_funds_cents: total_of as i64,
        scr_ratio_bps: scr_ratio,
        mcr_ratio_bps: mcr_ratio,
        scr_covered: scr_cov,
        mcr_covered: mcr_cov,
        intervention_level: level,
        plan_submission_months: plan_months,
        restore_deadline_months: restore_months,
        plan_due_ymd: checked_date_to_ymd(plan_due)?,
        immediate_notify_breach: notify_breach,
    })
}

pub fn eval_vag_2026(inp: VagInput) -> VagOutput {
    let bof = clamp_nonneg(inp.basic_own_funds_cents) as i128;
    let aof = clamp_nonneg(inp.ancillary_own_funds_approved_cents) as i128;
    let total_of = bof.saturating_add(aof);
    let scr = clamp_nonneg(inp.scr_cents) as i128;
    let mcr = clamp_nonneg(inp.mcr_cents) as i128;
    let scr_cov = total_of >= scr;
    let mcr_cov = bof >= mcr;
    let scr_ratio = if scr == 0 {
        100_000
    } else {
        nonneg_div_i128(total_of.saturating_mul(10_000), scr)
    };
    let mcr_ratio = if mcr == 0 {
        100_000
    } else {
        nonneg_div_i128(bof.saturating_mul(10_000), mcr)
    };
    let level = if !mcr_cov {
        3
    } else if !scr_cov {
        2
    } else if inp.threatened_breach_3m {
        1
    } else {
        0
    };
    let plan_months = if level == 3 {
        1
    } else if level == 2 {
        2
    } else {
        0
    };
    let restore_months = if level == 3 {
        3
    } else if level == 2 {
        if inp.eiopa_adverse_situation_134_4 {
            84
        } else {
            6
        }
    } else {
        0
    };
    let bgb_out = eval_bgb_deadline(BgbInput {
        start_year: inp.detect_year,
        start_month: inp.detect_month,
        start_day: inp.detect_day,
        add_months: plan_months,
        extra_half_month: false,
        ext_months: 0,
        noncontig_months: 0,
        noncontig_years: 0,
        frist_kind: 0,
        act_kind: 0,
        holiday_mask: inp.holiday_mask,
    });
    let plan_due = DateYMD {
        year: bgb_out.final_year,
        month: bgb_out.final_month,
        day: bgb_out.final_day,
    };
    let notify_breach = level >= 1 && !inp.bafin_notified_immediately;

    VagOutput {
        total_own_funds_cents: clamp_i128_to_i64(total_of),
        scr_ratio_bps: scr_ratio,
        mcr_ratio_bps: mcr_ratio,
        scr_covered: scr_cov,
        mcr_covered: mcr_cov,
        intervention_level: level,
        plan_submission_months: plan_months,
        restore_deadline_months: restore_months,
        plan_due_ymd: date_to_ymd(plan_due),
        immediate_notify_breach: notify_breach,
    }
}

// =========================================================================
// 5. VVG (§§ 19, 21, 28, 37, 38, 81) + BgbDeadlines + HortyPrecedent
// =========================================================================

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VvgInput {
    pub claim_cents: i64,
    pub disclosure_breach_19: bool,
    pub disclosure_fault_tier: i64,
    pub textform_warning_19_5: bool,
    pub insurer_knew_fact_19_5: bool,
    pub would_contract_other_terms_19_4: bool,
    pub disclosure_breach_causal_21_2: bool,
    pub years_since_contract_21_3: i64,
    pub obligation_breach_28: bool,
    pub obligation_fault_tier: i64,
    pub obligation_causal_28_3: bool,
    pub post_claim_info_warning_28_4: bool,
    pub insured_event_fault_tier_81: i64,
    pub gross_negligence_cut_bps: i64,
    pub first_premium_unpaid_37: bool,
    pub first_premium_fault_37: bool,
    pub first_premium_warning_37_2: bool,
    pub subseq_dunning_valid_38_1: bool,
    pub subseq_grace_days_specified: i64,
    pub dunning_year: i64,
    pub dunning_month: i64,
    pub dunning_day: i64,
    pub claim_year: i64,
    pub claim_month: i64,
    pub claim_day: i64,
    pub subseq_unpaid_at_claim: bool,
    pub holiday_mask_grace: i64,
    pub holiday_mask_cure: i64,
    pub horty_pro_mask: i64,
    pub horty_con_mask: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VvgOutput {
    pub remedy_19_code: i64,
    pub expiry_years_21_3: i64,
    pub disclosure_bars_payout: bool,
    pub first_premium_bars_payout: bool,
    pub subseq_premium_bars_payout: bool,
    pub grace_due_ymd: i64,
    pub cancel_cure_due_ymd: i64,
    pub cut_28_bps: i64,
    pub cut_81_bps: i64,
    pub total_reduction_bps: i64,
    pub payout_cents: i64,
    pub horty_classification_code: i64,
}

#[inline]
pub const fn validate_vvg_input(input: &VvgInput) -> Result<(), DomainError> {
    if let Err(e) = check_range(
        "dunning_year",
        input.dunning_year,
        MIN_DATE_YEAR,
        MAX_DATE_YEAR,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "dunning_month",
        input.dunning_month,
        MIN_DATE_MONTH,
        MAX_DATE_MONTH,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("dunning_day", input.dunning_day, MIN_DATE_DAY, MAX_DATE_DAY) {
        return Err(e);
    }
    if let Err(e) = check_range("claim_year", input.claim_year, MIN_DATE_YEAR, MAX_DATE_YEAR) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "claim_month",
        input.claim_month,
        MIN_DATE_MONTH,
        MAX_DATE_MONTH,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("claim_day", input.claim_day, MIN_DATE_DAY, MAX_DATE_DAY) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "subseq_grace_days_specified",
        input.subseq_grace_days_specified,
        MIN_DAY_DELTA,
        MAX_DAY_DELTA,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "holiday_mask_grace",
        input.holiday_mask_grace,
        0,
        MAX_HOLIDAY_MASK,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "holiday_mask_cure",
        input.holiday_mask_cure,
        0,
        MAX_HOLIDAY_MASK,
    ) {
        return Err(e);
    }
    Ok(())
}

pub fn try_eval_vvg_2026(inp: VvgInput) -> Result<VvgOutput, DomainError> {
    validate_vvg_input(&inp)?;
    let exp_years = if inp.disclosure_fault_tier >= 3 { 10 } else { 5 };
    let expired_21 = inp.years_since_contract_21_3 >= exp_years;
    let disc_active = inp.disclosure_breach_19
        && inp.textform_warning_19_5
        && !inp.insurer_knew_fact_19_5
        && !expired_21;
    let remedy_19 = if !disc_active {
        0
    } else if inp.disclosure_fault_tier >= 3 {
        3
    } else if inp.disclosure_fault_tier == 2 && !inp.would_contract_other_terms_19_4 {
        3
    } else if inp.would_contract_other_terms_19_4 {
        2
    } else {
        1
    };
    let disc_bars =
        remedy_19 == 3 && (inp.disclosure_breach_causal_21_2 || inp.disclosure_fault_tier >= 4);
    let first_prem_bars =
        inp.first_premium_unpaid_37 && inp.first_premium_fault_37 && inp.first_premium_warning_37_2;
    let dunning_eff = inp.subseq_dunning_valid_38_1 && inp.subseq_grace_days_specified >= 14;
    let grace_days = if inp.subseq_grace_days_specified > 14 {
        inp.subseq_grace_days_specified
    } else {
        14
    };
    let grace_raw = checked_add_days(
        DateYMD {
            year: inp.dunning_year,
            month: inp.dunning_month,
            day: inp.dunning_day,
        },
        grace_days,
    )?;
    let grace_dt = checked_bgb_193_shift(grace_raw, 0, inp.holiday_mask_grace)?;
    let cure_base = checked_add_months_clamped(grace_dt, 1)?;
    let cure_dt = checked_bgb_193_shift(cure_base, 0, inp.holiday_mask_cure)?;
    let claim_days = checked_days_from_civil(inp.claim_year, inp.claim_month, inp.claim_day)?;
    let grace_dt_days = checked_days_from_civil(grace_dt.year, grace_dt.month, grace_dt.day)?;
    let claim_after_grace = claim_days > grace_dt_days;
    let subseq_bars = dunning_eff && inp.subseq_unpaid_at_claim && claim_after_grace;

    let cut_bps = clamp_bps(inp.gross_negligence_cut_bps);
    let cut_28 = if !inp.obligation_breach_28 || !inp.post_claim_info_warning_28_4 {
        0
    } else if !inp.obligation_causal_28_3 && inp.obligation_fault_tier < 4 {
        0
    } else if inp.obligation_fault_tier >= 3 {
        10_000
    } else if inp.obligation_fault_tier == 2 {
        cut_bps
    } else {
        0
    };
    let cut_81 = if inp.insured_event_fault_tier_81 >= 3 {
        10_000
    } else if inp.insured_event_fault_tier_81 == 2 {
        cut_bps
    } else {
        0
    };
    let total_red = if disc_bars || first_prem_bars || subseq_bars {
        10_000
    } else if cut_28 >= cut_81 {
        cut_28
    } else {
        cut_81
    };
    let payout = nonneg_div_i128(
        (clamp_nonneg(inp.claim_cents) as i128) * ((10_000 - total_red) as i128),
        10_000,
    );
    let h_out = eval_horty_query(&HortyQueryInput {
        cases: vec![
            PrecedentCase {
                case_id: 401,
                pro_mask: 3,
                con_mask: 1,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 402,
                pro_mask: 5,
                con_mask: 2,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 403,
                pro_mask: 1,
                con_mask: 6,
                verdict: 1,
            },
            PrecedentCase {
                case_id: 404,
                pro_mask: 0,
                con_mask: 8,
                verdict: 1,
            },
        ],
        query_pro_mask: inp.horty_pro_mask,
        query_con_mask: inp.horty_con_mask,
    });

    Ok(VvgOutput {
        remedy_19_code: remedy_19,
        expiry_years_21_3: exp_years,
        disclosure_bars_payout: disc_bars,
        first_premium_bars_payout: first_prem_bars,
        subseq_premium_bars_payout: subseq_bars,
        grace_due_ymd: checked_date_to_ymd(grace_dt)?,
        cancel_cure_due_ymd: checked_date_to_ymd(cure_dt)?,
        cut_28_bps: cut_28,
        cut_81_bps: cut_81,
        total_reduction_bps: total_red,
        payout_cents: payout,
        horty_classification_code: h_out.classification,
    })
}

pub fn eval_vvg_2026(inp: VvgInput) -> VvgOutput {
    let exp_years = if inp.disclosure_fault_tier >= 3 { 10 } else { 5 };
    let expired_21 = inp.years_since_contract_21_3 >= exp_years;
    let disc_active = inp.disclosure_breach_19
        && inp.textform_warning_19_5
        && !inp.insurer_knew_fact_19_5
        && !expired_21;
    let remedy_19 = if !disc_active {
        0
    } else if inp.disclosure_fault_tier >= 3 {
        3
    } else if inp.disclosure_fault_tier == 2 && !inp.would_contract_other_terms_19_4 {
        3
    } else if inp.would_contract_other_terms_19_4 {
        2
    } else {
        1
    };
    let disc_bars =
        remedy_19 == 3 && (inp.disclosure_breach_causal_21_2 || inp.disclosure_fault_tier >= 4);
    let first_prem_bars =
        inp.first_premium_unpaid_37 && inp.first_premium_fault_37 && inp.first_premium_warning_37_2;
    let dunning_eff = inp.subseq_dunning_valid_38_1 && inp.subseq_grace_days_specified >= 14;
    let grace_days = if inp.subseq_grace_days_specified > 14 {
        inp.subseq_grace_days_specified
    } else {
        14
    };
    let grace_raw = add_days(
        DateYMD {
            year: inp.dunning_year,
            month: inp.dunning_month,
            day: inp.dunning_day,
        },
        grace_days,
    );
    let grace_dt = bgb_193_shift(grace_raw, 0, inp.holiday_mask_grace);
    let cure_out = eval_bgb_deadline(BgbInput {
        start_year: grace_dt.year,
        start_month: grace_dt.month,
        start_day: grace_dt.day,
        add_months: 1,
        extra_half_month: false,
        ext_months: 0,
        noncontig_months: 0,
        noncontig_years: 0,
        frist_kind: 0,
        act_kind: 0,
        holiday_mask: inp.holiday_mask_cure,
    });
    let cure_dt = DateYMD {
        year: cure_out.final_year,
        month: cure_out.final_month,
        day: cure_out.final_day,
    };
    let claim_after_grace = days_from_civil(inp.claim_year, inp.claim_month, inp.claim_day)
        > days_from_civil(grace_dt.year, grace_dt.month, grace_dt.day);
    let subseq_bars = dunning_eff && inp.subseq_unpaid_at_claim && claim_after_grace;

    let cut_bps = clamp_bps(inp.gross_negligence_cut_bps);
    let cut_28 = if !inp.obligation_breach_28 || !inp.post_claim_info_warning_28_4 {
        0
    } else if !inp.obligation_causal_28_3 && inp.obligation_fault_tier < 4 {
        0
    } else if inp.obligation_fault_tier >= 3 {
        10_000
    } else if inp.obligation_fault_tier == 2 {
        cut_bps
    } else {
        0
    };
    let cut_81 = if inp.insured_event_fault_tier_81 >= 3 {
        10_000
    } else if inp.insured_event_fault_tier_81 == 2 {
        cut_bps
    } else {
        0
    };
    let total_red = if disc_bars || first_prem_bars || subseq_bars {
        10_000
    } else if cut_28 >= cut_81 {
        cut_28
    } else {
        cut_81
    };
    let payout = nonneg_div_i128(
        (clamp_nonneg(inp.claim_cents) as i128) * ((10_000 - total_red) as i128),
        10_000,
    );
    let h_out = eval_horty_query(&HortyQueryInput {
        cases: vec![
            PrecedentCase {
                case_id: 401,
                pro_mask: 3,
                con_mask: 1,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 402,
                pro_mask: 5,
                con_mask: 2,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 403,
                pro_mask: 1,
                con_mask: 6,
                verdict: 1,
            },
            PrecedentCase {
                case_id: 404,
                pro_mask: 0,
                con_mask: 8,
                verdict: 1,
            },
        ],
        query_pro_mask: inp.horty_pro_mask,
        query_con_mask: inp.horty_con_mask,
    });

    VvgOutput {
        remedy_19_code: remedy_19,
        expiry_years_21_3: exp_years,
        disclosure_bars_payout: disc_bars,
        first_premium_bars_payout: first_prem_bars,
        subseq_premium_bars_payout: subseq_bars,
        grace_due_ymd: date_to_ymd(grace_dt),
        cancel_cure_due_ymd: date_to_ymd(cure_dt),
        cut_28_bps: cut_28,
        cut_81_bps: cut_81,
        total_reduction_bps: total_red,
        payout_cents: payout,
        horty_classification_code: h_out.classification,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_crr3_output_floor_sme_and_eu_primacy() {
        let out = eval_crr3_2026(Crr3Input {
            reporting_year: 2030,
            cet1_cents: 300_000_000,
            at1_cents: 100_000_000,
            tier2_cents: 100_000_000,
            modelled_rwa_non_sme_cents: 4_000_000_000,
            standardized_rwa_non_sme_cents: 10_000_000_000,
            sme_qualifying_exposure_cents: 400_000_000,
            sme_risk_weight_bps: 10_000,
            sme_eligible_art501: true,
            extra_buffer_bps: 100,
            max_single_exposure_cents: 120_000_000,
            is_gsii_to_gsii_exposure: false,
            kwg_national_waiver_claimed: true,
            epistemic_mode: 1,
        });
        assert_eq!(out.output_floor_bps, 7250);
        // SME: 250M * 0.7619 = 190,475,000 + 150M * 0.85 = 127,500,000 => 317,975,000
        assert_eq!(out.sme_adj_rwa_cents, 317_975_000);
        assert_eq!(out.sme_rwa_relief_cents, 82_025_000);
        assert!(out.output_floor_binding);
        assert!(!out.pillar1_compliant);
        assert!(out.large_exposure_breach); // 120M > 25% of 400M (100M)
        assert!(out.eu_primacy_preempted_kwg);
        assert!(out.deontic_strict_forbidden);
    }

    #[test]
    fn test_crr3_max_rwa_and_extra_buffer_no_panic() {
        let out = eval_crr3_2026(Crr3Input {
            reporting_year: 2026,
            cet1_cents: 1000,
            at1_cents: 0,
            tier2_cents: 0,
            modelled_rwa_non_sme_cents: i64::MAX,
            standardized_rwa_non_sme_cents: 0,
            sme_qualifying_exposure_cents: i64::MAX,
            sme_risk_weight_bps: 10_000,
            sme_eligible_art501: false,
            extra_buffer_bps: i64::MAX,
            max_single_exposure_cents: 0,
            is_gsii_to_gsii_exposure: false,
            kwg_national_waiver_claimed: false,
            epistemic_mode: 1,
        });
        assert_eq!(out.sme_adj_rwa_cents, i64::MAX);
        assert_eq!(out.sme_rwa_relief_cents, 0);
        assert_eq!(out.effective_trea_cents, i64::MAX);
        assert!(!out.pillar1_compliant);
        assert!(out.mda_restriction_triggered);
    }

    #[test]
    fn test_crr3_high_sme_risk_weight_zero_capital_no_wrap() {
        let out = eval_crr3_2026(Crr3Input {
            reporting_year: 2026,
            cet1_cents: 0,
            at1_cents: 0,
            tier2_cents: 0,
            modelled_rwa_non_sme_cents: 0,
            standardized_rwa_non_sme_cents: 0,
            sme_qualifying_exposure_cents: i64::MAX,
            sme_risk_weight_bps: 20_000,
            sme_eligible_art501: false,
            extra_buffer_bps: 0,
            max_single_exposure_cents: 0,
            is_gsii_to_gsii_exposure: false,
            kwg_national_waiver_claimed: false,
            epistemic_mode: 1,
        });
        assert!(out.sme_adj_rwa_cents >= 0);
        assert_eq!(out.sme_adj_rwa_cents, i64::MAX);
        assert_eq!(out.sme_rwa_relief_cents, 0);
        assert!(out.effective_trea_cents > 0);
        assert_eq!(out.effective_trea_cents, i64::MAX);
        assert!(!out.pillar1_compliant);
        assert!(out.mda_restriction_triggered);

        let out_art501 = eval_crr3_2026(Crr3Input {
            reporting_year: 2026,
            cet1_cents: 0,
            at1_cents: 0,
            tier2_cents: 0,
            modelled_rwa_non_sme_cents: 0,
            standardized_rwa_non_sme_cents: 0,
            sme_qualifying_exposure_cents: i64::MAX,
            sme_risk_weight_bps: i64::MAX,
            sme_eligible_art501: true,
            extra_buffer_bps: i64::MAX,
            max_single_exposure_cents: i64::MAX,
            is_gsii_to_gsii_exposure: false,
            kwg_national_waiver_claimed: false,
            epistemic_mode: 1,
        });
        assert!(out_art501.sme_adj_rwa_cents >= 0);
        assert!(out_art501.sme_rwa_relief_cents >= 0);
        assert!(out_art501.effective_trea_cents > 0);
        assert!(!out_art501.pillar1_compliant);
        assert!(out_art501.mda_restriction_triggered);
    }

    #[test]
    fn test_vag_max_own_funds_no_wrap() {
        let out = eval_vag_2026(VagInput {
            basic_own_funds_cents: i64::MAX,
            ancillary_own_funds_approved_cents: i64::MAX,
            scr_cents: 1,
            mcr_cents: 1,
            threatened_breach_3m: false,
            eiopa_adverse_situation_134_4: false,
            detect_year: 2026,
            detect_month: 5,
            detect_day: 4,
            holiday_mask: 0,
            bafin_notified_immediately: true,
        });
        assert_eq!(out.total_own_funds_cents, i64::MAX);
        assert_eq!(out.scr_ratio_bps, i64::MAX);
        assert_eq!(out.mcr_ratio_bps, i64::MAX);
        assert!(out.scr_covered);
        assert!(out.mcr_covered);
    }

    #[test]
    fn test_wphg_thresholds_and_44_safe_harbor() {
        let out = eval_wphg_2026(WphgInput {
            prev_voting_bps: 299,
            curr_voting_bps: 305,
            reported_voting_bps: 300,
            is_initial_admission_33_2: false,
            notice_filed: true,
            notice_trading_days_since_knowledge: 5,
            issuer_publish_trading_days: 2,
            fault_tier: 2,
            cured_late: false,
            is_investment_advice_64: true,
            is_retail_client: true,
            conflict_disclosed_63_2: true,
            product_governance_ok_63_4: true,
            suitability_assessed_64_3: true,
            suitability_report_given_64_4: true,
            org_and_dora_ict_ok_80_1: true,
            annual_turnover_cents: 50_000_000_000,
        });
        assert_eq!(out.prev_band, 0);
        assert_eq!(out.curr_band, 1);
        assert!(out.threshold_crossed_33);
        assert!(!out.notice_timely_33);
        assert!(out.voting_rights_suspended_44);
        // Reported 300 vs actual 305 -> diff 5, 5*10 = 50 < 305 and same band => § 44(1) S.4 safe harbor blocks 6m extension
        assert!(!out.extended_6m_suspension_44);
        assert_eq!(out.max_corporate_fine_120_cents, 2_500_000_000);
    }

    #[test]
    fn test_kagb_100m_vs_500m_thresholds() {
        let out = eval_kagb_2026(KagbInput {
            is_collective_investment_1_1: true,
            is_ogaw_1_2: false,
            is_spezial_aif_only: true,
            is_open_ended_publikums_aif: false,
            uses_leverage: false,
            redemption_lockup_years: 5,
            aum_incl_leverage_cents: 50_000_000_000,
            opted_into_full_kagb: false,
            has_kagb20_license: false,
            has_kagb44_registration: true,
            risk_diversified_214: false,
            fair_value_determinable_285: true,
            leverage_bps: 0,
            max_permitted_leverage_bps: 0,
        });
        assert_eq!(out.kagb_regime_code, 1);
        assert_eq!(out.active_threshold_cents, 50_000_000_000);
        assert!(out.registration_44_only);
        assert!(!out.authorization_breach);
    }

    #[test]
    fn test_vag_ancillary_excluded_from_mcr() {
        let out = eval_vag_2026(VagInput {
            basic_own_funds_cents: 90_000_000,
            ancillary_own_funds_approved_cents: 200_000_000,
            scr_cents: 250_000_000,
            mcr_cents: 100_000_000,
            threatened_breach_3m: false,
            eiopa_adverse_situation_134_4: false,
            detect_year: 2026,
            detect_month: 5,
            detect_day: 4,
            holiday_mask: 1, // e.g., June 4 Fronleichnam in Bavaria (DE-BY)
            bafin_notified_immediately: true,
        });
        assert!(out.scr_covered); // 290M >= 250M
        assert!(!out.mcr_covered); // Basic own funds 90M < 100M MCR!
        assert_eq!(out.intervention_level, 3);
        assert_eq!(out.plan_submission_months, 1);
        assert_eq!(out.plan_due_ymd, 20260605); // Shifted from Thu 2026-06-04 (Fronleichnam) to Fri 2026-06-05!
    }

    #[test]
    fn test_vvg_38_16state_holiday_divergence_and_fault_tiers() {
        // Notice on 2026-05-21 + 14d = 2026-06-04 (Thu, Fronleichnam in BY/BW/HE/NW/RP/SL, workday in BE/HH/NI)
        let base = VvgInput {
            claim_cents: 10_000_000,
            disclosure_breach_19: false,
            disclosure_fault_tier: 0,
            textform_warning_19_5: true,
            insurer_knew_fact_19_5: false,
            would_contract_other_terms_19_4: false,
            disclosure_breach_causal_21_2: false,
            years_since_contract_21_3: 1,
            obligation_breach_28: false,
            obligation_fault_tier: 0,
            obligation_causal_28_3: false,
            post_claim_info_warning_28_4: true,
            insured_event_fault_tier_81: 2,
            gross_negligence_cut_bps: 4000,
            first_premium_unpaid_37: false,
            first_premium_fault_37: false,
            first_premium_warning_37_2: false,
            subseq_dunning_valid_38_1: true,
            subseq_grace_days_specified: 14,
            dunning_year: 2026,
            dunning_month: 5,
            dunning_day: 21,
            claim_year: 2026,
            claim_month: 6,
            claim_day: 5,
            subseq_unpaid_at_claim: true,
            holiday_mask_grace: 0, // Berlin: 2026-06-04 is a normal workday -> grace expires 2026-06-04 -> claim on 2026-06-05 barred!
            holiday_mask_cure: 0,
            horty_pro_mask: 7,
            horty_con_mask: 1,
        };
        let berlin = eval_vvg_2026(base);
        assert_eq!(berlin.grace_due_ymd, 20260604);
        assert!(berlin.subseq_premium_bars_payout);
        assert_eq!(berlin.payout_cents, 0);
        assert_eq!(berlin.horty_classification_code, 0); // AFortioriSafe

        let bavaria = eval_vvg_2026(VvgInput {
            holiday_mask_grace: 1, // Bavaria: 2026-06-04 is Fronleichnam -> grace shifts to 2026-06-05 -> claim on 2026-06-05 NOT barred!
            ..base
        });
        assert_eq!(bavaria.grace_due_ymd, 20260605);
        assert!(!bavaria.subseq_premium_bars_payout);
        assert_eq!(bavaria.payout_cents, 6_000_000); // 40% gross negligence reduction under § 81(2) VVG
    }

    #[test]
    fn test_cluster4_extreme_dates_and_offsets_do_not_panic_and_reject() {
        let vag_base = VagInput {
            basic_own_funds_cents: 1_000_000,
            ancillary_own_funds_approved_cents: 0,
            scr_cents: 1_000_000,
            mcr_cents: 500_000,
            threatened_breach_3m: false,
            eiopa_adverse_situation_134_4: false,
            detect_year: 2026,
            detect_month: 5,
            detect_day: 4,
            holiday_mask: 0,
            bafin_notified_immediately: true,
        };
        assert_eq!(try_eval_vag_2026(vag_base), Ok(eval_vag_2026(vag_base)));
        for extreme_year in [1_000_000_000_000_000_i64, i64::MIN, i64::MAX] {
            let bad = VagInput {
                detect_year: extreme_year,
                ..vag_base
            };
            assert!(matches!(
                try_eval_vag_2026(bad),
                Err(DomainError::OutOfRange {
                    field: "detect_year",
                    ..
                })
            ));
            let _ = eval_vag_2026(bad);
        }

        let vvg_base = VvgInput {
            claim_cents: 10_000_000,
            disclosure_breach_19: false,
            disclosure_fault_tier: 0,
            textform_warning_19_5: true,
            insurer_knew_fact_19_5: false,
            would_contract_other_terms_19_4: false,
            disclosure_breach_causal_21_2: false,
            years_since_contract_21_3: 1,
            obligation_breach_28: false,
            obligation_fault_tier: 0,
            obligation_causal_28_3: false,
            post_claim_info_warning_28_4: true,
            insured_event_fault_tier_81: 0,
            gross_negligence_cut_bps: 0,
            first_premium_unpaid_37: false,
            first_premium_fault_37: false,
            first_premium_warning_37_2: false,
            subseq_dunning_valid_38_1: true,
            subseq_grace_days_specified: 14,
            dunning_year: 2026,
            dunning_month: 5,
            dunning_day: 21,
            claim_year: 2026,
            claim_month: 6,
            claim_day: 5,
            subseq_unpaid_at_claim: true,
            holiday_mask_grace: 0,
            holiday_mask_cure: 0,
            horty_pro_mask: 7,
            horty_con_mask: 1,
        };
        assert_eq!(try_eval_vvg_2026(vvg_base), Ok(eval_vvg_2026(vvg_base)));
        for extreme_year in [1_000_000_000_000_000_i64, i64::MIN, i64::MAX] {
            let bad = VvgInput {
                dunning_year: extreme_year,
                ..vvg_base
            };
            assert!(matches!(
                try_eval_vvg_2026(bad),
                Err(DomainError::OutOfRange {
                    field: "dunning_year",
                    ..
                })
            ));
            let _ = eval_vvg_2026(bad);
        }
        for extreme_delta in [i64::MAX, i64::MIN] {
            let bad = VvgInput {
                subseq_grace_days_specified: extreme_delta,
                ..vvg_base
            };
            assert!(matches!(
                try_eval_vvg_2026(bad),
                Err(DomainError::OutOfRange {
                    field: "subseq_grace_days_specified",
                    ..
                })
            ));
            let _ = eval_vvg_2026(bad);
        }
    }
}
