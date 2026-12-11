// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::vec::Vec;

use crate::deadlines_bgb::{
    add_days, add_months_clamped, bgb_193_shift, days_from_civil, days_in_month, DateYMD,
};
use crate::domain::{
    check_range, sat_i128_to_i64, DomainError, MAX_AS_OF_YMD, MAX_BPS, MAX_DATE_DAY,
    MAX_DATE_MONTH, MAX_DATE_YEAR, MAX_HOLIDAY_MASK, MAX_MONETARY_CENTS, MAX_TOLLING_DAYS,
    MIN_DATE_DAY, MIN_DATE_MONTH, MIN_DATE_YEAR,
};
use crate::deontic::{
    eval_static_deontic_action, eval_static_outcomes_ctx, BurdenBearer, EpistemicMode, EvalContext,
    Modality, RuleLayer, RuleOutcome, StaticNormRule,
};
use crate::horty::{eval_horty_slice, PrecedentCase};

pub const MOPEG_EFFECTIVE_YMD: i64 = 20_240_101;
pub const UMWG_SUPERMAJORITY_BPS: i64 = 7_500;
pub const BPS_FULL_DENOMINATOR: i64 = 10_000;
pub const BGB_195_REGULAR_MONTHS: i64 = 36;
pub const BGB_199_MAX_CAP_MONTHS: i64 = 120;
pub const BGB_203_S2_ABLAUF_MONTHS: i64 = 3;
pub const UMWG_14_CHALLENGE_MONTHS: i64 = 1;
pub const UMWG_133_STANDARD_YEARS: i64 = 5;
pub const UMWG_133_PENSION_YEARS: i64 = 10;

pub const ACT_BIND_EXTERNAL: i64 = 0;
pub const ACT_INTERNAL_DUTY: i64 = 1;
pub const ACT_FORM_AND_UMWG: i64 = 2;
pub const ACT_CLAIM_ENFORCE: i64 = 3;
pub const ACT_OMIT_DEAL: i64 = 4;

pub const CONTESTED_DIM_K: i64 = 5;
pub const TOTAL_CORNERS: i64 = 32;

pub const REWRITE_COST_BIT0_NOTARIAL_15_3_CENTS: i64 = 400_000;
pub const REWRITE_COST_BIT1_SUPERMAJORITY_OR_COSIGNER_CENTS: i64 = 250_000;
pub const REWRITE_COST_BIT2_SEVER_OR_NOTARIZE_SIDE_LETTER_CENTS: i64 = 150_000;
pub const REWRITE_COST_BIT3_SECURITY_OR_CURE_133_181_CENTS: i64 = 600_000;
pub const REWRITE_COST_BIT4_RINGFENCE_ASSETS_134_CENTS: i64 = 900_000;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct CorporateDealInput {
    pub transaction_value_cents: i64,
    pub approval_threshold_cents: i64,
    pub has_internal_approval: bool,
    pub is_real_estate_deal: bool,
    pub rep_kind: i64,
    pub joint_co_signer_present: bool,
    pub self_dealing_181_present: bool,
    pub self_dealing_181_exempted: bool,
    pub einheits_kg_mode: bool,
    pub kommanditist_voted_approval: bool,
    pub counterparty_bad_faith_epistemic: i64,
    pub share_transfer_deal: bool,
    pub notarial_deed_present: bool,
    pub informal_earnout_side_letter: bool,
    pub charter_waives_notarial_or_mandatory: bool,
    pub umwg_kind: i64,
    pub vote_yes_bps: i64,
    pub conflicted_shares_bps: i64,
    pub sonderrechte_impaired: bool,
    pub sonderrechte_consented: bool,
    pub anlagegesellschaft_asset_split: bool,
    pub operates_business_only_transferor: bool,
    pub pension_obligation_claim: bool,
    pub spaltung_operating_unit_cents: i64,
    pub claim_arose_year: i64,
    pub claim_arose_month: i64,
    pub claim_arose_day: i64,
    pub knowledge_year: i64,
    pub knowledge_month: i64,
    pub knowledge_day: i64,
    pub tolling_start_days: i64,
    pub tolling_days_negotiation_203: i64,
    pub neg_end_year: i64,
    pub neg_end_month: i64,
    pub neg_end_day: i64,
    pub litigation_tolling_days_204: i64,
    pub restarted_neubeginn_212: bool,
    pub restarted_year: i64,
    pub restarted_month: i64,
    pub restarted_day: i64,
    pub action_year: i64,
    pub action_month: i64,
    pub action_day: i64,
    pub holiday_mask: i64,
    pub as_of_ymd: i64,
    pub epistemic_mode: i64,
    pub enable_layer_b: bool,
    pub enable_layer_c: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct CorporateDealOutput {
    pub has_base_authority: bool,
    pub prokura_49_2_real_estate_blocked: bool,
    pub bgb_181_blocked: bool,
    pub einheits_kg_170_blocked: bool,
    pub evidenz_abuse_strict: bool,
    pub external_power_valid: bool,
    pub internal_duty_forbidden: bool,
    pub valid_yet_forbidden_trap: bool,
    pub form_defect_15_3: bool,
    pub side_letter_defect_15_4_139: bool,
    pub effective_vote_bps: i64,
    pub effective_vote_denominator_bps: i64,
    pub umwg_supermajority_failed: bool,
    pub umwg_sonderrechte_failed: bool,
    pub umwg_notarial_failed: bool,
    pub is_rechtsgrundverweisung_125: bool,
    pub is_rechtsfolgenverweisung_134_3: bool,
    pub anlagegesellschaft_134_triggered: bool,
    pub umwg_liability_years: i64,
    pub spaltung_liability_exposure_cents: i64,
    pub deal_valid_strict: bool,
    pub pre_mopeg_regime: bool,
    pub charter_clause_defeated_by_statute: bool,
    pub prescription_base_expiry_ymd: i64,
    pub prescription_expiry_ymd: i64,
    pub prescription_margin_days: i64,
    pub prescription_time_barred: bool,
    pub ablaufhemmung_203_s2_active: bool,
    pub umwg_14_raw_deadline_ymd: i64,
    pub umwg_14_shifted_deadline_ymd: i64,
    pub umwg_14_bgb193_shift_days: i64,
    pub umwg_14_margin_days: i64,
    pub umwg_14_time_barred: bool,
    pub safe_corners_count: i64,
    pub power_valid_corners_count: i64,
    pub deal_valid_corners_count: i64,
    pub spaltung_liable_corners_count: i64,
    pub universally_safe_all_32_corners: bool,
    pub deontic_external_power_strict: bool,
    pub deontic_external_power_possible: bool,
    pub deontic_internal_forbidden_strict: bool,
    pub deontic_deal_invalid_strict: bool,
    pub deontic_spaltung_liability_strict: bool,
    pub horty_power_cls: i64,
    pub horty_form_umwg_cls: i64,
    pub horty_form_umwg_delta_cost: i64,
    pub horty_verjaehrung_cls: i64,
    pub missing_evidence_mask: i64,
    pub missing_evidence_count: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ClauseRewriteOutput {
    pub found: bool,
    pub action_mask: i64,
    pub total_cost_cents: i64,
    pub safe_corners_before: i64,
    pub safe_corners_after: i64,
    pub invalid_or_liable_corners_after: i64,
    pub universally_safe_after: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct PhaseGridRequestC2 {
    pub base_input: CorporateDealInput,
    pub max_day_offset: i64,
    pub day_step: i64,
    pub min_vote_bps: i64,
    pub max_vote_bps: i64,
    pub bps_step: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct PhaseGridCellC2 {
    pub day_offset: i64,
    pub action_ymd: i64,
    pub vote_yes_bps: i64,
    pub effective_vote_bps: i64,
    pub umwg_supermajority_failed: bool,
    pub deal_valid_strict: bool,
    pub prescription_time_barred: bool,
    pub umwg_14_time_barred: bool,
    pub safe_corners_count: i64,
    pub universally_safe_all_32_corners: bool,
    pub deontic_deal_invalid_strict: bool,
    pub horty_form_umwg_cls: i64,
    pub horty_verjaehrung_cls: i64,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct PhaseGridResultC2 {
    pub day_offsets: Vec<i64>,
    pub vote_bps_values: Vec<i64>,
    pub cells: Vec<PhaseGridCellC2>,
    pub total_cells: i64,
    pub universally_safe_cells: i64,
    pub supermajority_failed_cells: i64,
    pub time_barred_cells: i64,
    pub cliff_supermajority_bps: i64,
    pub cliff_umwg_14_margin_days: i64,
    pub cliff_prescription_margin_days: i64,
}

#[inline]
const fn norm_date(y: i64, m: i64, d: i64) -> DateYMD {
    let cy = if y < 1900 {
        1900
    } else if y > 2400 {
        2400
    } else {
        y
    };
    let cm = if m < 1 {
        1
    } else if m > 12 {
        12
    } else {
        m
    };
    let dim = days_in_month(cy, cm);
    let cd = if d < 1 {
        1
    } else if d > dim {
        dim
    } else {
        d
    };
    DateYMD {
        year: cy,
        month: cm,
        day: cd,
    }
}

#[inline]
const fn ymd(d: DateYMD) -> i64 {
    sat_i128_to_i64((d.year as i128) * 10_000 + (d.month as i128) * 100 + (d.day as i128))
}

#[inline]
const fn date_days(d: DateYMD) -> i64 {
    days_from_civil(d.year, d.month, d.day)
}

/// Validate `CorporateDealInput` against safe corporate, monetary, and calendar domain bounds.
pub const fn validate_corporate_deal_input(input: &CorporateDealInput) -> Result<(), DomainError> {
    if let Err(e) = check_range(
        "transaction_value_cents",
        input.transaction_value_cents,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "approval_threshold_cents",
        input.approval_threshold_cents,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("rep_kind", input.rep_kind, 0, 4) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "counterparty_bad_faith_epistemic",
        input.counterparty_bad_faith_epistemic,
        0,
        3,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("umwg_kind", input.umwg_kind, 0, 3) {
        return Err(e);
    }
    if let Err(e) = check_range("vote_yes_bps", input.vote_yes_bps, 0, MAX_BPS) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "conflicted_shares_bps",
        input.conflicted_shares_bps,
        0,
        MAX_BPS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "spaltung_operating_unit_cents",
        input.spaltung_operating_unit_cents,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "claim_arose_year",
        input.claim_arose_year,
        MIN_DATE_YEAR,
        MAX_DATE_YEAR,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "claim_arose_month",
        input.claim_arose_month,
        MIN_DATE_MONTH,
        MAX_DATE_MONTH,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "claim_arose_day",
        input.claim_arose_day,
        MIN_DATE_DAY,
        MAX_DATE_DAY,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "knowledge_year",
        input.knowledge_year,
        MIN_DATE_YEAR,
        MAX_DATE_YEAR,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "knowledge_month",
        input.knowledge_month,
        MIN_DATE_MONTH,
        MAX_DATE_MONTH,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "knowledge_day",
        input.knowledge_day,
        MIN_DATE_DAY,
        MAX_DATE_DAY,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "tolling_start_days",
        input.tolling_start_days,
        0,
        MAX_TOLLING_DAYS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "tolling_days_negotiation_203",
        input.tolling_days_negotiation_203,
        0,
        MAX_TOLLING_DAYS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "neg_end_year",
        input.neg_end_year,
        MIN_DATE_YEAR,
        MAX_DATE_YEAR,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "neg_end_month",
        input.neg_end_month,
        MIN_DATE_MONTH,
        MAX_DATE_MONTH,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("neg_end_day", input.neg_end_day, MIN_DATE_DAY, MAX_DATE_DAY) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "litigation_tolling_days_204",
        input.litigation_tolling_days_204,
        0,
        MAX_TOLLING_DAYS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "restarted_year",
        input.restarted_year,
        MIN_DATE_YEAR,
        MAX_DATE_YEAR,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "restarted_month",
        input.restarted_month,
        MIN_DATE_MONTH,
        MAX_DATE_MONTH,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "restarted_day",
        input.restarted_day,
        MIN_DATE_DAY,
        MAX_DATE_DAY,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "action_year",
        input.action_year,
        MIN_DATE_YEAR,
        MAX_DATE_YEAR,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "action_month",
        input.action_month,
        MIN_DATE_MONTH,
        MAX_DATE_MONTH,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("action_day", input.action_day, MIN_DATE_DAY, MAX_DATE_DAY) {
        return Err(e);
    }
    if let Err(e) = check_range("holiday_mask", input.holiday_mask, 0, MAX_HOLIDAY_MASK) {
        return Err(e);
    }
    if let Err(e) = check_range("as_of_ymd", input.as_of_ymd, 0, MAX_AS_OF_YMD) {
        return Err(e);
    }
    if let Err(e) = check_range("epistemic_mode", input.epistemic_mode, 0, 1) {
        return Err(e);
    }
    Ok(())
}

/// Validate `PhaseGridRequestC2` against safe domain bounds.
pub const fn validate_phase_grid_request_c2(req: &PhaseGridRequestC2) -> Result<(), DomainError> {
    if let Err(e) = validate_corporate_deal_input(&req.base_input) {
        return Err(e);
    }
    if let Err(e) = check_range("max_day_offset", req.max_day_offset, 1, 365) {
        return Err(e);
    }
    if let Err(e) = check_range("day_step", req.day_step, 1, 365) {
        return Err(e);
    }
    if let Err(e) = check_range("min_vote_bps", req.min_vote_bps, 0, MAX_BPS) {
        return Err(e);
    }
    if let Err(e) = check_range("max_vote_bps", req.max_vote_bps, 0, MAX_BPS) {
        return Err(e);
    }
    if let Err(e) = check_range("bps_step", req.bps_step, 1, MAX_BPS) {
        return Err(e);
    }
    Ok(())
}

#[derive(Debug, Clone, Copy)]
struct NormalizedState {
    rk: i64,
    bad_faith_ep: i64,
    umwg: i64,
    as_of: i64,
    ep_mode: i64,
    pre_mopeg_regime: bool,
    has_base_authority: bool,
    prokura_49_2_real_estate_blocked: bool,
    bgb_181_blocked: bool,
    einheits_kg_170_blocked: bool,
    internal_duty_forbidden: bool,
    evidenz_abuse_strict: bool,
    external_power_valid: bool,
    valid_yet_forbidden_trap: bool,
    form_defect_15_3: bool,
    side_letter_defect_15_4_139: bool,
    effective_vote_bps: i64,
    effective_vote_denominator_bps: i64,
    umwg_supermajority_failed: bool,
    umwg_sonderrechte_failed: bool,
    umwg_notarial_failed: bool,
    is_rechtsgrundverweisung_125: bool,
    is_rechtsfolgenverweisung_134_3: bool,
    anlagegesellschaft_134_triggered: bool,
    umwg_liability_years: i64,
    spaltung_liability_exposure_cents: i64,
    deal_valid_strict: bool,
    tol_neg_203: i64,
    tol_lit_204: i64,
    neg_end_date: DateYMD,
    action_date: DateYMD,
    base_expiry_date: DateYMD,
    expiry_date: DateYMD,
    valid_tolling_start: bool,
    prescription_base_expiry_ymd: i64,
    prescription_expiry_ymd: i64,
    prescription_margin_days: i64,
    prescription_time_barred: bool,
    ablaufhemmung_203_s2_active: bool,
    umwg_14_raw: DateYMD,
    umwg_14_raw_deadline_ymd: i64,
    umwg_14_shifted_deadline_ymd: i64,
    umwg_14_bgb193_shift_days: i64,
    umwg_14_margin_days: i64,
    umwg_14_time_barred: bool,
}

#[inline]
fn normalize_state(input: &CorporateDealInput) -> NormalizedState {
    let tx_val = input.transaction_value_cents.max(0);
    let appr_thresh = input.approval_threshold_cents.max(0);
    let rk = if (0..=4).contains(&input.rep_kind) {
        input.rep_kind
    } else {
        4
    };
    let bad_faith_ep = if (0..=3).contains(&input.counterparty_bad_faith_epistemic) {
        input.counterparty_bad_faith_epistemic
    } else {
        0
    };
    let umwg = if (0..=3).contains(&input.umwg_kind) {
        input.umwg_kind
    } else {
        0
    };
    let yes_bps = input.vote_yes_bps.clamp(0, BPS_FULL_DENOMINATOR);
    let conf_bps = input.conflicted_shares_bps.clamp(0, BPS_FULL_DENOMINATOR);
    let spalt_unit_cents = input.spaltung_operating_unit_cents.max(0);

    let arose_date = norm_date(
        input.claim_arose_year,
        input.claim_arose_month,
        input.claim_arose_day,
    );
    let know_date = norm_date(
        input.knowledge_year,
        input.knowledge_month,
        input.knowledge_day,
    );
    let neg_end_date = norm_date(input.neg_end_year, input.neg_end_month, input.neg_end_day);
    let restarted_date = norm_date(
        input.restarted_year,
        input.restarted_month,
        input.restarted_day,
    );
    let action_date = norm_date(input.action_year, input.action_month, input.action_day);

    let tol_start = input.tolling_start_days.max(0);
    let tol_neg_203 = input.tolling_days_negotiation_203.max(0);
    let tol_lit_204 = input.litigation_tolling_days_204.max(0);
    let hmask = input.holiday_mask.clamp(0, 255);
    let as_of = input.as_of_ymd.max(0);
    let ep_mode = if input.epistemic_mode == 1 { 1 } else { 0 };
    let pre_mopeg_regime = as_of < MOPEG_EFFECTIVE_YMD;

    let has_base_authority = (rk == 0)
        || (rk == 1 && input.joint_co_signer_present)
        || (rk == 2)
        || (rk == 3 && input.joint_co_signer_present);
    let prokura_49_2_real_estate_blocked = (rk == 2 || rk == 3) && input.is_real_estate_deal;
    let bgb_181_blocked = input.self_dealing_181_present && !input.self_dealing_181_exempted;
    let einheits_kg_170_blocked =
        input.einheits_kg_mode && input.kommanditist_voted_approval && pre_mopeg_regime;
    let internal_duty_forbidden = (tx_val > appr_thresh) && !input.has_internal_approval;
    let evidenz_abuse_strict =
        input.enable_layer_b && internal_duty_forbidden && (bad_faith_ep == 3);
    let external_power_valid = has_base_authority
        && !prokura_49_2_real_estate_blocked
        && !bgb_181_blocked
        && !einheits_kg_170_blocked
        && !evidenz_abuse_strict;
    let valid_yet_forbidden_trap = external_power_valid && internal_duty_forbidden;

    let form_defect_15_3 = input.share_transfer_deal && !input.notarial_deed_present;
    let side_letter_defect_15_4_139 =
        (input.share_transfer_deal || umwg > 0) && input.informal_earnout_side_letter;
    let effective_yes = (yes_bps - conf_bps).max(0);
    let effective_vote_denominator_bps = (BPS_FULL_DENOMINATOR - conf_bps).max(0);
    let effective_vote_bps = if effective_vote_denominator_bps == 0 {
        0
    } else {
        (((effective_yes as i128) * (BPS_FULL_DENOMINATOR as i128))
            / (effective_vote_denominator_bps as i128)) as i64
    };
    let umwg_supermajority_failed = (umwg > 0) && (effective_vote_bps < UMWG_SUPERMAJORITY_BPS);
    let umwg_sonderrechte_failed =
        (umwg > 0) && input.sonderrechte_impaired && !input.sonderrechte_consented;
    let umwg_notarial_failed = (umwg > 0) && !input.notarial_deed_present;
    let is_rechtsgrundverweisung_125 = umwg == 2 || umwg == 3;
    let is_rechtsfolgenverweisung_134_3 =
        (umwg == 2 || umwg == 3) && input.anlagegesellschaft_asset_split;
    let anlagegesellschaft_134_triggered = (umwg == 2 || umwg == 3)
        && input.anlagegesellschaft_asset_split
        && input.operates_business_only_transferor;
    let umwg_liability_years = if umwg != 2 && umwg != 3 {
        0
    } else if input.pension_obligation_claim {
        UMWG_133_PENSION_YEARS
    } else {
        UMWG_133_STANDARD_YEARS
    };
    let spaltung_liability_exposure_cents = if anlagegesellschaft_134_triggered
        || ((umwg == 2 || umwg == 3) && input.pension_obligation_claim)
    {
        spalt_unit_cents
    } else {
        0
    };
    let deal_valid_strict = external_power_valid
        && !form_defect_15_3
        && !side_letter_defect_15_4_139
        && !umwg_notarial_failed
        && !umwg_supermajority_failed
        && !umwg_sonderrechte_failed;

    let (base_expiry_date, tol_anchor_date) = if input.restarted_neubeginn_212 {
        (
            add_months_clamped(restarted_date, BGB_195_REGULAR_MONTHS),
            restarted_date,
        )
    } else {
        let reg_3y_date = DateYMD {
            year: arose_date.year.max(know_date.year) + 3,
            month: 12,
            day: 31,
        };
        let max_10y_date = add_months_clamped(arose_date, BGB_199_MAX_CAP_MONTHS);
        let base_exp = if date_days(reg_3y_date) <= date_days(max_10y_date) {
            reg_3y_date
        } else {
            max_10y_date
        };
        (base_exp, arose_date)
    };
    let prescription_base_expiry_ymd = ymd(base_expiry_date);
    let tol_start_date = add_days(tol_anchor_date, tol_start);
    let valid_tolling_start = date_days(tol_start_date) <= date_days(base_expiry_date);
    let (ablaufhemmung_203_s2_active, expiry_date) =
        if valid_tolling_start && (tol_neg_203 > 0 || tol_lit_204 > 0) {
            let tol_total = tol_neg_203.saturating_add(tol_lit_204);
            let tolled_date = add_days(base_expiry_date, tol_total);
            if tol_neg_203 > 0 {
                let ablauf_date = add_months_clamped(neg_end_date, BGB_203_S2_ABLAUF_MONTHS);
                let ablauf_active = date_days(ablauf_date) > date_days(tolled_date);
                (
                    ablauf_active,
                    if ablauf_active {
                        ablauf_date
                    } else {
                        tolled_date
                    },
                )
            } else {
                (false, tolled_date)
            }
        } else {
            (false, base_expiry_date)
        };
    let prescription_expiry_ymd = ymd(expiry_date);
    let prescription_margin_days =
        sat_i128_to_i64((date_days(expiry_date) as i128) - (date_days(action_date) as i128));
    let prescription_time_barred = prescription_margin_days < 0;

    let (
        umwg_14_raw,
        umwg_14_raw_deadline_ymd,
        umwg_14_shifted_deadline_ymd,
        umwg_14_bgb193_shift_days,
        umwg_14_margin_days,
        umwg_14_time_barred,
    ) = if umwg > 0 {
        let raw = add_months_clamped(arose_date, UMWG_14_CHALLENGE_MONTHS);
        let shifted = bgb_193_shift(raw, 0, hmask);
        let shift_days =
            sat_i128_to_i64((date_days(shifted) as i128) - (date_days(raw) as i128));
        let margin_days =
            sat_i128_to_i64((date_days(shifted) as i128) - (date_days(action_date) as i128));
        (
            raw,
            ymd(raw),
            ymd(shifted),
            shift_days,
            margin_days,
            margin_days < 0,
        )
    } else {
        (arose_date, 0, 0, 0, 0, false)
    };

    NormalizedState {
        rk,
        bad_faith_ep,
        umwg,
        as_of,
        ep_mode,
        pre_mopeg_regime,
        has_base_authority,
        prokura_49_2_real_estate_blocked,
        bgb_181_blocked,
        einheits_kg_170_blocked,
        internal_duty_forbidden,
        evidenz_abuse_strict,
        external_power_valid,
        valid_yet_forbidden_trap,
        form_defect_15_3,
        side_letter_defect_15_4_139,
        effective_vote_bps,
        effective_vote_denominator_bps,
        umwg_supermajority_failed,
        umwg_sonderrechte_failed,
        umwg_notarial_failed,
        is_rechtsgrundverweisung_125,
        is_rechtsfolgenverweisung_134_3,
        anlagegesellschaft_134_triggered,
        umwg_liability_years,
        spaltung_liability_exposure_cents,
        deal_valid_strict,
        tol_neg_203,
        tol_lit_204,
        neg_end_date,
        action_date,
        base_expiry_date,
        expiry_date,
        valid_tolling_start,
        prescription_base_expiry_ymd,
        prescription_expiry_ymd,
        prescription_margin_days,
        prescription_time_barred,
        ablaufhemmung_203_s2_active,
        umwg_14_raw,
        umwg_14_raw_deadline_ymd,
        umwg_14_shifted_deadline_ymd,
        umwg_14_bgb193_shift_days,
        umwg_14_margin_days,
        umwg_14_time_barred,
    }
}

#[derive(Debug, Clone, Copy)]
struct CornerStats {
    safe_corners_count: i64,
    power_valid_corners_count: i64,
    deal_valid_corners_count: i64,
    spaltung_liable_corners_count: i64,
}

#[inline]
fn eval_32_corners(input: &CorporateDealInput, st: &NormalizedState) -> CornerStats {
    let expiry_strict_203 = if st.valid_tolling_start && st.tol_neg_203 > 0 {
        let min_neg = if st.tol_neg_203 < 30 {
            st.tol_neg_203
        } else {
            30
        };
        let tolled_strict_203 =
            add_days(st.base_expiry_date, min_neg.saturating_add(st.tol_lit_204));
        let ablauf_strict_203 = add_months_clamped(st.neg_end_date, BGB_203_S2_ABLAUF_MONTHS);
        if date_days(ablauf_strict_203) >= date_days(tolled_strict_203) {
            ablauf_strict_203
        } else {
            tolled_strict_203
        }
    } else {
        st.expiry_date
    };
    let prescr_barred_strict_203 =
        ((date_days(expiry_strict_203) as i128) - (date_days(st.action_date) as i128)) < 0;
    let umwg_14_barred_raw = (st.umwg > 0)
        && (((date_days(st.umwg_14_raw) as i128) - (date_days(st.action_date) as i128)) < 0);

    let base_power_ok = st.has_base_authority
        && !st.prokura_49_2_real_estate_blocked
        && !st.bgb_181_blocked
        && !st.einheits_kg_170_blocked;
    let base_form_or_umwg_void = st.form_defect_15_3
        || st.umwg_notarial_failed
        || st.umwg_supermajority_failed
        || st.umwg_sonderrechte_failed;
    let is_spaltung = st.umwg == 2 || st.umwg == 3;
    let side_letter_contested_healable =
        input.share_transfer_deal && input.notarial_deed_present && input.enable_layer_b;

    let mut safe_corners_count = 0i64;
    let mut power_valid_corners_count = 0i64;
    let mut deal_valid_corners_count = 0i64;
    let mut spaltung_liable_corners_count = 0i64;

    let mut mask = 0i64;
    while mask < TOTAL_CORNERS {
        let c0 = (mask & 1) != 0;
        let c1 = ((mask >> 1) & 1) != 0;
        let c2 = ((mask >> 2) & 1) != 0;
        let c3 = ((mask >> 3) & 1) != 0;
        let c4 = ((mask >> 4) & 1) != 0;

        let corner_evidenz = input.enable_layer_b
            && st.internal_duty_forbidden
            && ((st.bad_faith_ep == 3)
                || (!c0 && (st.bad_faith_ep == 2 || (st.bad_faith_ep == 1 && st.ep_mode == 0))));
        let corner_power_valid = base_power_ok && !corner_evidenz;
        let corner_side_letter_void = if !st.side_letter_defect_15_4_139 {
            false
        } else if side_letter_contested_healable {
            c4
        } else {
            true
        };
        let corner_form_or_umwg_void = base_form_or_umwg_void || corner_side_letter_void;
        let corner_deal_valid = corner_power_valid && !corner_form_or_umwg_void;
        let corner_internal_violation = st.internal_duty_forbidden;
        let corner_spaltung_liable = is_spaltung
            && ((input.anlagegesellschaft_asset_split
                && (input.operates_business_only_transferor || !c3))
                || input.pension_obligation_claim);
        let corner_umwg_14_barred = if c1 {
            st.umwg_14_time_barred
        } else {
            umwg_14_barred_raw
        };
        let corner_prescr_barred = if input.enable_layer_b && c2 {
            prescr_barred_strict_203
        } else {
            st.prescription_time_barred
        };
        let corner_time_barred = corner_prescr_barred || corner_umwg_14_barred;
        let corner_safe = corner_deal_valid
            && !corner_internal_violation
            && !corner_spaltung_liable
            && !corner_time_barred;

        if corner_power_valid {
            power_valid_corners_count += 1;
        }
        if corner_deal_valid {
            deal_valid_corners_count += 1;
        }
        if corner_spaltung_liable {
            spaltung_liable_corners_count += 1;
        }
        if corner_safe {
            safe_corners_count += 1;
        }

        mask += 1;
    }

    CornerStats {
        safe_corners_count,
        power_valid_corners_count,
        deal_valid_corners_count,
        spaltung_liable_corners_count,
    }
}

const HORTY_CASES_REPRESENTATION_POWER: [PrecedentCase; 6] = [
    PrecedentCase {
        case_id: 101,
        pro_mask: 31,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 102,
        pro_mask: 23,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 103,
        pro_mask: 31,
        con_mask: 2,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 104,
        pro_mask: 31,
        con_mask: 4,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 105,
        pro_mask: 31,
        con_mask: 8,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 106,
        pro_mask: 31,
        con_mask: 16,
        verdict: 1,
    },
];

const HORTY_CASES_FORM_AND_UMWG: [PrecedentCase; 6] = [
    PrecedentCase {
        case_id: 201,
        pro_mask: 31,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 202,
        pro_mask: 31,
        con_mask: 1,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 203,
        pro_mask: 31,
        con_mask: 2,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 204,
        pro_mask: 31,
        con_mask: 4,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 205,
        pro_mask: 31,
        con_mask: 8,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 206,
        pro_mask: 31,
        con_mask: 16,
        verdict: 1,
    },
];

const HORTY_CASES_VERJAEHRUNG: [PrecedentCase; 4] = [
    PrecedentCase {
        case_id: 301,
        pro_mask: 3,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 302,
        pro_mask: 15,
        con_mask: 1,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 303,
        pro_mask: 15,
        con_mask: 2,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 304,
        pro_mask: 15,
        con_mask: 8,
        verdict: 1,
    },
];

fn build_deontic_rules(input: &CorporateDealInput, st: &NormalizedState) -> [StaticNormRule; 14] {
    let r1 = StaticNormRule {
        rule_id: 1,
        modality: Modality::Power.to_i64(),
        target_action: ACT_BIND_EXTERNAL,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if st.has_base_authority { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r2 = StaticNormRule {
        rule_id: 2,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_BIND_EXTERNAL,
        priority_rank: 2500,
        defeats: if st.prokura_49_2_real_estate_blocked {
            &[1]
        } else {
            &[]
        },
        is_contested_bridge: false,
        premise_kind: if st.prokura_49_2_real_estate_blocked {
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

    let r3 = StaticNormRule {
        rule_id: 3,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_BIND_EXTERNAL,
        priority_rank: 2500,
        defeats: if st.bgb_181_blocked { &[1] } else { &[] },
        is_contested_bridge: false,
        premise_kind: if st.bgb_181_blocked { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let einheits_active = input.einheits_kg_mode && input.kommanditist_voted_approval;
    let r4 = StaticNormRule {
        rule_id: 4,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_BIND_EXTERNAL,
        priority_rank: 2500,
        defeats: if einheits_active { &[1] } else { &[] },
        is_contested_bridge: false,
        premise_kind: if einheits_active { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 20_231_231,
    };

    let r5 = StaticNormRule {
        rule_id: 5,
        modality: Modality::Power.to_i64(),
        target_action: ACT_BIND_EXTERNAL,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if einheits_active { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: MOPEG_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };

    let r6_pk = if st.internal_duty_forbidden {
        st.bad_faith_ep
    } else {
        0
    };
    let r6 = StaticNormRule {
        rule_id: 6,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_BIND_EXTERNAL,
        priority_rank: 2500,
        defeats: if r6_pk != 0 { &[1] } else { &[] },
        is_contested_bridge: false,
        premise_kind: r6_pk,
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerBRichterrecht,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r7 = StaticNormRule {
        rule_id: 7,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_INTERNAL_DUTY,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if st.internal_duty_forbidden { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r8 = StaticNormRule {
        rule_id: 8,
        modality: Modality::Liability.to_i64(),
        target_action: ACT_INTERNAL_DUTY,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if st.internal_duty_forbidden { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r9_active = st.form_defect_15_3 || st.umwg_notarial_failed;
    let r9 = StaticNormRule {
        rule_id: 9,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_FORM_AND_UMWG,
        priority_rank: 2500,
        defeats: if r9_active { &[14] } else { &[] },
        is_contested_bridge: false,
        premise_kind: if r9_active { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r10 = StaticNormRule {
        rule_id: 10,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_FORM_AND_UMWG,
        priority_rank: 2500,
        defeats: if st.side_letter_defect_15_4_139 {
            &[14]
        } else {
            &[]
        },
        is_contested_bridge: false,
        premise_kind: if st.side_letter_defect_15_4_139 { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r11_active = st.umwg_supermajority_failed || st.umwg_sonderrechte_failed;
    let r11 = StaticNormRule {
        rule_id: 11,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_FORM_AND_UMWG,
        priority_rank: 2500,
        defeats: if r11_active { &[14] } else { &[] },
        is_contested_bridge: false,
        premise_kind: if r11_active { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r12_active = st.anlagegesellschaft_134_triggered
        || ((st.umwg == 2 || st.umwg == 3) && input.pension_obligation_claim);
    let r12 = StaticNormRule {
        rule_id: 12,
        modality: Modality::Liability.to_i64(),
        target_action: ACT_CLAIM_ENFORCE,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if r12_active { 3 } else { 0 },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r13 = StaticNormRule {
        rule_id: 13,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_CLAIM_ENFORCE,
        priority_rank: 2500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if st.prescription_time_barred || st.umwg_14_time_barred {
            3
        } else {
            0
        },
        premise_env_id: -1,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    let r14 = StaticNormRule {
        rule_id: 14,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_FORM_AND_UMWG,
        priority_rank: 500,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if input.charter_waives_notarial_or_mandatory {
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

    [r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14]
}

#[inline]
const fn bit(cond: bool, shift: u32) -> i64 {
    if cond {
        1i64 << shift
    } else {
        0
    }
}

/// Validated wrapper around `eval_corporate_deal_2026`.
pub fn try_eval_corporate_deal_2026(
    input: CorporateDealInput,
) -> Result<CorporateDealOutput, DomainError> {
    validate_corporate_deal_input(&input)?;
    Ok(eval_corporate_deal_2026(input))
}

/// Validated wrapper around `synthesize_clause_rewrite_c2`.
pub fn try_synthesize_clause_rewrite_c2(
    input: CorporateDealInput,
) -> Result<ClauseRewriteOutput, DomainError> {
    validate_corporate_deal_input(&input)?;
    Ok(synthesize_clause_rewrite_c2(input))
}

/// Validated wrapper around `scan_cluster2_phase_grid`.
pub fn try_scan_cluster2_phase_grid(
    req: PhaseGridRequestC2,
) -> Result<PhaseGridResultC2, DomainError> {
    validate_phase_grid_request_c2(&req)?;
    Ok(scan_cluster2_phase_grid(req))
}

pub fn eval_corporate_deal_2026(input: CorporateDealInput) -> CorporateDealOutput {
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
    let int_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_INTERNAL_DUTY);
    let form_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_FORM_AND_UMWG);
    let claim_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_CLAIM_ENFORCE);

    let r1_outcome = base_outcomes[0];
    let deontic_external_power_strict = r1_outcome == RuleOutcome::Undefeated;
    let deontic_external_power_possible =
        r1_outcome == RuleOutcome::Undefeated || r1_outcome == RuleOutcome::ContestedSurvival;
    let charter_clause_defeated_by_statute = base_outcomes[13] == RuleOutcome::Defeated;

    // HORTY_SPACE_1_REPRESENTATION_POWER
    let h1_pro = bit(st.has_base_authority, 0)
        | bit(!input.is_real_estate_deal || st.rk == 0 || st.rk == 1, 1)
        | bit(
            !input.self_dealing_181_present || input.self_dealing_181_exempted,
            2,
        )
        | bit(st.bad_faith_ep == 0, 3)
        | bit(
            !input.einheits_kg_mode || !input.kommanditist_voted_approval || !st.pre_mopeg_regime,
            4,
        );
    let h1_con = bit(!st.has_base_authority, 0)
        | bit(st.prokura_49_2_real_estate_blocked, 1)
        | bit(st.bgb_181_blocked, 2)
        | bit(st.evidenz_abuse_strict, 3)
        | bit(st.einheits_kg_170_blocked, 4);
    let h1_out = eval_horty_slice(&HORTY_CASES_REPRESENTATION_POWER, h1_pro, h1_con);

    // HORTY_SPACE_2_FORM_AND_UMWG
    let h2_pro = bit(
        input.notarial_deed_present || (!input.share_transfer_deal && st.umwg == 0),
        0,
    ) | bit(
        !input.informal_earnout_side_letter || (!input.share_transfer_deal && st.umwg == 0),
        1,
    ) | bit(
        st.umwg == 0 || st.effective_vote_bps >= UMWG_SUPERMAJORITY_BPS,
        2,
    ) | bit(
        st.umwg == 0 || !input.sonderrechte_impaired || input.sonderrechte_consented,
        3,
    ) | bit(
        !st.anlagegesellschaft_134_triggered
            && !((st.umwg == 2 || st.umwg == 3) && input.pension_obligation_claim),
        4,
    );
    let h2_con = bit(st.form_defect_15_3 || st.umwg_notarial_failed, 0)
        | bit(st.side_letter_defect_15_4_139, 1)
        | bit(st.umwg_supermajority_failed, 2)
        | bit(st.umwg_sonderrechte_failed, 3)
        | bit(st.anlagegesellschaft_134_triggered, 4);
    let h2_out = eval_horty_slice(&HORTY_CASES_FORM_AND_UMWG, h2_pro, h2_con);

    // HORTY_SPACE_3_VERJAEHRUNG
    let has_tolling = st.tol_neg_203 > 0 || st.tol_lit_204 > 0;
    let h3_pro = bit(!st.prescription_time_barred, 0)
        | bit(!st.umwg_14_time_barred, 1)
        | bit(has_tolling && st.valid_tolling_start, 2)
        | bit(input.restarted_neubeginn_212, 3);
    let h3_con = bit(st.prescription_time_barred, 0)
        | bit(st.umwg_14_time_barred, 1)
        | bit(has_tolling && !st.valid_tolling_start, 2)
        | bit(
            (st.umwg == 2 || st.umwg == 3) && input.pension_obligation_claim,
            3,
        );
    let h3_out = eval_horty_slice(&HORTY_CASES_VERJAEHRUNG, h3_pro, h3_con);

    let missing_evidence_mask = bit(st.internal_duty_forbidden && st.bad_faith_ep == 1, 0);
    let missing_evidence_count = (missing_evidence_mask as u64).count_ones() as i64;

    CorporateDealOutput {
        has_base_authority: st.has_base_authority,
        prokura_49_2_real_estate_blocked: st.prokura_49_2_real_estate_blocked,
        bgb_181_blocked: st.bgb_181_blocked,
        einheits_kg_170_blocked: st.einheits_kg_170_blocked,
        evidenz_abuse_strict: st.evidenz_abuse_strict,
        external_power_valid: st.external_power_valid,
        internal_duty_forbidden: st.internal_duty_forbidden,
        valid_yet_forbidden_trap: st.valid_yet_forbidden_trap,
        form_defect_15_3: st.form_defect_15_3,
        side_letter_defect_15_4_139: st.side_letter_defect_15_4_139,
        effective_vote_bps: st.effective_vote_bps,
        effective_vote_denominator_bps: st.effective_vote_denominator_bps,
        umwg_supermajority_failed: st.umwg_supermajority_failed,
        umwg_sonderrechte_failed: st.umwg_sonderrechte_failed,
        umwg_notarial_failed: st.umwg_notarial_failed,
        is_rechtsgrundverweisung_125: st.is_rechtsgrundverweisung_125,
        is_rechtsfolgenverweisung_134_3: st.is_rechtsfolgenverweisung_134_3,
        anlagegesellschaft_134_triggered: st.anlagegesellschaft_134_triggered,
        umwg_liability_years: st.umwg_liability_years,
        spaltung_liability_exposure_cents: st.spaltung_liability_exposure_cents,
        deal_valid_strict: st.deal_valid_strict,
        pre_mopeg_regime: st.pre_mopeg_regime,
        charter_clause_defeated_by_statute,
        prescription_base_expiry_ymd: st.prescription_base_expiry_ymd,
        prescription_expiry_ymd: st.prescription_expiry_ymd,
        prescription_margin_days: st.prescription_margin_days,
        prescription_time_barred: st.prescription_time_barred,
        ablaufhemmung_203_s2_active: st.ablaufhemmung_203_s2_active,
        umwg_14_raw_deadline_ymd: st.umwg_14_raw_deadline_ymd,
        umwg_14_shifted_deadline_ymd: st.umwg_14_shifted_deadline_ymd,
        umwg_14_bgb193_shift_days: st.umwg_14_bgb193_shift_days,
        umwg_14_margin_days: st.umwg_14_margin_days,
        umwg_14_time_barred: st.umwg_14_time_barred,
        safe_corners_count: corners.safe_corners_count,
        power_valid_corners_count: corners.power_valid_corners_count,
        deal_valid_corners_count: corners.deal_valid_corners_count,
        spaltung_liable_corners_count: corners.spaltung_liable_corners_count,
        universally_safe_all_32_corners: corners.safe_corners_count == TOTAL_CORNERS,
        deontic_external_power_strict,
        deontic_external_power_possible,
        deontic_internal_forbidden_strict: int_st.strict_forbidden,
        deontic_deal_invalid_strict: form_st.strict_forbidden,
        deontic_spaltung_liability_strict: claim_st.strict_liability,
        horty_power_cls: h1_out.classification,
        horty_form_umwg_cls: h2_out.classification,
        horty_form_umwg_delta_cost: h2_out.delta_cost,
        horty_verjaehrung_cls: h3_out.classification,
        missing_evidence_mask,
        missing_evidence_count,
    }
}

#[inline]
const fn mask_cost_cents(act_mask: i64) -> i64 {
    (if (act_mask & 1) != 0 {
        REWRITE_COST_BIT0_NOTARIAL_15_3_CENTS
    } else {
        0
    }) + (if (act_mask & 2) != 0 {
        REWRITE_COST_BIT1_SUPERMAJORITY_OR_COSIGNER_CENTS
    } else {
        0
    }) + (if (act_mask & 4) != 0 {
        REWRITE_COST_BIT2_SEVER_OR_NOTARIZE_SIDE_LETTER_CENTS
    } else {
        0
    }) + (if (act_mask & 8) != 0 {
        REWRITE_COST_BIT3_SECURITY_OR_CURE_133_181_CENTS
    } else {
        0
    }) + (if (act_mask & 16) != 0 {
        REWRITE_COST_BIT4_RINGFENCE_ASSETS_134_CENTS
    } else {
        0
    })
}

#[inline]
const fn apply_rewrite_mask(input: &CorporateDealInput, act_mask: i64) -> CorporateDealInput {
    let mut patched = *input;
    if (act_mask & 1) != 0 {
        patched.notarial_deed_present = true;
    }
    if (act_mask & 2) != 0 {
        patched.has_internal_approval = true;
        patched.joint_co_signer_present = true;
        patched.vote_yes_bps = BPS_FULL_DENOMINATOR;
        patched.sonderrechte_consented = true;
    }
    if (act_mask & 4) != 0 {
        patched.informal_earnout_side_letter = false;
    }
    if (act_mask & 8) != 0 {
        patched.self_dealing_181_exempted = true;
        patched.pension_obligation_claim = false;
    }
    if (act_mask & 16) != 0 {
        patched.anlagegesellschaft_asset_split = false;
        patched.operates_business_only_transferor = false;
    }
    patched
}

pub fn synthesize_clause_rewrite_c2(input: CorporateDealInput) -> ClauseRewriteOutput {
    let base_st = normalize_state(&input);
    let base_corners = eval_32_corners(&input, &base_st);
    let safe_before = base_corners.safe_corners_count;

    if safe_before == TOTAL_CORNERS {
        return ClauseRewriteOutput {
            found: true,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: safe_before,
            safe_corners_after: safe_before,
            invalid_or_liable_corners_after: 0,
            universally_safe_after: true,
        };
    }

    let mut best: Option<(i64, i64, CornerStats)> = None;
    let mut act_mask = 1i64;
    while act_mask < TOTAL_CORNERS {
        let cost = mask_cost_cents(act_mask);
        if let Some((best_cost, best_mask, _)) = best {
            if cost > best_cost || (cost == best_cost && act_mask >= best_mask) {
                act_mask += 1;
                continue;
            }
        }
        let patched = apply_rewrite_mask(&input, act_mask);
        let st = normalize_state(&patched);
        let corners = eval_32_corners(&patched, &st);
        if corners.safe_corners_count == TOTAL_CORNERS {
            best = Some((cost, act_mask, corners));
        }
        act_mask += 1;
    }

    match best {
        Some((best_cost, best_mask, corners)) => ClauseRewriteOutput {
            found: true,
            action_mask: best_mask,
            total_cost_cents: best_cost,
            safe_corners_before: safe_before,
            safe_corners_after: corners.safe_corners_count,
            invalid_or_liable_corners_after: TOTAL_CORNERS - corners.safe_corners_count,
            universally_safe_after: true,
        },
        None => ClauseRewriteOutput {
            found: false,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: safe_before,
            safe_corners_after: safe_before,
            invalid_or_liable_corners_after: TOTAL_CORNERS - safe_before,
            universally_safe_after: false,
        },
    }
}

pub fn scan_cluster2_phase_grid(req: PhaseGridRequestC2) -> PhaseGridResultC2 {
    let max_day_offset = req.max_day_offset.clamp(1, 90);
    let day_step = req.day_step.clamp(1, 15);
    let min_vote_bps = req.min_vote_bps.clamp(0, BPS_FULL_DENOMINATOR);
    let max_vote_bps = req
        .max_vote_bps
        .clamp(min_vote_bps, BPS_FULL_DENOMINATOR);
    let bps_step = req.bps_step.clamp(100, 2_500);

    let mut day_offsets = Vec::new();
    let mut d = 0i64;
    while d <= max_day_offset {
        day_offsets.push(d);
        d += day_step;
    }

    let mut vote_bps_values = Vec::new();
    let mut v = min_vote_bps;
    while v <= max_vote_bps {
        vote_bps_values.push(v);
        v += bps_step;
    }

    let base_action = norm_date(
        req.base_input.action_year,
        req.base_input.action_month,
        req.base_input.action_day,
    );

    let mut cells = Vec::with_capacity(day_offsets.len() * vote_bps_values.len());
    let mut universally_safe_cells = 0i64;
    let mut supermajority_failed_cells = 0i64;
    let mut time_barred_cells = 0i64;

    let umwg = if (0..=3).contains(&req.base_input.umwg_kind) {
        req.base_input.umwg_kind
    } else {
        0
    };
    let conf_bps = req
        .base_input
        .conflicted_shares_bps
        .clamp(0, BPS_FULL_DENOMINATOR);
    let effective_vote_denominator_bps = (BPS_FULL_DENOMINATOR - conf_bps).max(0);

    for &day_offset in &day_offsets {
        let shifted_action = add_days(base_action, day_offset);
        let action_ymd = ymd(shifted_action);
        let mut cached: [Option<CorporateDealOutput>; 2] = [None; 2];
        for &vote_bps in &vote_bps_values {
            let effective_yes = (vote_bps - conf_bps).max(0);
            let effective_vote_bps = if effective_vote_denominator_bps == 0 {
                0
            } else {
                (((effective_yes as i128) * (BPS_FULL_DENOMINATOR as i128))
                    / (effective_vote_denominator_bps as i128)) as i64
            };
            let umwg_supermajority_failed =
                (umwg > 0) && (effective_vote_bps < UMWG_SUPERMAJORITY_BPS);
            let slot = umwg_supermajority_failed as usize;

            let out = match cached[slot] {
                Some(out) => out,
                None => {
                    let mut cell_in = req.base_input;
                    cell_in.action_year = shifted_action.year;
                    cell_in.action_month = shifted_action.month;
                    cell_in.action_day = shifted_action.day;
                    cell_in.vote_yes_bps = vote_bps;
                    let evaluated = eval_corporate_deal_2026(cell_in);
                    cached[slot] = Some(evaluated);
                    evaluated
                }
            };
            if out.universally_safe_all_32_corners {
                universally_safe_cells += 1;
            }
            if out.umwg_supermajority_failed {
                supermajority_failed_cells += 1;
            }
            if out.prescription_time_barred || out.umwg_14_time_barred {
                time_barred_cells += 1;
            }

            cells.push(PhaseGridCellC2 {
                day_offset,
                action_ymd,
                vote_yes_bps: vote_bps,
                effective_vote_bps,
                umwg_supermajority_failed: out.umwg_supermajority_failed,
                deal_valid_strict: out.deal_valid_strict,
                prescription_time_barred: out.prescription_time_barred,
                umwg_14_time_barred: out.umwg_14_time_barred,
                safe_corners_count: out.safe_corners_count,
                universally_safe_all_32_corners: out.universally_safe_all_32_corners,
                deontic_deal_invalid_strict: out.deontic_deal_invalid_strict,
                horty_form_umwg_cls: out.horty_form_umwg_cls,
                horty_verjaehrung_cls: out.horty_verjaehrung_cls,
            });
        }
    }

    let base_out = eval_corporate_deal_2026(req.base_input);

    PhaseGridResultC2 {
        total_cells: cells.len() as i64,
        day_offsets,
        vote_bps_values,
        cells,
        universally_safe_cells,
        supermajority_failed_cells,
        time_barred_cells,
        cliff_supermajority_bps: UMWG_SUPERMAJORITY_BPS,
        cliff_umwg_14_margin_days: base_out.umwg_14_margin_days,
        cliff_prescription_margin_days: base_out.prescription_margin_days,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    extern crate std;

    const fn base_c2_01() -> CorporateDealInput {
        CorporateDealInput {
            transaction_value_cents: 50_000_000,
            approval_threshold_cents: 10_000_000,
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
            vote_yes_bps: 10_000,
            conflicted_shares_bps: 0,
            sonderrechte_impaired: false,
            sonderrechte_consented: false,
            anlagegesellschaft_asset_split: false,
            operates_business_only_transferor: false,
            pension_obligation_claim: false,
            spaltung_operating_unit_cents: 0,
            claim_arose_year: 2026,
            claim_arose_month: 5,
            claim_arose_day: 15,
            knowledge_year: 2026,
            knowledge_month: 5,
            knowledge_day: 15,
            tolling_start_days: 0,
            tolling_days_negotiation_203: 0,
            neg_end_year: 2026,
            neg_end_month: 5,
            neg_end_day: 15,
            litigation_tolling_days_204: 0,
            restarted_neubeginn_212: false,
            restarted_year: 2026,
            restarted_month: 5,
            restarted_day: 15,
            action_year: 2026,
            action_month: 6,
            action_day: 1,
            holiday_mask: 0,
            as_of_ymd: 20_261_209,
            epistemic_mode: 1,
            enable_layer_b: true,
            enable_layer_c: true,
        }
    }

    const fn base_c2_02() -> CorporateDealInput {
        CorporateDealInput {
            transaction_value_cents: 5_000_000,
            has_internal_approval: true,
            ..base_c2_01()
        }
    }

    const fn safe_eval_c2_02() -> CorporateDealOutput {
        CorporateDealOutput {
            has_base_authority: true,
            prokura_49_2_real_estate_blocked: false,
            bgb_181_blocked: false,
            einheits_kg_170_blocked: false,
            evidenz_abuse_strict: false,
            external_power_valid: true,
            internal_duty_forbidden: false,
            valid_yet_forbidden_trap: false,
            form_defect_15_3: false,
            side_letter_defect_15_4_139: false,
            effective_vote_bps: 10_000,
            effective_vote_denominator_bps: 10_000,
            umwg_supermajority_failed: false,
            umwg_sonderrechte_failed: false,
            umwg_notarial_failed: false,
            is_rechtsgrundverweisung_125: false,
            is_rechtsfolgenverweisung_134_3: false,
            anlagegesellschaft_134_triggered: false,
            umwg_liability_years: 0,
            spaltung_liability_exposure_cents: 0,
            deal_valid_strict: true,
            pre_mopeg_regime: false,
            charter_clause_defeated_by_statute: false,
            prescription_base_expiry_ymd: 20_291_231,
            prescription_expiry_ymd: 20_291_231,
            prescription_margin_days: 1309,
            prescription_time_barred: false,
            ablaufhemmung_203_s2_active: false,
            umwg_14_raw_deadline_ymd: 0,
            umwg_14_shifted_deadline_ymd: 0,
            umwg_14_bgb193_shift_days: 0,
            umwg_14_margin_days: 0,
            umwg_14_time_barred: false,
            safe_corners_count: 32,
            power_valid_corners_count: 32,
            deal_valid_corners_count: 32,
            spaltung_liable_corners_count: 0,
            universally_safe_all_32_corners: true,
            deontic_external_power_strict: true,
            deontic_external_power_possible: true,
            deontic_internal_forbidden_strict: false,
            deontic_deal_invalid_strict: false,
            deontic_spaltung_liability_strict: false,
            horty_power_cls: 0,
            horty_form_umwg_cls: 0,
            horty_form_umwg_delta_cost: 0,
            horty_verjaehrung_cls: 0,
            missing_evidence_mask: 0,
            missing_evidence_count: 0,
        }
    }

    const fn safe_synth_0() -> ClauseRewriteOutput {
        ClauseRewriteOutput {
            found: true,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: 32,
            safe_corners_after: 32,
            invalid_or_liable_corners_after: 0,
            universally_safe_after: true,
        }
    }

    const fn unsat_synth_32(safe_before: i64) -> ClauseRewriteOutput {
        ClauseRewriteOutput {
            found: false,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: safe_before,
            safe_corners_after: safe_before,
            invalid_or_liable_corners_after: 32 - safe_before,
            universally_safe_after: false,
        }
    }

    #[test]
    fn test_all_24_cluster2_golden_fixtures() {
        let fixtures: [(&str, CorporateDealInput, CorporateDealOutput, ClauseRewriteOutput); 24] = [
            // C2-01
            (
                "C2-01",
                base_c2_01(),
                CorporateDealOutput {
                    internal_duty_forbidden: true,
                    valid_yet_forbidden_trap: true,
                    safe_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_internal_forbidden_strict: true,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 2,
                    total_cost_cents: 250_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-02
            ("C2-02", base_c2_02(), safe_eval_c2_02(), safe_synth_0()),
            // C2-03
            (
                "C2-03",
                CorporateDealInput {
                    is_real_estate_deal: true,
                    rep_kind: 2,
                    share_transfer_deal: false,
                    charter_waives_notarial_or_mandatory: true,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    prokura_49_2_real_estate_blocked: true,
                    external_power_valid: false,
                    deal_valid_strict: false,
                    safe_corners_count: 0,
                    power_valid_corners_count: 0,
                    deal_valid_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_external_power_strict: false,
                    deontic_external_power_possible: false,
                    horty_power_cls: 1,
                    ..safe_eval_c2_02()
                },
                unsat_synth_32(0),
            ),
            // C2-04
            (
                "C2-04",
                CorporateDealInput {
                    self_dealing_181_present: true,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    bgb_181_blocked: true,
                    external_power_valid: false,
                    deal_valid_strict: false,
                    safe_corners_count: 0,
                    power_valid_corners_count: 0,
                    deal_valid_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_external_power_strict: false,
                    deontic_external_power_possible: false,
                    horty_power_cls: 1,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 8,
                    total_cost_cents: 600_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-05
            (
                "C2-05",
                CorporateDealInput {
                    self_dealing_181_present: true,
                    self_dealing_181_exempted: true,
                    ..base_c2_02()
                },
                safe_eval_c2_02(),
                safe_synth_0(),
            ),
            // C2-06
            (
                "C2-06",
                CorporateDealInput {
                    counterparty_bad_faith_epistemic: 3,
                    ..base_c2_01()
                },
                CorporateDealOutput {
                    evidenz_abuse_strict: true,
                    external_power_valid: false,
                    internal_duty_forbidden: true,
                    deal_valid_strict: false,
                    safe_corners_count: 0,
                    power_valid_corners_count: 0,
                    deal_valid_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_external_power_strict: false,
                    deontic_external_power_possible: false,
                    deontic_internal_forbidden_strict: true,
                    horty_power_cls: 1,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 2,
                    total_cost_cents: 250_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-07
            (
                "C2-07",
                CorporateDealInput {
                    counterparty_bad_faith_epistemic: 1,
                    epistemic_mode: 0,
                    ..base_c2_01()
                },
                CorporateDealOutput {
                    internal_duty_forbidden: true,
                    valid_yet_forbidden_trap: true,
                    safe_corners_count: 0,
                    power_valid_corners_count: 16,
                    deal_valid_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    deontic_external_power_strict: false,
                    deontic_external_power_possible: true,
                    deontic_internal_forbidden_strict: true,
                    missing_evidence_mask: 1,
                    missing_evidence_count: 1,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 2,
                    total_cost_cents: 250_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-08
            (
                "C2-08",
                CorporateDealInput {
                    counterparty_bad_faith_epistemic: 1,
                    epistemic_mode: 1,
                    ..base_c2_01()
                },
                CorporateDealOutput {
                    internal_duty_forbidden: true,
                    valid_yet_forbidden_trap: true,
                    safe_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_internal_forbidden_strict: true,
                    missing_evidence_mask: 1,
                    missing_evidence_count: 1,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 2,
                    total_cost_cents: 250_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-09
            (
                "C2-09",
                CorporateDealInput {
                    notarial_deed_present: false,
                    charter_waives_notarial_or_mandatory: true,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    form_defect_15_3: true,
                    deal_valid_strict: false,
                    charter_clause_defeated_by_statute: true,
                    safe_corners_count: 0,
                    deal_valid_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_deal_invalid_strict: true,
                    horty_form_umwg_cls: 1,
                    horty_form_umwg_delta_cost: 2,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 1,
                    total_cost_cents: 400_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-10
            (
                "C2-10",
                CorporateDealInput {
                    informal_earnout_side_letter: true,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    side_letter_defect_15_4_139: true,
                    deal_valid_strict: false,
                    safe_corners_count: 16,
                    deal_valid_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    deontic_deal_invalid_strict: true,
                    horty_form_umwg_cls: 1,
                    horty_form_umwg_delta_cost: 2,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 4,
                    total_cost_cents: 150_000,
                    safe_corners_before: 16,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-11
            (
                "C2-11",
                CorporateDealInput {
                    notarial_deed_present: false,
                    informal_earnout_side_letter: true,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    form_defect_15_3: true,
                    side_letter_defect_15_4_139: true,
                    deal_valid_strict: false,
                    safe_corners_count: 0,
                    deal_valid_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_deal_invalid_strict: true,
                    horty_form_umwg_cls: 1,
                    horty_form_umwg_delta_cost: 4,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 5,
                    total_cost_cents: 550_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-12
            (
                "C2-12",
                CorporateDealInput {
                    share_transfer_deal: false,
                    umwg_kind: 1,
                    vote_yes_bps: 7500,
                    conflicted_shares_bps: 2000,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    effective_vote_bps: 6875,
                    effective_vote_denominator_bps: 8000,
                    umwg_supermajority_failed: true,
                    deal_valid_strict: false,
                    umwg_14_raw_deadline_ymd: 20_260_615,
                    umwg_14_shifted_deadline_ymd: 20_260_615,
                    umwg_14_margin_days: 14,
                    safe_corners_count: 0,
                    deal_valid_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_deal_invalid_strict: true,
                    horty_form_umwg_cls: 1,
                    horty_form_umwg_delta_cost: 2,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 2,
                    total_cost_cents: 250_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-13
            (
                "C2-13",
                CorporateDealInput {
                    share_transfer_deal: false,
                    umwg_kind: 1,
                    vote_yes_bps: 8000,
                    conflicted_shares_bps: 2000,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    effective_vote_bps: 7500,
                    effective_vote_denominator_bps: 8000,
                    umwg_14_raw_deadline_ymd: 20_260_615,
                    umwg_14_shifted_deadline_ymd: 20_260_615,
                    umwg_14_margin_days: 14,
                    ..safe_eval_c2_02()
                },
                safe_synth_0(),
            ),
            // C2-14
            (
                "C2-14",
                CorporateDealInput {
                    share_transfer_deal: false,
                    umwg_kind: 1,
                    vote_yes_bps: 9000,
                    sonderrechte_impaired: true,
                    sonderrechte_consented: false,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    effective_vote_bps: 9000,
                    umwg_sonderrechte_failed: true,
                    deal_valid_strict: false,
                    umwg_14_raw_deadline_ymd: 20_260_615,
                    umwg_14_shifted_deadline_ymd: 20_260_615,
                    umwg_14_margin_days: 14,
                    safe_corners_count: 0,
                    deal_valid_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_deal_invalid_strict: true,
                    horty_form_umwg_cls: 1,
                    horty_form_umwg_delta_cost: 2,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 2,
                    total_cost_cents: 250_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-15
            (
                "C2-15",
                CorporateDealInput {
                    share_transfer_deal: false,
                    umwg_kind: 2,
                    vote_yes_bps: 8500,
                    anlagegesellschaft_asset_split: true,
                    operates_business_only_transferor: true,
                    spaltung_operating_unit_cents: 100_000_000,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    effective_vote_bps: 8500,
                    is_rechtsgrundverweisung_125: true,
                    is_rechtsfolgenverweisung_134_3: true,
                    anlagegesellschaft_134_triggered: true,
                    umwg_liability_years: 5,
                    spaltung_liability_exposure_cents: 100_000_000,
                    umwg_14_raw_deadline_ymd: 20_260_615,
                    umwg_14_shifted_deadline_ymd: 20_260_615,
                    umwg_14_margin_days: 14,
                    safe_corners_count: 0,
                    spaltung_liable_corners_count: 32,
                    universally_safe_all_32_corners: false,
                    deontic_spaltung_liability_strict: true,
                    horty_form_umwg_cls: 1,
                    horty_form_umwg_delta_cost: 2,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 16,
                    total_cost_cents: 900_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-16
            (
                "C2-16",
                CorporateDealInput {
                    share_transfer_deal: false,
                    umwg_kind: 3,
                    vote_yes_bps: 8000,
                    pension_obligation_claim: true,
                    spaltung_operating_unit_cents: 50_000_000,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    effective_vote_bps: 8000,
                    is_rechtsgrundverweisung_125: true,
                    umwg_liability_years: 10,
                    spaltung_liability_exposure_cents: 50_000_000,
                    umwg_14_raw_deadline_ymd: 20_260_615,
                    umwg_14_shifted_deadline_ymd: 20_260_615,
                    umwg_14_margin_days: 14,
                    safe_corners_count: 0,
                    spaltung_liable_corners_count: 32,
                    universally_safe_all_32_corners: false,
                    deontic_spaltung_liability_strict: true,
                    horty_form_umwg_cls: 3,
                    horty_form_umwg_delta_cost: 1,
                    horty_verjaehrung_cls: 1,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 8,
                    total_cost_cents: 600_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-17
            (
                "C2-17",
                CorporateDealInput {
                    self_dealing_181_present: true,
                    share_transfer_deal: false,
                    notarial_deed_present: false,
                    umwg_kind: 2,
                    vote_yes_bps: 8000,
                    anlagegesellschaft_asset_split: true,
                    operates_business_only_transferor: true,
                    spaltung_operating_unit_cents: 80_000_000,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    bgb_181_blocked: true,
                    external_power_valid: false,
                    effective_vote_bps: 8000,
                    umwg_notarial_failed: true,
                    is_rechtsgrundverweisung_125: true,
                    is_rechtsfolgenverweisung_134_3: true,
                    anlagegesellschaft_134_triggered: true,
                    umwg_liability_years: 5,
                    spaltung_liability_exposure_cents: 80_000_000,
                    deal_valid_strict: false,
                    umwg_14_raw_deadline_ymd: 20_260_615,
                    umwg_14_shifted_deadline_ymd: 20_260_615,
                    umwg_14_margin_days: 14,
                    safe_corners_count: 0,
                    power_valid_corners_count: 0,
                    deal_valid_corners_count: 0,
                    spaltung_liable_corners_count: 32,
                    universally_safe_all_32_corners: false,
                    deontic_external_power_strict: false,
                    deontic_external_power_possible: false,
                    deontic_deal_invalid_strict: true,
                    deontic_spaltung_liability_strict: true,
                    horty_power_cls: 1,
                    horty_form_umwg_cls: 1,
                    horty_form_umwg_delta_cost: 4,
                    ..safe_eval_c2_02()
                },
                ClauseRewriteOutput {
                    found: true,
                    action_mask: 25,
                    total_cost_cents: 1_900_000,
                    safe_corners_before: 0,
                    safe_corners_after: 32,
                    invalid_or_liable_corners_after: 0,
                    universally_safe_after: true,
                },
            ),
            // C2-18
            (
                "C2-18",
                CorporateDealInput {
                    claim_arose_year: 2022,
                    claim_arose_month: 5,
                    claim_arose_day: 10,
                    knowledge_year: 2023,
                    knowledge_month: 2,
                    knowledge_day: 15,
                    tolling_start_days: 1000,
                    tolling_days_negotiation_203: 10,
                    neg_end_year: 2026,
                    neg_end_month: 10,
                    neg_end_day: 15,
                    action_year: 2027,
                    action_month: 1,
                    action_day: 15,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    prescription_base_expiry_ymd: 20_261_231,
                    prescription_expiry_ymd: 20_270_115,
                    prescription_margin_days: 0,
                    ablaufhemmung_203_s2_active: true,
                    ..safe_eval_c2_02()
                },
                safe_synth_0(),
            ),
            // C2-19
            (
                "C2-19",
                CorporateDealInput {
                    claim_arose_year: 2022,
                    claim_arose_month: 5,
                    claim_arose_day: 10,
                    knowledge_year: 2023,
                    knowledge_month: 2,
                    knowledge_day: 15,
                    tolling_start_days: 1000,
                    tolling_days_negotiation_203: 10,
                    neg_end_year: 2026,
                    neg_end_month: 10,
                    neg_end_day: 15,
                    action_year: 2027,
                    action_month: 1,
                    action_day: 16,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    prescription_base_expiry_ymd: 20_261_231,
                    prescription_expiry_ymd: 20_270_115,
                    prescription_margin_days: -1,
                    prescription_time_barred: true,
                    ablaufhemmung_203_s2_active: true,
                    safe_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    horty_verjaehrung_cls: 1,
                    ..safe_eval_c2_02()
                },
                unsat_synth_32(0),
            ),
            // C2-20
            (
                "C2-20",
                CorporateDealInput {
                    claim_arose_year: 2020,
                    claim_arose_month: 3,
                    claim_arose_day: 1,
                    knowledge_year: 2020,
                    knowledge_month: 4,
                    knowledge_day: 1,
                    tolling_start_days: 100,
                    litigation_tolling_days_204: 90,
                    restarted_neubeginn_212: true,
                    restarted_year: 2023,
                    restarted_month: 6,
                    restarted_day: 15,
                    action_year: 2026,
                    action_month: 9,
                    action_day: 1,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    prescription_base_expiry_ymd: 20_260_615,
                    prescription_expiry_ymd: 20_260_913,
                    prescription_margin_days: 12,
                    ..safe_eval_c2_02()
                },
                safe_synth_0(),
            ),
            // C2-21
            (
                "C2-21",
                CorporateDealInput {
                    share_transfer_deal: false,
                    umwg_kind: 1,
                    vote_yes_bps: 8000,
                    claim_arose_year: 2026,
                    claim_arose_month: 5,
                    claim_arose_day: 4,
                    knowledge_year: 2026,
                    knowledge_month: 5,
                    knowledge_day: 4,
                    action_year: 2026,
                    action_month: 6,
                    action_day: 5,
                    holiday_mask: 1,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    effective_vote_bps: 8000,
                    prescription_margin_days: 1305,
                    umwg_14_raw_deadline_ymd: 20_260_604,
                    umwg_14_shifted_deadline_ymd: 20_260_605,
                    umwg_14_bgb193_shift_days: 1,
                    umwg_14_margin_days: 0,
                    safe_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    ..safe_eval_c2_02()
                },
                unsat_synth_32(16),
            ),
            // C2-22
            (
                "C2-22",
                CorporateDealInput {
                    share_transfer_deal: false,
                    umwg_kind: 1,
                    vote_yes_bps: 8000,
                    claim_arose_year: 2026,
                    claim_arose_month: 5,
                    claim_arose_day: 4,
                    knowledge_year: 2026,
                    knowledge_month: 5,
                    knowledge_day: 4,
                    action_year: 2026,
                    action_month: 6,
                    action_day: 5,
                    holiday_mask: 0,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    effective_vote_bps: 8000,
                    prescription_margin_days: 1305,
                    umwg_14_raw_deadline_ymd: 20_260_604,
                    umwg_14_shifted_deadline_ymd: 20_260_604,
                    umwg_14_bgb193_shift_days: 0,
                    umwg_14_margin_days: -1,
                    umwg_14_time_barred: true,
                    safe_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    horty_verjaehrung_cls: 1,
                    ..safe_eval_c2_02()
                },
                unsat_synth_32(0),
            ),
            // C2-23
            (
                "C2-23",
                CorporateDealInput {
                    einheits_kg_mode: true,
                    kommanditist_voted_approval: true,
                    as_of_ymd: 20_231_215,
                    ..base_c2_02()
                },
                CorporateDealOutput {
                    einheits_kg_170_blocked: true,
                    external_power_valid: false,
                    deal_valid_strict: false,
                    pre_mopeg_regime: true,
                    safe_corners_count: 0,
                    power_valid_corners_count: 0,
                    deal_valid_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_external_power_strict: false,
                    deontic_external_power_possible: false,
                    horty_power_cls: 1,
                    ..safe_eval_c2_02()
                },
                unsat_synth_32(0),
            ),
            // C2-24
            (
                "C2-24",
                CorporateDealInput {
                    einheits_kg_mode: true,
                    kommanditist_voted_approval: true,
                    as_of_ymd: 20_261_209,
                    ..base_c2_02()
                },
                safe_eval_c2_02(),
                safe_synth_0(),
            ),
        ];

        for (id, inp, exp_eval, exp_synth) in fixtures {
            let got_eval = eval_corporate_deal_2026(inp);
            assert_eq!(got_eval, exp_eval, "eval mismatch on {id}");
            let got_synth = synthesize_clause_rewrite_c2(inp);
            assert_eq!(got_synth, exp_synth, "synth mismatch on {id}");
        }
    }

    #[test]
    fn test_c2_counterexamples_ce1_through_ce6() {
        // C2-CE-1: Valid-yet-forbidden Hohfeldian trap (external_power_valid && internal_duty_forbidden)
        // vs Evidenzprinzip Layer B override (bad_faith_ep=2 contested c_0 split)
        let ce1_trap = base_c2_01();
        let out_ce1_trap = eval_corporate_deal_2026(ce1_trap);
        assert!(out_ce1_trap.external_power_valid);
        assert!(out_ce1_trap.internal_duty_forbidden);
        assert!(out_ce1_trap.valid_yet_forbidden_trap);
        assert!(out_ce1_trap.deontic_external_power_strict);
        assert!(out_ce1_trap.deontic_internal_forbidden_strict);

        let ce1_contested = CorporateDealInput {
            counterparty_bad_faith_epistemic: 2,
            ..base_c2_01()
        };
        let out_ce1_cont = eval_corporate_deal_2026(ce1_contested);
        assert!(out_ce1_cont.external_power_valid);
        assert_eq!(out_ce1_cont.power_valid_corners_count, 16);
        assert!(!out_ce1_cont.deontic_external_power_strict);
        assert!(out_ce1_cont.deontic_external_power_possible);

        // C2-CE-2: ZPO Beweislast Advisory (mode=0) vs NonLiquetZPO (mode=1) on MissingFact (ep=1)
        let ce2_adv = eval_corporate_deal_2026(CorporateDealInput {
            counterparty_bad_faith_epistemic: 1,
            epistemic_mode: 0,
            ..base_c2_01()
        });
        let ce2_zpo = eval_corporate_deal_2026(CorporateDealInput {
            counterparty_bad_faith_epistemic: 1,
            epistemic_mode: 1,
            ..base_c2_01()
        });
        assert_eq!(ce2_adv.power_valid_corners_count, 16);
        assert_eq!(ce2_zpo.power_valid_corners_count, 32);
        assert!(!ce2_adv.deontic_external_power_strict);
        assert!(ce2_zpo.deontic_external_power_strict);
        assert_eq!(ce2_adv.missing_evidence_mask, 1);
        assert_eq!(ce2_zpo.missing_evidence_mask, 1);

        // C2-CE-3: GmbHG § 47(4) Stimmverbot exact 7500 bps cliff (7499 fails, 7500 passes)
        // plus 10000 conflicted denominator = 0 edge case
        let ce3_all_conflicted = eval_corporate_deal_2026(CorporateDealInput {
            share_transfer_deal: false,
            umwg_kind: 1,
            vote_yes_bps: 10_000,
            conflicted_shares_bps: 10_000,
            ..base_c2_02()
        });
        assert_eq!(ce3_all_conflicted.effective_vote_denominator_bps, 0);
        assert_eq!(ce3_all_conflicted.effective_vote_bps, 0);
        assert!(ce3_all_conflicted.umwg_supermajority_failed);

        let ce3_cliff_fail = eval_corporate_deal_2026(CorporateDealInput {
            share_transfer_deal: false,
            umwg_kind: 1,
            vote_yes_bps: 7499,
            conflicted_shares_bps: 0,
            ..base_c2_02()
        });
        let ce3_cliff_pass = eval_corporate_deal_2026(CorporateDealInput {
            share_transfer_deal: false,
            umwg_kind: 1,
            vote_yes_bps: 7500,
            conflicted_shares_bps: 0,
            ..base_c2_02()
        });
        assert!(ce3_cliff_fail.umwg_supermajority_failed);
        assert!(!ce3_cliff_pass.umwg_supermajority_failed);

        // C2-CE-4: Exact MoPeG bitemporal boundary 20231231 (pre) vs 20240101 (post)
        let ce4_pre = eval_corporate_deal_2026(CorporateDealInput {
            einheits_kg_mode: true,
            kommanditist_voted_approval: true,
            as_of_ymd: 20_231_231,
            ..base_c2_02()
        });
        let ce4_post = eval_corporate_deal_2026(CorporateDealInput {
            einheits_kg_mode: true,
            kommanditist_voted_approval: true,
            as_of_ymd: 20_240_101,
            ..base_c2_02()
        });
        assert!(ce4_pre.pre_mopeg_regime);
        assert!(ce4_pre.einheits_kg_170_blocked);
        assert!(!ce4_pre.external_power_valid);
        assert!(!ce4_post.pre_mopeg_regime);
        assert!(!ce4_post.einheits_kg_170_blocked);
        assert!(ce4_post.external_power_valid);

        // C2-CE-5: LayerCContract charter waiver defeated by mandatory § 15(3) / UmwG § 6
        // + UmwG § 134 c_3 corner split (anlagegesellschaft_asset_split=true, operates_business_only_transferor=false)
        let ce5_charter = eval_corporate_deal_2026(CorporateDealInput {
            share_transfer_deal: false,
            umwg_kind: 2,
            notarial_deed_present: false,
            charter_waives_notarial_or_mandatory: true,
            anlagegesellschaft_asset_split: true,
            operates_business_only_transferor: false,
            spaltung_operating_unit_cents: 40_000_000,
            ..base_c2_02()
        });
        assert!(ce5_charter.umwg_notarial_failed);
        assert!(ce5_charter.charter_clause_defeated_by_statute);
        assert!(!ce5_charter.anlagegesellschaft_134_triggered);
        assert_eq!(ce5_charter.spaltung_liable_corners_count, 16);
        let ce5_synth = synthesize_clause_rewrite_c2(CorporateDealInput {
            share_transfer_deal: false,
            umwg_kind: 2,
            notarial_deed_present: false,
            charter_waives_notarial_or_mandatory: true,
            anlagegesellschaft_asset_split: true,
            operates_business_only_transferor: false,
            spaltung_operating_unit_cents: 40_000_000,
            ..base_c2_02()
        });
        assert!(ce5_synth.found);
        assert_eq!(ce5_synth.action_mask, 1 | 16);
        assert_eq!(ce5_synth.total_cost_cents, 1_300_000);

        // C2-CE-6: BGB § 199(3) 10-year absolute cap beats 3-year Ultimo + § 203 S. 2 Einschlafenlassen c_2 split
        let ce6_cap = eval_corporate_deal_2026(CorporateDealInput {
            claim_arose_year: 2016,
            claim_arose_month: 6,
            claim_arose_day: 15,
            knowledge_year: 2025,
            knowledge_month: 1,
            knowledge_day: 10,
            action_year: 2026,
            action_month: 6,
            action_day: 16,
            ..base_c2_02()
        });
        assert_eq!(ce6_cap.prescription_base_expiry_ymd, 20_260_615);
        assert!(ce6_cap.prescription_time_barred);

        let ce6_einschlafen = eval_corporate_deal_2026(CorporateDealInput {
            claim_arose_year: 2022,
            claim_arose_month: 5,
            claim_arose_day: 10,
            knowledge_year: 2023,
            knowledge_month: 2,
            knowledge_day: 15,
            tolling_start_days: 1000,
            tolling_days_negotiation_203: 90,
            neg_end_year: 2026,
            neg_end_month: 10,
            neg_end_day: 15,
            action_year: 2027,
            action_month: 2,
            action_day: 15,
            ..base_c2_02()
        });
        assert_eq!(ce6_einschlafen.prescription_expiry_ymd, 20_270_331);
        assert!(!ce6_einschlafen.prescription_time_barred);
        assert_eq!(ce6_einschlafen.safe_corners_count, 16);
    }

    #[test]
    fn test_phase_grid_c2_cliffs_and_latency_budget() {
        let base_umwg = CorporateDealInput {
            share_transfer_deal: false,
            umwg_kind: 1,
            vote_yes_bps: 8000,
            claim_arose_year: 2026,
            claim_arose_month: 5,
            claim_arose_day: 15,
            knowledge_year: 2026,
            knowledge_month: 5,
            knowledge_day: 15,
            action_year: 2026,
            action_month: 6,
            action_day: 1,
            ..base_c2_02()
        };
        let req = PhaseGridRequestC2 {
            base_input: base_umwg,
            max_day_offset: 30,
            day_step: 2,
            min_vote_bps: 5000,
            max_vote_bps: 10000,
            bps_step: 500,
        };
        let grid = scan_cluster2_phase_grid(req);
        assert_eq!(grid.day_offsets.len(), 16);
        assert_eq!(grid.vote_bps_values.len(), 11);
        assert_eq!(grid.total_cells, 176);
        assert_eq!(grid.cliff_supermajority_bps, 7500);
        assert_eq!(grid.cliff_umwg_14_margin_days, 14);
        assert_eq!(grid.cliff_prescription_margin_days, 1309);
        assert!(grid.universally_safe_cells > 0);
        assert!(grid.supermajority_failed_cells > 0);
        assert!(grid.time_barred_cells > 0);

        // Verify exact supermajority cliff at vote_yes_bps = 7000 vs 7500 on day_offset = 0
        let cell_7000 = grid
            .cells
            .iter()
            .find(|c| c.day_offset == 0 && c.vote_yes_bps == 7000)
            .expect("cell 7000");
        let cell_7500 = grid
            .cells
            .iter()
            .find(|c| c.day_offset == 0 && c.vote_yes_bps == 7500)
            .expect("cell 7500");
        assert!(cell_7000.umwg_supermajority_failed);
        assert!(!cell_7000.deal_valid_strict);
        assert!(!cell_7500.umwg_supermajority_failed);
        assert!(cell_7500.deal_valid_strict);

        // Verify UmwG § 14(1) deadline cliff at day_offset = 14 (2026-06-15, timely) vs 16 (2026-06-17, barred)
        let cell_d14 = grid
            .cells
            .iter()
            .find(|c| c.day_offset == 14 && c.vote_yes_bps == 7500)
            .expect("day 14");
        let cell_d16 = grid
            .cells
            .iter()
            .find(|c| c.day_offset == 16 && c.vote_yes_bps == 7500)
            .expect("day 16");
        assert!(!cell_d14.umwg_14_time_barred);
        assert!(cell_d14.universally_safe_all_32_corners);
        assert!(cell_d16.umwg_14_time_barred);
        assert!(!cell_d16.universally_safe_all_32_corners);

        // Latency budget: < 50 us per eval and per synth
        let inp = base_c2_01();
        let t0 = std::time::Instant::now();
        let mut acc = 0i64;
        for _ in 0..1000 {
            let out = eval_corporate_deal_2026(inp);
            acc += out.power_valid_corners_count;
        }
        let eval_us = t0.elapsed().as_micros() / 1000;
        assert_eq!(acc, 32_000);
        assert!(eval_us < 50, "expected <50 us avg per eval, got {eval_us} us");

        let t1 = std::time::Instant::now();
        let mut acc_cost = 0i64;
        for _ in 0..1000 {
            let s = synthesize_clause_rewrite_c2(inp);
            acc_cost += s.total_cost_cents;
        }
        let synth_us = t1.elapsed().as_micros() / 1000;
        assert_eq!(acc_cost, 250_000_000);
        assert!(
            synth_us < 50,
            "expected <50 us avg per synth, got {synth_us} us"
        );
    }

    fn naive_scan_cluster2_phase_grid(req: PhaseGridRequestC2) -> PhaseGridResultC2 {
        let max_day_offset = req.max_day_offset.clamp(1, 90);
        let day_step = req.day_step.clamp(1, 15);
        let min_vote_bps = req.min_vote_bps.clamp(0, BPS_FULL_DENOMINATOR);
        let max_vote_bps = req
            .max_vote_bps
            .clamp(min_vote_bps, BPS_FULL_DENOMINATOR);
        let bps_step = req.bps_step.clamp(100, 2_500);

        let mut day_offsets = Vec::new();
        let mut d = 0i64;
        while d <= max_day_offset {
            day_offsets.push(d);
            d += day_step;
        }

        let mut vote_bps_values = Vec::new();
        let mut v = min_vote_bps;
        while v <= max_vote_bps {
            vote_bps_values.push(v);
            v += bps_step;
        }

        let base_action = norm_date(
            req.base_input.action_year,
            req.base_input.action_month,
            req.base_input.action_day,
        );

        let mut cells = Vec::with_capacity(day_offsets.len() * vote_bps_values.len());
        let mut universally_safe_cells = 0i64;
        let mut supermajority_failed_cells = 0i64;
        let mut time_barred_cells = 0i64;

        for &day_offset in &day_offsets {
            let shifted_action = add_days(base_action, day_offset);
            let action_ymd = ymd(shifted_action);
            for &vote_bps in &vote_bps_values {
                let mut cell_in = req.base_input;
                cell_in.action_year = shifted_action.year;
                cell_in.action_month = shifted_action.month;
                cell_in.action_day = shifted_action.day;
                cell_in.vote_yes_bps = vote_bps;

                let out = eval_corporate_deal_2026(cell_in);
                if out.universally_safe_all_32_corners {
                    universally_safe_cells += 1;
                }
                if out.umwg_supermajority_failed {
                    supermajority_failed_cells += 1;
                }
                if out.prescription_time_barred || out.umwg_14_time_barred {
                    time_barred_cells += 1;
                }

                cells.push(PhaseGridCellC2 {
                    day_offset,
                    action_ymd,
                    vote_yes_bps: vote_bps,
                    effective_vote_bps: out.effective_vote_bps,
                    umwg_supermajority_failed: out.umwg_supermajority_failed,
                    deal_valid_strict: out.deal_valid_strict,
                    prescription_time_barred: out.prescription_time_barred,
                    umwg_14_time_barred: out.umwg_14_time_barred,
                    safe_corners_count: out.safe_corners_count,
                    universally_safe_all_32_corners: out.universally_safe_all_32_corners,
                    deontic_deal_invalid_strict: out.deontic_deal_invalid_strict,
                    horty_form_umwg_cls: out.horty_form_umwg_cls,
                    horty_verjaehrung_cls: out.horty_verjaehrung_cls,
                });
            }
        }

        let base_out = eval_corporate_deal_2026(req.base_input);

        PhaseGridResultC2 {
            total_cells: cells.len() as i64,
            day_offsets,
            vote_bps_values,
            cells,
            universally_safe_cells,
            supermajority_failed_cells,
            time_barred_cells,
            cliff_supermajority_bps: UMWG_SUPERMAJORITY_BPS,
            cliff_umwg_14_margin_days: base_out.umwg_14_margin_days,
            cliff_prescription_margin_days: base_out.prescription_margin_days,
        }
    }

    #[test]
    fn test_phase_grid_c2_dedup_exact_parity_and_edge_cases() {
        let base_umwg = CorporateDealInput {
            share_transfer_deal: false,
            umwg_kind: 1,
            vote_yes_bps: 8000,
            claim_arose_year: 2026,
            claim_arose_month: 5,
            claim_arose_day: 15,
            knowledge_year: 2026,
            knowledge_month: 5,
            knowledge_day: 15,
            action_year: 2026,
            action_month: 6,
            action_day: 1,
            ..base_c2_02()
        };

        let cases = [
            // Max grid with conflicted shares shifting effective_vote_bps
            PhaseGridRequestC2 {
                base_input: CorporateDealInput {
                    conflicted_shares_bps: 1500,
                    ..base_umwg
                },
                max_day_offset: 90,
                day_step: 1,
                min_vote_bps: 0,
                max_vote_bps: 10_000,
                bps_step: 100,
            },
            // Non-divisible conflicted shares (3333 bps)
            PhaseGridRequestC2 {
                base_input: CorporateDealInput {
                    conflicted_shares_bps: 3333,
                    ..base_umwg
                },
                max_day_offset: 30,
                day_step: 5,
                min_vote_bps: 0,
                max_vote_bps: 10_000,
                bps_step: 100,
            },
            // Division-by-zero guard: conflicted_shares_bps == 10_000
            PhaseGridRequestC2 {
                base_input: CorporateDealInput {
                    conflicted_shares_bps: 10_000,
                    ..base_umwg
                },
                max_day_offset: 30,
                day_step: 5,
                min_vote_bps: 0,
                max_vote_bps: 10_000,
                bps_step: 500,
            },
            // umwg_kind == 0 (non-UmwG deal, single cached state per day)
            PhaseGridRequestC2 {
                base_input: CorporateDealInput {
                    umwg_kind: 0,
                    ..base_umwg
                },
                max_day_offset: 30,
                day_step: 5,
                min_vote_bps: 0,
                max_vote_bps: 10_000,
                bps_step: 500,
            },
            // Out-of-range umwg_kind normalized to 0
            PhaseGridRequestC2 {
                base_input: CorporateDealInput {
                    umwg_kind: 9,
                    ..base_umwg
                },
                max_day_offset: 30,
                day_step: 5,
                min_vote_bps: 0,
                max_vote_bps: 10_000,
                bps_step: 500,
            },
            // Spaltung (umwg_kind == 2) with conflicted shares
            PhaseGridRequestC2 {
                base_input: CorporateDealInput {
                    umwg_kind: 2,
                    conflicted_shares_bps: 2000,
                    ..base_umwg
                },
                max_day_offset: 30,
                day_step: 5,
                min_vote_bps: 0,
                max_vote_bps: 10_000,
                bps_step: 250,
            },
        ];

        for (idx, req) in cases.iter().enumerate() {
            let opt = scan_cluster2_phase_grid(*req);
            let naive = naive_scan_cluster2_phase_grid(*req);
            assert_eq!(opt, naive, "cluster2 phase grid mismatch on case {idx}");
        }
    }
}
