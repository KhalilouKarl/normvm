// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

//! NormVM 2.1 Sprint 2 — Insolvency Doctrine, BGHZ 163/18, § 15b(8) Patch & ErbStG § 13c vs § 28a.
//! Pure `#![no_std]`, `#[inline(always)]`, exact `i128` / `u64` / `u32`, ZERO `f32`/`f64`,
//! composing directly on `crate::norm_ir` and `crate::starug_cramdown`.

use crate::norm_ir::{
    eval_reparational_ctd_3step, lex_dominates, sgb4_sec23_due_day, InstitutionalValidity,
    LexLoss, TriTemporalCoord,
};

#[inline(always)]
pub const fn nonneg_div_i128(val: i128, d: i128) -> i128 {
    if val <= 0 || d <= 0 {
        0
    } else {
        val / d
    }
}

#[inline(always)]
const fn max0_i128(x: i128) -> i128 {
    if x < 0 {
        0
    } else {
        x
    }
}

#[inline(always)]
const fn min_i128(a: i128, b: i128) -> i128 {
    if a <= b {
        a
    } else {
        b
    }
}

#[inline(always)]
const fn max_i128(a: i128, b: i128) -> i128 {
    if a >= b {
        a
    } else {
        b
    }
}

// ============================================================================
// Component (a): 3-Zone BGHZ 163, 134 (IX ZR 123/04) Illiquidity Envelope
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(u8)]
pub enum Bghz163Zone {
    Zone1Zahlungsstockung = 0,
    Zone2ContestedAktiva2Envelope = 1,
    Zone3Zahlungsunfaehig17 = 2,
}

impl Bghz163Zone {
    #[inline(always)]
    pub const fn code(self) -> u8 {
        self as u8
    }

    #[inline(always)]
    pub const fn as_str(self) -> &'static str {
        match self {
            Self::Zone1Zahlungsstockung => "ZONE_1_ZAHLUNGSSTOCKUNG",
            Self::Zone2ContestedAktiva2Envelope => "ZONE_2_CONTESTED_AKTIVA2_ENVELOPE",
            Self::Zone3Zahlungsunfaehig17 => "ZONE_3_ZAHLUNGSUNFAEHIG_17",
        }
    }
}

#[inline(always)]
pub const fn eval_bghz163_zone(
    gap_bps: i128,
    duration_days: i128,
    aktiva2_lower_bps: i128,
    aktiva2_upper_bps: i128,
) -> Bghz163Zone {
    if duration_days <= 21 {
        return Bghz163Zone::Zone1Zahlungsstockung;
    }
    let (eff_lo, eff_hi) = if aktiva2_lower_bps == 0 && aktiva2_upper_bps == 0 {
        (gap_bps, gap_bps)
    } else {
        (
            min_i128(aktiva2_lower_bps, aktiva2_upper_bps),
            max_i128(aktiva2_lower_bps, aktiva2_upper_bps),
        )
    };
    if eff_hi < 1000 {
        Bghz163Zone::Zone1Zahlungsstockung
    } else if eff_lo < 1000 {
        Bghz163Zone::Zone2ContestedAktiva2Envelope
    } else {
        Bghz163Zone::Zone3Zahlungsunfaehig17
    }
}

// ============================================================================
// Component (b): Corrected § 15b(8) InsO × § 266a StGB × § 23(1) SGB IV
//                × §§ 34, 69, 191 AO + OLG Hamm vs LG Karlsruhe + BGH II ZR 63/25
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(u8)]
pub enum InsoRegime {
    GmbHG64aF = 0,
    InsO15b = 1,
}

impl InsoRegime {
    #[inline(always)]
    pub const fn code(self) -> u8 {
        self as u8
    }

    #[inline(always)]
    pub const fn as_str(self) -> &'static str {
        match self {
            Self::GmbHG64aF => "GMBHG_64_AF",
            Self::InsO15b => "INSO_15B",
        }
    }
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct InsoDoctrineInput {
    pub gap_bps: i128,
    pub duration_days: i128,
    pub aktiva2_lower_bps: i128,
    pub aktiva2_upper_bps: i128,
    pub fact_year: u32,
    pub fact_month: u32,
    pub fact_day: u32,
    pub holiday_mask: u32,
    pub t_fact: u64,
    pub t_bgbl: u64,
    pub t_eval: u64,
    pub t_organ_exit: u64,
    pub timely_15a_filing: bool,
    pub insolvency_refused_fault: bool,
    pub sgb4_paid_on_time: bool,
    pub self_disclosure_266a6_s1: bool,
    pub grace_payment_266a6_s2: bool,
    pub employee_sv_withheld_cents: i128,
    pub sv_paid_after_trigger: bool,
    pub tax_withheld_cents: i128,
    pub tax_paid_after_trigger: bool,
    pub gross_outflows_cents: i128,
    pub estate_inflows_cents: i128,
    pub include_social_security_in_15b8: bool,
    pub ao_basis_swapped_71: bool,
    pub criminal_sanction_cents: i128,
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct InsoDoctrineOutput {
    pub bghz163_zone: Bghz163Zone,
    pub sgb4_due_ymd: u64,
    pub sgb4_due_passed: bool,
    pub regime: InsoRegime,
    pub organ_active_at_fact: bool,
    pub stgb266a_ctd_sanction_cents: i128,
    pub stgb266a_criminal_exposed: bool,
    pub tax_15b8_shielded: bool,
    pub sv_15b8_shielded: bool,
    pub ao34_69_tax_liability_cents: i128,
    pub hamm_cents: i128,
    pub karlsruhe_cents: i128,
    pub sv_15b4_liability_cents: i128,
    pub ao191_validity: InstitutionalValidity,
    pub timely_double_bind_active: bool,
}

#[inline(always)]
pub fn eval_inso_doctrine_2026(inp: &InsoDoctrineInput) -> InsoDoctrineOutput {
    let zone = eval_bghz163_zone(
        inp.gap_bps,
        inp.duration_days,
        inp.aktiva2_lower_bps,
        inp.aktiva2_upper_bps,
    );
    let due_opt = if inp.fact_month >= 1 && inp.fact_month <= 12 {
        sgb4_sec23_due_day(inp.fact_year, inp.fact_month as u8, inp.holiday_mask)
    } else {
        None
    };
    let (sgb4_due_ymd, sgb4_due_passed) = match due_opt {
        Some(d) => (
            (d.year as u64) * 10_000 + (d.month as u64) * 100 + (d.day as u64),
            inp.fact_day >= (d.day as u32),
        ),
        None => (0, false),
    };
    let regime = if inp.t_fact < 20_210_101 {
        InsoRegime::GmbHG64aF
    } else {
        InsoRegime::InsO15b
    };
    let coord = TriTemporalCoord {
        t_fact: inp.t_fact,
        t_bgbl: inp.t_bgbl,
        t_eval: inp.t_eval,
        t_organ_exit: inp.t_organ_exit,
    };
    let organ_active_at_fact = coord.is_organ_active_at_fact();
    let sv_withheld = max0_i128(inp.employee_sv_withheld_cents);
    let tax_withheld = max0_i128(inp.tax_withheld_cents);
    let gross_out = max0_i128(inp.gross_outflows_cents);
    let estate_in = max0_i128(inp.estate_inflows_cents);
    let crim_penalty = max0_i128(inp.criminal_sanction_cents);
    let primary_pay_sgb4_ok = sv_withheld <= 0 || !sgb4_due_passed || inp.sgb4_paid_on_time;
    let terminal_sanction = if sv_withheld > 0 { crim_penalty } else { 0 };
    let stgb266a_ctd_sanction_cents = eval_reparational_ctd_3step(
        0,
        primary_pay_sgb4_ok,
        inp.self_disclosure_266a6_s1,
        inp.grace_payment_266a6_s2,
        terminal_sanction,
    );
    let stgb266a_criminal_exposed = stgb266a_ctd_sanction_cents > 0;
    let inso_15b8_win = matches!(regime, InsoRegime::InsO15b)
        && inp.timely_15a_filing
        && !inp.insolvency_refused_fault;
    let tax_15b8_shielded = inso_15b8_win;
    let sv_15b8_shielded = inso_15b8_win && inp.include_social_security_in_15b8;
    let ins_trig = !matches!(zone, Bghz163Zone::Zone1Zahlungsstockung);
    let ao34_69_tax_liability_cents = if !organ_active_at_fact || tax_15b8_shielded {
        0
    } else if !inp.tax_paid_after_trigger {
        tax_withheld
    } else {
        0
    };
    let hamm_cents = if !ins_trig {
        0
    } else {
        max0_i128(gross_out - estate_in)
    };
    let karlsruhe_cents = if !ins_trig { 0 } else { gross_out };
    let sv_15b4_liability_cents = if !ins_trig || sv_15b8_shielded || !inp.sv_paid_after_trigger {
        0
    } else {
        sv_withheld
    };
    let ao191_validity = if inp.ao_basis_swapped_71 {
        InstitutionalValidity::RechtswidrigWirksam {
            contest_days: 30,
            sgb_x44_retro_years: 0,
            vertrauensschutz_45: false,
        }
    } else {
        InstitutionalValidity::Valid
    };
    let timely_double_bind_active = ins_trig
        && matches!(regime, InsoRegime::InsO15b)
        && inp.timely_15a_filing
        && !inp.insolvency_refused_fault
        && sgb4_due_passed
        && !inp.sgb4_paid_on_time
        && sv_withheld > 0
        && !sv_15b8_shielded;

    InsoDoctrineOutput {
        bghz163_zone: zone,
        sgb4_due_ymd,
        sgb4_due_passed,
        regime,
        organ_active_at_fact,
        stgb266a_ctd_sanction_cents,
        stgb266a_criminal_exposed,
        tax_15b8_shielded,
        sv_15b8_shielded,
        ao34_69_tax_liability_cents,
        hamm_cents,
        karlsruhe_cents,
        sv_15b4_liability_cents,
        ao191_validity,
        timely_double_bind_active,
    }
}

// ============================================================================
// Component (c): 4-Word § 15b Abs. 8 S. 1 InsO Patch Verifier
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct Patch15b8Input {
    pub timely_15a_filing: bool,
    pub insolvency_refused_fault: bool,
    pub insolvency_triggered: bool,
    pub sv_withheld_cents: i128,
    pub pay_sv: bool,
    pub tax_withheld_cents: i128,
    pub pay_tax: bool,
    pub general_outflows_cents: i128,
    pub pay_general: bool,
    pub self_disclosure_266a6_s1: bool,
    pub grace_payment_266a6_s2: bool,
    pub include_social_security_in_15b8: bool,
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct Patch15b8Output {
    pub tax_shielded: bool,
    pub sv_shielded: bool,
    pub tax_liability_15b_cents: i128,
    pub sv_liability_15b_cents: i128,
    pub general_liability_15b_cents: i128,
    pub total_civil_liability_cents: i128,
    pub criminal_266a_exposed: bool,
    pub timely_double_bind_active: bool,
    pub safe_timely_exit_exists: bool,
}

#[inline(always)]
pub const fn eval_inso_15b8_with_patch(inp: &Patch15b8Input) -> Patch15b8Output {
    let tax_shielded = inp.timely_15a_filing && !inp.insolvency_refused_fault;
    let sv_shielded = inp.timely_15a_filing
        && !inp.insolvency_refused_fault
        && inp.include_social_security_in_15b8;
    let sv = max0_i128(inp.sv_withheld_cents);
    let tx = max0_i128(inp.tax_withheld_cents);
    let gen = max0_i128(inp.general_outflows_cents);
    let tax_liability_15b_cents = if !inp.insolvency_triggered || !inp.pay_tax || tax_shielded {
        0
    } else {
        tx
    };
    let sv_liability_15b_cents = if !inp.insolvency_triggered || !inp.pay_sv || sv_shielded {
        0
    } else {
        sv
    };
    let general_liability_15b_cents = if !inp.insolvency_triggered || !inp.pay_general {
        0
    } else {
        gen
    };
    let total_civil_liability_cents =
        tax_liability_15b_cents + sv_liability_15b_cents + general_liability_15b_cents;
    let criminal_266a_exposed = sv > 0
        && !inp.pay_sv
        && !inp.self_disclosure_266a6_s1
        && !inp.grace_payment_266a6_s2;
    let timely_double_bind_active = inp.insolvency_triggered
        && inp.timely_15a_filing
        && !inp.insolvency_refused_fault
        && sv > 0
        && !sv_shielded;
    let safe_timely_exit_exists = !inp.insolvency_triggered
        || sv <= 0
        || sv_shielded
        || inp.self_disclosure_266a6_s1
        || inp.grace_payment_266a6_s2;

    Patch15b8Output {
        tax_shielded,
        sv_shielded,
        tax_liability_15b_cents,
        sv_liability_15b_cents,
        general_liability_15b_cents,
        total_civil_liability_cents,
        criminal_266a_exposed,
        timely_double_bind_active,
        safe_timely_exit_exists,
    }
}

// ============================================================================
// Component (d): Corporate Validity & BGHZ 18, 205 (§ 47(4) GmbHG × UmwG)
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct CorporateValidityBghz18Input {
    pub violates_bgb_181: bool,
    pub violates_hgb_49_2_prokura_real_estate: bool,
    pub exceeds_gmbhg_37_2_internal_cap: bool,
    pub ratified_ex_post: bool,
    pub is_umwg_merger: bool,
    pub is_self_deal_or_discharge: bool,
    pub total_yes: u64,
    pub total_shares: u64,
    pub conflicted_yes: u64,
    pub conflicted_shares: u64,
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct CorporateValidityBghz18Output {
    pub raw_validity: InstitutionalValidity,
    pub effective_validity: InstitutionalValidity,
    pub currently_binding: bool,
    pub ratifiable_ex_tunc: bool,
    pub eff_yes: u64,
    pub eff_denom: u64,
    pub majority_over_50: bool,
    pub supermajority_75: bool,
}

#[inline(always)]
pub const fn validity_code(v: InstitutionalValidity) -> u8 {
    match v {
        InstitutionalValidity::Valid => 0,
        InstitutionalValidity::RechtswidrigWirksam { .. } => 1,
        InstitutionalValidity::SchwebendUnwirksam { .. } => 2,
        InstitutionalValidity::Nichtig => 3,
    }
}

#[inline(always)]
pub const fn validity_str(v: InstitutionalValidity) -> &'static str {
    match v {
        InstitutionalValidity::Valid => "VALID",
        InstitutionalValidity::RechtswidrigWirksam { .. } => "RECHTSWIDRIG_WIRKSAM",
        InstitutionalValidity::SchwebendUnwirksam { .. } => "SCHWEBEND_UNWIRKSAM",
        InstitutionalValidity::Nichtig => "NICHTIG",
    }
}

#[inline(always)]
pub const fn eval_corporate_validity_bghz18(
    inp: &CorporateValidityBghz18Input,
) -> CorporateValidityBghz18Output {
    let raw_validity = if inp.violates_bgb_181 || inp.violates_hgb_49_2_prokura_real_estate {
        InstitutionalValidity::SchwebendUnwirksam {
            ratifiable_ex_tunc: true,
        }
    } else if inp.exceeds_gmbhg_37_2_internal_cap {
        InstitutionalValidity::RechtswidrigWirksam {
            contest_days: 0,
            sgb_x44_retro_years: 0,
            vertrauensschutz_45: false,
        }
    } else {
        InstitutionalValidity::Valid
    };
    let effective_validity = raw_validity.ratify(inp.ratified_ex_post);
    let ratifiable_ex_tunc = match raw_validity {
        InstitutionalValidity::SchwebendUnwirksam { ratifiable_ex_tunc } => ratifiable_ex_tunc,
        _ => false,
    };
    let eff_yes = if inp.is_umwg_merger {
        inp.total_yes
    } else if inp.is_self_deal_or_discharge {
        let sub = if inp.conflicted_yes < inp.total_yes {
            inp.conflicted_yes
        } else {
            inp.total_yes
        };
        inp.total_yes - sub
    } else {
        inp.total_yes
    };
    let eff_denom = if inp.is_umwg_merger {
        inp.total_shares
    } else if inp.is_self_deal_or_discharge {
        let sub = if inp.conflicted_shares < inp.total_shares {
            inp.conflicted_shares
        } else {
            inp.total_shares
        };
        inp.total_shares - sub
    } else {
        inp.total_shares
    };
    let majority_over_50 = eff_denom > 0 && (eff_yes as u128) * 2 > (eff_denom as u128);
    let supermajority_75 = eff_denom > 0 && (eff_yes as u128) * 4 >= (eff_denom as u128) * 3;

    CorporateValidityBghz18Output {
        raw_validity,
        effective_validity,
        currently_binding: effective_validity.is_currently_binding(),
        ratifiable_ex_tunc,
        eff_yes,
        eff_denom,
        majority_over_50,
        supermajority_75,
    }
}

// ============================================================================
// Component (e): ErbStG § 13c vs § 28a Elective Trade-Off
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(u8)]
pub enum ErbStgElection {
    Elect13cRegel = 0,
    Elect13cOption = 1,
    Elect28aErlass = 2,
}

impl ErbStgElection {
    #[inline(always)]
    pub const fn code(self) -> u8 {
        self as u8
    }

    #[inline(always)]
    pub const fn as_str(self) -> &'static str {
        match self {
            Self::Elect13cRegel => "ELECT_13C_REGEL",
            Self::Elect13cOption => "ELECT_13C_OPTION",
            Self::Elect28aErlass => "ELECT_28A_ERLASS",
        }
    }
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct ErbStg13c28aInput {
    pub favored_business_cents: i128,
    pub non_favored_inherited_cents: i128,
    pub existing_private_wealth_cents: i128,
    pub steuerklasse: i128,
    pub personal_exemption_cents: i128,
    pub option_20_eligible: bool,
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct ErbStg13c28aOutput {
    pub unmitigated_tax_cents: i128,
    pub regel_13c_tax_cents: i128,
    pub option_13c_tax_cents: i128,
    pub erlass_28a_payable_cents: i128,
    pub erlass_28a_remitted_cents: i128,
    pub max_private_wealth_for_28a_domination_cents: i128,
    pub optimal_election: ErbStgElection,
    pub optimal_tax_cents: i128,
}

#[inline(always)]
const fn erbstg_tarif_bracket_28a(net: i128, stkl: i128) -> (i128, i128, i128, bool) {
    let (r0, r1, r2, r3, r4, r5, r6) = if stkl <= 1 {
        (7, 11, 15, 19, 23, 27, 30)
    } else if stkl == 2 {
        (15, 20, 25, 30, 35, 40, 43)
    } else {
        (30, 30, 30, 30, 50, 50, 50)
    };
    if net <= 7_500_000 {
        (r0, 0, 0, false)
    } else if net <= 30_000_000 {
        (r1, 7_500_000, r0, true)
    } else if net <= 60_000_000 {
        (r2, 30_000_000, r1, true)
    } else if net <= 600_000_000 {
        (r3, 60_000_000, r2, true)
    } else if net <= 1_300_000_000 {
        (r4, 600_000_000, r3, true)
    } else if net <= 2_600_000_000 {
        (r5, 1_300_000_000, r4, true)
    } else {
        (r6, 2_600_000_000, r5, true)
    }
}

#[inline(always)]
pub const fn erbstg_tarif_tax_exact(net: i128, stkl: i128) -> i128 {
    if net <= 0 {
        return 0;
    }
    let (rate, b_prev, r_prev, has_prev) = erbstg_tarif_bracket_28a(net, stkl);
    let t_raw = nonneg_div_i128(net * rate, 100);
    if !has_prev {
        t_raw
    } else {
        let t_prev = nonneg_div_i128(b_prev * r_prev, 100);
        let cap_pct = if rate <= 30 { 50 } else { 75 };
        let t_capped = t_prev + nonneg_div_i128((net - b_prev) * cap_pct, 100);
        min_i128(t_raw, t_capped)
    }
}

#[inline(always)]
pub const fn erbstg_floor_100_euro(cents: i128) -> i128 {
    if cents <= 0 {
        0
    } else {
        nonneg_div_i128(cents, 10_000) * 10_000
    }
}

#[inline(always)]
const fn compute_13c_tax(
    fav: i128,
    non_fav: i128,
    exemption: i128,
    stkl: i128,
    is_option: bool,
) -> i128 {
    if fav <= 0 {
        return erbstg_tarif_tax_exact(erbstg_floor_100_euro(max0_i128(non_fav - exemption)), stkl);
    }
    let base_rate_bps: i128 = if is_option { 10_000 } else { 8_500 };
    let (exempt_abs1, abzug) = if fav <= 2_600_000_000 {
        let ex1 = nonneg_div_i128(fav * base_rate_bps, 10_000);
        let after1 = fav - ex1;
        let abz = if after1 <= 15_000_000 {
            after1
        } else {
            max0_i128(15_000_000 - nonneg_div_i128((after1 - 15_000_000) * 50, 100))
        };
        (ex1, abz)
    } else {
        let steps = nonneg_div_i128(fav - 2_600_000_000, 75_000_000);
        let v_bps = if is_option && fav >= 9_000_000_000 {
            0
        } else {
            max0_i128(base_rate_bps - steps * 100)
        };
        (nonneg_div_i128(fav * v_bps, 10_000), 0)
    };
    let taxable_fav = max0_i128(fav - exempt_abs1 - abzug);
    let taxable_net = erbstg_floor_100_euro(max0_i128(taxable_fav + non_fav - exemption));
    erbstg_tarif_tax_exact(taxable_net, stkl)
}

#[inline(always)]
pub const fn eval_erbstg_13c_vs_28a(inp: &ErbStg13c28aInput) -> ErbStg13c28aOutput {
    let fav = max0_i128(inp.favored_business_cents);
    let non_fav = max0_i128(inp.non_favored_inherited_cents);
    let priv_w = max0_i128(inp.existing_private_wealth_cents);
    let stkl = max_i128(1, min_i128(3, inp.steuerklasse));
    let exemption = max0_i128(inp.personal_exemption_cents);

    let unmitigated_tax_cents =
        erbstg_tarif_tax_exact(erbstg_floor_100_euro(max0_i128(fav + non_fav - exemption)), stkl);
    let regel_13c_tax_cents = compute_13c_tax(fav, non_fav, exemption, stkl, false);
    let option_13c_tax_cents = if inp.option_20_eligible {
        compute_13c_tax(fav, non_fav, exemption, stkl, true)
    } else {
        unmitigated_tax_cents
    };

    let eligible_28a = fav > 2_600_000_000;
    let avail_50 = nonneg_div_i128(non_fav + priv_w, 2);
    let erlass_28a_payable_cents = if eligible_28a {
        min_i128(unmitigated_tax_cents, avail_50)
    } else {
        unmitigated_tax_cents
    };
    let erlass_28a_remitted_cents = max0_i128(unmitigated_tax_cents - erlass_28a_payable_cents);
    let best_13c = min_i128(regel_13c_tax_cents, option_13c_tax_cents);
    let max_private_wealth_for_28a_domination_cents = if eligible_28a {
        max0_i128(2 * best_13c - non_fav)
    } else {
        0
    };

    let total_gross = fav + non_fav;
    let loss_regel = LexLoss {
        crim: 0,
        pers: regel_13c_tax_cents,
        neg_net_value: regel_13c_tax_cents - total_gross,
        proc: 0,
    };
    let loss_option = LexLoss {
        crim: 0,
        pers: option_13c_tax_cents,
        neg_net_value: option_13c_tax_cents - total_gross,
        proc: if inp.option_20_eligible { 1 } else { 99 },
    };
    let loss_28a = LexLoss {
        crim: 0,
        pers: erlass_28a_payable_cents,
        neg_net_value: erlass_28a_payable_cents - total_gross,
        proc: if eligible_28a { 2 } else { 99 },
    };

    let (optimal_election, optimal_tax_cents) = if eligible_28a
        && lex_dominates(loss_28a, loss_regel)
        && lex_dominates(loss_28a, loss_option)
    {
        (ErbStgElection::Elect28aErlass, erlass_28a_payable_cents)
    } else if inp.option_20_eligible && lex_dominates(loss_option, loss_regel) {
        (ErbStgElection::Elect13cOption, option_13c_tax_cents)
    } else {
        (ErbStgElection::Elect13cRegel, regel_13c_tax_cents)
    };

    ErbStg13c28aOutput {
        unmitigated_tax_cents,
        regel_13c_tax_cents,
        option_13c_tax_cents,
        erlass_28a_payable_cents,
        erlass_28a_remitted_cents,
        max_private_wealth_for_28a_domination_cents,
        optimal_election,
        optimal_tax_cents,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_bghz163_three_zones() {
        assert_eq!(
            eval_bghz163_zone(1500, 14, 1400, 1600),
            Bghz163Zone::Zone1Zahlungsstockung
        );
        assert_eq!(
            eval_bghz163_zone(950, 30, 0, 0),
            Bghz163Zone::Zone1Zahlungsstockung
        );
        assert_eq!(
            eval_bghz163_zone(1050, 30, 850, 1250),
            Bghz163Zone::Zone2ContestedAktiva2Envelope
        );
        assert_eq!(
            eval_bghz163_zone(1300, 30, 1100, 1500),
            Bghz163Zone::Zone3Zahlungsunfaehig17
        );
    }

    #[test]
    fn test_inso_doctrine_2026_ctd_hamm_karlsruhe_cutoffs_and_ao191() {
        let mut base = InsoDoctrineInput {
            gap_bps: 1300,
            duration_days: 30,
            aktiva2_lower_bps: 1100,
            aktiva2_upper_bps: 1500,
            fact_year: 2026,
            fact_month: 5,
            fact_day: 28,
            holiday_mask: 0,
            t_fact: 20_260_528,
            t_bgbl: 20_210_101,
            t_eval: 20_260_615,
            t_organ_exit: 20_260_630,
            timely_15a_filing: true,
            insolvency_refused_fault: false,
            sgb4_paid_on_time: false,
            self_disclosure_266a6_s1: false,
            grace_payment_266a6_s2: false,
            employee_sv_withheld_cents: 4_500_000,
            sv_paid_after_trigger: true,
            tax_withheld_cents: 8_000_000,
            tax_paid_after_trigger: false,
            gross_outflows_cents: 12_000_000,
            estate_inflows_cents: 5_000_000,
            include_social_security_in_15b8: false,
            ao_basis_swapped_71: true,
            criminal_sanction_cents: 1_000_000,
        };
        let out = eval_inso_doctrine_2026(&base);
        assert_eq!(out.bghz163_zone, Bghz163Zone::Zone3Zahlungsunfaehig17);
        assert_eq!(out.sgb4_due_ymd, 20_260_527);
        assert!(out.sgb4_due_passed);
        assert_eq!(out.regime, InsoRegime::InsO15b);
        assert!(out.organ_active_at_fact);
        assert!(out.stgb266a_criminal_exposed);
        assert!(out.tax_15b8_shielded);
        assert!(!out.sv_15b8_shielded);
        assert_eq!(out.ao34_69_tax_liability_cents, 0);
        assert_eq!(out.hamm_cents, 7_000_000);
        assert_eq!(out.karlsruhe_cents, 12_000_000);
        assert_eq!(out.sv_15b4_liability_cents, 4_500_000);
        assert_eq!(
            out.ao191_validity,
            InstitutionalValidity::RechtswidrigWirksam {
                contest_days: 30,
                sgb_x44_retro_years: 0,
                vertrauensschutz_45: false
            }
        );
        assert!(out.timely_double_bind_active);

        // § 266a(6) CTD extinguishes criminal sanction even when § 23(1) SGB IV overdue
        base.self_disclosure_266a6_s1 = true;
        let out_sd = eval_inso_doctrine_2026(&base);
        assert_eq!(out_sd.stgb266a_ctd_sanction_cents, 0);
        assert!(!out_sd.stgb266a_criminal_exposed);

        // BGH II ZR 63/25 pre-2021 cutoff -> GmbHG64aF + BFH organ exit cutoff -> 0 AO tax
        base.t_fact = 20_201_231;
        base.t_organ_exit = 20_201_130;
        let out_pre = eval_inso_doctrine_2026(&base);
        assert_eq!(out_pre.regime, InsoRegime::GmbHG64aF);
        assert!(!out_pre.organ_active_at_fact);
        assert_eq!(out_pre.ao34_69_tax_liability_cents, 0);
    }

    #[test]
    fn test_patch_15b8_eliminates_timely_double_bind_zero_regression() {
        let mut p = Patch15b8Input {
            timely_15a_filing: true,
            insolvency_refused_fault: false,
            insolvency_triggered: true,
            sv_withheld_cents: 4_500_000,
            pay_sv: true,
            tax_withheld_cents: 8_000_000,
            pay_tax: true,
            general_outflows_cents: 2_000_000,
            pay_general: true,
            self_disclosure_266a6_s1: false,
            grace_payment_266a6_s2: false,
            include_social_security_in_15b8: false,
        };
        let unpatched = eval_inso_15b8_with_patch(&p);
        assert!(unpatched.timely_double_bind_active);
        assert_eq!(unpatched.sv_liability_15b_cents, 4_500_000);
        assert_eq!(unpatched.general_liability_15b_cents, 2_000_000);

        p.include_social_security_in_15b8 = true;
        let patched = eval_inso_15b8_with_patch(&p);
        assert!(!patched.timely_double_bind_active);
        assert!(patched.safe_timely_exit_exists);
        assert_eq!(patched.sv_liability_15b_cents, 0);
        assert_eq!(patched.general_liability_15b_cents, 2_000_000);

        // Late filing -> zero regression (identical unpatched vs patched)
        p.timely_15a_filing = false;
        let late_patched = eval_inso_15b8_with_patch(&p);
        p.include_social_security_in_15b8 = false;
        let late_unpatched = eval_inso_15b8_with_patch(&p);
        assert_eq!(late_patched, late_unpatched);
    }

    #[test]
    fn test_corporate_validity_and_bghz18_205() {
        let mut inp = CorporateValidityBghz18Input {
            violates_bgb_181: true,
            violates_hgb_49_2_prokura_real_estate: false,
            exceeds_gmbhg_37_2_internal_cap: false,
            ratified_ex_post: false,
            is_umwg_merger: true,
            is_self_deal_or_discharge: true,
            total_yes: 8_000,
            total_shares: 10_000,
            conflicted_yes: 6_000,
            conflicted_shares: 6_000,
        };
        let unratified = eval_corporate_validity_bghz18(&inp);
        assert_eq!(
            unratified.raw_validity,
            InstitutionalValidity::SchwebendUnwirksam {
                ratifiable_ex_tunc: true
            }
        );
        assert!(!unratified.currently_binding);
        // BGHZ 18, 205: UmwG merger keeps conflicted votes
        assert_eq!(unratified.eff_yes, 8_000);
        assert_eq!(unratified.eff_denom, 10_000);
        assert!(unratified.majority_over_50);
        assert!(unratified.supermajority_75);

        // Ratified ex post -> Valid; non-merger § 47(4) subtracts conflicted votes
        inp.ratified_ex_post = true;
        inp.is_umwg_merger = false;
        let non_umwg = eval_corporate_validity_bghz18(&inp);
        assert_eq!(non_umwg.effective_validity, InstitutionalValidity::Valid);
        assert_eq!(non_umwg.eff_yes, 2_000);
        assert_eq!(non_umwg.eff_denom, 4_000);
        assert!(!non_umwg.majority_over_50);

        // § 37(2) GmbHG -> RechtswidrigWirksam (externally binding)
        inp.violates_bgb_181 = false;
        inp.exceeds_gmbhg_37_2_internal_cap = true;
        let ultra = eval_corporate_validity_bghz18(&inp);
        assert_eq!(
            ultra.raw_validity,
            InstitutionalValidity::RechtswidrigWirksam {
                contest_days: 0,
                sgb_x44_retro_years: 0,
                vertrauensschutz_45: false
            }
        );
        assert!(ultra.currently_binding);
    }

    #[test]
    fn test_erbstg_90m_cliff_and_28a_domination() {
        let pre = eval_erbstg_13c_vs_28a(&ErbStg13c28aInput {
            favored_business_cents: 8_999_999_900,
            non_favored_inherited_cents: 0,
            existing_private_wealth_cents: 0,
            steuerklasse: 1,
            personal_exemption_cents: 40_000_000,
            option_20_eligible: true,
        });
        let at_90m = eval_erbstg_13c_vs_28a(&ErbStg13c28aInput {
            favored_business_cents: 9_000_000_000,
            non_favored_inherited_cents: 0,
            existing_private_wealth_cents: 0,
            steuerklasse: 1,
            personal_exemption_cents: 40_000_000,
            option_20_eligible: true,
        });
        assert_eq!(pre.option_13c_tax_cents, 2_282_997_000);
        assert_eq!(at_90m.option_13c_tax_cents, 2_688_000_000);
        assert_eq!(at_90m.option_13c_tax_cents - pre.option_13c_tax_cents, 405_003_000);

        let at_100m = eval_erbstg_13c_vs_28a(&ErbStg13c28aInput {
            favored_business_cents: 10_000_000_000,
            non_favored_inherited_cents: 0,
            existing_private_wealth_cents: 0,
            steuerklasse: 1,
            personal_exemption_cents: 40_000_000,
            option_20_eligible: true,
        });
        assert_eq!(at_100m.optimal_election, ErbStgElection::Elect28aErlass);
        assert_eq!(at_100m.erlass_28a_payable_cents, 0);
        assert_eq!(at_100m.regel_13c_tax_cents, 2_988_000_000);
        assert_eq!(
            at_100m.max_private_wealth_for_28a_domination_cents,
            5_976_000_000
        );
    }
}
