// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use normvm_core::cluster1_inso::{
    eval_director_insolvency_2026, scan_cluster1_phase_grid, synthesize_survival_plan_c1,
    DirectorInsolvencyInput, DirectorInsolvencyOutput, PhaseGridCell, PhaseGridRequest,
    PhaseGridResult, SurvivalPlanOutput,
};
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

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct DirectorInsolvencyInputDto {
    due_obligations_cents: i64,
    liquid_assets_3w_cents: i64,
    liquidity_gap_duration_days: i64,
    assets_cents: i64,
    liabilities_cents: i64,
    subordinated_loans_19_2_cents: i64,
    fortfuehrungsprognose_positive: bool,
    share_capital_cents: i64,
    equity_cents: i64,
    upstream_payment_cents: i64,
    upstream_adequate_consideration: bool,
    charter_authorizes_upstream: bool,
    trigger_year: i64,
    trigger_month: i64,
    trigger_day: i64,
    days_since_insolvency: i64,
    holiday_mask: i64,
    petition_filed: bool,
    provisional_admin_appointed: bool,
    provisional_admin_consent: bool,
    restructuring_measures_viable: bool,
    restructuring_plan_certified: bool,
    sv_contribution_due_cents: i64,
    sv_due_date_contested: bool,
    tax_claim_due_cents: i64,
    self_disclosure_266a6_filed: bool,
    insolvency_opened_or_non_fault_rejection: bool,
    as_of_ymd: i64,
    epistemic_mode: i64,
    enable_layer_b: bool,
    enable_layer_c: bool,
    sorgfalt_epistemic: i64,
    disclosure_266a6_epistemic: i64,
    upstream_consideration_epistemic: i64,
    creditor_deferral_epistemic: i64,
}

impl From<DirectorInsolvencyInputDto> for DirectorInsolvencyInput {
    fn from(d: DirectorInsolvencyInputDto) -> Self {
        Self {
            due_obligations_cents: d.due_obligations_cents,
            liquid_assets_3w_cents: d.liquid_assets_3w_cents,
            liquidity_gap_duration_days: d.liquidity_gap_duration_days,
            assets_cents: d.assets_cents,
            liabilities_cents: d.liabilities_cents,
            subordinated_loans_19_2_cents: d.subordinated_loans_19_2_cents,
            fortfuehrungsprognose_positive: d.fortfuehrungsprognose_positive,
            share_capital_cents: d.share_capital_cents,
            equity_cents: d.equity_cents,
            upstream_payment_cents: d.upstream_payment_cents,
            upstream_adequate_consideration: d.upstream_adequate_consideration,
            charter_authorizes_upstream: d.charter_authorizes_upstream,
            trigger_year: d.trigger_year,
            trigger_month: d.trigger_month,
            trigger_day: d.trigger_day,
            days_since_insolvency: d.days_since_insolvency,
            holiday_mask: d.holiday_mask,
            petition_filed: d.petition_filed,
            provisional_admin_appointed: d.provisional_admin_appointed,
            provisional_admin_consent: d.provisional_admin_consent,
            restructuring_measures_viable: d.restructuring_measures_viable,
            restructuring_plan_certified: d.restructuring_plan_certified,
            sv_contribution_due_cents: d.sv_contribution_due_cents,
            sv_due_date_contested: d.sv_due_date_contested,
            tax_claim_due_cents: d.tax_claim_due_cents,
            self_disclosure_266a6_filed: d.self_disclosure_266a6_filed,
            insolvency_opened_or_non_fault_rejection: d.insolvency_opened_or_non_fault_rejection,
            as_of_ymd: d.as_of_ymd,
            epistemic_mode: d.epistemic_mode,
            enable_layer_b: d.enable_layer_b,
            enable_layer_c: d.enable_layer_c,
            sorgfalt_epistemic: d.sorgfalt_epistemic,
            disclosure_266a6_epistemic: d.disclosure_266a6_epistemic,
            upstream_consideration_epistemic: d.upstream_consideration_epistemic,
            creditor_deferral_epistemic: d.creditor_deferral_epistemic,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct DirectorInsolvencyOutputDto {
    liquidity_gap_cents: i64,
    liquidity_gap_bps: i64,
    gap_ge_10pct: bool,
    liquidity_margin_cents: i64,
    illiquid_17: bool,
    over_indebted_19: bool,
    insolvency_occurred: bool,
    hgb_268_3_uncovered_deficit: bool,
    gmbhg_49_3_half_capital_loss: bool,
    gmbhg_30_stammkapital_breach: bool,
    stammkapital_margin_cents: i64,
    half_capital_margin_cents: i64,
    base_limit_days: i64,
    raw_deadline_ymd: i64,
    shifted_deadline_ymd: i64,
    bgb193_shift_days: i64,
    filing_margin_days_strict: i64,
    filing_margin_days_shifted: i64,
    pre_saninsfog_regime: bool,
    charter_clause_defeated_by_statute: bool,
    ctd_266a6_active: bool,
    safe_corners_sv_count: i64,
    double_bind_corners_count: i64,
    tax_shield_corners_count: i64,
    upstream_liable_corners_count: i64,
    universally_safe_all_32_corners: bool,
    sv_double_bind_strict: bool,
    sv_double_bind_possible: bool,
    deontic_sv_strict_double_bind: bool,
    deontic_sv_possible_double_bind: bool,
    deontic_tax_shielded_strict: bool,
    deontic_upstream_forbidden_strict: bool,
    horty_illiquidity_cls: i64,
    horty_sorgfalt_cls: i64,
    horty_sorgfalt_delta_cost: i64,
    horty_criminal_cls: i64,
    missing_evidence_mask: i64,
    missing_evidence_count: i64,
}

impl From<DirectorInsolvencyOutput> for DirectorInsolvencyOutputDto {
    fn from(o: DirectorInsolvencyOutput) -> Self {
        Self {
            liquidity_gap_cents: o.liquidity_gap_cents,
            liquidity_gap_bps: o.liquidity_gap_bps,
            gap_ge_10pct: o.gap_ge_10pct,
            liquidity_margin_cents: o.liquidity_margin_cents,
            illiquid_17: o.illiquid_17,
            over_indebted_19: o.over_indebted_19,
            insolvency_occurred: o.insolvency_occurred,
            hgb_268_3_uncovered_deficit: o.hgb_268_3_uncovered_deficit,
            gmbhg_49_3_half_capital_loss: o.gmbhg_49_3_half_capital_loss,
            gmbhg_30_stammkapital_breach: o.gmbhg_30_stammkapital_breach,
            stammkapital_margin_cents: o.stammkapital_margin_cents,
            half_capital_margin_cents: o.half_capital_margin_cents,
            base_limit_days: o.base_limit_days,
            raw_deadline_ymd: o.raw_deadline_ymd,
            shifted_deadline_ymd: o.shifted_deadline_ymd,
            bgb193_shift_days: o.bgb193_shift_days,
            filing_margin_days_strict: o.filing_margin_days_strict,
            filing_margin_days_shifted: o.filing_margin_days_shifted,
            pre_saninsfog_regime: o.pre_saninsfog_regime,
            charter_clause_defeated_by_statute: o.charter_clause_defeated_by_statute,
            ctd_266a6_active: o.ctd_266a6_active,
            safe_corners_sv_count: o.safe_corners_sv_count,
            double_bind_corners_count: o.double_bind_corners_count,
            tax_shield_corners_count: o.tax_shield_corners_count,
            upstream_liable_corners_count: o.upstream_liable_corners_count,
            universally_safe_all_32_corners: o.universally_safe_all_32_corners,
            sv_double_bind_strict: o.sv_double_bind_strict,
            sv_double_bind_possible: o.sv_double_bind_possible,
            deontic_sv_strict_double_bind: o.deontic_sv_strict_double_bind,
            deontic_sv_possible_double_bind: o.deontic_sv_possible_double_bind,
            deontic_tax_shielded_strict: o.deontic_tax_shielded_strict,
            deontic_upstream_forbidden_strict: o.deontic_upstream_forbidden_strict,
            horty_illiquidity_cls: o.horty_illiquidity_cls,
            horty_sorgfalt_cls: o.horty_sorgfalt_cls,
            horty_sorgfalt_delta_cost: o.horty_sorgfalt_delta_cost,
            horty_criminal_cls: o.horty_criminal_cls,
            missing_evidence_mask: o.missing_evidence_mask,
            missing_evidence_count: o.missing_evidence_count,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct SurvivalPlanOutputDto {
    found: bool,
    action_mask: i64,
    total_cost_cents: i64,
    safe_corners_before: i64,
    safe_corners_after: i64,
    double_bind_corners_after: i64,
    universally_safe_after: bool,
}

impl From<SurvivalPlanOutput> for SurvivalPlanOutputDto {
    fn from(o: SurvivalPlanOutput) -> Self {
        Self {
            found: o.found,
            action_mask: o.action_mask,
            total_cost_cents: o.total_cost_cents,
            safe_corners_before: o.safe_corners_before,
            safe_corners_after: o.safe_corners_after,
            double_bind_corners_after: o.double_bind_corners_after,
            universally_safe_after: o.universally_safe_after,
        }
    }
}

const fn default_max_day() -> i64 {
    45
}
const fn default_day_step() -> i64 {
    3
}
const fn default_max_gap_bps() -> i64 {
    2000
}
const fn default_bps_step() -> i64 {
    100
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridRequestDto {
    base_input: DirectorInsolvencyInputDto,
    #[serde(default = "default_max_day")]
    max_day: i64,
    #[serde(default = "default_day_step")]
    day_step: i64,
    #[serde(default = "default_max_gap_bps")]
    max_gap_bps: i64,
    #[serde(default = "default_bps_step")]
    bps_step: i64,
}

impl From<PhaseGridRequestDto> for PhaseGridRequest {
    fn from(d: PhaseGridRequestDto) -> Self {
        Self {
            base_input: d.base_input.into(),
            max_day: d.max_day,
            day_step: d.day_step,
            max_gap_bps: d.max_gap_bps,
            bps_step: d.bps_step,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridCellDto {
    days_since_insolvency: i64,
    gap_bps: i64,
    illiquid_17: bool,
    insolvency_occurred: bool,
    safe_corners_sv_count: i64,
    double_bind_corners_count: i64,
    tax_shield_corners_count: i64,
    upstream_liable_corners_count: i64,
    universally_safe_all_32_corners: bool,
    sv_double_bind_strict: bool,
    sv_double_bind_possible: bool,
    deontic_sv_strict_double_bind: bool,
    deontic_sv_possible_double_bind: bool,
    horty_sorgfalt_cls: i64,
}

impl From<PhaseGridCell> for PhaseGridCellDto {
    fn from(c: PhaseGridCell) -> Self {
        Self {
            days_since_insolvency: c.days_since_insolvency,
            gap_bps: c.gap_bps,
            illiquid_17: c.illiquid_17,
            insolvency_occurred: c.insolvency_occurred,
            safe_corners_sv_count: c.safe_corners_sv_count,
            double_bind_corners_count: c.double_bind_corners_count,
            tax_shield_corners_count: c.tax_shield_corners_count,
            upstream_liable_corners_count: c.upstream_liable_corners_count,
            universally_safe_all_32_corners: c.universally_safe_all_32_corners,
            sv_double_bind_strict: c.sv_double_bind_strict,
            sv_double_bind_possible: c.sv_double_bind_possible,
            deontic_sv_strict_double_bind: c.deontic_sv_strict_double_bind,
            deontic_sv_possible_double_bind: c.deontic_sv_possible_double_bind,
            horty_sorgfalt_cls: c.horty_sorgfalt_cls,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridResultDto {
    day_values: Vec<i64>,
    bps_values: Vec<i64>,
    cells: Vec<PhaseGridCellDto>,
    total_cells: i64,
    universally_safe_cells: i64,
    strict_double_bind_cells: i64,
    possible_double_bind_cells: i64,
    cliff_10pct_bps: i64,
    cliff_deadline_days: i64,
}

impl From<PhaseGridResult> for PhaseGridResultDto {
    fn from(r: PhaseGridResult) -> Self {
        Self {
            day_values: r.day_values,
            bps_values: r.bps_values,
            cells: r.cells.into_iter().map(Into::into).collect(),
            total_cells: r.total_cells,
            universally_safe_cells: r.universally_safe_cells,
            strict_double_bind_cells: r.strict_double_bind_cells,
            possible_double_bind_cells: r.possible_double_bind_cells,
            cliff_10pct_bps: r.cliff_10pct_bps,
            cliff_deadline_days: r.cliff_deadline_days,
        }
    }
}

const fn default_c1_01_dto() -> DirectorInsolvencyInputDto {
    DirectorInsolvencyInputDto {
        due_obligations_cents: 10_000_000,
        liquid_assets_3w_cents: 8_500_000,
        liquidity_gap_duration_days: 25,
        assets_cents: 50_000_000,
        liabilities_cents: 40_000_000,
        subordinated_loans_19_2_cents: 0,
        fortfuehrungsprognose_positive: true,
        share_capital_cents: 2_500_000,
        equity_cents: 10_000_000,
        upstream_payment_cents: 0,
        upstream_adequate_consideration: false,
        charter_authorizes_upstream: false,
        trigger_year: 2026,
        trigger_month: 5,
        trigger_day: 14,
        days_since_insolvency: 10,
        holiday_mask: 0,
        petition_filed: false,
        provisional_admin_appointed: false,
        provisional_admin_consent: false,
        restructuring_measures_viable: true,
        restructuring_plan_certified: false,
        sv_contribution_due_cents: 2_000_000,
        sv_due_date_contested: false,
        tax_claim_due_cents: 1_500_000,
        self_disclosure_266a6_filed: false,
        insolvency_opened_or_non_fault_rejection: true,
        as_of_ymd: 20_261_209,
        epistemic_mode: 1,
        enable_layer_b: true,
        enable_layer_c: true,
        sorgfalt_epistemic: 3,
        disclosure_266a6_epistemic: 3,
        upstream_consideration_epistemic: 0,
        creditor_deferral_epistemic: 0,
    }
}

#[wasm_bindgen]
pub fn eval_director_insolvency_json(input_json: &str) -> String {
    let dto: DirectorInsolvencyInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid DirectorInsolvencyInput JSON: {e}")),
    };
    let out: DirectorInsolvencyOutputDto = eval_director_insolvency_2026(dto.into()).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn synthesize_survival_plan_json(input_json: &str) -> String {
    let dto: DirectorInsolvencyInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid DirectorInsolvencyInput JSON: {e}")),
    };
    let out: SurvivalPlanOutputDto = synthesize_survival_plan_c1(dto.into()).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn scan_cluster1_phase_grid_json(input_json: &str) -> String {
    let dto: PhaseGridRequestDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid PhaseGridRequest JSON: {e}")),
    };
    let out: PhaseGridResultDto = scan_cluster1_phase_grid(dto.into()).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn default_c1_01_json() -> String {
    serde_json::to_string(&default_c1_01_dto()).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn version() -> String {
    concat!(env!("CARGO_PKG_NAME"), " ", env!("CARGO_PKG_VERSION")).to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_wasm_cluster1_endpoints() {
        assert_eq!(version(), "normvm-wasm-cluster1 0.1.0");
        let c1_01 = default_c1_01_json();
        let eval_out: serde_json::Value =
            serde_json::from_str(&eval_director_insolvency_json(&c1_01)).unwrap();
        assert_eq!(eval_out["safe_corners_sv_count"], 8);
        assert_eq!(eval_out["double_bind_corners_count"], 24);
        assert_eq!(eval_out["universally_safe_all_32_corners"], false);

        let synth_out: serde_json::Value =
            serde_json::from_str(&synthesize_survival_plan_json(&c1_01)).unwrap();
        assert_eq!(synth_out["found"], true);
        assert_eq!(synth_out["action_mask"], 5);
        assert_eq!(synth_out["total_cost_cents"], 600_000);
        assert_eq!(synth_out["safe_corners_after"], 32);

        let scan_req = serde_json::json!({
            "base_input": serde_json::from_str::<serde_json::Value>(&c1_01).unwrap(),
            "max_day": 30,
            "day_step": 10,
            "max_gap_bps": 2000,
            "bps_step": 500
        })
        .to_string();
        let scan_out: serde_json::Value =
            serde_json::from_str(&scan_cluster1_phase_grid_json(&scan_req)).unwrap();
        assert_eq!(scan_out["total_cells"], 20);
        assert_eq!(scan_out["cliff_10pct_bps"], 1000);
        assert_eq!(scan_out["cliff_deadline_days"], 21);
    }
}
