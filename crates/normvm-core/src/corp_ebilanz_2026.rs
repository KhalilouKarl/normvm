// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

pub const GMBHG_5A_MIN_STAMMKAPITAL_CENTS: i64 = 2_500_000;
pub const GMBHG_5A_RESERVE_PCT: i64 = 25;
pub const INSO_17_BGH_LIQUIDITY_GAP_BPS: i64 = 1_000;
pub const INSO_17_BGH_LIQUIDITY_GAP_DAYS: i64 = 21;
pub const INSO_15A_ILLIQUID_MAX_DAYS: i64 = 21;
pub const INSO_15A_OVERINDEBTED_MAX_DAYS: i64 = 42;
pub const UMWSTG_22_LOCKUP_YEARS: i64 = 7;

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Kleene3 {
    CoreFalse = 0,
    Penumbra = 1,
    CoreTrue = 2,
}

impl Kleene3 {
    #[inline]
    pub const fn from_i64(v: i64) -> Self {
        match v {
            0 => Kleene3::CoreFalse,
            2 => Kleene3::CoreTrue,
            _ => Kleene3::Penumbra,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct CorpEBilanzInput {
    pub is_ug_5a: bool,
    pub stammkapital_cents: i64,
    pub total_equity_cents: i64,
    pub free_revenue_reserves_cents: i64,
    pub retained_earnings_cents: i64,
    pub net_income_cents: i64,
    pub planned_dividend_cents: i64,
    pub self_created_intangibles_cents: i64,
    pub dtl_for_intangibles_cents: i64,
    pub dta_total_cents: i64,
    pub dtl_total_cents: i64,
    pub plan_assets_excess_246_cents: i64,
    pub dtl_for_plan_assets_cents: i64,
    pub has_bgav_291: bool,
    pub vollwertig_counterclaim_kleene: i64,
    pub total_assets_insolvency_cents: i64,
    pub total_liabilities_cents: i64,
    pub subordinated_shareholder_loans_39_2_cents: i64,
    pub fortfuehrungsprognose_12m_kleene: i64,
    pub liquidity_gap_bps: i64,
    pub liquidity_gap_days: i64,
    pub drohende_zu_18: bool,
    pub umwstg_22_fmv_cents: i64,
    pub umwstg_22_costs_cents: i64,
    pub umwstg_22_book_cents: i64,
    pub umwstg_22_elapsed_years: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct CorpEBilanzOutput {
    pub ug_mandatory_reserve_5a_cents: i64,
    pub blocked_268_8_cents: i64,
    pub available_pool_268_8_cents: i64,
    pub max_dividend_268_8_cents: i64,
    pub max_dividend_30_low_cents: i64,
    pub max_dividend_30_high_cents: i64,
    pub max_legal_dividend_low_cents: i64,
    pub max_legal_dividend_high_cents: i64,
    pub planned_dividend_legal_low: bool,
    pub planned_dividend_legal_high: bool,
    pub loss_half_capital_49_3: bool,
    pub ug_meeting_5a_4: bool,
    pub overindebted_balance_19: bool,
    pub insolvency_17_illiquid: bool,
    pub insolvency_19_low: bool,
    pub insolvency_19_high: bool,
    pub filing_deadline_days_min: i64,
    pub filing_deadline_days_max: i64,
    pub umwstg_22_einbringungsgewinn_1_cents: i64,
    pub penumbra_active: bool,
}

#[inline]
const fn nonneg_div(val: i128, d: i128) -> i128 {
    if val <= 0 || d <= 0 {
        0
    } else {
        val / d
    }
}

#[inline]
const fn max0(x: i128) -> i128 {
    if x > 0 {
        x
    } else {
        0
    }
}

#[inline]
const fn min0(x: i128) -> i128 {
    if x < 0 {
        x
    } else {
        0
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
const fn clamp_i128(v: i128, lo: i128, hi: i128) -> i128 {
    if v < lo {
        lo
    } else if v > hi {
        hi
    } else {
        v
    }
}

#[inline]
const fn sat_i64(v: i128) -> i64 {
    if v < i64::MIN as i128 {
        i64::MIN
    } else if v > i64::MAX as i128 {
        i64::MAX
    } else {
        v as i64
    }
}

pub const fn eval_corp_ebilanz_2026(input: CorpEBilanzInput) -> CorpEBilanzOutput {
    let stammkapital = input.stammkapital_cents as i128;
    let total_equity = input.total_equity_cents as i128;
    let free_reserves = input.free_revenue_reserves_cents as i128;
    let retained_earnings = input.retained_earnings_cents as i128;
    let net_income = input.net_income_cents as i128;

    // 1. GmbHG § 5a UG mandatory 25% reserve & § 5a(5) €25,000 upgrade cutoff
    let ug_active = input.is_ug_5a && (stammkapital < GMBHG_5A_MIN_STAMMKAPITAL_CENTS as i128);
    let ug_mandatory_reserve_5a = if ug_active {
        let ug_loss_adjusted_base = max0(net_income + min0(retained_earnings));
        nonneg_div(
            ug_loss_adjusted_base * (GMBHG_5A_RESERVE_PCT as i128),
            100,
        )
    } else {
        0
    };

    // 2. HGB § 268(8) payout block (intangibles, net DTA, § 246(2) S. 2 plan assets excess)
    let blocked_intangibles = max0(
        (input.self_created_intangibles_cents as i128) - (input.dtl_for_intangibles_cents as i128),
    );
    let blocked_dta = max0((input.dta_total_cents as i128) - (input.dtl_total_cents as i128));
    let blocked_plan_assets = max0(
        (input.plan_assets_excess_246_cents as i128) - (input.dtl_for_plan_assets_cents as i128),
    );
    let blocked_268_8 = blocked_intangibles + blocked_dta + blocked_plan_assets;

    let available_pool_268_8 =
        max0(free_reserves + retained_earnings + net_income - ug_mandatory_reserve_5a);
    let max_dividend_268_8 = max0(available_pool_268_8 - blocked_268_8);

    // 3. GmbHG § 30(1) capital maintenance + S. 2 BGAV (§ 291 AktG) & Kleene3 counterclaim
    let cap_30_false = max0(total_equity - stammkapital);
    let available_unrestricted = max0(total_equity);
    let cc_kleene = Kleene3::from_i64(input.vollwertig_counterclaim_kleene);

    let max_dividend_30_low = if input.has_bgav_291 || matches!(cc_kleene, Kleene3::CoreTrue) {
        available_unrestricted
    } else {
        cap_30_false
    };
    let max_dividend_30_high = if input.has_bgav_291 || !matches!(cc_kleene, Kleene3::CoreFalse) {
        available_unrestricted
    } else {
        cap_30_false
    };

    let max_legal_dividend_low = min_i128(max_dividend_30_low, max_dividend_268_8);
    let max_legal_dividend_high = min_i128(max_dividend_30_high, max_dividend_268_8);

    let planned = input.planned_dividend_cents as i128;
    let planned_dividend_legal_low = (planned >= 0) && (planned <= max_legal_dividend_low);
    let planned_dividend_legal_high = (planned >= 0) && (planned <= max_legal_dividend_high);

    // 4. GmbHG § 49(3) strict half-capital loss & § 5a(4) meeting on drohende Zahlungsunfähigkeit
    let loss_half_capital_49_3 = total_equity * 2 < stammkapital;
    let ug_meeting_5a_4 = ug_active && input.drohende_zu_18;

    // 5. InsO § 19 & § 39(2) overindebtedness + Kleene3 12m Fortführungsprognose
    let effective_liabilities_19 = max0(
        (input.total_liabilities_cents as i128)
            - max0(input.subordinated_shareholder_loans_39_2_cents as i128),
    );
    let overindebted_balance_19 =
        (input.total_assets_insolvency_cents as i128) < effective_liabilities_19;

    let prog_kleene = Kleene3::from_i64(input.fortfuehrungsprognose_12m_kleene);
    let insolvency_19_low =
        overindebted_balance_19 && matches!(prog_kleene, Kleene3::CoreFalse);
    let insolvency_19_high =
        overindebted_balance_19 && !matches!(prog_kleene, Kleene3::CoreTrue);

    // 6. InsO § 17 (BGH IX ZR 123/04: >= 10% gap & >= 21 days) & § 15a deadlines
    let insolvency_17_illiquid = (input.liquidity_gap_bps >= INSO_17_BGH_LIQUIDITY_GAP_BPS)
        && (input.liquidity_gap_days >= INSO_17_BGH_LIQUIDITY_GAP_DAYS);

    let filing_deadline_days_min = if insolvency_17_illiquid {
        INSO_15A_ILLIQUID_MAX_DAYS
    } else if insolvency_19_low {
        INSO_15A_OVERINDEBTED_MAX_DAYS
    } else {
        0
    };
    let filing_deadline_days_max = if insolvency_17_illiquid {
        INSO_15A_ILLIQUID_MAX_DAYS
    } else if insolvency_19_high {
        INSO_15A_OVERINDEBTED_MAX_DAYS
    } else {
        0
    };

    // 7. UmwStG § 22(1) Einbringungsgewinn I (7-year 1/7 step decay)
    let gain_base = max0(
        (input.umwstg_22_fmv_cents as i128)
            - max0(input.umwstg_22_costs_cents as i128)
            - max0(input.umwstg_22_book_cents as i128),
    );
    let elapsed_clamped = clamp_i128(
        input.umwstg_22_elapsed_years as i128,
        0,
        UMWSTG_22_LOCKUP_YEARS as i128,
    );
    let rem_sevenths = (UMWSTG_22_LOCKUP_YEARS as i128) - elapsed_clamped;
    let umwstg_22_einbringungsgewinn_1 =
        nonneg_div(gain_base * rem_sevenths, UMWSTG_22_LOCKUP_YEARS as i128);

    // 8. Outcome-sensitive Penumbra indicator
    let penumbra_active = (max_dividend_30_low != max_dividend_30_high)
        || (max_legal_dividend_low != max_legal_dividend_high)
        || (filing_deadline_days_min != filing_deadline_days_max);

    CorpEBilanzOutput {
        ug_mandatory_reserve_5a_cents: sat_i64(ug_mandatory_reserve_5a),
        blocked_268_8_cents: sat_i64(blocked_268_8),
        available_pool_268_8_cents: sat_i64(available_pool_268_8),
        max_dividend_268_8_cents: sat_i64(max_dividend_268_8),
        max_dividend_30_low_cents: sat_i64(max_dividend_30_low),
        max_dividend_30_high_cents: sat_i64(max_dividend_30_high),
        max_legal_dividend_low_cents: sat_i64(max_legal_dividend_low),
        max_legal_dividend_high_cents: sat_i64(max_legal_dividend_high),
        planned_dividend_legal_low,
        planned_dividend_legal_high,
        loss_half_capital_49_3,
        ug_meeting_5a_4,
        overindebted_balance_19,
        insolvency_17_illiquid,
        insolvency_19_low,
        insolvency_19_high,
        filing_deadline_days_min,
        filing_deadline_days_max,
        umwstg_22_einbringungsgewinn_1_cents: sat_i64(umwstg_22_einbringungsgewinn_1),
        penumbra_active,
    }
}

#[cfg(test)]
mod tests {
    extern crate std;
    use super::*;
    use std::time::Instant;

    const fn base_input() -> CorpEBilanzInput {
        CorpEBilanzInput {
            is_ug_5a: false,
            stammkapital_cents: 2_500_000,
            total_equity_cents: 2_500_000,
            free_revenue_reserves_cents: 0,
            retained_earnings_cents: 0,
            net_income_cents: 0,
            planned_dividend_cents: 0,
            self_created_intangibles_cents: 0,
            dtl_for_intangibles_cents: 0,
            dta_total_cents: 0,
            dtl_total_cents: 0,
            plan_assets_excess_246_cents: 0,
            dtl_for_plan_assets_cents: 0,
            has_bgav_291: false,
            vollwertig_counterclaim_kleene: 0,
            total_assets_insolvency_cents: 10_000_000,
            total_liabilities_cents: 5_000_000,
            subordinated_shareholder_loans_39_2_cents: 0,
            fortfuehrungsprognose_12m_kleene: 2,
            liquidity_gap_bps: 0,
            liquidity_gap_days: 0,
            drohende_zu_18: false,
            umwstg_22_fmv_cents: 0,
            umwstg_22_costs_cents: 0,
            umwstg_22_book_cents: 0,
            umwstg_22_elapsed_years: 0,
        }
    }

    #[test]
    fn test_golden_fixtures_b3_01_through_b3_16() {
        // B3-01
        let b01 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_equity_cents: 8_500_000,
            free_revenue_reserves_cents: 2_000_000,
            net_income_cents: 4_000_000,
            planned_dividend_cents: 3_000_000,
            self_created_intangibles_cents: 5_000_000,
            dtl_for_intangibles_cents: 1_500_000,
            ..base_input()
        });
        assert_eq!(b01.blocked_268_8_cents, 3_500_000);
        assert_eq!(b01.available_pool_268_8_cents, 6_000_000);
        assert_eq!(b01.max_dividend_268_8_cents, 2_500_000);
        assert_eq!(b01.max_legal_dividend_low_cents, 2_500_000);
        assert!(!b01.planned_dividend_legal_low);
        assert!(!b01.penumbra_active);

        // B3-02
        let b02 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_equity_cents: 7_500_000,
            free_revenue_reserves_cents: 3_000_000,
            net_income_cents: 2_000_000,
            planned_dividend_cents: 1_500_000,
            self_created_intangibles_cents: 1_000_000,
            dtl_for_intangibles_cents: 300_000,
            dta_total_cents: 4_000_000,
            dtl_total_cents: 1_200_000,
            ..base_input()
        });
        assert_eq!(b02.blocked_268_8_cents, 3_500_000);
        assert_eq!(b02.max_legal_dividend_low_cents, 1_500_000);
        assert!(b02.planned_dividend_legal_low);

        // B3-03
        let b03 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_equity_cents: 4_500_000,
            free_revenue_reserves_cents: 1_000_000,
            net_income_cents: 1_000_000,
            planned_dividend_cents: 600_001,
            plan_assets_excess_246_cents: 2_000_000,
            dtl_for_plan_assets_cents: 600_000,
            ..base_input()
        });
        assert_eq!(b03.blocked_268_8_cents, 1_400_000);
        assert_eq!(b03.max_dividend_268_8_cents, 600_000);
        assert!(!b03.planned_dividend_legal_low);

        // B3-04
        let b04 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_equity_cents: 3_000_000,
            free_revenue_reserves_cents: 2_000_000,
            net_income_cents: 500_000,
            planned_dividend_cents: 1_000_000,
            ..base_input()
        });
        assert_eq!(b04.max_dividend_30_low_cents, 500_000);
        assert_eq!(b04.max_legal_dividend_low_cents, 500_000);
        assert!(!b04.planned_dividend_legal_low);

        // B3-05
        let b05 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_equity_cents: 3_000_000,
            free_revenue_reserves_cents: 2_000_000,
            net_income_cents: 500_000,
            planned_dividend_cents: 1_000_000,
            has_bgav_291: true,
            ..base_input()
        });
        assert_eq!(b05.max_dividend_30_low_cents, 3_000_000);
        assert_eq!(b05.max_legal_dividend_low_cents, 2_500_000);
        assert!(b05.planned_dividend_legal_low);

        // B3-06
        let b06 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_equity_cents: 3_000_000,
            free_revenue_reserves_cents: 2_000_000,
            net_income_cents: 500_000,
            planned_dividend_cents: 1_000_000,
            vollwertig_counterclaim_kleene: 1,
            ..base_input()
        });
        assert_eq!(b06.max_dividend_30_low_cents, 500_000);
        assert_eq!(b06.max_dividend_30_high_cents, 3_000_000);
        assert_eq!(b06.max_legal_dividend_low_cents, 500_000);
        assert_eq!(b06.max_legal_dividend_high_cents, 2_500_000);
        assert!(!b06.planned_dividend_legal_low);
        assert!(b06.planned_dividend_legal_high);
        assert!(b06.penumbra_active);

        // B3-07
        let b07 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            is_ug_5a: true,
            stammkapital_cents: 100_000,
            total_equity_cents: 900_000,
            retained_earnings_cents: -200_000,
            net_income_cents: 1_000_000,
            planned_dividend_cents: 600_000,
            drohende_zu_18: true,
            ..base_input()
        });
        assert_eq!(b07.ug_mandatory_reserve_5a_cents, 200_000);
        assert_eq!(b07.available_pool_268_8_cents, 600_000);
        assert_eq!(b07.max_legal_dividend_low_cents, 600_000);
        assert!(b07.planned_dividend_legal_low);
        assert!(b07.ug_meeting_5a_4);

        // B3-08
        let b08 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            is_ug_5a: true,
            stammkapital_cents: 2_500_000,
            total_equity_cents: 4_000_000,
            retained_earnings_cents: 500_000,
            net_income_cents: 1_000_000,
            planned_dividend_cents: 1_500_000,
            drohende_zu_18: true,
            ..base_input()
        });
        assert_eq!(b08.ug_mandatory_reserve_5a_cents, 0);
        assert!(!b08.ug_meeting_5a_4);
        assert_eq!(b08.max_legal_dividend_low_cents, 1_500_000);

        // B3-09
        let b09 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_equity_cents: 1_250_000,
            retained_earnings_cents: -1_250_000,
            ..base_input()
        });
        assert!(!b09.loss_half_capital_49_3);

        // B3-10
        let b10 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_equity_cents: 1_249_999,
            retained_earnings_cents: -1_250_001,
            ..base_input()
        });
        assert!(b10.loss_half_capital_49_3);

        // B3-11
        let b11 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_assets_insolvency_cents: 10_000_000,
            total_liabilities_cents: 12_000_000,
            subordinated_shareholder_loans_39_2_cents: 3_000_000,
            fortfuehrungsprognose_12m_kleene: 0,
            ..base_input()
        });
        assert!(!b11.overindebted_balance_19);
        assert_eq!(b11.filing_deadline_days_min, 0);
        assert_eq!(b11.filing_deadline_days_max, 0);

        // B3-12
        let b12 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_assets_insolvency_cents: 10_000_000,
            total_liabilities_cents: 12_000_000,
            subordinated_shareholder_loans_39_2_cents: 1_000_000,
            fortfuehrungsprognose_12m_kleene: 2,
            ..base_input()
        });
        assert!(b12.overindebted_balance_19);
        assert!(!b12.insolvency_19_low);
        assert!(!b12.insolvency_19_high);
        assert_eq!(b12.filing_deadline_days_max, 0);

        // B3-13
        let b13 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_assets_insolvency_cents: 10_000_000,
            total_liabilities_cents: 12_000_000,
            subordinated_shareholder_loans_39_2_cents: 1_000_000,
            fortfuehrungsprognose_12m_kleene: 1,
            ..base_input()
        });
        assert!(b13.overindebted_balance_19);
        assert!(!b13.insolvency_19_low);
        assert!(b13.insolvency_19_high);
        assert_eq!(b13.filing_deadline_days_min, 0);
        assert_eq!(b13.filing_deadline_days_max, 42);
        assert!(b13.penumbra_active);

        // B3-14
        let b14 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            total_assets_insolvency_cents: 10_000_000,
            total_liabilities_cents: 12_000_000,
            fortfuehrungsprognose_12m_kleene: 0,
            liquidity_gap_bps: 1_000,
            liquidity_gap_days: 21,
            ..base_input()
        });
        assert!(b14.insolvency_17_illiquid);
        assert!(b14.insolvency_19_low);
        assert_eq!(b14.filing_deadline_days_min, 21);
        assert_eq!(b14.filing_deadline_days_max, 21);

        // B3-15
        let b15 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            umwstg_22_fmv_cents: 700_000_000,
            umwstg_22_costs_cents: 10_000_000,
            umwstg_22_book_cents: 200_000_000,
            umwstg_22_elapsed_years: 6,
            ..base_input()
        });
        assert_eq!(b15.umwstg_22_einbringungsgewinn_1_cents, 70_000_000);

        // B3-16
        let b16 = eval_corp_ebilanz_2026(CorpEBilanzInput {
            umwstg_22_fmv_cents: 700_000_000,
            umwstg_22_costs_cents: 10_000_000,
            umwstg_22_book_cents: 200_000_000,
            umwstg_22_elapsed_years: 7,
            ..base_input()
        });
        assert_eq!(b16.umwstg_22_einbringungsgewinn_1_cents, 0);
    }

    #[test]
    fn test_eval_corp_ebilanz_2026_latency_under_50us() {
        let inp = CorpEBilanzInput {
            is_ug_5a: true,
            stammkapital_cents: 100_000,
            total_equity_cents: 900_000,
            retained_earnings_cents: -200_000,
            net_income_cents: 1_000_000,
            vollwertig_counterclaim_kleene: 1,
            fortfuehrungsprognose_12m_kleene: 1,
            umwstg_22_fmv_cents: 700_000_000,
            umwstg_22_costs_cents: 10_000_000,
            umwstg_22_book_cents: 200_000_000,
            umwstg_22_elapsed_years: 3,
            ..base_input()
        };
        let t0 = Instant::now();
        let mut acc: i64 = 0;
        for _ in 0..10_000 {
            let out = eval_corp_ebilanz_2026(std::hint::black_box(inp));
            acc = acc.wrapping_add(out.max_legal_dividend_low_cents);
        }
        let elapsed_ns = t0.elapsed().as_nanos();
        std::hint::black_box(acc);
        let avg_ns = elapsed_ns / 10_000;
        assert!(avg_ns < 50_000, "avg latency {avg_ns} ns exceeded 50 us");
    }
}
