// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use crate::domain::{checked_i128_to_i64, sat_i128_to_i64, DomainError};
use crate::tax_transfer::{
    estg_32a_1_2026, estg_32a_5_splitting_2026, sgb2_11b_freibetrag_cents, try_estg_32a_1_2026,
    try_estg_32a_5_splitting_2026, try_wogg_19_21_cents, try_wogg_eligible_rent_cents,
    validate_household_input_2026, wogg_19_21_cents, wogg_eligible_rent_cents, HouseholdInput2026,
    BKGG_6A_ABS1A_TOLERANCE_CENTS, BKGG_6A_GATE_COUPLE_CENTS, BKGG_6A_GATE_SINGLE_CENTS,
    ESTG_66_KINDERGELD_CENTS, ESTG_9A_WERBUNGSKOSTEN_ANNUAL_CENTS,
    ESTG_9A_WERBUNGSKOSTEN_MONTHLY_CENTS, SGB2_20_CHILD_0_5_CENTS, SGB2_20_CHILD_14_17_CENTS,
    SGB2_20_CHILD_6_13_CENTS, SGB2_20_RBS1_SINGLE_CENTS, SGB2_20_RBS2_PARTNER_CENTS,
};

pub const ESTG_24B_BASE_CENTS: i64 = 426_000;
pub const ESTG_24B_EXTRA_CHILD_CENTS: i64 = 24_000;
pub const SOLZG_3_SINGLE_THRESHOLD_CENTS: i64 = 2_035_000;
pub const SOLZG_3_SPLITTING_THRESHOLD_CENTS: i64 = 4_070_000;
pub const SOLZG_4_FULL_PERMILLE: i64 = 55;
pub const SOLZG_4_MILDERUNG_PERMILLE: i64 = 119;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct CliffMap2026Input {
    pub household: HouseholdInput2026,
    pub single_parent_24b: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct CliffMap2026Output {
    pub entlastung_24b_annual_cents: i64,
    pub zve_eur: i64,
    pub annual_est_eur: i64,
    pub monthly_est_cents: i64,
    pub solz_threshold_cents: i64,
    pub annual_solz_cents: i64,
    pub monthly_solz_cents: i64,
    pub solz_in_milderungszone: bool,
    pub monthly_social_sec_cents: i64,
    pub kindergeld_cents: i64,
    pub sgb2_freibetrag_cents: i64,
    pub sgb2_countable_cents: i64,
    pub wogg_eligible_rent_cents: i64,
    pub wogg_countable_cents: i64,
    pub wogg_low_cents: i64,
    pub wogg_high_cents: i64,
    pub wogg_cents: i64,
    pub kiz_cents: i64,
    pub sgb2_cents: i64,
    pub net_disposable_cents: i64,
    pub kiz_eligible: bool,
    pub kiz_low_cents: i64,
    pub kiz_high_cents: i64,
    pub sgb2_low_cents: i64,
    pub sgb2_high_cents: i64,
    pub net_low_cents: i64,
    pub net_high_cents: i64,
    pub kiz_eligible_low: bool,
    pub kiz_eligible_high: bool,
}

#[inline]
const fn max_i64(a: i64, b: i64) -> i64 {
    if a > b {
        a
    } else {
        b
    }
}

#[inline]
const fn min_i64(a: i64, b: i64) -> i64 {
    if a < b {
        a
    } else {
        b
    }
}

#[inline]
const fn clamp_i64(v: i64, lo: i64, hi: i64) -> i64 {
    min_i64(max_i64(v, lo), hi)
}

#[inline]
const fn max_i128(a: i128, b: i128) -> i128 {
    if a > b {
        a
    } else {
        b
    }
}

#[inline]
const fn min_i128(a: i128, b: i128) -> i128 {
    if a < b {
        a
    } else {
        b
    }
}

#[inline]
const fn nonneg_div(val: i128, divisor: i128) -> i128 {
    if val <= 0 {
        0
    } else {
        val / divisor
    }
}

/// Validate `CliffMap2026Input` against safe domain bounds.
#[inline]
pub const fn validate_cliffmap_input_2026(input: &CliffMap2026Input) -> Result<(), DomainError> {
    validate_household_input_2026(&input.household)
}

/// Checked EStG § 24b Entlastungsbetrag für Alleinerziehende in Euro-Cents (annual).
#[inline]
pub const fn try_estg_24b_annual_cents(
    adults: i64,
    children_count: i64,
    single_parent_24b: bool,
) -> Result<i64, DomainError> {
    let ad = if adults <= 1 { 1 } else { 2 };
    let ch = max_i64(0, children_count);
    if single_parent_24b && ad == 1 && ch >= 1 {
        let Some(extra_children) = ch.checked_sub(1) else {
            return Err(DomainError::ArithmeticOverflow {
                context: "cliffmap_2026.estg_24b.extra_children",
            });
        };
        let Some(extra_cents) = extra_children.checked_mul(ESTG_24B_EXTRA_CHILD_CENTS) else {
            return Err(DomainError::ArithmeticOverflow {
                context: "cliffmap_2026.estg_24b.extra_cents",
            });
        };
        match ESTG_24B_BASE_CENTS.checked_add(extra_cents) {
            Some(total) => Ok(total),
            None => Err(DomainError::ArithmeticOverflow {
                context: "cliffmap_2026.estg_24b.total",
            }),
        }
    } else {
        Ok(0)
    }
}

/// EStG § 24b Entlastungsbetrag für Alleinerziehende in Euro-Cents (annual).
#[inline]
pub const fn estg_24b_annual_cents(adults: i64, children_count: i64, single_parent_24b: bool) -> i64 {
    let ad = if adults <= 1 { 1 } else { 2 };
    let ch = max_i64(0, children_count);
    if single_parent_24b && ad == 1 && ch >= 1 {
        ESTG_24B_BASE_CENTS.saturating_add(ch.saturating_sub(1).saturating_mul(ESTG_24B_EXTRA_CHILD_CENTS))
    } else {
        0
    }
}

/// Checked SolzG 1995 §§ 3-4 VZ 2026 in exact Euro-Cents (with § 4 S. 3 integer cent truncation).
#[inline]
pub const fn try_solzg_3_4_2026(
    annual_est_eur: i64,
    splitting: bool,
) -> Result<(i64, i64, bool), DomainError> {
    let est_cents = max_i64(0, annual_est_eur) as i128 * 100;
    let threshold = if splitting {
        SOLZG_3_SPLITTING_THRESHOLD_CENTS as i128
    } else {
        SOLZG_3_SINGLE_THRESHOLD_CENTS as i128
    };
    if est_cents <= threshold {
        Ok((threshold as i64, 0, false))
    } else {
        let full_solz = nonneg_div(est_cents * (SOLZG_4_FULL_PERMILLE as i128), 1_000);
        let milderung_solz = nonneg_div(
            (est_cents - threshold) * (SOLZG_4_MILDERUNG_PERMILLE as i128),
            1_000,
        );
        let annual_solz = min_i128(full_solz, milderung_solz);
        let in_milderung = milderung_solz < full_solz;
        match checked_i128_to_i64(annual_solz, "cliffmap_2026.solzg_3_4_2026") {
            Ok(solz) => Ok((threshold as i64, solz, in_milderung)),
            Err(e) => Err(e),
        }
    }
}

/// SolzG 1995 §§ 3-4 VZ 2026 in exact Euro-Cents (with § 4 S. 3 integer cent truncation).
#[inline]
pub const fn solzg_3_4_2026(annual_est_eur: i64, splitting: bool) -> (i64, i64, bool) {
    let est_cents = max_i64(0, annual_est_eur) as i128 * 100;
    let threshold = if splitting {
        SOLZG_3_SPLITTING_THRESHOLD_CENTS as i128
    } else {
        SOLZG_3_SINGLE_THRESHOLD_CENTS as i128
    };
    if est_cents <= threshold {
        (threshold as i64, 0, false)
    } else {
        let full_solz = nonneg_div(est_cents * (SOLZG_4_FULL_PERMILLE as i128), 1_000);
        let milderung_solz = nonneg_div(
            (est_cents - threshold) * (SOLZG_4_MILDERUNG_PERMILLE as i128),
            1_000,
        );
        let annual_solz = min_i128(full_solz, milderung_solz);
        let in_milderung = milderung_solz < full_solz;
        (threshold as i64, sat_i128_to_i64(annual_solz), in_milderung)
    }
}

#[inline]
#[allow(clippy::too_many_arguments)]
const fn eval_cliffmap_regime_checked(
    w_eff: i64,
    gross: i64,
    m_est: i64,
    m_solz: i64,
    soc: i64,
    kg: i64,
    fb: i64,
    sgb2_cnt: i64,
    t_need: i64,
    ch: i64,
    gate: bool,
    raw_kiz: i64,
) -> Result<(i64, i64, i64, i64, bool), DomainError> {
    let resources_i128 = (sgb2_cnt as i128) + (kg as i128) + (w_eff as i128) + (raw_kiz as i128);
    let sf_i128 = (t_need as i128) - resources_i128;
    let kiz_elig = gate
        && (sf_i128 <= 0 || (sf_i128 <= (BKGG_6A_ABS1A_TOLERANCE_CENTS as i128) && fb >= 10_000));
    let use_wk = (ch > 0 && kiz_elig)
        || (ch == 0 && (sgb2_cnt as i128) + (w_eff as i128) >= (t_need as i128));
    let (wogg, kiz, sgb2) = if use_wk {
        (w_eff, if ch > 0 { raw_kiz } else { 0 }, 0)
    } else {
        let sgb2_i128 = max_i128(0, (t_need as i128) - (sgb2_cnt as i128) - (kg as i128));
        let sgb2 = match checked_i128_to_i64(sgb2_i128, "cliffmap_2026.eval_regime.sgb2") {
            Ok(v) => v,
            Err(e) => return Err(e),
        };
        (0, 0, sgb2)
    };
    let net_i128 = (gross as i128) - (m_est as i128) - (m_solz as i128) - (soc as i128)
        + (kg as i128)
        + (sgb2 as i128)
        + (wogg as i128)
        + (kiz as i128);
    let net = match checked_i128_to_i64(net_i128, "cliffmap_2026.eval_regime.net") {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    Ok((wogg, kiz, sgb2, net, kiz_elig))
}

#[inline]
#[allow(clippy::too_many_arguments)]
const fn eval_cliffmap_regime(
    w_eff: i64,
    gross: i64,
    m_est: i64,
    m_solz: i64,
    soc: i64,
    kg: i64,
    fb: i64,
    sgb2_cnt: i64,
    t_need: i64,
    ch: i64,
    gate: bool,
    raw_kiz: i64,
) -> (i64, i64, i64, i64, bool) {
    let resources_i128 = (sgb2_cnt as i128) + (kg as i128) + (w_eff as i128) + (raw_kiz as i128);
    let sf_i128 = (t_need as i128) - resources_i128;
    let kiz_elig = gate
        && (sf_i128 <= 0 || (sf_i128 <= (BKGG_6A_ABS1A_TOLERANCE_CENTS as i128) && fb >= 10_000));
    let use_wk = (ch > 0 && kiz_elig)
        || (ch == 0 && (sgb2_cnt as i128) + (w_eff as i128) >= (t_need as i128));
    let (wogg, kiz, sgb2) = if use_wk {
        (w_eff, if ch > 0 { raw_kiz } else { 0 }, 0)
    } else {
        (
            0,
            0,
            sat_i128_to_i64(max_i128(
                0,
                (t_need as i128) - (sgb2_cnt as i128) - (kg as i128),
            )),
        )
    };
    let net = sat_i128_to_i64(
        (gross as i128) - (m_est as i128) - (m_solz as i128) - (soc as i128)
            + (kg as i128)
            + (sgb2 as i128)
            + (wogg as i128)
            + (kiz as i128),
    );
    (wogg, kiz, sgb2, net, kiz_elig)
}

/// Validated, overflow-checked VZ 2026 CliffMap-DE evaluator.
pub const fn try_eval_cliffmap_2026(
    input: CliffMap2026Input,
) -> Result<CliffMap2026Output, DomainError> {
    if let Err(e) = validate_cliffmap_input_2026(&input) {
        return Err(e);
    }
    let h = input.household;
    let gross = max_i64(0, h.monthly_gross_cents);
    let ad: i64 = if h.adults <= 1 { 1 } else { 2 };
    let c05 = max_i64(0, h.children_0_5);
    let c613 = max_i64(0, h.children_6_13);
    let c1417 = max_i64(0, h.children_14_17);
    let Some(ch_01) = c05.checked_add(c613) else {
        return Err(DomainError::ArithmeticOverflow {
            context: "cliffmap_2026.children_sum",
        });
    };
    let Some(ch) = ch_01.checked_add(c1417) else {
        return Err(DomainError::ArithmeticOverflow {
            context: "cliffmap_2026.children_sum",
        });
    };
    let Some(hh) = ad.checked_add(ch) else {
        return Err(DomainError::ArithmeticOverflow {
            context: "cliffmap_2026.household_size",
        });
    };

    let entlastung_24b_annual_cents =
        match try_estg_24b_annual_cents(ad, ch, input.single_parent_24b) {
            Ok(v) => v,
            Err(e) => return Err(e),
        };

    let soc_bps = max_i64(0, h.social_sec_bps);
    let soc = match checked_i128_to_i64(
        nonneg_div((gross as i128) * (soc_bps as i128), 10_000),
        "cliffmap_2026.soc",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    let zve_eur = match checked_i128_to_i64(
        nonneg_div(
            (gross as i128) * 12
                - (soc as i128) * 12
                - (ESTG_9A_WERBUNGSKOSTEN_ANNUAL_CENTS as i128)
                - (entlastung_24b_annual_cents as i128),
            100,
        ),
        "cliffmap_2026.zve_eur",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    let ann_est_eur = if ad >= 2 {
        match try_estg_32a_5_splitting_2026(zve_eur) {
            Ok(v) => v,
            Err(e) => return Err(e),
        }
    } else {
        match try_estg_32a_1_2026(zve_eur) {
            Ok(v) => v,
            Err(e) => return Err(e),
        }
    };
    let m_est = match checked_i128_to_i64(
        nonneg_div((ann_est_eur as i128) * 100, 12),
        "cliffmap_2026.monthly_est_cents",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    let (solz_threshold_cents, annual_solz_cents, solz_in_milderungszone) =
        match try_solzg_3_4_2026(ann_est_eur, ad >= 2) {
            Ok(v) => v,
            Err(e) => return Err(e),
        };
    let m_solz = match checked_i128_to_i64(
        nonneg_div(annual_solz_cents as i128, 12),
        "cliffmap_2026.monthly_solz_cents",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    let Some(kg) = ch.checked_mul(ESTG_66_KINDERGELD_CENTS) else {
        return Err(DomainError::ArithmeticOverflow {
            context: "cliffmap_2026.kindergeld_cents",
        });
    };
    let fb = sgb2_11b_freibetrag_cents(gross, ch > 0);
    let sgb2_cnt = match checked_i128_to_i64(
        max_i128(
            0,
            (gross as i128) - (m_est as i128) - (m_solz as i128) - (soc as i128) - (fb as i128),
        ),
        "cliffmap_2026.sgb2_countable_cents",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    let cold = max_i64(0, h.actual_cold_rent_cents);
    let heat = max_i64(0, h.heating_cents);
    let share_bps = clamp_i64(h.parent_housing_share_bps, 0, 10_000);
    let adult_rbs = if ad == 1 {
        SGB2_20_RBS1_SINGLE_CENTS
    } else {
        2 * SGB2_20_RBS2_PARTNER_CENTS
    };

    let housing_sum = (cold as i128) + (heat as i128);
    let p_need = match checked_i128_to_i64(
        (adult_rbs as i128) + nonneg_div(housing_sum * (share_bps as i128), 10_000),
        "cliffmap_2026.p_need",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let t_need = match checked_i128_to_i64(
        (adult_rbs as i128)
            + (c05 as i128) * (SGB2_20_CHILD_0_5_CENTS as i128)
            + (c613 as i128) * (SGB2_20_CHILD_6_13_CENTS as i128)
            + (c1417 as i128) * (SGB2_20_CHILD_14_17_CENTS as i128)
            + housing_sum,
        "cliffmap_2026.t_need",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    let wogg_elig_rent = match try_wogg_eligible_rent_cents(hh, h.mietenstufe, cold) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let pct_deduct = (if ann_est_eur > 0 { 10 } else { 0 })
        + (if h.pays_kv { 10 } else { 0 })
        + (if h.pays_rv { 10 } else { 0 });
    let wogg_cnt = match checked_i128_to_i64(
        nonneg_div(
            max_i128(
                0,
                (gross as i128) - (ESTG_9A_WERBUNGSKOSTEN_MONTHLY_CENTS as i128),
            ) * ((100 - pct_deduct) as i128),
            100,
        ),
        "cliffmap_2026.wogg_countable_cents",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    let w_raw = match try_wogg_19_21_cents(hh, wogg_elig_rent, wogg_cnt) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let pen = h.wogg_21_3_abuse_penumbra;
    let w_low_raw = if pen == 0 { w_raw } else { 0 };
    let w_high_raw = if pen == 2 { 0 } else { w_raw };

    let gate_threshold = if ad == 1 {
        BKGG_6A_GATE_SINGLE_CENTS
    } else {
        BKGG_6A_GATE_COUPLE_CENTS
    };
    let gate = (gross >= gate_threshold) && (ch > 0);
    let kiz_max = max_i64(0, h.kiz_max_per_child_cents);
    let kiz_taper = match checked_i128_to_i64(
        nonneg_div(max_i128(0, (sgb2_cnt as i128) - (p_need as i128)) * 45, 100),
        "cliffmap_2026.kiz_taper",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let raw_kiz = match checked_i128_to_i64(
        max_i128(0, (ch as i128) * (kiz_max as i128) - (kiz_taper as i128)),
        "cliffmap_2026.raw_kiz",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    let (w_lo, kiz_lo, sgb2_lo, net_lo, ke_lo) = match eval_cliffmap_regime_checked(
        w_low_raw, gross, m_est, m_solz, soc, kg, fb, sgb2_cnt, t_need, ch, gate, raw_kiz,
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let (w_hi, kiz_hi, sgb2_hi, net_hi, ke_hi) = match eval_cliffmap_regime_checked(
        w_high_raw, gross, m_est, m_solz, soc, kg, fb, sgb2_cnt, t_need, ch, gate, raw_kiz,
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    Ok(CliffMap2026Output {
        entlastung_24b_annual_cents,
        zve_eur,
        annual_est_eur: ann_est_eur,
        monthly_est_cents: m_est,
        solz_threshold_cents,
        annual_solz_cents,
        monthly_solz_cents: m_solz,
        solz_in_milderungszone,
        monthly_social_sec_cents: soc,
        kindergeld_cents: kg,
        sgb2_freibetrag_cents: fb,
        sgb2_countable_cents: sgb2_cnt,
        wogg_eligible_rent_cents: wogg_elig_rent,
        wogg_countable_cents: wogg_cnt,
        wogg_low_cents: min_i64(w_lo, w_hi),
        wogg_high_cents: max_i64(w_lo, w_hi),
        wogg_cents: w_hi,
        kiz_cents: kiz_hi,
        sgb2_cents: sgb2_hi,
        net_disposable_cents: net_hi,
        kiz_eligible: ke_hi,
        kiz_low_cents: min_i64(kiz_lo, kiz_hi),
        kiz_high_cents: max_i64(kiz_lo, kiz_hi),
        sgb2_low_cents: min_i64(sgb2_lo, sgb2_hi),
        sgb2_high_cents: max_i64(sgb2_lo, sgb2_hi),
        net_low_cents: min_i64(net_lo, net_hi),
        net_high_cents: max_i64(net_lo, net_hi),
        kiz_eligible_low: ke_lo && ke_hi,
        kiz_eligible_high: ke_lo || ke_hi,
    })
}

/// Evaluate composed VZ 2026 CliffMap-DE: EStG §§ 24b/32a/66 + SolzG §§ 3-4 + SGB II + WoGG + BKGG § 6a.
pub const fn eval_cliffmap_2026(input: CliffMap2026Input) -> CliffMap2026Output {
    let h = input.household;
    let gross = max_i64(0, h.monthly_gross_cents);
    let ad: i64 = if h.adults <= 1 { 1 } else { 2 };
    let c05 = max_i64(0, h.children_0_5);
    let c613 = max_i64(0, h.children_6_13);
    let c1417 = max_i64(0, h.children_14_17);
    let ch = c05.saturating_add(c613).saturating_add(c1417);
    let hh = ad.saturating_add(ch);

    let entlastung_24b_annual_cents = estg_24b_annual_cents(ad, ch, input.single_parent_24b);

    let soc_bps = max_i64(0, h.social_sec_bps);
    let soc = sat_i128_to_i64(nonneg_div((gross as i128) * (soc_bps as i128), 10_000));

    let zve_eur = sat_i128_to_i64(nonneg_div(
        (gross as i128) * 12
            - (soc as i128) * 12
            - (ESTG_9A_WERBUNGSKOSTEN_ANNUAL_CENTS as i128)
            - (entlastung_24b_annual_cents as i128),
        100,
    ));

    let ann_est_eur = if ad >= 2 {
        estg_32a_5_splitting_2026(zve_eur)
    } else {
        estg_32a_1_2026(zve_eur)
    };
    let m_est = sat_i128_to_i64(nonneg_div((ann_est_eur as i128) * 100, 12));

    let (solz_threshold_cents, annual_solz_cents, solz_in_milderungszone) =
        solzg_3_4_2026(ann_est_eur, ad >= 2);
    let m_solz = sat_i128_to_i64(nonneg_div(annual_solz_cents as i128, 12));

    let kg = ch.saturating_mul(ESTG_66_KINDERGELD_CENTS);
    let fb = sgb2_11b_freibetrag_cents(gross, ch > 0);
    let sgb2_cnt = sat_i128_to_i64(max_i128(
        0,
        (gross as i128) - (m_est as i128) - (m_solz as i128) - (soc as i128) - (fb as i128),
    ));

    let cold = max_i64(0, h.actual_cold_rent_cents);
    let heat = max_i64(0, h.heating_cents);
    let share_bps = clamp_i64(h.parent_housing_share_bps, 0, 10_000);
    let adult_rbs = if ad == 1 {
        SGB2_20_RBS1_SINGLE_CENTS
    } else {
        2 * SGB2_20_RBS2_PARTNER_CENTS
    };

    let housing_sum = (cold as i128) + (heat as i128);
    let p_need = sat_i128_to_i64(
        (adult_rbs as i128) + nonneg_div(housing_sum * (share_bps as i128), 10_000),
    );
    let t_need = sat_i128_to_i64(
        (adult_rbs as i128)
            + (c05 as i128) * (SGB2_20_CHILD_0_5_CENTS as i128)
            + (c613 as i128) * (SGB2_20_CHILD_6_13_CENTS as i128)
            + (c1417 as i128) * (SGB2_20_CHILD_14_17_CENTS as i128)
            + housing_sum,
    );

    let wogg_elig_rent = wogg_eligible_rent_cents(hh, h.mietenstufe, cold);
    let pct_deduct = (if ann_est_eur > 0 { 10 } else { 0 })
        + (if h.pays_kv { 10 } else { 0 })
        + (if h.pays_rv { 10 } else { 0 });
    let wogg_cnt = sat_i128_to_i64(nonneg_div(
        max_i128(
            0,
            (gross as i128) - (ESTG_9A_WERBUNGSKOSTEN_MONTHLY_CENTS as i128),
        ) * ((100 - pct_deduct) as i128),
        100,
    ));

    let w_raw = wogg_19_21_cents(hh, wogg_elig_rent, wogg_cnt);
    let pen = h.wogg_21_3_abuse_penumbra;
    let w_low_raw = if pen == 0 { w_raw } else { 0 };
    let w_high_raw = if pen == 2 { 0 } else { w_raw };

    let gate_threshold = if ad == 1 {
        BKGG_6A_GATE_SINGLE_CENTS
    } else {
        BKGG_6A_GATE_COUPLE_CENTS
    };
    let gate = (gross >= gate_threshold) && (ch > 0);
    let kiz_max = max_i64(0, h.kiz_max_per_child_cents);
    let kiz_taper = sat_i128_to_i64(nonneg_div(
        max_i128(0, (sgb2_cnt as i128) - (p_need as i128)) * 45,
        100,
    ));
    let raw_kiz = sat_i128_to_i64(max_i128(
        0,
        (ch as i128) * (kiz_max as i128) - (kiz_taper as i128),
    ));

    let (w_lo, kiz_lo, sgb2_lo, net_lo, ke_lo) = eval_cliffmap_regime(
        w_low_raw, gross, m_est, m_solz, soc, kg, fb, sgb2_cnt, t_need, ch, gate, raw_kiz,
    );
    let (w_hi, kiz_hi, sgb2_hi, net_hi, ke_hi) = eval_cliffmap_regime(
        w_high_raw, gross, m_est, m_solz, soc, kg, fb, sgb2_cnt, t_need, ch, gate, raw_kiz,
    );

    CliffMap2026Output {
        entlastung_24b_annual_cents,
        zve_eur,
        annual_est_eur: ann_est_eur,
        monthly_est_cents: m_est,
        solz_threshold_cents,
        annual_solz_cents,
        monthly_solz_cents: m_solz,
        solz_in_milderungszone,
        monthly_social_sec_cents: soc,
        kindergeld_cents: kg,
        sgb2_freibetrag_cents: fb,
        sgb2_countable_cents: sgb2_cnt,
        wogg_eligible_rent_cents: wogg_elig_rent,
        wogg_countable_cents: wogg_cnt,
        wogg_low_cents: min_i64(w_lo, w_hi),
        wogg_high_cents: max_i64(w_lo, w_hi),
        wogg_cents: w_hi,
        kiz_cents: kiz_hi,
        sgb2_cents: sgb2_hi,
        net_disposable_cents: net_hi,
        kiz_eligible: ke_hi,
        kiz_low_cents: min_i64(kiz_lo, kiz_hi),
        kiz_high_cents: max_i64(kiz_lo, kiz_hi),
        sgb2_low_cents: min_i64(sgb2_lo, sgb2_hi),
        sgb2_high_cents: max_i64(sgb2_lo, sgb2_hi),
        net_low_cents: min_i64(net_lo, net_hi),
        net_high_cents: max_i64(net_lo, net_hi),
        kiz_eligible_low: ke_lo && ke_hi,
        kiz_eligible_high: ke_lo || ke_hi,
    }
}

#[cfg(test)]
mod tests {
    extern crate std;
    use super::*;
    use crate::tax_transfer::evaluate_household_2026;

    #[test]
    fn test_b2_22_23_24_cliffmap_solz_and_24b() {
        let base_single = HouseholdInput2026 {
            monthly_gross_cents: 798_700,
            adults: 1,
            children_0_5: 0,
            children_6_13: 0,
            children_14_17: 0,
            mietenstufe: 4,
            actual_cold_rent_cents: 70_000,
            heating_cents: 10_000,
            social_sec_bps: 2_050,
            kiz_max_per_child_cents: 29_700,
            parent_housing_share_bps: 7_700,
            pays_kv: true,
            pays_rv: true,
            wogg_21_3_abuse_penumbra: 0,
        };

        // B2-22: SolZ threshold exact boundary (€20,350 ESt -> €0 SolZ)
        let b22 = eval_cliffmap_2026(CliffMap2026Input {
            household: base_single,
            single_parent_24b: false,
        });
        assert_eq!(b22.zve_eur, 74_966);
        assert_eq!(b22.annual_est_eur, 20_350);
        assert_eq!(b22.solz_threshold_cents, 2_035_000);
        assert_eq!(b22.annual_solz_cents, 0);
        assert!(!b22.solz_in_milderungszone);
        assert_eq!(b22.net_disposable_cents, 465_384);

        // Bit-identity with Banger #1 evaluate_household_2026 when no § 24b and SolZ == 0
        let b1_eq = evaluate_household_2026(base_single);
        assert_eq!(b22.zve_eur, b1_eq.zve_eur);
        assert_eq!(b22.annual_est_eur, b1_eq.annual_est_eur);
        assert_eq!(b22.net_disposable_cents, b1_eq.net_disposable_cents);

        // B2-23: Milderungszone + § 4 S. 3 cent truncation (€20,353 -> 35 cents)
        let b23 = eval_cliffmap_2026(CliffMap2026Input {
            household: HouseholdInput2026 {
                monthly_gross_cents: 798_800,
                ..base_single
            },
            single_parent_24b: false,
        });
        assert_eq!(b23.zve_eur, 74_975);
        assert_eq!(b23.annual_est_eur, 20_353);
        assert_eq!(b23.annual_solz_cents, 35);
        assert_eq!(b23.monthly_solz_cents, 2);
        assert!(b23.solz_in_milderungszone);
        assert_eq!(b23.sgb2_countable_cents, 430_636);
        assert_eq!(b23.net_disposable_cents, 465_436);

        // B2-24: EStG § 24b eliminates ESt, shifting WoGG § 16 10% deduction cliff
        let b24 = eval_cliffmap_2026(CliffMap2026Input {
            household: HouseholdInput2026 {
                monthly_gross_cents: 142_500,
                adults: 1,
                children_0_5: 0,
                children_6_13: 1,
                children_14_17: 0,
                mietenstufe: 4,
                actual_cold_rent_cents: 70_000,
                heating_cents: 10_000,
                social_sec_bps: 2_050,
                kiz_max_per_child_cents: 29_700,
                parent_housing_share_bps: 7_700,
                pays_kv: true,
                pays_rv: true,
                wogg_21_3_abuse_penumbra: 0,
            },
            single_parent_24b: true,
        });
        assert_eq!(b24.entlastung_24b_annual_cents, 426_000);
        assert_eq!(b24.zve_eur, 8_104);
        assert_eq!(b24.annual_est_eur, 0);
        assert_eq!(b24.wogg_countable_cents, 105_800);
        assert_eq!(b24.wogg_cents, 48_700);
        assert_eq!(b24.kiz_cents, 29_700);
        assert_eq!(b24.net_disposable_cents, 217_588);
    }

    #[test]
    fn test_cliffmap_and_erbstg_latency_under_50us() {
        let inp = CliffMap2026Input {
            household: HouseholdInput2026 {
                monthly_gross_cents: 200_800,
                adults: 1,
                children_0_5: 0,
                children_6_13: 2,
                children_14_17: 0,
                mietenstufe: 4,
                actual_cold_rent_cents: 85_000,
                heating_cents: 12_000,
                social_sec_bps: 2_050,
                kiz_max_per_child_cents: 29_700,
                parent_housing_share_bps: 7_700,
                pays_kv: true,
                pays_rv: true,
                wogg_21_3_abuse_penumbra: 1,
            },
            single_parent_24b: true,
        };
        let t0 = std::time::Instant::now();
        let mut acc: i64 = 0;
        for i in 0..10_000 {
            let mut cur = inp;
            cur.household.monthly_gross_cents += i;
            let out = eval_cliffmap_2026(std::hint::black_box(cur));
            acc = acc.wrapping_add(out.net_disposable_cents);
        }
        let elapsed_ns = t0.elapsed().as_nanos();
        std::hint::black_box(acc);
        // Average per-call latency must be well under 50 us (50,000 ns) even in debug mode
        assert!(
            elapsed_ns / 10_000 < 50_000,
            "cliffmap avg latency {} ns >= 50000 ns",
            elapsed_ns / 10_000
        );

        let erb_in = crate::erbstg_2026::ErbStGInput {
            gemeiner_wert_cents: 2_000_000_000,
            vw_1_to_4_non_young_cents: 120_000_000,
            junges_vw_cents: 50_000_000,
            finanzmittel_non_young_cents: 1_800_000_000,
            junge_fm_cents: 30_000_000,
            altersvorsorge_cents: 40_000_000,
            altersvorsorge_schulden_cents: 40_000_000,
            schulden_cents: 1_400_000_000,
            schulden_3y_avg_cents: 0,
            ninety_pct_mode: 1,
            hauptzweck_kleene: 1,
            optionsverschonung: true,
            vorweg_pct_bps: 3_000,
            vorweg_practice_kleene: 1,
            use_28a_erlass: false,
            steuerklasse: 2,
            personal_exemption_kind: 4,
            non_business_net_cents: 640_000_000,
            acquirer_existing_non_beg_cents: 0,
            prior_10y_beg_cents: 100_000_000,
            prior_10y_total_cents: 500_000_000,
            prior_10y_actual_tax_cents: 50_000_000,
            reform_scenario: 0,
        };
        let t1 = std::time::Instant::now();
        let mut acc2: i64 = 0;
        for i in 0..10_000 {
            let mut cur = erb_in;
            cur.gemeiner_wert_cents += i * 100;
            let out = crate::erbstg_2026::eval_erbstg_2026(std::hint::black_box(cur));
            acc2 = acc2.wrapping_add(out.final_tax_cents);
        }
        let elapsed_ns_erb = t1.elapsed().as_nanos();
        std::hint::black_box(acc2);
        assert!(
            elapsed_ns_erb / 10_000 < 50_000,
            "erbstg avg latency {} ns >= 50000 ns",
            elapsed_ns_erb / 10_000
        );
    }
}
