// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

pub const ESTG_32A_GRUNDFREIBETRAG_EUR: i64 = 12_348;
pub const ESTG_32A_Z2_MAX_EUR: i64 = 17_799;
pub const ESTG_32A_Z3_MAX_EUR: i64 = 69_878;
pub const ESTG_32A_Z4_MAX_EUR: i64 = 277_825;
pub const ESTG_9A_WERBUNGSKOSTEN_ANNUAL_CENTS: i64 = 123_000;
pub const ESTG_9A_WERBUNGSKOSTEN_MONTHLY_CENTS: i64 = 10_250;
pub const ESTG_66_KINDERGELD_CENTS: i64 = 25_900;

pub const SGB2_20_RBS1_SINGLE_CENTS: i64 = 56_300;
pub const SGB2_20_RBS2_PARTNER_CENTS: i64 = 50_600;
pub const SGB2_20_CHILD_0_5_CENTS: i64 = 35_700;
pub const SGB2_20_CHILD_6_13_CENTS: i64 = 39_000;
pub const SGB2_20_CHILD_14_17_CENTS: i64 = 47_100;

pub const WOGG_21_MIN_CENTS: i64 = 1_000;
pub const BKGG_6A_GATE_SINGLE_CENTS: i64 = 60_000;
pub const BKGG_6A_GATE_COUPLE_CENTS: i64 = 90_000;
pub const BKGG_6A_ABS1A_TOLERANCE_CENTS: i64 = 10_000;

const ANLAGE_1_EUR: [[i64; 7]; 5] = [
    [361, 408, 456, 511, 562, 615, 677],
    [437, 493, 551, 619, 680, 745, 820],
    [521, 587, 657, 737, 809, 887, 975],
    [608, 686, 766, 858, 946, 1035, 1139],
    [694, 782, 875, 982, 1080, 1183, 1302],
];
const ANLAGE_1_EXTRA_EUR: [i64; 7] = [82, 94, 106, 119, 129, 149, 163];

const HEIZ_12_6_CENTS: [i64; 6] = [0, 11_040, 14_260, 17_020, 19_780, 22_540];
const HEIZ_EXTRA_CENTS: i64 = 2_760;

const KLIMA_12_7_CENTS: [i64; 6] = [0, 1_920, 2_480, 2_960, 3_440, 3_920];
const KLIMA_EXTRA_CENTS: i64 = 480;

const ANLAGE_2_SCALED_1E10: [[i128; 3]; 13] = [
    [0, 0, 0],
    [400_000_000, 4_797_000, 408_000],
    [300_000_000, 3_571_000, 304_000],
    [200_000_000, 2_917_000, 245_000],
    [100_000_000, 2_163_000, 176_000],
    [0, 1_907_000, 172_000],
    [-100_000_000, 1_722_000, 166_000],
    [-200_000_000, 1_592_000, 165_000],
    [-300_000_000, 1_583_000, 165_000],
    [-400_000_000, 1_376_000, 166_000],
    [-600_000_000, 1_249_000, 166_000],
    [-900_000_000, 1_141_000, 196_000],
    [-1_200_000_000, 1_107_000, 221_000],
];

const ANLAGE_3_M_MIN_EUR: [i64; 13] = [0, 54, 67, 79, 92, 103, 103, 115, 128, 140, 152, 187, 298];
const ANLAGE_3_Y_MIN_EUR: [i64; 13] = [
    0, 396, 679, 906, 1132, 1358, 1585, 1811, 2037, 2264, 2490, 2717, 2943,
];

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct HouseholdInput2026 {
    pub monthly_gross_cents: i64,
    pub adults: i64,
    pub children_0_5: i64,
    pub children_6_13: i64,
    pub children_14_17: i64,
    pub mietenstufe: i64,
    pub actual_cold_rent_cents: i64,
    pub heating_cents: i64,
    pub social_sec_bps: i64,
    pub kiz_max_per_child_cents: i64,
    pub parent_housing_share_bps: i64,
    pub pays_kv: bool,
    pub pays_rv: bool,
    pub wogg_21_3_abuse_penumbra: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct HouseholdOutput2026 {
    pub zve_eur: i64,
    pub annual_est_eur: i64,
    pub monthly_est_cents: i64,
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

/// EStG § 32a Abs. 1 VZ 2026 (5-zone progressive tariff, zero floats, floored to full EUR).
#[inline]
pub const fn estg_32a_1_2026(zve_eur: i64) -> i64 {
    let x = max_i64(0, zve_eur) as i128;
    if x <= ESTG_32A_GRUNDFREIBETRAG_EUR as i128 {
        0
    } else if x <= ESTG_32A_Z2_MAX_EUR as i128 {
        let dy = x - (ESTG_32A_GRUNDFREIBETRAG_EUR as i128);
        let num = (91_451 * dy + 1_400_000_000) * dy;
        nonneg_div(num, 10_000_000_000) as i64
    } else if x <= ESTG_32A_Z3_MAX_EUR as i128 {
        let dz = x - (ESTG_32A_Z2_MAX_EUR as i128);
        let num = (17_310 * dz + 2_397_000_000) * dz + 10_348_700_000_000;
        nonneg_div(num, 10_000_000_000) as i64
    } else if x <= ESTG_32A_Z4_MAX_EUR as i128 {
        nonneg_div(42 * x - 1_113_563, 100) as i64
    } else {
        nonneg_div(45 * x - 1_947_038, 100) as i64
    }
}

/// EStG § 32a Abs. 5 Splitting-Verfahren VZ 2026.
#[inline]
pub const fn estg_32a_5_splitting_2026(zve_eur: i64) -> i64 {
    let half = nonneg_div(max_i64(0, zve_eur) as i128, 2) as i64;
    2 * estg_32a_1_2026(half)
}

/// SGB II § 11b Abs. 2-3 Erwerbstätigenfreibetrag in cents.
#[inline]
pub const fn sgb2_11b_freibetrag_cents(monthly_gross_cents: i64, has_child: bool) -> i64 {
    let gross = max_i64(0, monthly_gross_cents) as i128;
    if gross == 0 {
        return 0;
    }
    let grund = min_i128(gross, 10_000);
    let b1 = max_i128(0, min_i128(gross, 52_000) - 10_000);
    let b2 = max_i128(0, min_i128(gross, 100_000) - 52_000);
    let cap = if has_child { 150_000 } else { 120_000 };
    let b3 = max_i128(0, min_i128(gross, cap) - 100_000);
    let fb = grund + nonneg_div(b1 * 20, 100) + nonneg_div(b2 * 30, 100) + nonneg_div(b3 * 10, 100);
    fb as i64
}

#[inline]
const fn wogg_anlage1_eur(hh_size: i64, mietenstufe: i64) -> i64 {
    let hh = max_i64(1, hh_size);
    let ms_idx = (clamp_i64(mietenstufe, 1, 7) - 1) as usize;
    if hh <= 5 {
        ANLAGE_1_EUR[(hh - 1) as usize][ms_idx]
    } else {
        ANLAGE_1_EUR[4][ms_idx] + (hh - 5) * ANLAGE_1_EXTRA_EUR[ms_idx]
    }
}

#[inline]
const fn wogg_klima_cents(hh_size: i64) -> i64 {
    let hh = max_i64(1, hh_size);
    if hh <= 5 {
        KLIMA_12_7_CENTS[hh as usize]
    } else {
        KLIMA_12_7_CENTS[5] + (hh - 5) * KLIMA_EXTRA_CENTS
    }
}

#[inline]
const fn wogg_heiz_cents(hh_size: i64) -> i64 {
    let hh = max_i64(1, hh_size);
    if hh <= 5 {
        HEIZ_12_6_CENTS[hh as usize]
    } else {
        HEIZ_12_6_CENTS[5] + (hh - 5) * HEIZ_EXTRA_CENTS
    }
}

/// WoGG §§ 12, 12 Abs. 6 & 7, Anlage 1: eligible rent in cents.
#[inline]
pub const fn wogg_eligible_rent_cents(
    hh_size: i64,
    mietenstufe: i64,
    actual_cold_rent_cents: i64,
) -> i64 {
    let hh = max_i64(1, hh_size);
    let cold = max_i64(0, actual_cold_rent_cents);
    let cap = wogg_anlage1_eur(hh, mietenstufe) * 100 + wogg_klima_cents(hh);
    min_i64(cold, cap) + wogg_heiz_cents(hh)
}

/// WoGG §§ 19, 21 & Anlagen 2-3: exact-cent Wohngeld in cents using 1e10-scaled integers.
#[inline]
pub const fn wogg_19_21_cents(
    hh_size: i64,
    eligible_rent_cents: i64,
    wogg_countable_cents: i64,
) -> i64 {
    let hh = max_i64(1, hh_size);
    let hh_t = min_i64(12, hh) as usize;
    let m_min = ANLAGE_3_M_MIN_EUR[hh_t] as i128;
    let y_min = ANLAGE_3_Y_MIN_EUR[hh_t] as i128;

    let m_c = max_i128(max_i64(0, eligible_rent_cents) as i128, m_min * 100);
    let y_c = max_i128(max_i64(0, wogg_countable_cents) as i128, y_min * 100);

    let coeffs = ANLAGE_2_SCALED_1E10[hh_t];
    let a_s = coeffs[0];
    let b_c = coeffs[1] / 100;
    let c_c = coeffs[2] / 100;

    let z1 = a_s + b_c * m_c + c_c * y_c;
    let z2 = (z1 * y_c) / 100;
    let z3 = m_c * 100_000_000 - z2;
    if z3 <= 0 {
        return 0;
    }

    let z4 = nonneg_div(115 * z3, 100);
    let extra_65 = if hh > 12 { (hh - 12) as i128 * 65 } else { 0 };
    let rounded_eur = nonneg_div(z4 + 5_000_000_000, 10_000_000_000) + extra_65;
    let w_eur = min_i128(rounded_eur, nonneg_div(m_c, 100));
    if w_eur < 10 {
        0
    } else {
        (w_eur * 100) as i64
    }
}

#[inline]
#[allow(clippy::too_many_arguments)]
const fn eval_regime(
    w_eff: i64,
    gross: i64,
    m_est: i64,
    soc: i64,
    kg: i64,
    fb: i64,
    sgb2_cnt: i64,
    t_need: i64,
    ch: i64,
    gate: bool,
    raw_kiz: i64,
) -> (i64, i64, i64, i64, bool) {
    let sf = t_need - (sgb2_cnt + kg + w_eff + raw_kiz);
    let kiz_elig = gate && (sf <= 0 || (sf <= BKGG_6A_ABS1A_TOLERANCE_CENTS && fb >= 10_000));
    let use_wk = (ch > 0 && kiz_elig) || (ch == 0 && sgb2_cnt + w_eff >= t_need);
    let (wogg, kiz, sgb2) = if use_wk {
        (w_eff, if ch > 0 { raw_kiz } else { 0 }, 0)
    } else {
        (0, 0, max_i64(0, t_need - sgb2_cnt - kg))
    };
    let net = gross - m_est - soc + kg + sgb2 + wogg + kiz;
    (wogg, kiz, sgb2, net, kiz_elig)
}

#[inline]
pub const fn evaluate_household_2026(input: HouseholdInput2026) -> HouseholdOutput2026 {
    let gross = max_i64(0, input.monthly_gross_cents);
    let ad = if input.adults <= 1 { 1 } else { 2 };
    let c05 = max_i64(0, input.children_0_5);
    let c613 = max_i64(0, input.children_6_13);
    let c1417 = max_i64(0, input.children_14_17);
    let ch = c05 + c613 + c1417;
    let hh = ad + ch;

    let soc_bps = max_i64(0, input.social_sec_bps);
    let soc = nonneg_div((gross as i128) * (soc_bps as i128), 10_000) as i64;

    let zve_eur = nonneg_div(
        (gross as i128) * 12 - (soc as i128) * 12 - (ESTG_9A_WERBUNGSKOSTEN_ANNUAL_CENTS as i128),
        100,
    ) as i64;

    let ann_est_eur = if ad >= 2 {
        estg_32a_5_splitting_2026(zve_eur)
    } else {
        estg_32a_1_2026(zve_eur)
    };
    let m_est = nonneg_div((ann_est_eur as i128) * 100, 12) as i64;

    let kg = ch * ESTG_66_KINDERGELD_CENTS;
    let fb = sgb2_11b_freibetrag_cents(gross, ch > 0);
    let sgb2_cnt = max_i64(0, gross - m_est - soc - fb);

    let cold = max_i64(0, input.actual_cold_rent_cents);
    let heat = max_i64(0, input.heating_cents);
    let share_bps = clamp_i64(input.parent_housing_share_bps, 0, 10_000);
    let adult_rbs = if ad == 1 {
        SGB2_20_RBS1_SINGLE_CENTS
    } else {
        2 * SGB2_20_RBS2_PARTNER_CENTS
    };

    let p_need = adult_rbs
        + nonneg_div(((cold + heat) as i128) * (share_bps as i128), 10_000) as i64;
    let t_need = adult_rbs
        + c05 * SGB2_20_CHILD_0_5_CENTS
        + c613 * SGB2_20_CHILD_6_13_CENTS
        + c1417 * SGB2_20_CHILD_14_17_CENTS
        + cold
        + heat;

    let wogg_elig_rent = wogg_eligible_rent_cents(hh, input.mietenstufe, cold);
    let pct_deduct = (if ann_est_eur > 0 { 10 } else { 0 })
        + (if input.pays_kv { 10 } else { 0 })
        + (if input.pays_rv { 10 } else { 0 });
    let wogg_cnt = nonneg_div(
        (max_i64(0, gross - ESTG_9A_WERBUNGSKOSTEN_MONTHLY_CENTS) as i128)
            * ((100 - pct_deduct) as i128),
        100,
    ) as i64;

    let w_raw = wogg_19_21_cents(hh, wogg_elig_rent, wogg_cnt);
    let pen = input.wogg_21_3_abuse_penumbra;
    let w_low_raw = if pen == 0 { w_raw } else { 0 };
    let w_high_raw = if pen == 2 { 0 } else { w_raw };

    let gate_threshold = if ad == 1 {
        BKGG_6A_GATE_SINGLE_CENTS
    } else {
        BKGG_6A_GATE_COUPLE_CENTS
    };
    let gate = (gross >= gate_threshold) && (ch > 0);
    let kiz_max = max_i64(0, input.kiz_max_per_child_cents);
    let kiz_taper = nonneg_div((max_i64(0, sgb2_cnt - p_need) as i128) * 45, 100) as i64;
    let raw_kiz = max_i64(0, ch * kiz_max - kiz_taper);

    let (w_lo, kiz_lo, sgb2_lo, net_lo, ke_lo) = eval_regime(
        w_low_raw, gross, m_est, soc, kg, fb, sgb2_cnt, t_need, ch, gate, raw_kiz,
    );
    let (w_hi, kiz_hi, sgb2_hi, net_hi, ke_hi) = eval_regime(
        w_high_raw, gross, m_est, soc, kg, fb, sgb2_cnt, t_need, ch, gate, raw_kiz,
    );

    HouseholdOutput2026 {
        zve_eur,
        annual_est_eur: ann_est_eur,
        monthly_est_cents: m_est,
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
    use super::*;

    #[test]
    fn test_estg_32a_2026_all_5_zones_and_splitting() {
        // Zone 1: <= 12348
        assert_eq!(estg_32a_1_2026(-100), 0);
        assert_eq!(estg_32a_1_2026(0), 0);
        assert_eq!(estg_32a_1_2026(12_348), 0);

        // Zone 2: 12349 ..= 17799
        assert_eq!(estg_32a_1_2026(12_349), 0);
        assert_eq!(estg_32a_1_2026(12_354), 0);
        assert_eq!(estg_32a_1_2026(12_364), 2);
        assert_eq!(estg_32a_1_2026(17_799), 1_034);

        // Zone 3: 17800 ..= 69878
        assert_eq!(estg_32a_1_2026(17_800), 1_035);
        assert_eq!(estg_32a_1_2026(20_759), 1_759);
        assert_eq!(estg_32a_1_2026(69_878), 18_213);

        // Zone 4: 69879 ..= 277825
        assert_eq!(estg_32a_1_2026(69_879), 18_213);
        assert_eq!(estg_32a_1_2026(277_825), 105_550);

        // Zone 5: >= 277826
        assert_eq!(estg_32a_1_2026(277_826), 105_551);

        // Splitting on 358_770 EUR (half = 179_385 -> Zone 4 -> 64_206 * 2 = 128_412)
        assert_eq!(estg_32a_5_splitting_2026(358_770), 128_412);
        assert_eq!(estg_32a_5_splitting_2026(24_718), 2);
    }

    #[test]
    fn test_sgb2_11b_freibetrag() {
        assert_eq!(sgb2_11b_freibetrag_cents(0, false), 0);
        assert_eq!(sgb2_11b_freibetrag_cents(10_000, false), 10_000);
        assert_eq!(sgb2_11b_freibetrag_cents(52_000, false), 18_400);
        assert_eq!(sgb2_11b_freibetrag_cents(59_900, true), 20_770);
        assert_eq!(sgb2_11b_freibetrag_cents(120_000, false), 34_800);
        assert_eq!(sgb2_11b_freibetrag_cents(150_000, false), 34_800);
        assert_eq!(sgb2_11b_freibetrag_cents(150_000, true), 37_800);
        assert_eq!(sgb2_11b_freibetrag_cents(200_000, true), 37_800);
    }

    #[test]
    fn test_wogg_10_decimal_rounding_and_hh_over_12() {
        // B1-11 (CRIT-01): single 2304 EUR gross -> exactly 1000 cents (10 EUR)
        assert_eq!(wogg_19_21_cents(1, 64_060, 154_105), 1_000);
        // B1-12 (CRIT-01): single 2305 EUR gross -> < 10 EUR -> 0 cents
        assert_eq!(wogg_19_21_cents(1, 64_060, 154_175), 0);

        // Large household (> 12 persons) adds (hh - 12)*65 EUR subject to cap M_eur
        // Also exercises negative z1 truncation toward zero (CRIT-01)
        let elig_13 = wogg_eligible_rent_cents(13, 4, 250_000);
        assert!(elig_13 > 0);
        let w13 = wogg_19_21_cents(13, elig_13, 100_000);
        assert!(w13 >= 1_000);
    }

    #[test]
    fn test_bkgg_6a_cliff_and_penumbra() {
        let base_couple_1ch = HouseholdInput2026 {
            monthly_gross_cents: 200_700,
            adults: 2,
            children_0_5: 0,
            children_6_13: 1,
            children_14_17: 0,
            mietenstufe: 4,
            actual_cold_rent_cents: 85_000,
            heating_cents: 12_000,
            social_sec_bps: 2_050,
            kiz_max_per_child_cents: 29_700,
            parent_housing_share_bps: 7_700,
            pays_kv: true,
            pays_rv: true,
            wogg_21_3_abuse_penumbra: 0,
        };
        let pre = evaluate_household_2026(base_couple_1ch);
        assert!(!pre.kiz_eligible);
        assert_eq!(pre.sgb2_cents, 89_543);
        assert_eq!(pre.net_disposable_cents, 275_000);

        let post = evaluate_household_2026(HouseholdInput2026 {
            monthly_gross_cents: 200_800,
            ..base_couple_1ch
        });
        assert!(post.kiz_eligible);
        assert_eq!(post.sgb2_cents, 0);
        assert_eq!(post.wogg_cents, 49_800);
        assert_eq!(post.kiz_cents, 29_700);
        assert_eq!(post.net_disposable_cents, 265_036);
        // -99.64 EUR net drop on +1.00 EUR gross (CRIT-01 exact-cent)
        assert_eq!(post.net_disposable_cents - pre.net_disposable_cents, -9_964);

        // Penumbra modes 0, 1, 2 (childless single at 2304 EUR, B1-20)
        let p_base = HouseholdInput2026 {
            monthly_gross_cents: 230_400,
            adults: 1,
            children_0_5: 0,
            children_6_13: 0,
            children_14_17: 0,
            mietenstufe: 4,
            actual_cold_rent_cents: 60_000,
            heating_cents: 10_000,
            social_sec_bps: 2_050,
            kiz_max_per_child_cents: 29_700,
            parent_housing_share_bps: 7_700,
            pays_kv: true,
            pays_rv: true,
            wogg_21_3_abuse_penumbra: 1,
        };
        let out_pen1 = evaluate_household_2026(p_base);
        assert_eq!(out_pen1.wogg_low_cents, 0);
        assert_eq!(out_pen1.wogg_high_cents, 1_000);
        assert_eq!(out_pen1.wogg_cents, 1_000);
        assert_eq!(out_pen1.net_low_cents, 168_527);
        assert_eq!(out_pen1.net_high_cents, 169_527);

        let out_pen2 = evaluate_household_2026(HouseholdInput2026 {
            wogg_21_3_abuse_penumbra: 2,
            ..p_base
        });
        assert_eq!(out_pen2.wogg_low_cents, 0);
        assert_eq!(out_pen2.wogg_high_cents, 0);
        assert_eq!(out_pen2.wogg_cents, 0);

        // CRIT-05: Full Tier-2 Kleene interval on ch > 0 (B1-24: couple+1ch at 2008 EUR, pen=1)
        let ch_pen1 = evaluate_household_2026(HouseholdInput2026 {
            monthly_gross_cents: 200_800,
            wogg_21_3_abuse_penumbra: 1,
            ..base_couple_1ch
        });
        assert_eq!(ch_pen1.wogg_low_cents, 0);
        assert_eq!(ch_pen1.wogg_high_cents, 49_800);
        assert_eq!(ch_pen1.wogg_cents, 49_800);
        assert_eq!(ch_pen1.kiz_cents, 29_700);
        assert_eq!(ch_pen1.sgb2_cents, 0);
        assert_eq!(ch_pen1.net_disposable_cents, 265_036);
        assert!(ch_pen1.kiz_eligible);
        assert_eq!(ch_pen1.kiz_low_cents, 0);
        assert_eq!(ch_pen1.kiz_high_cents, 29_700);
        assert_eq!(ch_pen1.sgb2_low_cents, 0);
        assert_eq!(ch_pen1.sgb2_high_cents, 89_464);
        assert_eq!(ch_pen1.net_low_cents, 265_036);
        assert_eq!(ch_pen1.net_high_cents, 275_000);
        assert!(!ch_pen1.kiz_eligible_low);
        assert!(ch_pen1.kiz_eligible_high);
    }

    #[test]
    fn test_high_gross_10e10_cents_no_overflow() {
        // CRIT-07: admissible domain cap monthly_gross_cents = 10^10 (100M EUR/mo)
        let out = evaluate_household_2026(HouseholdInput2026 {
            monthly_gross_cents: 10_000_000_000,
            adults: 2,
            children_0_5: 1,
            children_6_13: 1,
            children_14_17: 1,
            mietenstufe: 7,
            actual_cold_rent_cents: 500_000,
            heating_cents: 50_000,
            social_sec_bps: 2_050,
            kiz_max_per_child_cents: 29_700,
            parent_housing_share_bps: 7_700,
            pays_kv: true,
            pays_rv: true,
            wogg_21_3_abuse_penumbra: 0,
        });
        assert_eq!(out.monthly_social_sec_cents, 2_050_000_000);
        assert_eq!(out.zve_eur, 953_998_770);
        assert!(out.annual_est_eur > 0);
        assert_eq!(out.wogg_cents, 0);
        assert_eq!(out.kiz_cents, 0);
        assert_eq!(out.sgb2_cents, 0);
        assert!(out.net_disposable_cents > 0);
        assert_eq!(out.net_low_cents, out.net_disposable_cents);
        assert_eq!(out.net_high_cents, out.net_disposable_cents);
    }
}
