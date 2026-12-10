// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::vec;

use crate::deadlines_bgb::{
    add_days, bgb_193_shift, days_from_civil, eval_bgb_deadline, BgbInput, DateYMD,
};
use crate::deontic::{
    eval_deontic_query, BurdenBearer, DeonticQueryInput, EpistemicMode, EpistemicVal, Modality,
    NormRule, RuleLayer,
};
use crate::horty::{eval_horty_query, HortyQueryInput, PrecedentCase};

pub const ZPO_511_APPEAL_THRESHOLD_CENTS: i64 = 100_000;
pub const FAMFG_61_APPEAL_THRESHOLD_CENTS: i64 = 100_000;
pub const VWVFG_41_POSTAL_FICTION_DAYS: i64 = 4;
pub const VWVFG_41_PUBLIC_NOTICE_DAYS: i64 = 14;

#[inline]
pub const fn clamp_nonneg(x: i64) -> i64 {
    if x < 0 {
        0
    } else {
        x
    }
}

#[inline]
pub const fn date_to_ymd(d: DateYMD) -> i64 {
    d.year * 10_000 + d.month * 100 + d.day
}

#[inline]
const fn shift_declaration(d: DateYMD, holiday_mask: i64) -> DateYMD {
    bgb_193_shift(d, 0, holiday_mask)
}

#[inline]
const fn add_months_shifted(y: i64, m: i64, d: i64, add_m: i64, holiday_mask: i64) -> DateYMD {
    let out = eval_bgb_deadline(BgbInput {
        start_year: y,
        start_month: m,
        start_day: d,
        add_months: add_m,
        extra_half_month: false,
        ext_months: 0,
        noncontig_months: 0,
        noncontig_years: 0,
        frist_kind: 0,
        act_kind: 0,
        holiday_mask,
    });
    DateYMD {
        year: out.final_year,
        month: out.final_month,
        day: out.final_day,
    }
}

// =========================================================================
// 1. ZPO (§§ 12, 17, 29, 222, 233, 234, 276, 331, 339, 511, 517, 520)
// =========================================================================

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ZpoInput {
    pub venue_general_or_29_ok: bool,
    pub grievance_cents: i64,
    pub leave_granted_511_2_2: bool,
    pub is_default_judgment_339: bool,
    pub service_abroad_339_2: bool,
    pub judgment_served_517: bool,
    pub event_year: i64,
    pub event_month: i64,
    pub event_day: i64,
    pub filing_year: i64,
    pub filing_month: i64,
    pub filing_day: i64,
    pub holiday_mask: i64,
    pub claimant_fact_proven: bool,
    pub respondent_defense_proven: bool,
    pub epistemic_mode: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ZpoOutput {
    pub venue_ok: bool,
    pub appeal_admissible_511: bool,
    pub deadline_ymd: i64,
    pub brief_deadline_ymd: i64,
    pub filing_timely: bool,
    pub default_judgment_risk_331: bool,
    pub claimant_claim_strict: bool,
    pub respondent_defense_strict: bool,
    pub non_liquet_claim_defeated: bool,
}

pub fn eval_zpo_2026(inp: ZpoInput) -> ZpoOutput {
    let appeal_ok =
        clamp_nonneg(inp.grievance_cents) > ZPO_511_APPEAL_THRESHOLD_CENTS || inp.leave_granted_511_2_2;
    let dl = if inp.is_default_judgment_339 {
        if inp.service_abroad_339_2 {
            add_months_shifted(inp.event_year, inp.event_month, inp.event_day, 1, inp.holiday_mask)
        } else {
            let raw = add_days(
                DateYMD {
                    year: inp.event_year,
                    month: inp.event_month,
                    day: inp.event_day,
                },
                14,
            );
            shift_declaration(raw, inp.holiday_mask)
        }
    } else {
        let add_m = if inp.judgment_served_517 { 1 } else { 6 };
        add_months_shifted(inp.event_year, inp.event_month, inp.event_day, add_m, inp.holiday_mask)
    };
    let brief_dl = if inp.is_default_judgment_339 {
        dl
    } else {
        let add_m = if inp.judgment_served_517 { 2 } else { 7 };
        add_months_shifted(inp.event_year, inp.event_month, inp.event_day, add_m, inp.holiday_mask)
    };
    let filing_days = days_from_civil(inp.filing_year, inp.filing_month, inp.filing_day);
    let dl_days = days_from_civil(dl.year, dl.month, dl.day);
    let timely = filing_days <= dl_days;
    let default_risk = inp.is_default_judgment_339 && !timely;
    let mode = EpistemicMode::from_i64(inp.epistemic_mode);
    let dq = eval_deontic_query(&DeonticQueryInput {
        rules: vec![
            NormRule {
                rule_id: 501,
                modality: Modality::Obligated.to_i64(),
                target_action: 0,
                priority_rank: 2500,
                defeats: vec![],
                is_contested_bridge: false,
                premise_kind: if inp.claimant_fact_proven {
                    EpistemicVal::KnownTrue.to_i64()
                } else {
                    EpistemicVal::MissingFact.to_i64()
                },
                premise_env_id: 1,
                beneficiary: BurdenBearer::Claimant,
                premise_burden: BurdenBearer::Claimant,
                rule_layer: RuleLayer::LayerALiteral,
                valid_from_ymd: 18_791_001,
                valid_to_ymd: 99_991_231,
            },
            NormRule {
                rule_id: 502,
                modality: Modality::Forbidden.to_i64(),
                target_action: 0,
                priority_rank: 2600,
                defeats: vec![501],
                is_contested_bridge: false,
                premise_kind: if inp.respondent_defense_proven {
                    EpistemicVal::KnownTrue.to_i64()
                } else {
                    EpistemicVal::MissingFact.to_i64()
                },
                premise_env_id: 2,
                beneficiary: BurdenBearer::Respondent,
                premise_burden: BurdenBearer::Respondent,
                rule_layer: RuleLayer::LayerALiteral,
                valid_from_ymd: 18_791_001,
                valid_to_ymd: 99_991_231,
            },
        ],
        do_action: 0,
        omit_action: 1,
        contested_dim_k: 0,
        epistemic_mode: mode,
        as_of_ymd: 20_261_209,
        enable_layer_b: true,
        enable_layer_c: true,
    });
    let nl_defeated =
        mode == EpistemicMode::NonLiquetZPO && !inp.claimant_fact_proven && !dq.do_status.possible_obligated;

    ZpoOutput {
        venue_ok: inp.venue_general_or_29_ok,
        appeal_admissible_511: appeal_ok,
        deadline_ymd: date_to_ymd(dl),
        brief_deadline_ymd: date_to_ymd(brief_dl),
        filing_timely: timely,
        default_judgment_risk_331: default_risk,
        claimant_claim_strict: dq.do_status.strict_obligated,
        respondent_defense_strict: dq.do_status.strict_forbidden,
        non_liquet_claim_defeated: nl_defeated,
    }
}

// =========================================================================
// 2. VwVfG (§§ 31, 35, 37, 41, 43, 44, 48, 49, 53)
// =========================================================================

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VwvfgInput {
    pub is_administrative_act_35: bool,
    pub dispatch_mode_41: i64,
    pub dispatch_year: i64,
    pub dispatch_month: i64,
    pub dispatch_day: i64,
    pub actual_receipt_days_after_dispatch: i64,
    pub holiday_mask: i64,
    pub is_lawful: bool,
    pub nullity_catalogue_44_2: bool,
    pub grave_manifest_defect_44_1: bool,
    pub is_beneficial_money_va_48_2: bool,
    pub trust_worthy_48_2: bool,
    pub trust_excluded_48_2_s3: bool,
    pub fraud_or_coercion_48_2_s3_1: bool,
    pub years_since_knowledge_48_4: i64,
    pub revocation_ground_49_2: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VwvfgOutput {
    pub service_effective_ymd: i64,
    pub va_validity_code: i64,
    pub va_legally_effective_43: bool,
    pub withdrawal_48_permitted: bool,
    pub revocation_49_permitted: bool,
    pub limitation_tolled_53: bool,
}

pub fn eval_vwvfg_2026(inp: VwvfgInput) -> VwvfgOutput {
    let base_days = if inp.dispatch_mode_41 == 2 {
        VWVFG_41_PUBLIC_NOTICE_DAYS
    } else {
        VWVFG_41_POSTAL_FICTION_DAYS
    };
    let start_dt = DateYMD {
        year: inp.dispatch_year,
        month: inp.dispatch_month,
        day: inp.dispatch_day,
    };
    let fict_shifted = shift_declaration(add_days(start_dt, base_days), inp.holiday_mask);
    let fict_days = days_from_civil(fict_shifted.year, fict_shifted.month, fict_shifted.day);
    let actual_days = days_from_civil(inp.dispatch_year, inp.dispatch_month, inp.dispatch_day)
        + inp.actual_receipt_days_after_dispatch;
    let svc_dt = if inp.actual_receipt_days_after_dispatch > 0 && actual_days > fict_days {
        add_days(start_dt, inp.actual_receipt_days_after_dispatch)
    } else {
        fict_shifted
    };
    let is_void = inp.nullity_catalogue_44_2 || (!inp.is_lawful && inp.grave_manifest_defect_44_1);
    let val_code = if !inp.is_administrative_act_35 || is_void {
        0
    } else if !inp.is_lawful {
        1
    } else {
        2
    };
    let eff_43 = inp.is_administrative_act_35 && !is_void;
    let trust_blocks_48 = inp.is_beneficial_money_va_48_2
        && inp.trust_worthy_48_2
        && !inp.trust_excluded_48_2_s3
        && !inp.fraud_or_coercion_48_2_s3_1;
    let within_1y_48 = inp.years_since_knowledge_48_4 < 1 || inp.fraud_or_coercion_48_2_s3_1;
    let withdraw_48 = eff_43 && !inp.is_lawful && !trust_blocks_48 && within_1y_48;
    let revoke_49 = eff_43
        && inp.is_lawful
        && (!inp.is_beneficial_money_va_48_2
            || (inp.revocation_ground_49_2 && inp.years_since_knowledge_48_4 < 1));

    VwvfgOutput {
        service_effective_ymd: date_to_ymd(svc_dt),
        va_validity_code: val_code,
        va_legally_effective_43: eff_43,
        withdrawal_48_permitted: withdraw_48,
        revocation_49_permitted: revoke_49,
        limitation_tolled_53: eff_43,
    }
}

// =========================================================================
// 3. VwGO (§§ 40, 42, 58, 68, 70, 74, 75, 80, 124, 124a)
// =========================================================================

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VwgoInput {
    pub public_law_non_const_40: bool,
    pub special_court_assigned_40: bool,
    pub standing_42_2: bool,
    pub remedy_instruction_valid_58: bool,
    pub vorverfahren_completed_68: bool,
    pub vorverfahren_waived_68_1: bool,
    pub months_without_decision_75: i64,
    pub sufficient_cause_75: bool,
    pub service_year: i64,
    pub service_month: i64,
    pub service_day: i64,
    pub filing_year: i64,
    pub filing_month: i64,
    pub filing_day: i64,
    pub holiday_mask: i64,
    pub immediate_exec_kind_80_2: i64,
    pub written_reason_80_3: bool,
    pub prior_agency_stay_denied_80_6: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VwgoOutput {
    pub recourse_40_ok: bool,
    pub vorverfahren_satisfied: bool,
    pub deadline_months_58: i64,
    pub action_deadline_ymd: i64,
    pub filing_timely: bool,
    pub action_admissible: bool,
    pub suspensive_effect_80_1: bool,
    pub interim_80_5_admissible: bool,
}

pub fn eval_vwgo_2026(inp: VwgoInput) -> VwgoOutput {
    let rec_40 = inp.public_law_non_const_40 && !inp.special_court_assigned_40;
    let untaetig_75 = inp.months_without_decision_75 >= 3 && !inp.sufficient_cause_75;
    let vorv_ok = inp.vorverfahren_completed_68 || inp.vorverfahren_waived_68_1 || untaetig_75;
    let dl_months = if inp.remedy_instruction_valid_58 { 1 } else { 12 };
    let dl_dt = add_months_shifted(
        inp.service_year,
        inp.service_month,
        inp.service_day,
        dl_months,
        inp.holiday_mask,
    );
    let timely = untaetig_75
        || days_from_civil(inp.filing_year, inp.filing_month, inp.filing_day)
            <= days_from_civil(dl_dt.year, dl_dt.month, dl_dt.day);
    let admissible = rec_40 && inp.standing_42_2 && vorv_ok && timely;
    let suspensive = if inp.immediate_exec_kind_80_2 == 0 {
        true
    } else if inp.immediate_exec_kind_80_2 == 4 {
        !inp.written_reason_80_3
    } else {
        false
    };
    let interim_ok = rec_40
        && !suspensive
        && (inp.immediate_exec_kind_80_2 != 1 || inp.prior_agency_stay_denied_80_6);

    VwgoOutput {
        recourse_40_ok: rec_40,
        vorverfahren_satisfied: vorv_ok,
        deadline_months_58: dl_months,
        action_deadline_ymd: date_to_ymd(dl_dt),
        filing_timely: timely,
        action_admissible: admissible,
        suspensive_effect_80_1: suspensive,
        interim_80_5_admissible: interim_ok,
    }
}

// =========================================================================
// 4. FamFG (§§ 16, 17, 26, 38, 58, 61, 63, 64, 113) + HortyPrecedent
// =========================================================================

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct FamfgInput {
    pub is_family_dispute_113: bool,
    pub is_pecuniary_matter_61: bool,
    pub grievance_cents: i64,
    pub leave_granted_61_2: bool,
    pub is_expedited_2w_63_2: bool,
    pub remedy_instruction_valid_17_2: bool,
    pub notice_year: i64,
    pub notice_month: i64,
    pub notice_day: i64,
    pub filing_year: i64,
    pub filing_month: i64,
    pub filing_day: i64,
    pub holiday_mask: i64,
    pub horty_pro_mask: i64,
    pub horty_con_mask: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct FamfgOutput {
    pub ex_officio_investigation_26: bool,
    pub zpo_regime_113: bool,
    pub complaint_admissible_61: bool,
    pub deadline_ymd: i64,
    pub filing_timely_63: bool,
    pub reinstatement_no_fault_presumed_17_2: bool,
    pub horty_reinstatement_code: i64,
}

pub fn eval_famfg_2026(inp: FamfgInput) -> FamfgOutput {
    let ex_off = !inp.is_family_dispute_113;
    let adm_61 = !inp.is_pecuniary_matter_61
        || clamp_nonneg(inp.grievance_cents) > FAMFG_61_APPEAL_THRESHOLD_CENTS
        || inp.leave_granted_61_2;
    let dl_dt = if inp.is_expedited_2w_63_2 {
        let raw = add_days(
            DateYMD {
                year: inp.notice_year,
                month: inp.notice_month,
                day: inp.notice_day,
            },
            14,
        );
        shift_declaration(raw, inp.holiday_mask)
    } else {
        add_months_shifted(inp.notice_year, inp.notice_month, inp.notice_day, 1, inp.holiday_mask)
    };
    let timely = days_from_civil(inp.filing_year, inp.filing_month, inp.filing_day)
        <= days_from_civil(dl_dt.year, dl_dt.month, dl_dt.day);
    let h_out = eval_horty_query(&HortyQueryInput {
        cases: vec![
            PrecedentCase {
                case_id: 501,
                pro_mask: 3,
                con_mask: 1,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 502,
                pro_mask: 5,
                con_mask: 2,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 503,
                pro_mask: 1,
                con_mask: 6,
                verdict: 1,
            },
            PrecedentCase {
                case_id: 504,
                pro_mask: 0,
                con_mask: 8,
                verdict: 1,
            },
        ],
        query_pro_mask: inp.horty_pro_mask,
        query_con_mask: inp.horty_con_mask,
    });

    FamfgOutput {
        ex_officio_investigation_26: ex_off,
        zpo_regime_113: inp.is_family_dispute_113,
        complaint_admissible_61: adm_61,
        deadline_ymd: date_to_ymd(dl_dt),
        filing_timely_63: timely,
        reinstatement_no_fault_presumed_17_2: !inp.remedy_instruction_valid_17_2,
        horty_reinstatement_code: h_out.classification,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_zpo_511_1000_eur_cliff_and_rosenberg_non_liquet() {
        let base = ZpoInput {
            venue_general_or_29_ok: true,
            grievance_cents: 100_000,
            leave_granted_511_2_2: false,
            is_default_judgment_339: false,
            service_abroad_339_2: false,
            judgment_served_517: true,
            event_year: 2026,
            event_month: 5,
            event_day: 4,
            filing_year: 2026,
            filing_month: 6,
            filing_day: 5,
            holiday_mask: 1, // Bavaria Fronleichnam 2026-06-04 -> shifts to 2026-06-05
            claimant_fact_proven: false,
            respondent_defense_proven: false,
            epistemic_mode: 1,
        };
        let exact = eval_zpo_2026(base);
        assert!(!exact.appeal_admissible_511); // exact €1,000.00 NOT > €1,000
        assert_eq!(exact.deadline_ymd, 20260605);
        assert!(exact.filing_timely);
        assert!(exact.non_liquet_claim_defeated);

        let plus_cent = eval_zpo_2026(ZpoInput {
            grievance_cents: 100_001,
            claimant_fact_proven: true,
            ..base
        });
        assert!(plus_cent.appeal_admissible_511);
        assert!(plus_cent.claimant_claim_strict);
        assert!(!plus_cent.non_liquet_claim_defeated);
    }

    #[test]
    fn test_vwvfg_postmodg_4day_fiction_and_48_trust() {
        // Dispatch 2026-05-31 (Sun) + 4 days = 2026-06-04 (Thu, Fronleichnam in Bavaria -> 2026-06-05!)
        let out = eval_vwvfg_2026(VwvfgInput {
            is_administrative_act_35: true,
            dispatch_mode_41: 0,
            dispatch_year: 2026,
            dispatch_month: 5,
            dispatch_day: 31,
            actual_receipt_days_after_dispatch: 0,
            holiday_mask: 1,
            is_lawful: false,
            nullity_catalogue_44_2: false,
            grave_manifest_defect_44_1: false,
            is_beneficial_money_va_48_2: true,
            trust_worthy_48_2: true,
            trust_excluded_48_2_s3: false,
            fraud_or_coercion_48_2_s3_1: false,
            years_since_knowledge_48_4: 0,
            revocation_ground_49_2: false,
        });
        assert_eq!(out.service_effective_ymd, 20260605);
        assert_eq!(out.va_validity_code, 1); // unlawful but effective under § 43(2)
        assert!(out.va_legally_effective_43);
        assert!(!out.withdrawal_48_permitted); // § 48(2) trust blocks withdrawal
    }

    #[test]
    fn test_vwgo_58_2_one_year_extension_and_80_3() {
        let out = eval_vwgo_2026(VwgoInput {
            public_law_non_const_40: true,
            special_court_assigned_40: false,
            standing_42_2: true,
            remedy_instruction_valid_58: false,
            vorverfahren_completed_68: true,
            vorverfahren_waived_68_1: false,
            months_without_decision_75: 0,
            sufficient_cause_75: false,
            service_year: 2026,
            service_month: 5,
            service_day: 4,
            filing_year: 2027,
            filing_month: 5,
            filing_day: 4,
            holiday_mask: 0,
            immediate_exec_kind_80_2: 4,
            written_reason_80_3: false,
            prior_agency_stay_denied_80_6: false,
        });
        assert_eq!(out.deadline_months_58, 12);
        assert_eq!(out.action_deadline_ymd, 20270504);
        assert!(out.action_admissible);
        assert!(out.suspensive_effect_80_1); // § 80(3) missing written reason keeps suspensive effect
    }

    #[test]
    fn test_famfg_61_1000_eur_and_63_2_2w_expedited() {
        let out = eval_famfg_2026(FamfgInput {
            is_family_dispute_113: false,
            is_pecuniary_matter_61: true,
            grievance_cents: 100_001,
            leave_granted_61_2: false,
            is_expedited_2w_63_2: true,
            remedy_instruction_valid_17_2: false,
            notice_year: 2026,
            notice_month: 5,
            notice_day: 21,
            filing_year: 2026,
            filing_month: 6,
            filing_day: 5,
            holiday_mask: 1, // Bavaria Fronleichnam 2026-06-04 -> 2026-06-05
            horty_pro_mask: 7,
            horty_con_mask: 1,
        });
        assert!(out.ex_officio_investigation_26);
        assert!(out.complaint_admissible_61);
        assert_eq!(out.deadline_ymd, 20260605);
        assert!(out.filing_timely_63);
        assert!(out.reinstatement_no_fault_presumed_17_2);
        assert_eq!(out.horty_reinstatement_code, 0);
    }
}
