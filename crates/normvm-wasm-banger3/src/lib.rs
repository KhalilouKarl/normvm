// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use normvm_core::corp_ebilanz_2026::{
    eval_corp_ebilanz_2026, CorpEBilanzInput, CorpEBilanzOutput,
};
use normvm_core::xjustiz_ebnf::{parse_xjustiz_rep_clause, XJustizRepOutput};
use serde::{Deserialize, Serialize};
use wasm_bindgen::prelude::*;

#[derive(Serialize)]
struct InputError {
    status: &'static str,
    ok: bool,
    error_name: &'static str,
    message: String,
}

fn input_err(msg: String) -> String {
    serde_json::to_string(&InputError {
        status: "Err",
        ok: false,
        error_name: "InvalidInput",
        message: msg,
    })
    .unwrap_or_else(|_| r#"{"status":"Err","ok":false,"error_name":"InvalidInput"}"#.to_string())
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct CorpEBilanzInputDto {
    is_ug_5a: bool,
    stammkapital_cents: i64,
    total_equity_cents: i64,
    free_revenue_reserves_cents: i64,
    retained_earnings_cents: i64,
    net_income_cents: i64,
    planned_dividend_cents: i64,
    self_created_intangibles_cents: i64,
    dtl_for_intangibles_cents: i64,
    dta_total_cents: i64,
    dtl_total_cents: i64,
    plan_assets_excess_246_cents: i64,
    dtl_for_plan_assets_cents: i64,
    has_bgav_291: bool,
    vollwertig_counterclaim_kleene: i64,
    total_assets_insolvency_cents: i64,
    total_liabilities_cents: i64,
    subordinated_shareholder_loans_39_2_cents: i64,
    fortfuehrungsprognose_12m_kleene: i64,
    liquidity_gap_bps: i64,
    liquidity_gap_days: i64,
    drohende_zu_18: bool,
    umwstg_22_fmv_cents: i64,
    umwstg_22_costs_cents: i64,
    umwstg_22_book_cents: i64,
    umwstg_22_elapsed_years: i64,
}

impl From<CorpEBilanzInputDto> for CorpEBilanzInput {
    fn from(d: CorpEBilanzInputDto) -> Self {
        Self {
            is_ug_5a: d.is_ug_5a,
            stammkapital_cents: d.stammkapital_cents,
            total_equity_cents: d.total_equity_cents,
            free_revenue_reserves_cents: d.free_revenue_reserves_cents,
            retained_earnings_cents: d.retained_earnings_cents,
            net_income_cents: d.net_income_cents,
            planned_dividend_cents: d.planned_dividend_cents,
            self_created_intangibles_cents: d.self_created_intangibles_cents,
            dtl_for_intangibles_cents: d.dtl_for_intangibles_cents,
            dta_total_cents: d.dta_total_cents,
            dtl_total_cents: d.dtl_total_cents,
            plan_assets_excess_246_cents: d.plan_assets_excess_246_cents,
            dtl_for_plan_assets_cents: d.dtl_for_plan_assets_cents,
            has_bgav_291: d.has_bgav_291,
            vollwertig_counterclaim_kleene: d.vollwertig_counterclaim_kleene,
            total_assets_insolvency_cents: d.total_assets_insolvency_cents,
            total_liabilities_cents: d.total_liabilities_cents,
            subordinated_shareholder_loans_39_2_cents: d.subordinated_shareholder_loans_39_2_cents,
            fortfuehrungsprognose_12m_kleene: d.fortfuehrungsprognose_12m_kleene,
            liquidity_gap_bps: d.liquidity_gap_bps,
            liquidity_gap_days: d.liquidity_gap_days,
            drohende_zu_18: d.drohende_zu_18,
            umwstg_22_fmv_cents: d.umwstg_22_fmv_cents,
            umwstg_22_costs_cents: d.umwstg_22_costs_cents,
            umwstg_22_book_cents: d.umwstg_22_book_cents,
            umwstg_22_elapsed_years: d.umwstg_22_elapsed_years,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct CorpEBilanzOutputDto {
    ug_mandatory_reserve_5a_cents: i64,
    blocked_268_8_cents: i64,
    available_pool_268_8_cents: i64,
    max_dividend_268_8_cents: i64,
    max_dividend_30_low_cents: i64,
    max_dividend_30_high_cents: i64,
    max_legal_dividend_low_cents: i64,
    max_legal_dividend_high_cents: i64,
    planned_dividend_legal_low: bool,
    planned_dividend_legal_high: bool,
    loss_half_capital_49_3: bool,
    ug_meeting_5a_4: bool,
    overindebted_balance_19: bool,
    insolvency_17_illiquid: bool,
    insolvency_19_low: bool,
    insolvency_19_high: bool,
    filing_deadline_days_min: i64,
    filing_deadline_days_max: i64,
    umwstg_22_einbringungsgewinn_1_cents: i64,
    penumbra_active: bool,
}

impl From<CorpEBilanzOutput> for CorpEBilanzOutputDto {
    fn from(o: CorpEBilanzOutput) -> Self {
        Self {
            ug_mandatory_reserve_5a_cents: o.ug_mandatory_reserve_5a_cents,
            blocked_268_8_cents: o.blocked_268_8_cents,
            available_pool_268_8_cents: o.available_pool_268_8_cents,
            max_dividend_268_8_cents: o.max_dividend_268_8_cents,
            max_dividend_30_low_cents: o.max_dividend_30_low_cents,
            max_dividend_30_high_cents: o.max_dividend_30_high_cents,
            max_legal_dividend_low_cents: o.max_legal_dividend_low_cents,
            max_legal_dividend_high_cents: o.max_legal_dividend_high_cents,
            planned_dividend_legal_low: o.planned_dividend_legal_low,
            planned_dividend_legal_high: o.planned_dividend_legal_high,
            loss_half_capital_49_3: o.loss_half_capital_49_3,
            ug_meeting_5a_4: o.ug_meeting_5a_4,
            overindebted_balance_19: o.overindebted_balance_19,
            insolvency_17_illiquid: o.insolvency_17_illiquid,
            insolvency_19_low: o.insolvency_19_low,
            insolvency_19_high: o.insolvency_19_high,
            filing_deadline_days_min: o.filing_deadline_days_min,
            filing_deadline_days_max: o.filing_deadline_days_max,
            umwstg_22_einbringungsgewinn_1_cents: o.umwstg_22_einbringungsgewinn_1_cents,
            penumbra_active: o.penumbra_active,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct XJustizRepInputDto {
    clause_text: String,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct XJustizRepOutputDto {
    status: String,
    authority_mode: String,
    exempt_181: String,
    abstain_reason: String,
    matched_rule_id: String,
}

impl From<XJustizRepOutput> for XJustizRepOutputDto {
    fn from(o: XJustizRepOutput) -> Self {
        Self {
            status: o.status,
            authority_mode: o.authority_mode,
            exempt_181: o.exempt_181,
            abstain_reason: o.abstain_reason,
            matched_rule_id: o.matched_rule_id,
        }
    }
}

#[derive(Serialize)]
struct PresetsB3Response {
    hgb_268_8_intangibles_block: CorpEBilanzInputDto,
    gmbhg_30_penumbra_counterclaim: CorpEBilanzInputDto,
    gmbhg_5a_ug_reserve_and_meeting: CorpEBilanzInputDto,
    inso_19_39_2_penumbra_prognose: CorpEBilanzInputDto,
    inso_17_illiquid_dominates_19: CorpEBilanzInputDto,
    umwstg_22_year6_clawback: CorpEBilanzInputDto,
    xjustiz_sole_exempt_181: XJustizRepInputDto,
    xjustiz_joint_gf_oder_prok_exempt: XJustizRepInputDto,
    xjustiz_carveout_abstain: XJustizRepInputDto,
    xjustiz_cap_abstain: XJustizRepInputDto,
}

const fn base_ebilanz_dto() -> CorpEBilanzInputDto {
    CorpEBilanzInputDto {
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

#[wasm_bindgen]
pub fn eval_corp_ebilanz_2026_json(input_json: &str) -> String {
    let dto: CorpEBilanzInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid CorpEBilanzInput JSON: {e}")),
    };
    let out: CorpEBilanzOutputDto = eval_corp_ebilanz_2026(dto.into()).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn parse_xjustiz_rep_clause_json(input_json: &str) -> String {
    let dto: XJustizRepInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid XJustizRepInput JSON: {e}")),
    };
    let out: XJustizRepOutputDto = parse_xjustiz_rep_clause(&dto.clause_text).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn default_presets_b3_json() -> String {
    let presets = PresetsB3Response {
        hgb_268_8_intangibles_block: CorpEBilanzInputDto {
            total_equity_cents: 8_500_000,
            free_revenue_reserves_cents: 2_000_000,
            net_income_cents: 4_000_000,
            planned_dividend_cents: 3_000_000,
            self_created_intangibles_cents: 5_000_000,
            dtl_for_intangibles_cents: 1_500_000,
            ..base_ebilanz_dto()
        },
        gmbhg_30_penumbra_counterclaim: CorpEBilanzInputDto {
            total_equity_cents: 3_000_000,
            free_revenue_reserves_cents: 2_000_000,
            net_income_cents: 500_000,
            planned_dividend_cents: 1_000_000,
            vollwertig_counterclaim_kleene: 1,
            ..base_ebilanz_dto()
        },
        gmbhg_5a_ug_reserve_and_meeting: CorpEBilanzInputDto {
            is_ug_5a: true,
            stammkapital_cents: 100_000,
            total_equity_cents: 900_000,
            retained_earnings_cents: -200_000,
            net_income_cents: 1_000_000,
            planned_dividend_cents: 600_000,
            drohende_zu_18: true,
            ..base_ebilanz_dto()
        },
        inso_19_39_2_penumbra_prognose: CorpEBilanzInputDto {
            total_assets_insolvency_cents: 10_000_000,
            total_liabilities_cents: 12_000_000,
            subordinated_shareholder_loans_39_2_cents: 1_000_000,
            fortfuehrungsprognose_12m_kleene: 1,
            ..base_ebilanz_dto()
        },
        inso_17_illiquid_dominates_19: CorpEBilanzInputDto {
            total_assets_insolvency_cents: 10_000_000,
            total_liabilities_cents: 12_000_000,
            fortfuehrungsprognose_12m_kleene: 0,
            liquidity_gap_bps: 1_000,
            liquidity_gap_days: 21,
            ..base_ebilanz_dto()
        },
        umwstg_22_year6_clawback: CorpEBilanzInputDto {
            umwstg_22_fmv_cents: 700_000_000,
            umwstg_22_costs_cents: 10_000_000,
            umwstg_22_book_cents: 200_000_000,
            umwstg_22_elapsed_years: 6,
            ..base_ebilanz_dto()
        },
        xjustiz_sole_exempt_181: XJustizRepInputDto {
            clause_text: "Einzelvertretungsberechtigt; mit der Befugnis, im Namen der Gesellschaft mit sich im eigenen Namen oder als Vertreter eines Dritten Rechtsgeschäfte abzuschließen.".to_string(),
        },
        xjustiz_joint_gf_oder_prok_exempt: XJustizRepInputDto {
            clause_text: "Gesamtvertretungsberechtigt mit einem anderen Geschäftsführer oder einem Prokuristen; von den Beschränkungen des § 181 BGB befreit.".to_string(),
        },
        xjustiz_carveout_abstain: XJustizRepInputDto {
            clause_text: "Einzelvertretungsberechtigt, mit Ausnahme von Grundstücksgeschäften; von den Beschränkungen des § 181 BGB befreit.".to_string(),
        },
        xjustiz_cap_abstain: XJustizRepInputDto {
            clause_text: "Einzelvertretungsberechtigt bis zu einem Geschäftswert von 50.000 EUR.".to_string(),
        },
    };
    serde_json::to_string(&presets).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn version() -> String {
    concat!(env!("CARGO_PKG_NAME"), " ", env!("CARGO_PKG_VERSION")).to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_wasm_b3_endpoints_and_presets() {
        assert_eq!(version(), "normvm-wasm-banger3 0.1.0");

        let presets_str = default_presets_b3_json();
        let presets: serde_json::Value = serde_json::from_str(&presets_str).unwrap();

        let b01_in = presets["hgb_268_8_intangibles_block"].to_string();
        let b01_out: serde_json::Value =
            serde_json::from_str(&eval_corp_ebilanz_2026_json(&b01_in)).unwrap();
        assert_eq!(b01_out["blocked_268_8_cents"], 3_500_000);
        assert_eq!(b01_out["max_legal_dividend_low_cents"], 2_500_000);
        assert_eq!(b01_out["planned_dividend_legal_low"], false);

        let b06_in = presets["gmbhg_30_penumbra_counterclaim"].to_string();
        let b06_out: serde_json::Value =
            serde_json::from_str(&eval_corp_ebilanz_2026_json(&b06_in)).unwrap();
        assert_eq!(b06_out["penumbra_active"], true);
        assert_eq!(b06_out["max_legal_dividend_low_cents"], 500_000);
        assert_eq!(b06_out["max_legal_dividend_high_cents"], 2_500_000);

        let b15_in = presets["umwstg_22_year6_clawback"].to_string();
        let b15_out: serde_json::Value =
            serde_json::from_str(&eval_corp_ebilanz_2026_json(&b15_in)).unwrap();
        assert_eq!(b15_out["umwstg_22_einbringungsgewinn_1_cents"], 70_000_000);

        let xj1_in = presets["xjustiz_sole_exempt_181"].to_string();
        let xj1_out: serde_json::Value =
            serde_json::from_str(&parse_xjustiz_rep_clause_json(&xj1_in)).unwrap();
        assert_eq!(xj1_out["status"], "PARSED");
        assert_eq!(xj1_out["authority_mode"], "ALLEIN");
        assert_eq!(xj1_out["exempt_181"], "EXEMPT");
        assert_eq!(xj1_out["matched_rule_id"], "EBNF_ALLEIN_EXEMPT181");

        let xj3_in = presets["xjustiz_carveout_abstain"].to_string();
        let xj3_out: serde_json::Value =
            serde_json::from_str(&parse_xjustiz_rep_clause_json(&xj3_in)).unwrap();
        assert_eq!(xj3_out["status"], "UNPARSED_ABSTAIN");
        assert_eq!(xj3_out["matched_rule_id"], "ABSTAIN_CARVEOUT");
    }
}
