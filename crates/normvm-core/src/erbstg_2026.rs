// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

pub const ERBSTG_VORWEG_MAX_BPS: i64 = 3_000;
pub const ERBSTG_90_PCT_BPS: i64 = 9_000;
pub const ERBSTG_20_PCT_OPTION_BPS: i64 = 2_000;
pub const ERBSTG_15_PCT_FM_BPS: i64 = 1_500;
pub const ERBSTG_10_PCT_UNSCHAEDLICH_BPS: i64 = 1_000;
pub const ERBSTG_ABZUGSBETRAG_MAX_CENTS: i64 = 15_000_000;
pub const ERBSTG_26M_THRESHOLD_CENTS: i64 = 2_600_000_000;
pub const ERBSTG_90M_OPTION_CLIFF_CENTS: i64 = 9_000_000_000;
pub const ERBSTG_13C_STEP_CENTS: i64 = 75_000_000;
pub const ERBSTG_10_1_6_FLOOR_STEP_CENTS: i64 = 10_000;
pub const ERBSTG_14_3_CAP_PCT: i64 = 50;
pub const ERBSTG_28A_AVAIL_PCT: i64 = 50;
pub const MODEL1_SPD_CAP_CENTS: i64 = 500_000_000;
pub const MODEL1_FLAT_RATE_PCT: i64 = 30;
pub const MODEL2_FLAT_RATE_PCT: i64 = 10;

const BRACKETS_CENTS: [i128; 6] = [
    7_500_000,
    30_000_000,
    60_000_000,
    600_000_000,
    1_300_000_000,
    2_600_000_000,
];
const RATES_STKL1: [i128; 7] = [7, 11, 15, 19, 23, 27, 30];
const RATES_STKL2: [i128; 7] = [15, 20, 25, 30, 35, 40, 43];
const RATES_STKL3: [i128; 7] = [30, 30, 30, 30, 50, 50, 50];

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct VerbundEntityInput {
    pub share_bps: i64,
    pub gemeiner_wert_cents: i64,
    pub vw_1_to_4_non_young_cents: i64,
    pub junges_vw_cents: i64,
    pub finanzmittel_non_young_cents: i64,
    pub junge_fm_cents: i64,
    pub altersvorsorge_cents: i64,
    pub altersvorsorge_schulden_cents: i64,
    pub schulden_cents: i64,
    pub schulden_3y_avg_cents: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Verbund13b9Input {
    pub entities: [VerbundEntityInput; 4],
    pub intercompany_loan_cents: i64,
    pub intercompany_common_share_bps: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct Verbund13b9Output {
    pub gemeiner_wert_cents: i64,
    pub vw_1_to_4_non_young_cents: i64,
    pub junges_vw_cents: i64,
    pub finanzmittel_non_young_cents: i64,
    pub junge_fm_cents: i64,
    pub altersvorsorge_cents: i64,
    pub altersvorsorge_schulden_cents: i64,
    pub schulden_cents: i64,
    pub schulden_3y_avg_cents: i64,
    pub eliminated_loan_cents: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ErbStGInput {
    pub gemeiner_wert_cents: i64,
    pub vw_1_to_4_non_young_cents: i64,
    pub junges_vw_cents: i64,
    pub finanzmittel_non_young_cents: i64,
    pub junge_fm_cents: i64,
    pub altersvorsorge_cents: i64,
    pub altersvorsorge_schulden_cents: i64,
    pub schulden_cents: i64,
    pub schulden_3y_avg_cents: i64,
    pub ninety_pct_mode: i64,
    pub hauptzweck_kleene: i64,
    pub optionsverschonung: bool,
    pub vorweg_pct_bps: i64,
    pub vorweg_practice_kleene: i64,
    pub use_28a_erlass: bool,
    pub steuerklasse: i64,
    pub personal_exemption_kind: i64,
    pub non_business_net_cents: i64,
    pub acquirer_existing_non_beg_cents: i64,
    pub prior_10y_beg_cents: i64,
    pub prior_10y_total_cents: i64,
    pub prior_10y_actual_tax_cents: i64,
    pub reform_scenario: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ErbStGOutput {
    pub beguenstigtes_vermoegen_cents: i64,
    pub beg_after_vorweg_cents: i64,
    pub harmful_vw_cents: i64,
    pub verschonung_bps: i64,
    pub abzugsbetrag_cents: i64,
    pub taxable_beg_cents: i64,
    pub taxable_erwerb_cents: i64,
    pub tarif_tax_cents: i64,
    pub entlastung_19a_cents: i64,
    pub erlass_28a_cents: i64,
    pub final_tax_cents: i64,
    pub tax_low_cents: i64,
    pub tax_high_cents: i64,
    pub beg_low_cents: i64,
    pub beg_high_cents: i64,
    pub effective_tax_rate_bps: i64,
    pub private_benchmark_tax_cents: i64,
    pub tax_privilege_delta_cents: i64,
    pub fails_90_test: bool,
    pub option_20_ok: bool,
    pub penumbra_active: bool,
    pub art3_gg_privilege_witness: bool,
    pub is_policy_scenario_model: bool,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum ErbStGSweepField {
    GemeinerWertCents = 0,
    FinanzmittelNonYoungCents = 1,
    Vw1To4NonYoungCents = 2,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ErbStGScanPoint {
    pub param_cents: i64,
    pub beguenstigtes_vermoegen_cents: i64,
    pub verschonung_bps: i64,
    pub final_tax_cents: i64,
    pub effective_tax_rate_bps: i64,
    pub fails_90_test: bool,
    pub option_20_ok: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ErbStGCliffEvent {
    pub prev_param_cents: i64,
    pub param_cents: i64,
    pub prev_tax_cents: i64,
    pub tax_cents: i64,
    pub delta_tax_cents: i64,
    pub step_cents: i64,
    pub marginal_rate_bps: i64,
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
const fn clamp_i128(v: i128, lo: i128, hi: i128) -> i128 {
    min_i128(max_i128(v, lo), hi)
}

#[inline]
const fn saturating_i128_to_i64(v: i128) -> i64 {
    clamp_i128(v, i64::MIN as i128, i64::MAX as i128) as i64
}

#[inline]
const fn nonneg_div(val: i128, divisor: i128) -> i128 {
    if val <= 0 {
        0
    } else {
        val / divisor
    }
}

#[inline]
const fn floor_100(val: i128) -> i128 {
    if val <= 0 {
        0
    } else {
        (val / (ERBSTG_10_1_6_FLOOR_STEP_CENTS as i128)) * (ERBSTG_10_1_6_FLOOR_STEP_CENTS as i128)
    }
}

#[inline]
const fn sec_16_exemption(steuerklasse: i64, personal_exemption_kind: i64) -> i128 {
    if steuerklasse >= 2 {
        2_000_000
    } else {
        match personal_exemption_kind {
            0 => 50_000_000,
            1 => 40_000_000,
            2 => 20_000_000,
            3 => 10_000_000,
            _ => 2_000_000,
        }
    }
}

#[inline]
const fn erbstg_19_i128(taxable_erwerb_cents: i128, steuerklasse: i64) -> i128 {
    if taxable_erwerb_cents <= 0 {
        return 0;
    }
    let rates = if steuerklasse <= 1 {
        &RATES_STKL1
    } else if steuerklasse == 2 {
        &RATES_STKL2
    } else {
        &RATES_STKL3
    };
    let mut idx = 0usize;
    while idx < 6 && taxable_erwerb_cents > BRACKETS_CENTS[idx] {
        idx += 1;
    }
    let t_raw = nonneg_div(taxable_erwerb_cents * rates[idx], 100);
    if idx == 0 {
        t_raw
    } else {
        let prev_b = BRACKETS_CENTS[idx - 1];
        let t_prev = nonneg_div(prev_b * rates[idx - 1], 100);
        let cap_pct = if rates[idx] <= 30 { 50 } else { 75 };
        let t_capped = t_prev + nonneg_div((taxable_erwerb_cents - prev_b) * cap_pct, 100);
        min_i128(t_raw, t_capped)
    }
}

/// ErbStG § 19 Abs. 1 & Abs. 3 Härteausgleich in exact Euro-Cents.
#[inline]
pub const fn erbstg_19(taxable_erwerb_cents: i64, steuerklasse: i64) -> i64 {
    saturating_i128_to_i64(erbstg_19_i128(taxable_erwerb_cents as i128, steuerklasse))
}

#[inline]
const fn sec_14_tariff(
    curr_enrich: i128,
    prior_10y_total: i128,
    prior_10y_actual_tax: i128,
    stkl: i64,
    exemption: i128,
) -> (i128, i128) {
    let standalone_taxable = floor_100(max_i128(0, curr_enrich - exemption));
    let tax_standalone = erbstg_19_i128(standalone_taxable, stkl);
    if prior_10y_total <= 0 {
        (standalone_taxable, tax_standalone)
    } else {
        let combined_taxable = floor_100(max_i128(0, curr_enrich + prior_10y_total - exemption));
        let prior_taxable = floor_100(max_i128(0, prior_10y_total - exemption));
        let tax_prior_tariff = erbstg_19_i128(prior_taxable, stkl);
        let deduct_prior = max_i128(tax_prior_tariff, prior_10y_actual_tax);
        let tax_combined = erbstg_19_i128(combined_taxable, stkl);
        let tax_agg = max_i128(0, tax_combined - deduct_prior);
        let cap_50 = nonneg_div(curr_enrich * (ERBSTG_14_3_CAP_PCT as i128), 100);
        let tarif_tax = min_i128(max_i128(tax_agg, tax_standalone), cap_50);
        (combined_taxable, tarif_tax)
    }
}

/// ErbStG § 13b Abs. 9 Verbund aggregation & § 13b Abs. 9 S. 3 intercompany loan elimination.
#[inline]
pub const fn eval_verbund_13b9(input: Verbund13b9Input) -> Verbund13b9Output {
    let mut agg_gw: i128 = 0;
    let mut agg_vw: i128 = 0;
    let mut agg_jvw: i128 = 0;
    let mut agg_fm: i128 = 0;
    let mut agg_jfm: i128 = 0;
    let mut agg_av: i128 = 0;
    let mut agg_avs: i128 = 0;
    let mut agg_schulden: i128 = 0;
    let mut agg_schulden_3y: i128 = 0;

    let mut i = 0usize;
    while i < 4 {
        let e = input.entities[i];
        let w = clamp_i128(e.share_bps as i128, 0, 10_000);
        agg_gw += nonneg_div(max_i128(0, e.gemeiner_wert_cents as i128) * w, 10_000);
        agg_vw += nonneg_div(max_i128(0, e.vw_1_to_4_non_young_cents as i128) * w, 10_000);
        agg_jvw += nonneg_div(max_i128(0, e.junges_vw_cents as i128) * w, 10_000);
        agg_fm += nonneg_div(max_i128(0, e.finanzmittel_non_young_cents as i128) * w, 10_000);
        agg_jfm += nonneg_div(max_i128(0, e.junge_fm_cents as i128) * w, 10_000);
        agg_av += nonneg_div(max_i128(0, e.altersvorsorge_cents as i128) * w, 10_000);
        agg_avs += nonneg_div(max_i128(0, e.altersvorsorge_schulden_cents as i128) * w, 10_000);
        agg_schulden += nonneg_div(max_i128(0, e.schulden_cents as i128) * w, 10_000);
        agg_schulden_3y += nonneg_div(max_i128(0, e.schulden_3y_avg_cents as i128) * w, 10_000);
        i += 1;
    }

    let common_w = clamp_i128(input.intercompany_common_share_bps as i128, 0, 10_000);
    let raw_elim = nonneg_div(
        max_i128(0, input.intercompany_loan_cents as i128) * common_w,
        10_000,
    );
    let eliminated = min_i128(raw_elim, min_i128(agg_fm, agg_schulden));

    Verbund13b9Output {
        gemeiner_wert_cents: saturating_i128_to_i64(agg_gw),
        vw_1_to_4_non_young_cents: saturating_i128_to_i64(agg_vw),
        junges_vw_cents: saturating_i128_to_i64(agg_jvw),
        finanzmittel_non_young_cents: saturating_i128_to_i64(agg_fm - eliminated),
        junge_fm_cents: saturating_i128_to_i64(agg_jfm),
        altersvorsorge_cents: saturating_i128_to_i64(agg_av),
        altersvorsorge_schulden_cents: saturating_i128_to_i64(agg_avs),
        schulden_cents: saturating_i128_to_i64(agg_schulden - eliminated),
        schulden_3y_avg_cents: saturating_i128_to_i64(agg_schulden_3y),
        eliminated_loan_cents: saturating_i128_to_i64(eliminated),
    }
}

#[derive(Clone, Copy)]
struct CornerEval {
    beguenstigtes_vermoegen_cents: i64,
    beg_after_vorweg_cents: i64,
    harmful_vw_cents: i64,
    verschonung_bps: i64,
    abzugsbetrag_cents: i64,
    taxable_beg_cents: i64,
    taxable_erwerb_cents: i64,
    tarif_tax_cents: i64,
    entlastung_19a_cents: i64,
    erlass_28a_cents: i64,
    final_tax_cents: i64,
    fails_90_test: bool,
    option_20_ok: bool,
}

#[inline]
const fn eval_erbstg_corner(
    input: ErbStGInput,
    hauptzweck_ok: bool,
    vorweg_ok: bool,
) -> CornerEval {
    let gw = max_i128(0, input.gemeiner_wert_cents as i128);
    let vw_old = max_i128(0, input.vw_1_to_4_non_young_cents as i128);
    let jvw = max_i128(0, input.junges_vw_cents as i128);
    let fm_old = max_i128(0, input.finanzmittel_non_young_cents as i128);
    let jfm = max_i128(0, input.junge_fm_cents as i128);
    let av = max_i128(0, input.altersvorsorge_cents as i128);
    let avs = max_i128(0, input.altersvorsorge_schulden_cents as i128);
    let schulden = max_i128(0, input.schulden_cents as i128);
    let schulden_3y = max_i128(0, input.schulden_3y_avg_cents as i128);

    // 2.1 Altersvorsorge (§ 13b Abs. 3)
    let av_offset = min_i128(av, avs);
    let av_excess = max_i128(0, av - av_offset);
    let fm_base = fm_old + av_excess;

    // 2.2 Debt cap (§ 13b Abs. 8 S. 2)
    let cap_schulden = if schulden_3y > 0 {
        min_i128(schulden, schulden_3y)
    } else {
        schulden
    };

    // 2.3-2.7 Business relief (§ 13b Abs. 2, 4, 6, 7, 8; § 13a Abs. 10)
    let (beg, harmful_vw, fails_90_test, option_20_ok) = if gw <= 0 {
        (0, 0, true, false)
    } else {
        let net_fm_90 = if input.ninety_pct_mode == 1 && hauptzweck_ok {
            max_i128(0, fm_base - cap_schulden)
        } else {
            fm_base
        };
        let test_90_num = vw_old + jvw + net_fm_90 + jfm;
        let fails_90 = test_90_num * 100 >= gw * 90;
        if fails_90 {
            (0, gw, true, false)
        } else {
            let fm_after_debt = max_i128(0, fm_base - cap_schulden);
            let rem_schulden = max_i128(0, cap_schulden - fm_base);
            let fm_allowance = if hauptzweck_ok {
                nonneg_div(gw * 15, 100)
            } else {
                0
            };
            let excess_fm = max_i128(0, fm_after_debt - fm_allowance);

            let vw_for_20_test = vw_old + excess_fm + jvw + jfm;
            let opt_20_ok = vw_for_20_test * 100 <= gw * 20;

            let vw_old_gross = vw_old + excess_fm;
            let denom_6 = gw + rem_schulden;
            let prop_debt = if denom_6 > 0 && rem_schulden > 0 && vw_old_gross > 0 {
                nonneg_div(vw_old_gross * rem_schulden, denom_6)
            } else {
                0
            };
            let net_old_vw = max_i128(0, vw_old_gross - prop_debt);
            let net_young_vw = jvw + jfm;
            let net_vw_total = net_old_vw + net_young_vw;

            let unschaedlich_cap = nonneg_div(max_i128(0, gw - net_vw_total) * 10, 100);
            let unschaedlich_vw = min_i128(net_old_vw, unschaedlich_cap);
            let harmful = min_i128(gw, max_i128(0, net_vw_total - unschaedlich_vw));
            let beg_val = max_i128(0, gw - harmful);
            (beg_val, harmful, false, opt_20_ok)
        }
    };

    // 3. Vorwegabschlag (§ 13a Abs. 9)
    let eff_vorweg_bps = if vorweg_ok && beg > 0 {
        clamp_i128(input.vorweg_pct_bps as i128, 0, ERBSTG_VORWEG_MAX_BPS as i128)
    } else {
        0
    };
    let vorweg_discount = nonneg_div(beg * eff_vorweg_bps, 10_000);
    let beg_after_vorweg = beg - vorweg_discount;

    let stkl = if input.steuerklasse <= 1 {
        1
    } else if input.steuerklasse == 2 {
        2
    } else {
        3
    };
    let exemption = sec_16_exemption(stkl, input.personal_exemption_kind);
    let non_biz_net = max_i128(0, input.non_business_net_cents as i128);
    let existing_non_beg = max_i128(0, input.acquirer_existing_non_beg_cents as i128);
    let prior_10y_beg = max_i128(0, input.prior_10y_beg_cents as i128);
    let prior_10y_total = max_i128(0, input.prior_10y_total_cents as i128);
    let prior_10y_actual = max_i128(0, input.prior_10y_actual_tax_cents as i128);

    // 6. Karlsruhe-2027 POLICY_SCENARIO_MODEL branches 1..3 vs StatusQuo2026 (0)
    if input.reform_scenario == 1 {
        let rem_5m = max_i128(0, (MODEL1_SPD_CAP_CENTS as i128) - prior_10y_beg);
        let exempt_biz = min_i128(beg, rem_5m);
        let excess_biz = beg - exempt_biz;
        let verschonung_bps = if beg > 0 {
            nonneg_div(exempt_biz * 10_000, beg)
        } else {
            0
        };
        let non_biz_total = harmful_vw + non_biz_net;
        let taxable_non_biz = floor_100(max_i128(0, non_biz_total - exemption));
        let unused_ex = max_i128(0, exemption - non_biz_total);
        let taxable_excess_biz = floor_100(max_i128(0, excess_biz - unused_ex));
        let tax_non_biz = erbstg_19_i128(taxable_non_biz, stkl);
        let tax_excess_biz = nonneg_div(taxable_excess_biz * (MODEL1_FLAT_RATE_PCT as i128), 100);
        let final_tax = tax_non_biz + tax_excess_biz;
        return CornerEval {
            beguenstigtes_vermoegen_cents: saturating_i128_to_i64(beg),
            beg_after_vorweg_cents: saturating_i128_to_i64(beg_after_vorweg),
            harmful_vw_cents: saturating_i128_to_i64(harmful_vw),
            verschonung_bps: saturating_i128_to_i64(verschonung_bps),
            abzugsbetrag_cents: 0,
            taxable_beg_cents: saturating_i128_to_i64(excess_biz),
            taxable_erwerb_cents: saturating_i128_to_i64(taxable_non_biz + taxable_excess_biz),
            tarif_tax_cents: saturating_i128_to_i64(final_tax),
            entlastung_19a_cents: 0,
            erlass_28a_cents: 0,
            final_tax_cents: saturating_i128_to_i64(final_tax),
            fails_90_test,
            option_20_ok,
        };
    }

    if input.reform_scenario == 2 {
        let total_curr = gw + non_biz_net;
        let taxable_erwerb = floor_100(
            max_i128(0, total_curr + prior_10y_total - exemption)
                - max_i128(0, prior_10y_total - exemption),
        );
        let final_tax = nonneg_div(taxable_erwerb * (MODEL2_FLAT_RATE_PCT as i128), 100);
        return CornerEval {
            beguenstigtes_vermoegen_cents: saturating_i128_to_i64(beg),
            beg_after_vorweg_cents: saturating_i128_to_i64(beg_after_vorweg),
            harmful_vw_cents: saturating_i128_to_i64(harmful_vw),
            verschonung_bps: 0,
            abzugsbetrag_cents: 0,
            taxable_beg_cents: saturating_i128_to_i64(beg),
            taxable_erwerb_cents: saturating_i128_to_i64(taxable_erwerb),
            tarif_tax_cents: saturating_i128_to_i64(final_tax),
            entlastung_19a_cents: 0,
            erlass_28a_cents: 0,
            final_tax_cents: saturating_i128_to_i64(final_tax),
            fails_90_test,
            option_20_ok,
        };
    }

    let total_beg_10y = beg_after_vorweg + prior_10y_beg;
    let effective_option = input.optionsverschonung && option_20_ok && !fails_90_test;
    let base_rate_bps: i128 = if effective_option { 10_000 } else { 8_500 };

    if input.reform_scenario == 3 {
        let cap_26m = ERBSTG_26M_THRESHOLD_CENTS as i128;
        let eligible_slice = min_i128(beg_after_vorweg, max_i128(0, cap_26m - prior_10y_beg));
        let exempt_abs1 = nonneg_div(eligible_slice * base_rate_bps, 10_000);
        let verschonung_bps = if beg_after_vorweg > 0 {
            nonneg_div(exempt_abs1 * 10_000, beg_after_vorweg)
        } else {
            0
        };
        let abzugsbetrag = if total_beg_10y <= cap_26m && beg_after_vorweg > 0 {
            let after_abs1 = beg_after_vorweg - exempt_abs1;
            let max_abzug = ERBSTG_ABZUGSBETRAG_MAX_CENTS as i128;
            if after_abs1 <= max_abzug {
                after_abs1
            } else {
                max_i128(0, max_abzug - nonneg_div((after_abs1 - max_abzug) * 50, 100))
            }
        } else {
            0
        };
        let taxable_beg = max_i128(0, beg_after_vorweg - exempt_abs1 - abzugsbetrag);
        let curr_enrich = taxable_beg + harmful_vw + non_biz_net;
        let (taxable_erwerb, tarif_tax) =
            sec_14_tariff(curr_enrich, prior_10y_total, prior_10y_actual, stkl, exemption);
        let entlastung_19a = if stkl >= 2 && taxable_beg > 0 && curr_enrich > 0 {
            let (_, tax_stkl1) =
                sec_14_tariff(curr_enrich, prior_10y_total, prior_10y_actual, 1, exemption);
            let tax_beg_actual = nonneg_div(tarif_tax * taxable_beg, curr_enrich);
            let tax_beg_stkl1 = nonneg_div(tax_stkl1 * taxable_beg, curr_enrich);
            max_i128(0, tax_beg_actual - tax_beg_stkl1)
        } else {
            0
        };
        let final_tax = max_i128(0, tarif_tax - entlastung_19a);
        return CornerEval {
            beguenstigtes_vermoegen_cents: saturating_i128_to_i64(beg),
            beg_after_vorweg_cents: saturating_i128_to_i64(beg_after_vorweg),
            harmful_vw_cents: saturating_i128_to_i64(harmful_vw),
            verschonung_bps: saturating_i128_to_i64(verschonung_bps),
            abzugsbetrag_cents: saturating_i128_to_i64(abzugsbetrag),
            taxable_beg_cents: saturating_i128_to_i64(taxable_beg),
            taxable_erwerb_cents: saturating_i128_to_i64(taxable_erwerb),
            tarif_tax_cents: saturating_i128_to_i64(tarif_tax),
            entlastung_19a_cents: saturating_i128_to_i64(entlastung_19a),
            erlass_28a_cents: 0,
            final_tax_cents: saturating_i128_to_i64(final_tax),
            fails_90_test,
            option_20_ok,
        };
    }

    // 4. StatusQuo2026 (§§ 13a, 13c, 14)
    let cap_26m = ERBSTG_26M_THRESHOLD_CENTS as i128;
    let use_28a_active = total_beg_10y > cap_26m && input.use_28a_erlass && beg_after_vorweg > 0;
    let (verschonung_bps, exempt_abs1, abzugsbetrag) = if beg_after_vorweg <= 0 || use_28a_active {
        (0, 0, 0)
    } else if total_beg_10y <= cap_26m {
        let exempt = nonneg_div(beg_after_vorweg * base_rate_bps, 10_000);
        let after_abs1 = beg_after_vorweg - exempt;
        let max_abzug = ERBSTG_ABZUGSBETRAG_MAX_CENTS as i128;
        let abzug = if after_abs1 <= max_abzug {
            after_abs1
        } else {
            max_i128(0, max_abzug - nonneg_div((after_abs1 - max_abzug) * 50, 100))
        };
        (base_rate_bps, exempt, abzug)
    } else {
        let steps = nonneg_div(total_beg_10y - cap_26m, ERBSTG_13C_STEP_CENTS as i128);
        let v_bps = if effective_option && total_beg_10y >= (ERBSTG_90M_OPTION_CLIFF_CENTS as i128)
        {
            0
        } else {
            max_i128(0, base_rate_bps - steps * 100)
        };
        let exempt = nonneg_div(beg_after_vorweg * v_bps, 10_000);
        (v_bps, exempt, 0)
    };

    let taxable_beg = max_i128(0, beg_after_vorweg - exempt_abs1 - abzugsbetrag);
    let curr_enrich = taxable_beg + harmful_vw + non_biz_net;

    let (taxable_erwerb, tarif_tax) =
        sec_14_tariff(curr_enrich, prior_10y_total, prior_10y_actual, stkl, exemption);

    // § 19a relief
    let entlastung_19a = if stkl >= 2 && taxable_beg > 0 && curr_enrich > 0 {
        let (_, tax_stkl1) =
            sec_14_tariff(curr_enrich, prior_10y_total, prior_10y_actual, 1, exemption);
        let tax_beg_actual = nonneg_div(tarif_tax * taxable_beg, curr_enrich);
        let tax_beg_stkl1 = nonneg_div(tax_stkl1 * taxable_beg, curr_enrich);
        max_i128(0, tax_beg_actual - tax_beg_stkl1)
    } else {
        0
    };
    let tax_after_19a = max_i128(0, tarif_tax - entlastung_19a);

    // § 28a Erlass
    let erlass_28a = if use_28a_active && taxable_beg > 0 && curr_enrich > 0 {
        let tax_on_beg = nonneg_div(tax_after_19a * taxable_beg, curr_enrich);
        let avail_50_pct = nonneg_div(
            (harmful_vw + non_biz_net + existing_non_beg) * (ERBSTG_28A_AVAIL_PCT as i128),
            100,
        );
        tax_on_beg - min_i128(tax_on_beg, avail_50_pct)
    } else {
        0
    };
    let final_tax = max_i128(0, tax_after_19a - erlass_28a);

    CornerEval {
        beguenstigtes_vermoegen_cents: saturating_i128_to_i64(beg),
        beg_after_vorweg_cents: saturating_i128_to_i64(beg_after_vorweg),
        harmful_vw_cents: saturating_i128_to_i64(harmful_vw),
        verschonung_bps: saturating_i128_to_i64(verschonung_bps),
        abzugsbetrag_cents: saturating_i128_to_i64(abzugsbetrag),
        taxable_beg_cents: saturating_i128_to_i64(taxable_beg),
        taxable_erwerb_cents: saturating_i128_to_i64(taxable_erwerb),
        tarif_tax_cents: saturating_i128_to_i64(tarif_tax),
        entlastung_19a_cents: saturating_i128_to_i64(entlastung_19a),
        erlass_28a_cents: saturating_i128_to_i64(erlass_28a),
        final_tax_cents: saturating_i128_to_i64(final_tax),
        fails_90_test,
        option_20_ok,
    }
}

#[inline]
const fn compute_effective_tax_rate_bps(input: ErbStGInput, final_tax_cents: i64) -> i64 {
    let gw = max_i128(0, input.gemeiner_wert_cents as i128);
    let non_biz_net = max_i128(0, input.non_business_net_cents as i128);
    let total_gross_wealth = gw + non_biz_net;

    if total_gross_wealth > 0 {
        saturating_i128_to_i64(nonneg_div(
            (final_tax_cents as i128) * 10_000,
            total_gross_wealth,
        ))
    } else {
        0
    }
}

#[inline]
const fn apply_sweep_field(
    base: ErbStGInput,
    field: ErbStGSweepField,
    param_cents: i64,
) -> ErbStGInput {
    match field {
        ErbStGSweepField::GemeinerWertCents => ErbStGInput {
            gemeiner_wert_cents: param_cents,
            ..base
        },
        ErbStGSweepField::FinanzmittelNonYoungCents => ErbStGInput {
            finanzmittel_non_young_cents: param_cents,
            ..base
        },
        ErbStGSweepField::Vw1To4NonYoungCents => ErbStGInput {
            vw_1_to_4_non_young_cents: param_cents,
            ..base
        },
    }
}

/// Evaluate ErbStG §§ 10, 13a-13c, 14, 15, 16, 19, 19a, 28a + BFH II R 49/21 + Kleene Tier-2 + Art. 3 GG witness.
pub const fn eval_erbstg_2026(input: ErbStGInput) -> ErbStGOutput {
    let primary_hz = input.hauptzweck_kleene != 2;
    let primary_vw = input.vorweg_practice_kleene != 2;
    let primary = eval_erbstg_corner(input, primary_hz, primary_vw);

    let mut tax_low = primary.final_tax_cents;
    let mut tax_high = primary.final_tax_cents;
    let mut beg_low = primary.beguenstigtes_vermoegen_cents;
    let mut beg_high = primary.beguenstigtes_vermoegen_cents;

    let hz_uncertain = input.hauptzweck_kleene != 0 && input.hauptzweck_kleene != 2;
    let vw_uncertain = input.vorweg_practice_kleene != 0 && input.vorweg_practice_kleene != 2;

    if hz_uncertain {
        let c = eval_erbstg_corner(input, false, primary_vw);
        tax_low = min_i64(tax_low, c.final_tax_cents);
        tax_high = max_i64(tax_high, c.final_tax_cents);
        beg_low = min_i64(beg_low, c.beguenstigtes_vermoegen_cents);
        beg_high = max_i64(beg_high, c.beguenstigtes_vermoegen_cents);
    }
    if vw_uncertain {
        let c = eval_erbstg_corner(input, primary_hz, false);
        tax_low = min_i64(tax_low, c.final_tax_cents);
        tax_high = max_i64(tax_high, c.final_tax_cents);
        beg_low = min_i64(beg_low, c.beguenstigtes_vermoegen_cents);
        beg_high = max_i64(beg_high, c.beguenstigtes_vermoegen_cents);
    }
    if hz_uncertain && vw_uncertain {
        let c = eval_erbstg_corner(input, false, false);
        tax_low = min_i64(tax_low, c.final_tax_cents);
        tax_high = max_i64(tax_high, c.final_tax_cents);
        beg_low = min_i64(beg_low, c.beguenstigtes_vermoegen_cents);
        beg_high = max_i64(beg_high, c.beguenstigtes_vermoegen_cents);
    }

    let gw = max_i128(0, input.gemeiner_wert_cents as i128);
    let non_biz_net = max_i128(0, input.non_business_net_cents as i128);
    let total_gross_wealth = gw + non_biz_net;

    let effective_tax_rate_bps = compute_effective_tax_rate_bps(input, primary.final_tax_cents);

    let stkl = if input.steuerklasse <= 1 {
        1
    } else if input.steuerklasse == 2 {
        2
    } else {
        3
    };
    let exemption = sec_16_exemption(stkl, input.personal_exemption_kind);
    let prior_10y_total = max_i128(0, input.prior_10y_total_cents as i128);
    let prior_10y_actual = max_i128(0, input.prior_10y_actual_tax_cents as i128);
    let (_, private_benchmark_tax) = sec_14_tariff(
        total_gross_wealth,
        prior_10y_total,
        prior_10y_actual,
        stkl,
        exemption,
    );
    let private_benchmark_tax_cents = saturating_i128_to_i64(private_benchmark_tax);
    let tax_privilege_delta_cents = private_benchmark_tax_cents - primary.final_tax_cents;

    ErbStGOutput {
        beguenstigtes_vermoegen_cents: primary.beguenstigtes_vermoegen_cents,
        beg_after_vorweg_cents: primary.beg_after_vorweg_cents,
        harmful_vw_cents: primary.harmful_vw_cents,
        verschonung_bps: primary.verschonung_bps,
        abzugsbetrag_cents: primary.abzugsbetrag_cents,
        taxable_beg_cents: primary.taxable_beg_cents,
        taxable_erwerb_cents: primary.taxable_erwerb_cents,
        tarif_tax_cents: primary.tarif_tax_cents,
        entlastung_19a_cents: primary.entlastung_19a_cents,
        erlass_28a_cents: primary.erlass_28a_cents,
        final_tax_cents: primary.final_tax_cents,
        tax_low_cents: tax_low,
        tax_high_cents: tax_high,
        beg_low_cents: beg_low,
        beg_high_cents: beg_high,
        effective_tax_rate_bps,
        private_benchmark_tax_cents,
        tax_privilege_delta_cents,
        fails_90_test: primary.fails_90_test,
        option_20_ok: primary.option_20_ok,
        penumbra_active: (tax_low != tax_high) || (beg_low != beg_high),
        art3_gg_privilege_witness: tax_privilege_delta_cents > 0,
        is_policy_scenario_model: input.reform_scenario != 0,
    }
}

/// Evaluate a single point on an ErbStG parameter sweep.
#[inline]
pub const fn eval_erbstg_sweep_point(
    base: ErbStGInput,
    field: ErbStGSweepField,
    param_cents: i64,
) -> ErbStGOutput {
    eval_erbstg_2026(apply_sweep_field(base, field, param_cents))
}

#[inline]
const fn eval_erbstg_scan_point(
    base: ErbStGInput,
    field: ErbStGSweepField,
    param_cents: i64,
) -> ErbStGScanPoint {
    let input = apply_sweep_field(base, field, param_cents);
    let primary_hz = input.hauptzweck_kleene != 2;
    let primary_vw = input.vorweg_practice_kleene != 2;
    let primary = eval_erbstg_corner(input, primary_hz, primary_vw);
    let effective_tax_rate_bps = compute_effective_tax_rate_bps(input, primary.final_tax_cents);
    ErbStGScanPoint {
        param_cents,
        beguenstigtes_vermoegen_cents: primary.beguenstigtes_vermoegen_cents,
        verschonung_bps: primary.verschonung_bps,
        final_tax_cents: primary.final_tax_cents,
        effective_tax_rate_bps,
        fails_90_test: primary.fails_90_test,
        option_20_ok: primary.option_20_ok,
    }
}

/// Scan an ErbStG parameter grid into caller-provided buffers, returning `(points_written, cliffs_written)`.
pub fn scan_erbstg_cliff_2026(
    base: ErbStGInput,
    field: ErbStGSweepField,
    start_cents: i64,
    step_cents: i64,
    steps: usize,
    points_out: &mut [ErbStGScanPoint],
    cliffs_out: &mut [ErbStGCliffEvent],
) -> (usize, usize) {
    if step_cents <= 0 || steps == 0 || points_out.is_empty() {
        return (0, 0);
    }
    let count = if steps < points_out.len() {
        steps
    } else {
        points_out.len()
    };
    let mut pt_idx = 0usize;
    let mut cliff_idx = 0usize;
    let mut prev_param: Option<i64> = None;
    let mut prev_tax: i64 = 0;

    while pt_idx < count {
        let param = match (pt_idx as i64)
            .checked_mul(step_cents)
            .and_then(|off| start_cents.checked_add(off))
        {
            Some(v) => v,
            None => break,
        };
        let pt = eval_erbstg_scan_point(base, field, param);
        points_out[pt_idx] = pt;

        if let Some(pp) = prev_param {
            let delta = (pt.final_tax_cents as i128) - (prev_tax as i128);
            if delta > (step_cents as i128) || delta < 0 {
                if cliff_idx < cliffs_out.len() {
                    let marg_bps = if delta >= 0 {
                        saturating_i128_to_i64(nonneg_div(delta * 10_000, step_cents as i128))
                    } else {
                        saturating_i128_to_i64(-nonneg_div((-delta) * 10_000, step_cents as i128))
                    };
                    cliffs_out[cliff_idx] = ErbStGCliffEvent {
                        prev_param_cents: pp,
                        param_cents: param,
                        prev_tax_cents: prev_tax,
                        tax_cents: pt.final_tax_cents,
                        delta_tax_cents: saturating_i128_to_i64(delta),
                        step_cents,
                        marginal_rate_bps: marg_bps,
                    };
                    cliff_idx += 1;
                }
            }
        }
        prev_param = Some(param);
        prev_tax = pt.final_tax_cents;
        pt_idx += 1;
    }

    (pt_idx, cliff_idx)
}

#[cfg(test)]
mod tests {
    use super::*;

    const fn base_erbstg_input() -> ErbStGInput {
        ErbStGInput {
            gemeiner_wert_cents: 0,
            vw_1_to_4_non_young_cents: 0,
            junges_vw_cents: 0,
            finanzmittel_non_young_cents: 0,
            junge_fm_cents: 0,
            altersvorsorge_cents: 0,
            altersvorsorge_schulden_cents: 0,
            schulden_cents: 0,
            schulden_3y_avg_cents: 0,
            ninety_pct_mode: 0,
            hauptzweck_kleene: 0,
            optionsverschonung: false,
            vorweg_pct_bps: 0,
            vorweg_practice_kleene: 0,
            use_28a_erlass: false,
            steuerklasse: 1,
            personal_exemption_kind: 1,
            non_business_net_cents: 0,
            acquirer_existing_non_beg_cents: 0,
            prior_10y_beg_cents: 0,
            prior_10y_total_cents: 0,
            prior_10y_actual_tax_cents: 0,
            reform_scenario: 0,
        }
    }

    #[test]
    fn test_b2_01_through_b2_12_cliffs_and_28a() {
        // B2-01: €89,999,999 Option (15% relief)
        let b01 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 8_999_999_900,
            optionsverschonung: true,
            ..base_erbstg_input()
        });
        assert_eq!(b01.verschonung_bps, 1_500);
        assert_eq!(b01.taxable_beg_cents, 7_649_999_915);
        assert_eq!(b01.taxable_erwerb_cents, 7_609_990_000);
        assert_eq!(b01.final_tax_cents, 2_282_997_000);
        assert_eq!(b01.effective_tax_rate_bps, 2_536);
        assert_eq!(b01.private_benchmark_tax_cents, 2_687_997_000);
        assert_eq!(b01.tax_privilege_delta_cents, 405_000_000);
        assert!(b01.art3_gg_privilege_witness);

        // B2-02: €90,000,000 hard cliff
        let b02 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 9_000_000_000,
            optionsverschonung: true,
            ..base_erbstg_input()
        });
        assert_eq!(b02.verschonung_bps, 0);
        assert_eq!(b02.final_tax_cents, 2_688_000_000);
        assert_eq!(b02.tax_privilege_delta_cents, 0);
        assert!(!b02.art3_gg_privilege_witness);

        // B2-03 & B2-04: €26M entry & €26.75M first full €750k step
        let b03 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 2_600_000_100,
            ..base_erbstg_input()
        });
        assert_eq!(b03.verschonung_bps, 8_500);
        assert_eq!(b03.final_tax_cents, 66_500_000);

        let b04 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 2_675_000_000,
            ..base_erbstg_input()
        });
        assert_eq!(b04.verschonung_bps, 8_400);
        assert_eq!(b04.final_tax_cents, 73_720_000);

        // B2-05, B2-06, B2-07: 90%-test StatutoryLiteral vs BFH II R 49/21 & Kleene Penumbra
        let b05_in = ErbStGInput {
            gemeiner_wert_cents: 2_000_000_000,
            finanzmittel_non_young_cents: 1_800_000_000,
            schulden_cents: 1_400_000_000,
            optionsverschonung: true,
            non_business_net_cents: 640_000_000,
            ..base_erbstg_input()
        };
        let b05 = eval_erbstg_2026(b05_in);
        assert!(b05.fails_90_test);
        assert_eq!(b05.final_tax_cents, 702_000_000);

        let b06 = eval_erbstg_2026(ErbStGInput {
            ninety_pct_mode: 1,
            ..b05_in
        });
        assert!(!b06.fails_90_test);
        assert_eq!(b06.verschonung_bps, 10_000);
        assert_eq!(b06.final_tax_cents, 114_000_000);

        let b07 = eval_erbstg_2026(ErbStGInput {
            ninety_pct_mode: 1,
            hauptzweck_kleene: 1,
            ..b05_in
        });
        assert!(b07.penumbra_active);
        assert_eq!(b07.tax_low_cents, 114_000_000);
        assert_eq!(b07.tax_high_cents, 702_000_000);
        assert_eq!(b07.beg_low_cents, 0);
        assert_eq!(b07.beg_high_cents, 2_000_000_000);

        // B2-08 & B2-09: 20% Option gate & BFH II R 25/20 fallback
        let b08 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 1_000_000_000,
            vw_1_to_4_non_young_cents: 200_000_000,
            optionsverschonung: true,
            ..base_erbstg_input()
        });
        assert!(b08.option_20_ok);
        assert_eq!(b08.verschonung_bps, 10_000);
        assert_eq!(b08.final_tax_cents, 15_200_000);

        let b09 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 1_000_000_000,
            vw_1_to_4_non_young_cents: 200_010_000,
            optionsverschonung: true,
            ..base_erbstg_input()
        });
        assert!(!b09.option_20_ok);
        assert_eq!(b09.verschonung_bps, 8_500);
        assert_eq!(b09.final_tax_cents, 40_280_000);

        // B2-10, B2-11, B2-12
        let b10 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 1_000_000_000,
            ..base_erbstg_input()
        });
        assert_eq!(b10.final_tax_cents, 20_900_000);

        let b11 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 10_000_000_000,
            use_28a_erlass: true,
            ..base_erbstg_input()
        });
        assert_eq!(b11.erlass_28a_cents, 2_988_000_000);
        assert_eq!(b11.final_tax_cents, 0);

        let b12 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 10_000_000_000,
            use_28a_erlass: true,
            acquirer_existing_non_beg_cents: 1_000_000_000,
            ..base_erbstg_input()
        });
        assert_eq!(b12.erlass_28a_cents, 2_488_000_000);
        assert_eq!(b12.final_tax_cents, 500_000_000);
    }

    #[test]
    fn test_b2_13_through_b2_21_verbund_19a_14_and_reforms() {
        // B2-13: Verbund 13b(9)
        let zero_e = VerbundEntityInput {
            share_bps: 0,
            gemeiner_wert_cents: 0,
            vw_1_to_4_non_young_cents: 0,
            junges_vw_cents: 0,
            finanzmittel_non_young_cents: 0,
            junge_fm_cents: 0,
            altersvorsorge_cents: 0,
            altersvorsorge_schulden_cents: 0,
            schulden_cents: 0,
            schulden_3y_avg_cents: 0,
        };
        let v_out = eval_verbund_13b9(Verbund13b9Input {
            entities: [
                VerbundEntityInput {
                    share_bps: 10_000,
                    gemeiner_wert_cents: 1_000_000_000,
                    vw_1_to_4_non_young_cents: 50_000_000,
                    finanzmittel_non_young_cents: 300_000_000,
                    schulden_cents: 100_000_000,
                    schulden_3y_avg_cents: 120_000_000,
                    ..zero_e
                },
                VerbundEntityInput {
                    share_bps: 10_000,
                    gemeiner_wert_cents: 2_000_000_000,
                    vw_1_to_4_non_young_cents: 100_000_000,
                    junges_vw_cents: 40_000_000,
                    finanzmittel_non_young_cents: 250_000_000,
                    schulden_cents: 250_000_000,
                    schulden_3y_avg_cents: 260_000_000,
                    ..zero_e
                },
                VerbundEntityInput {
                    share_bps: 5_000,
                    gemeiner_wert_cents: 1_000_000_000,
                    vw_1_to_4_non_young_cents: 80_000_000,
                    finanzmittel_non_young_cents: 200_000_000,
                    junge_fm_cents: 20_000_000,
                    altersvorsorge_cents: 60_000_000,
                    altersvorsorge_schulden_cents: 60_000_000,
                    schulden_cents: 100_000_000,
                    schulden_3y_avg_cents: 100_000_000,
                    ..zero_e
                },
                zero_e,
            ],
            intercompany_loan_cents: 200_000_000,
            intercompany_common_share_bps: 10_000,
        });
        assert_eq!(v_out.gemeiner_wert_cents, 3_500_000_000);
        assert_eq!(v_out.finanzmittel_non_young_cents, 450_000_000);
        assert_eq!(v_out.schulden_cents, 200_000_000);
        assert_eq!(v_out.eliminated_loan_cents, 200_000_000);

        // B2-14
        let b14 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 1_000_000_000,
            vw_1_to_4_non_young_cents: 120_000_000,
            junges_vw_cents: 50_000_000,
            finanzmittel_non_young_cents: 200_000_000,
            junge_fm_cents: 30_000_000,
            altersvorsorge_cents: 40_000_000,
            altersvorsorge_schulden_cents: 40_000_000,
            schulden_cents: 300_000_000,
            schulden_3y_avg_cents: 250_000_000,
            ..base_erbstg_input()
        });
        assert_eq!(b14.beguenstigtes_vermoegen_cents, 886_285_713);
        assert_eq!(b14.harmful_vw_cents, 113_714_287);
        assert_eq!(b14.final_tax_cents, 39_263_500);

        // B2-15
        let b15 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 200_000_000,
            vorweg_pct_bps: 3_000,
            vorweg_practice_kleene: 1,
            non_business_net_cents: 50_000_000,
            ..base_erbstg_input()
        });
        assert_eq!(b15.beg_after_vorweg_cents, 140_000_000);
        assert_eq!(b15.abzugsbetrag_cents, 12_000_000);
        assert_eq!(b15.final_tax_cents, 2_090_000);
        assert_eq!(b15.tax_low_cents, 2_090_000);
        assert_eq!(b15.tax_high_cents, 4_550_000);
        assert!(b15.penumbra_active);

        // B2-16
        let b16 = eval_erbstg_2026(ErbStGInput {
            non_business_net_cents: 47_510_000,
            ..base_erbstg_input()
        });
        assert_eq!(b16.final_tax_cents, 530_000);
        assert!(b16.fails_90_test);

        // B2-17
        let b17 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 4_000_000_000,
            steuerklasse: 3,
            personal_exemption_kind: 4,
            ..base_erbstg_input()
        });
        assert_eq!(b17.entlastung_19a_cents, 351_000_000);
        assert_eq!(b17.final_tax_cents, 308_000_000);

        // B2-18
        let b18 = eval_erbstg_2026(ErbStGInput {
            steuerklasse: 2,
            personal_exemption_kind: 4,
            non_business_net_cents: 10_000_000,
            prior_10y_total_cents: 2_602_000_000,
            prior_10y_actual_tax_cents: 1_040_000_000,
            ..base_erbstg_input()
        });
        assert_eq!(b18.taxable_erwerb_cents, 2_610_000_000);
        assert_eq!(b18.final_tax_cents, 5_000_000);

        // B2-19, B2-20, B2-21: Karlsruhe-2027 POLICY_SCENARIO_MODEL 1..3
        let b19 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 10_000_000_000,
            optionsverschonung: true,
            reform_scenario: 1,
            ..base_erbstg_input()
        });
        assert!(b19.is_policy_scenario_model);
        assert_eq!(b19.verschonung_bps, 500);
        assert_eq!(b19.final_tax_cents, 2_838_000_000);

        let b20 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 10_000_000_000,
            optionsverschonung: true,
            reform_scenario: 2,
            ..base_erbstg_input()
        });
        assert!(b20.is_policy_scenario_model);
        assert_eq!(b20.final_tax_cents, 996_000_000);

        let b21 = eval_erbstg_2026(ErbStGInput {
            gemeiner_wert_cents: 10_000_000_000,
            optionsverschonung: true,
            reform_scenario: 3,
            ..base_erbstg_input()
        });
        assert!(b21.is_policy_scenario_model);
        assert_eq!(b21.verschonung_bps, 2_600);
        assert_eq!(b21.final_tax_cents, 2_208_000_000);
    }

    #[test]
    fn test_scan_erbstg_cliff_2026_detects_90m_cliff() {
        let base = ErbStGInput {
            gemeiner_wert_cents: 8_999_999_900,
            optionsverschonung: true,
            ..base_erbstg_input()
        };
        let mut points = [ErbStGScanPoint {
            param_cents: 0,
            beguenstigtes_vermoegen_cents: 0,
            verschonung_bps: 0,
            final_tax_cents: 0,
            effective_tax_rate_bps: 0,
            fails_90_test: false,
            option_20_ok: false,
        }; 4];
        let mut cliffs = [ErbStGCliffEvent {
            prev_param_cents: 0,
            param_cents: 0,
            prev_tax_cents: 0,
            tax_cents: 0,
            delta_tax_cents: 0,
            step_cents: 0,
            marginal_rate_bps: 0,
        }; 4];
        let (pt_n, cliff_n) = scan_erbstg_cliff_2026(
            base,
            ErbStGSweepField::GemeinerWertCents,
            8_999_999_900,
            100,
            3,
            &mut points,
            &mut cliffs,
        );
        assert_eq!(pt_n, 3);
        assert_eq!(cliff_n, 1);
        assert_eq!(cliffs[0].param_cents, 9_000_000_000);
        assert_eq!(cliffs[0].delta_tax_cents, 405_003_000);
    }

    #[test]
    fn test_verbund_13b9_and_erbstg_corner_saturate_without_wraparound() {
        let zero_e = VerbundEntityInput {
            share_bps: 0,
            gemeiner_wert_cents: 0,
            vw_1_to_4_non_young_cents: 0,
            junges_vw_cents: 0,
            finanzmittel_non_young_cents: 0,
            junge_fm_cents: 0,
            altersvorsorge_cents: 0,
            altersvorsorge_schulden_cents: 0,
            schulden_cents: 0,
            schulden_3y_avg_cents: 0,
        };

        // Two 6e18 Verbund entities sum to 1.2e19 > i64::MAX and must saturate to i64::MAX.
        let two_entity_out = eval_verbund_13b9(Verbund13b9Input {
            entities: [
                VerbundEntityInput {
                    share_bps: 10_000,
                    gemeiner_wert_cents: 6_000_000_000_000_000_000,
                    ..zero_e
                },
                VerbundEntityInput {
                    share_bps: 10_000,
                    gemeiner_wert_cents: 6_000_000_000_000_000_000,
                    ..zero_e
                },
                zero_e,
                zero_e,
            ],
            intercompany_loan_cents: 0,
            intercompany_common_share_bps: 0,
        });
        assert_eq!(two_entity_out.gemeiner_wert_cents, i64::MAX);

        // Four Verbund entities at i64::MAX across all fields must saturate all 10 outputs.
        let max_e = VerbundEntityInput {
            share_bps: 10_000,
            gemeiner_wert_cents: i64::MAX,
            vw_1_to_4_non_young_cents: i64::MAX,
            junges_vw_cents: i64::MAX,
            finanzmittel_non_young_cents: i64::MAX,
            junge_fm_cents: i64::MAX,
            altersvorsorge_cents: i64::MAX,
            altersvorsorge_schulden_cents: i64::MAX,
            schulden_cents: i64::MAX,
            schulden_3y_avg_cents: i64::MAX,
        };
        let four_max_out = eval_verbund_13b9(Verbund13b9Input {
            entities: [max_e, max_e, max_e, max_e],
            intercompany_loan_cents: i64::MAX,
            intercompany_common_share_bps: 10_000,
        });
        assert_eq!(four_max_out.gemeiner_wert_cents, i64::MAX);
        assert_eq!(four_max_out.vw_1_to_4_non_young_cents, i64::MAX);
        assert_eq!(four_max_out.junges_vw_cents, i64::MAX);
        assert_eq!(four_max_out.finanzmittel_non_young_cents, i64::MAX);
        assert_eq!(four_max_out.junge_fm_cents, i64::MAX);
        assert_eq!(four_max_out.altersvorsorge_cents, i64::MAX);
        assert_eq!(four_max_out.altersvorsorge_schulden_cents, i64::MAX);
        assert_eq!(four_max_out.schulden_cents, i64::MAX);
        assert_eq!(four_max_out.schulden_3y_avg_cents, i64::MAX);
        assert_eq!(four_max_out.eliminated_loan_cents, i64::MAX);

        // Extreme ErbStG inputs across all reform scenarios must saturate rather than wrap negative.
        for scenario in 0..=3 {
            let out = eval_erbstg_2026(ErbStGInput {
                gemeiner_wert_cents: i64::MAX,
                non_business_net_cents: i64::MAX,
                prior_10y_total_cents: i64::MAX,
                reform_scenario: scenario,
                ..base_erbstg_input()
            });
            assert_eq!(out.taxable_erwerb_cents, i64::MAX);
            assert!(out.tarif_tax_cents >= 0);
            assert!(out.final_tax_cents >= 0);
            assert!(out.private_benchmark_tax_cents >= 0);
        }
    }

    fn eval_erbstg_2026_reference_2x2(input: ErbStGInput) -> ErbStGOutput {
        let primary_hz = input.hauptzweck_kleene != 2;
        let primary_vw = input.vorweg_practice_kleene != 2;
        let primary = eval_erbstg_corner(input, primary_hz, primary_vw);

        let mut tax_low = primary.final_tax_cents;
        let mut tax_high = primary.final_tax_cents;
        let mut beg_low = primary.beguenstigtes_vermoegen_cents;
        let mut beg_high = primary.beguenstigtes_vermoegen_cents;

        let hz_opts: [bool; 2] = match input.hauptzweck_kleene {
            0 => [true, true],
            2 => [false, false],
            _ => [false, true],
        };
        let vw_opts: [bool; 2] = match input.vorweg_practice_kleene {
            0 => [true, true],
            2 => [false, false],
            _ => [false, true],
        };

        for &hz in &hz_opts {
            for &vw in &vw_opts {
                let c = eval_erbstg_corner(input, hz, vw);
                if c.final_tax_cents < tax_low {
                    tax_low = c.final_tax_cents;
                }
                if c.final_tax_cents > tax_high {
                    tax_high = c.final_tax_cents;
                }
                if c.beguenstigtes_vermoegen_cents < beg_low {
                    beg_low = c.beguenstigtes_vermoegen_cents;
                }
                if c.beguenstigtes_vermoegen_cents > beg_high {
                    beg_high = c.beguenstigtes_vermoegen_cents;
                }
            }
        }

        let gw = max_i128(0, input.gemeiner_wert_cents as i128);
        let non_biz_net = max_i128(0, input.non_business_net_cents as i128);
        let total_gross_wealth = gw + non_biz_net;

        let effective_tax_rate_bps = if total_gross_wealth > 0 {
            saturating_i128_to_i64(nonneg_div(
                (primary.final_tax_cents as i128) * 10_000,
                total_gross_wealth,
            ))
        } else {
            0
        };

        let stkl = if input.steuerklasse <= 1 {
            1
        } else if input.steuerklasse == 2 {
            2
        } else {
            3
        };
        let exemption = sec_16_exemption(stkl, input.personal_exemption_kind);
        let prior_10y_total = max_i128(0, input.prior_10y_total_cents as i128);
        let prior_10y_actual = max_i128(0, input.prior_10y_actual_tax_cents as i128);
        let (_, private_benchmark_tax) = sec_14_tariff(
            total_gross_wealth,
            prior_10y_total,
            prior_10y_actual,
            stkl,
            exemption,
        );
        let private_benchmark_tax_cents = saturating_i128_to_i64(private_benchmark_tax);
        let tax_privilege_delta_cents = private_benchmark_tax_cents - primary.final_tax_cents;

        ErbStGOutput {
            beguenstigtes_vermoegen_cents: primary.beguenstigtes_vermoegen_cents,
            beg_after_vorweg_cents: primary.beg_after_vorweg_cents,
            harmful_vw_cents: primary.harmful_vw_cents,
            verschonung_bps: primary.verschonung_bps,
            abzugsbetrag_cents: primary.abzugsbetrag_cents,
            taxable_beg_cents: primary.taxable_beg_cents,
            taxable_erwerb_cents: primary.taxable_erwerb_cents,
            tarif_tax_cents: primary.tarif_tax_cents,
            entlastung_19a_cents: primary.entlastung_19a_cents,
            erlass_28a_cents: primary.erlass_28a_cents,
            final_tax_cents: primary.final_tax_cents,
            tax_low_cents: tax_low,
            tax_high_cents: tax_high,
            beg_low_cents: beg_low,
            beg_high_cents: beg_high,
            effective_tax_rate_bps,
            private_benchmark_tax_cents,
            tax_privilege_delta_cents,
            fails_90_test: primary.fails_90_test,
            option_20_ok: primary.option_20_ok,
            penumbra_active: (tax_low != tax_high) || (beg_low != beg_high),
            art3_gg_privilege_witness: tax_privilege_delta_cents > 0,
            is_policy_scenario_model: input.reform_scenario != 0,
        }
    }

    #[test]
    fn test_eval_erbstg_2026_kleene_flag_matrix_parity() {
        // Input where both hauptzweck_kleene (BFH II R 49/21 + 15% FM allowance)
        // and vorweg_practice_kleene (§ 13a Abs. 9 Vorwegabschlag) alter tax & beg.
        let base = ErbStGInput {
            gemeiner_wert_cents: 2_000_000_000,
            finanzmittel_non_young_cents: 1_800_000_000,
            schulden_cents: 1_400_000_000,
            ninety_pct_mode: 1,
            optionsverschonung: false,
            vorweg_pct_bps: 3_000,
            non_business_net_cents: 640_000_000,
            ..base_erbstg_input()
        };

        let flags = [-1i64, 0, 1, 2, 3];
        for &hz in &flags {
            for &vw in &flags {
                let input = ErbStGInput {
                    hauptzweck_kleene: hz,
                    vorweg_practice_kleene: vw,
                    ..base
                };
                let got = eval_erbstg_2026(input);
                let expected = eval_erbstg_2026_reference_2x2(input);
                assert_eq!(got, expected, "mismatch for hauptzweck_kleene={hz}, vorweg_practice_kleene={vw}");

                let deterministic = (hz == 0 || hz == 2) && (vw == 0 || vw == 2);
                if deterministic {
                    assert!(!got.penumbra_active);
                    assert_eq!(got.tax_low_cents, got.tax_high_cents);
                    assert_eq!(got.beg_low_cents, got.beg_high_cents);
                }
            }
        }
    }

    #[test]
    fn test_scan_erbstg_cliff_2026_parity_across_all_sweep_fields() {
        let base = ErbStGInput {
            gemeiner_wert_cents: 2_000_000_000,
            vw_1_to_4_non_young_cents: 150_000_000,
            finanzmittel_non_young_cents: 500_000_000,
            schulden_cents: 400_000_000,
            ninety_pct_mode: 1,
            hauptzweck_kleene: 1,
            optionsverschonung: true,
            vorweg_pct_bps: 3_000,
            vorweg_practice_kleene: 1,
            non_business_net_cents: 100_000_000,
            ..base_erbstg_input()
        };

        let zero_pt = ErbStGScanPoint {
            param_cents: 0,
            beguenstigtes_vermoegen_cents: 0,
            verschonung_bps: 0,
            final_tax_cents: 0,
            effective_tax_rate_bps: 0,
            fails_90_test: false,
            option_20_ok: false,
        };
        let zero_cliff = ErbStGCliffEvent {
            prev_param_cents: 0,
            param_cents: 0,
            prev_tax_cents: 0,
            tax_cents: 0,
            delta_tax_cents: 0,
            step_cents: 0,
            marginal_rate_bps: 0,
        };

        let cases = [
            (ErbStGSweepField::GemeinerWertCents, -50_000_000i64, 50_000_000i64, 8usize),
            (ErbStGSweepField::FinanzmittelNonYoungCents, 1_500_000_000i64, 100_000_000i64, 8usize),
            (ErbStGSweepField::Vw1To4NonYoungCents, 350_000_000i64, 25_000_000i64, 8usize),
        ];

        for (field, start_cents, step_cents, steps) in cases {
            let mut points = [zero_pt; 8];
            let mut cliffs = [zero_cliff; 8];
            let (pt_n, _cliff_n) = scan_erbstg_cliff_2026(
                base,
                field,
                start_cents,
                step_cents,
                steps,
                &mut points,
                &mut cliffs,
            );
            assert_eq!(pt_n, steps);
            for (i, pt) in points.iter().enumerate().take(pt_n) {
                let param = start_cents + (i as i64) * step_cents;
                let full = eval_erbstg_sweep_point(base, field, param);
                let direct = eval_erbstg_2026(apply_sweep_field(base, field, param));
                assert_eq!(full, direct);
                assert_eq!(pt.param_cents, param);
                assert_eq!(pt.beguenstigtes_vermoegen_cents, full.beguenstigtes_vermoegen_cents);
                assert_eq!(pt.verschonung_bps, full.verschonung_bps);
                assert_eq!(pt.final_tax_cents, full.final_tax_cents);
                assert_eq!(pt.effective_tax_rate_bps, full.effective_tax_rate_bps);
                assert_eq!(pt.fails_90_test, full.fails_90_test);
                assert_eq!(pt.option_20_ok, full.option_20_ok);
            }
        }

        // Extreme saturation parity: i64::MAX and negative gemeiner_wert_cents
        for start in [i64::MAX, -1_000_000i64] {
            let mut points = [zero_pt; 1];
            let mut cliffs = [zero_cliff; 1];
            let (pt_n, _) = scan_erbstg_cliff_2026(
                ErbStGInput {
                    non_business_net_cents: i64::MAX,
                    ..base
                },
                ErbStGSweepField::GemeinerWertCents,
                start,
                1,
                1,
                &mut points,
                &mut cliffs,
            );
            assert_eq!(pt_n, 1);
            let full = eval_erbstg_sweep_point(
                ErbStGInput {
                    non_business_net_cents: i64::MAX,
                    ..base
                },
                ErbStGSweepField::GemeinerWertCents,
                start,
            );
            assert_eq!(points[0].final_tax_cents, full.final_tax_cents);
            assert_eq!(points[0].effective_tax_rate_bps, full.effective_tax_rate_bps);
            assert_eq!(points[0].beguenstigtes_vermoegen_cents, full.beguenstigtes_vermoegen_cents);
        }
    }
}
