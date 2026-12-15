// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

//! Bit-exact `#![no_std]` Rust mirror of `NormVM.Sgb2Reform2026`:
//! 13. SGB II-Änderungsgesetz (`§ 10(1) Nr. 3, 5`, `§ 31a`, `§ 31b`) × `BEEG § 15` *Elternzeit* ×
//! `§ 24(1) S. 3` / `§ 35a VwVfG`. Zero floating-point arithmetic.

use crate::deontic::{EpistemicVal, StatutoryVerdict};

pub const SGB2_XML_SHA256: &str =
    "cc8dcb90d60d89dd389233629d8051d5fff537907a69e2bbfb6257bda0f3d3df";
pub const BEEG_XML_SHA256: &str =
    "4b4f14b75f9b03433133aa4fc348f1ae753aeb5f92c3fbc44a8b8c857f2bad55";

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Sgb2ElternzeitInput {
    pub child_age_months: u64,
    pub beeg_15_elternzeit_active: bool,
    pub childcare_secured_ep: EpistemicVal,
    pub wichtiger_grund_ep: EpistemicVal,
    pub exceptional_hardship_31a3_ep: EpistemicVal,
    pub employer_part_time_available_ep: EpistemicVal,
    pub duty_breach_type: u8,
    pub cured_or_committed_31a1_s2: bool,
    pub personal_hearing_requested_31a2: bool,
    pub regelsatz_cents: i64,
    pub kdu_cents: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Sgb2ReformOutput {
    pub zumutbarkeit_verdict: StatutoryVerdict,
    pub elternzeit_collision: bool,
    pub sanction_pct: u8,
    pub sanction_cents: i64,
    pub payable_regelsatz_cents: i64,
    pub bridge_grant_euro_100_cents: i64,
    pub kdu_payable_cents: i64,
    pub kdu_direct_to_landlord: bool,
    pub vwvfg_35a_automation_allowed: bool,
    pub vwvfg_24_fact_elicitation_required: bool,
    pub missing_facts_mask: u32,
}

#[inline]
pub const fn is_unresolved_ep(v: EpistemicVal) -> bool {
    matches!(v, EpistemicVal::MissingFact | EpistemicVal::Contested)
}

pub fn eval_sgb2_reform_2026(inp: Sgb2ElternzeitInput) -> Sgb2ReformOutput {
    let reg = if inp.regelsatz_cents > 0 {
        inp.regelsatz_cents
    } else {
        0
    };
    let kdu = if inp.kdu_cents > 0 { inp.kdu_cents } else { 0 };

    if inp.child_age_months < 14 {
        return Sgb2ReformOutput {
            zumutbarkeit_verdict: StatutoryVerdict::Negated,
            elternzeit_collision: false,
            sanction_pct: 0,
            sanction_cents: 0,
            payable_regelsatz_cents: reg,
            bridge_grant_euro_100_cents: 0,
            kdu_payable_cents: kdu,
            kdu_direct_to_landlord: false,
            vwvfg_35a_automation_allowed: !inp.personal_hearing_requested_31a2,
            vwvfg_24_fact_elicitation_required: false,
            missing_facts_mask: 0,
        };
    }

    let explicit_negated = inp.childcare_secured_ep == EpistemicVal::KnownFalse
        || inp.wichtiger_grund_ep == EpistemicVal::KnownTrue;
    let m_childcare: u32 = if is_unresolved_ep(inp.childcare_secured_ep) {
        1
    } else {
        0
    };
    let m_grund: u32 = if is_unresolved_ep(inp.wichtiger_grund_ep) {
        2
    } else {
        0
    };
    let m_hardship: u32 =
        if inp.duty_breach_type > 0 && is_unresolved_ep(inp.exceptional_hardship_31a3_ep) {
            4
        } else {
            0
        };

    if explicit_negated {
        return Sgb2ReformOutput {
            zumutbarkeit_verdict: StatutoryVerdict::Negated,
            elternzeit_collision: false,
            sanction_pct: 0,
            sanction_cents: 0,
            payable_regelsatz_cents: reg,
            bridge_grant_euro_100_cents: 0,
            kdu_payable_cents: kdu,
            kdu_direct_to_landlord: false,
            vwvfg_35a_automation_allowed: !inp.personal_hearing_requested_31a2,
            vwvfg_24_fact_elicitation_required: false,
            missing_facts_mask: 0,
        };
    }

    if (m_childcare + m_grund) > 0 {
        return Sgb2ReformOutput {
            zumutbarkeit_verdict: StatutoryVerdict::Silent,
            elternzeit_collision: false,
            sanction_pct: 0,
            sanction_cents: 0,
            payable_regelsatz_cents: reg,
            bridge_grant_euro_100_cents: 0,
            kdu_payable_cents: kdu,
            kdu_direct_to_landlord: false,
            vwvfg_35a_automation_allowed: false,
            vwvfg_24_fact_elicitation_required: true,
            missing_facts_mask: m_childcare + m_grund + m_hardship,
        };
    }

    let collision = inp.beeg_15_elternzeit_active
        && inp.child_age_months < 36
        && inp.employer_part_time_available_ep != EpistemicVal::KnownTrue;
    let m_part_time: u32 =
        if collision && is_unresolved_ep(inp.employer_part_time_available_ep) {
            8
        } else {
            0
        };
    let raw_mask = m_hardship + m_part_time;

    if inp.duty_breach_type == 0
        || inp.cured_or_committed_31a1_s2
        || inp.exceptional_hardship_31a3_ep == EpistemicVal::KnownTrue
    {
        return Sgb2ReformOutput {
            zumutbarkeit_verdict: StatutoryVerdict::Holds,
            elternzeit_collision: collision,
            sanction_pct: 0,
            sanction_cents: 0,
            payable_regelsatz_cents: reg,
            bridge_grant_euro_100_cents: 0,
            kdu_payable_cents: kdu,
            kdu_direct_to_landlord: false,
            vwvfg_35a_automation_allowed: !collision
                && !inp.personal_hearing_requested_31a2
                && raw_mask == 0,
            vwvfg_24_fact_elicitation_required: raw_mask > 0,
            missing_facts_mask: raw_mask,
        };
    }

    if is_unresolved_ep(inp.exceptional_hardship_31a3_ep) {
        return Sgb2ReformOutput {
            zumutbarkeit_verdict: StatutoryVerdict::Holds,
            elternzeit_collision: collision,
            sanction_pct: 0,
            sanction_cents: 0,
            payable_regelsatz_cents: reg,
            bridge_grant_euro_100_cents: 0,
            kdu_payable_cents: kdu,
            kdu_direct_to_landlord: false,
            vwvfg_35a_automation_allowed: false,
            vwvfg_24_fact_elicitation_required: true,
            missing_facts_mask: raw_mask,
        };
    }

    let pct: u8 = if inp.duty_breach_type == 2 { 100 } else { 30 };
    let cut: i64 = if inp.duty_breach_type == 2 {
        reg
    } else {
        ((i128::from(reg) * 30) / 100) as i64
    };
    let pay_reg = reg - cut;
    let direct_landlord = inp.duty_breach_type == 2 && kdu > 0;
    let bridge = if pct == 100 && pay_reg == 0 && kdu == 0 && reg > 0 {
        100
    } else {
        0
    };

    Sgb2ReformOutput {
        zumutbarkeit_verdict: StatutoryVerdict::Holds,
        elternzeit_collision: collision,
        sanction_pct: pct,
        sanction_cents: cut,
        payable_regelsatz_cents: pay_reg,
        bridge_grant_euro_100_cents: bridge,
        kdu_payable_cents: kdu,
        kdu_direct_to_landlord: direct_landlord,
        vwvfg_35a_automation_allowed: !collision
            && !inp.personal_hearing_requested_31a2
            && raw_mask == 0,
        vwvfg_24_fact_elicitation_required: raw_mask > 0,
        missing_facts_mask: raw_mask,
    }
}

pub fn eval_sgb2_reform_2026_patched(mut inp: Sgb2ElternzeitInput) -> Sgb2ReformOutput {
    if inp.beeg_15_elternzeit_active && inp.child_age_months < 36 {
        if inp.employer_part_time_available_ep == EpistemicVal::KnownFalse {
            inp.wichtiger_grund_ep = EpistemicVal::KnownTrue;
        } else if is_unresolved_ep(inp.employer_part_time_available_ep)
            && inp.wichtiger_grund_ep == EpistemicVal::KnownFalse
        {
            inp.wichtiger_grund_ep = inp.employer_part_time_available_ep;
        }
    }
    eval_sgb2_reform_2026(inp)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn base_inp() -> Sgb2ElternzeitInput {
        Sgb2ElternzeitInput {
            child_age_months: 18,
            beeg_15_elternzeit_active: true,
            childcare_secured_ep: EpistemicVal::KnownTrue,
            wichtiger_grund_ep: EpistemicVal::KnownFalse,
            exceptional_hardship_31a3_ep: EpistemicVal::KnownFalse,
            employer_part_time_available_ep: EpistemicVal::KnownFalse,
            duty_breach_type: 1,
            cured_or_committed_31a1_s2: false,
            personal_hearing_requested_31a2: false,
            regelsatz_cents: 56_300,
            kdu_cents: 75_000,
        }
    }

    #[test]
    fn test_14_month_cutoff_and_beeg_collision() {
        let mut under14 = base_inp();
        under14.child_age_months = 13;
        let u_out = eval_sgb2_reform_2026(under14);
        assert_eq!(u_out.zumutbarkeit_verdict, StatutoryVerdict::Negated);
        assert!(!u_out.elternzeit_collision);
        assert_eq!(u_out.sanction_cents, 0);

        let col_out = eval_sgb2_reform_2026(base_inp());
        assert_eq!(col_out.zumutbarkeit_verdict, StatutoryVerdict::Holds);
        assert!(col_out.elternzeit_collision);
        assert!(!col_out.vwvfg_35a_automation_allowed);
        assert_eq!(col_out.sanction_cents, 16_890);
        assert_eq!(col_out.kdu_payable_cents, 75_000);

        let patched = eval_sgb2_reform_2026_patched(base_inp());
        assert_eq!(patched.zumutbarkeit_verdict, StatutoryVerdict::Negated);
        assert!(!patched.elternzeit_collision);
        assert_eq!(patched.sanction_cents, 0);
    }

    #[test]
    fn test_vwvfg_24_silent_and_total_sanction_one_euro_bridge() {
        let mut missing = base_inp();
        missing.childcare_secured_ep = EpistemicVal::MissingFact;
        let m_out = eval_sgb2_reform_2026(missing);
        assert_eq!(m_out.zumutbarkeit_verdict, StatutoryVerdict::Silent);
        assert!(!m_out.vwvfg_35a_automation_allowed);
        assert!(m_out.vwvfg_24_fact_elicitation_required);
        assert_eq!(m_out.sanction_cents, 0);

        let mut total_zero_kdu = base_inp();
        total_zero_kdu.beeg_15_elternzeit_active = false;
        total_zero_kdu.duty_breach_type = 2;
        total_zero_kdu.kdu_cents = 0;
        let t_out = eval_sgb2_reform_2026(total_zero_kdu);
        assert_eq!(t_out.sanction_pct, 100);
        assert_eq!(t_out.payable_regelsatz_cents, 0);
        assert_eq!(t_out.bridge_grant_euro_100_cents, 100);
        assert!(t_out.vwvfg_35a_automation_allowed);
    }

    #[test]
    fn test_patched_missing_part_time_forces_silent() {
        let mut inp = base_inp();
        inp.employer_part_time_available_ep = EpistemicVal::MissingFact;
        let out = eval_sgb2_reform_2026_patched(inp);
        assert_eq!(out.zumutbarkeit_verdict, StatutoryVerdict::Silent);
        assert!(!out.vwvfg_35a_automation_allowed);
        assert!(out.vwvfg_24_fact_elicitation_required);
        assert_eq!(out.sanction_cents, 0);
    }

    #[test]
    fn test_large_regelsatz_no_overflow() {
        let cases: [(i64, i64, i64); 3] = [
            (
                500_000_000_000_000_000,
                150_000_000_000_000_000,
                350_000_000_000_000_000,
            ),
            (
                i64::MAX / 30 + 1,
                92_233_720_368_547_758,
                215_212_014_193_278_103,
            ),
            (
                i64::MAX,
                2_767_011_611_056_432_742,
                6_456_360_425_798_343_065,
            ),
        ];

        for (reg, expected_cut, expected_payable) in cases {
            let mut inp = base_inp();
            inp.duty_breach_type = 1;
            inp.regelsatz_cents = reg;

            let out = eval_sgb2_reform_2026(inp);
            assert_eq!(out.sanction_pct, 30);
            assert_eq!(out.sanction_cents, expected_cut);
            assert_eq!(out.payable_regelsatz_cents, expected_payable);

            // Patched with active Elternzeit + unavailable part-time negates sanction.
            let patched_negated = eval_sgb2_reform_2026_patched(inp);
            assert_eq!(
                patched_negated.zumutbarkeit_verdict,
                StatutoryVerdict::Negated
            );
            assert_eq!(patched_negated.sanction_cents, 0);
            assert_eq!(patched_negated.payable_regelsatz_cents, reg);

            // Patched without Elternzeit executes the 30% sanction branch.
            let mut inp_no_elternzeit = inp;
            inp_no_elternzeit.beeg_15_elternzeit_active = false;
            let patched_cut = eval_sgb2_reform_2026_patched(inp_no_elternzeit);
            assert_eq!(patched_cut.sanction_pct, 30);
            assert_eq!(patched_cut.sanction_cents, expected_cut);
            assert_eq!(patched_cut.payable_regelsatz_cents, expected_payable);
        }
    }

    #[test]
    fn test_sanction_edge_cases_zero_negative_and_total_cut() {
        for reg in [0_i64, -10_000, i64::MIN] {
            for breach_type in [1_u8, 2] {
                let mut inp = base_inp();
                inp.beeg_15_elternzeit_active = false;
                inp.duty_breach_type = breach_type;
                inp.regelsatz_cents = reg;
                let out = eval_sgb2_reform_2026(inp);
                assert_eq!(out.sanction_cents, 0);
                assert_eq!(out.payable_regelsatz_cents, 0);
            }
        }

        for reg in [i64::MAX / 30 + 1, i64::MAX] {
            let mut inp = base_inp();
            inp.beeg_15_elternzeit_active = false;
            inp.duty_breach_type = 2;
            inp.regelsatz_cents = reg;
            let out = eval_sgb2_reform_2026(inp);
            assert_eq!(out.sanction_pct, 100);
            assert_eq!(out.sanction_cents, reg);
            assert_eq!(out.payable_regelsatz_cents, 0);
        }
    }
}
