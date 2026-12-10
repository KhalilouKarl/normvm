// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use normvm_core::waterfall_de::{
    try_eval_gmbhg_governance_2026, try_eval_waterfall_nash_2026,
    try_scan_waterfall_breakpoints_2026, GmbhgGovernanceInput, GmbhgGovernanceOutput,
    WaterfallBreakpointPoint, WaterfallBreakpointScanInput, WaterfallBreakpointScanOutput,
    WaterfallInput, WaterfallOutput, WaterfallSeriesInput,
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
struct WaterfallSeriesInputDto {
    shares: i64,
    invested_cents: i64,
    pref_multiple_bps: i64,
    seniority_rank: i64,
    pref_kind: i64,
    cap_multiple_bps: i64,
    anti_dilution_kind: i64,
    issue_price_cents: i64,
}

impl From<WaterfallSeriesInputDto> for WaterfallSeriesInput {
    fn from(d: WaterfallSeriesInputDto) -> Self {
        Self {
            shares: d.shares,
            invested_cents: d.invested_cents,
            pref_multiple_bps: d.pref_multiple_bps,
            seniority_rank: d.seniority_rank,
            pref_kind: d.pref_kind,
            cap_multiple_bps: d.cap_multiple_bps,
            anti_dilution_kind: d.anti_dilution_kind,
            issue_price_cents: d.issue_price_cents,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct WaterfallInputDto {
    exit_proceeds_cents: i64,
    common_shares: i64,
    vsop_units: i64,
    vsop_strike_cents_per_unit: i64,
    vsop_hurdle_exit_cents: i64,
    vsop_cliff_hurdle: bool,
    vsop_cliff_bps: i64,
    down_round_active: bool,
    down_round_price_cents: i64,
    down_round_new_money_cents: i64,
    s0: WaterfallSeriesInputDto,
    s1: WaterfallSeriesInputDto,
    s2: WaterfallSeriesInputDto,
    s3: WaterfallSeriesInputDto,
}

impl From<WaterfallInputDto> for WaterfallInput {
    fn from(d: WaterfallInputDto) -> Self {
        Self {
            exit_proceeds_cents: d.exit_proceeds_cents,
            common_shares: d.common_shares,
            vsop_units: d.vsop_units,
            vsop_strike_cents_per_unit: d.vsop_strike_cents_per_unit,
            vsop_hurdle_exit_cents: d.vsop_hurdle_exit_cents,
            vsop_cliff_hurdle: d.vsop_cliff_hurdle,
            vsop_cliff_bps: d.vsop_cliff_bps,
            down_round_active: d.down_round_active,
            down_round_price_cents: d.down_round_price_cents,
            down_round_new_money_cents: d.down_round_new_money_cents,
            s0: d.s0.into(),
            s1: d.s1.into(),
            s2: d.s2.into(),
            s3: d.s3.into(),
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct WaterfallOutputDto {
    selected_mask: i64,
    nash_count: i64,
    no_pure_nash: bool,
    common_payout_cents: i64,
    vsop_payout_cents: i64,
    s0_payout_cents: i64,
    s1_payout_cents: i64,
    s2_payout_cents: i64,
    s3_payout_cents: i64,
    s0_adj_shares: i64,
    s1_adj_shares: i64,
    s2_adj_shares: i64,
    s3_adj_shares: i64,
    nash_founder_min_cents: i64,
    nash_founder_max_cents: i64,
    total_distributed_cents: i64,
}

impl From<WaterfallOutput> for WaterfallOutputDto {
    fn from(o: WaterfallOutput) -> Self {
        Self {
            selected_mask: o.selected_mask,
            nash_count: o.nash_count,
            no_pure_nash: o.no_pure_nash,
            common_payout_cents: o.common_payout_cents,
            vsop_payout_cents: o.vsop_payout_cents,
            s0_payout_cents: o.s0_payout_cents,
            s1_payout_cents: o.s1_payout_cents,
            s2_payout_cents: o.s2_payout_cents,
            s3_payout_cents: o.s3_payout_cents,
            s0_adj_shares: o.s0_adj_shares,
            s1_adj_shares: o.s1_adj_shares,
            s2_adj_shares: o.s2_adj_shares,
            s3_adj_shares: o.s3_adj_shares,
            nash_founder_min_cents: o.nash_founder_min_cents,
            nash_founder_max_cents: o.nash_founder_max_cents,
            total_distributed_cents: o.total_distributed_cents,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct GmbhgGovernanceInputDto {
    resolution_kind: i64,
    eligible_shares_total: i64,
    votes_yes: i64,
    votes_no: i64,
    votes_abstain: i64,
    conflicted_yes_47_4: i64,
    conflicted_no_47_4: i64,
    conflicted_abstain_47_4: i64,
    charter_supermajority_bps: i64,
    affected_minority_no_53_4: i64,
    sha_veto_triggered: bool,
    notarized_53_3: bool,
    treuepflicht_abuse_kleene: i64,
}

impl From<GmbhgGovernanceInputDto> for GmbhgGovernanceInput {
    fn from(d: GmbhgGovernanceInputDto) -> Self {
        Self {
            resolution_kind: d.resolution_kind,
            eligible_shares_total: d.eligible_shares_total,
            votes_yes: d.votes_yes,
            votes_no: d.votes_no,
            votes_abstain: d.votes_abstain,
            conflicted_yes_47_4: d.conflicted_yes_47_4,
            conflicted_no_47_4: d.conflicted_no_47_4,
            conflicted_abstain_47_4: d.conflicted_abstain_47_4,
            charter_supermajority_bps: d.charter_supermajority_bps,
            affected_minority_no_53_4: d.affected_minority_no_53_4,
            sha_veto_triggered: d.sha_veto_triggered,
            notarized_53_3: d.notarized_53_3,
            treuepflicht_abuse_kleene: d.treuepflicht_abuse_kleene,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct GmbhgGovernanceOutputDto {
    eligible_votes_yes: i64,
    eligible_votes_no: i64,
    eligible_votes_cast: i64,
    excluded_conflicted_votes_47_4: i64,
    yes_share_bps: i64,
    required_bps: i64,
    statutory_majority_met: bool,
    unanimity_53_4_met: bool,
    notarial_form_ok: bool,
    resolution_passes_low: bool,
    resolution_passes_high: bool,
    penumbra_active: bool,
}

impl From<GmbhgGovernanceOutput> for GmbhgGovernanceOutputDto {
    fn from(o: GmbhgGovernanceOutput) -> Self {
        Self {
            eligible_votes_yes: o.eligible_votes_yes,
            eligible_votes_no: o.eligible_votes_no,
            eligible_votes_cast: o.eligible_votes_cast,
            excluded_conflicted_votes_47_4: o.excluded_conflicted_votes_47_4,
            yes_share_bps: o.yes_share_bps,
            required_bps: o.required_bps,
            statutory_majority_met: o.statutory_majority_met,
            unanimity_53_4_met: o.unanimity_53_4_met,
            notarial_form_ok: o.notarial_form_ok,
            resolution_passes_low: o.resolution_passes_low,
            resolution_passes_high: o.resolution_passes_high,
            penumbra_active: o.penumbra_active,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct WaterfallBreakpointScanInputDto {
    base_input: WaterfallInputDto,
    start_exit_cents: i64,
    end_exit_cents: i64,
    steps: i64,
    extra_critical_exits: Vec<i64>,
}

impl From<WaterfallBreakpointScanInputDto> for WaterfallBreakpointScanInput {
    fn from(d: WaterfallBreakpointScanInputDto) -> Self {
        Self {
            base_input: d.base_input.into(),
            start_exit_cents: d.start_exit_cents,
            end_exit_cents: d.end_exit_cents,
            steps: d.steps,
            extra_critical_exits: d.extra_critical_exits,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct WaterfallBreakpointPointDto {
    exit_proceeds_cents: i64,
    selected_mask: i64,
    nash_count: i64,
    common_payout_cents: i64,
    nash_founder_min_cents: i64,
    nash_founder_max_cents: i64,
}

impl From<WaterfallBreakpointPoint> for WaterfallBreakpointPointDto {
    fn from(p: WaterfallBreakpointPoint) -> Self {
        Self {
            exit_proceeds_cents: p.exit_proceeds_cents,
            selected_mask: p.selected_mask,
            nash_count: p.nash_count,
            common_payout_cents: p.common_payout_cents,
            nash_founder_min_cents: p.nash_founder_min_cents,
            nash_founder_max_cents: p.nash_founder_max_cents,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct WaterfallBreakpointScanOutputDto {
    points: Vec<WaterfallBreakpointPointDto>,
    non_monotonic_founder_detected: bool,
    paradox_exit_lo_cents: i64,
    paradox_exit_hi_cents: i64,
    paradox_founder_loss_cents: i64,
    multi_nash_detected: bool,
}

impl From<WaterfallBreakpointScanOutput> for WaterfallBreakpointScanOutputDto {
    fn from(o: WaterfallBreakpointScanOutput) -> Self {
        Self {
            points: o.points.into_iter().map(Into::into).collect(),
            non_monotonic_founder_detected: o.non_monotonic_founder_detected,
            paradox_exit_lo_cents: o.paradox_exit_lo_cents,
            paradox_exit_hi_cents: o.paradox_exit_hi_cents,
            paradox_founder_loss_cents: o.paradox_founder_loss_cents,
            multi_nash_detected: o.multi_nash_detected,
        }
    }
}

#[derive(Serialize)]
struct PresetsB4Response {
    paradox_41m: WaterfallInputDto,
    paradox_45m: WaterfallInputDto,
    gessi_cure_45m: WaterfallInputDto,
    downround_full_ratchet: WaterfallInputDto,
    participating_capped_waterfall: WaterfallInputDto,
    gov_47_4_flip: GmbhgGovernanceInputDto,
    gov_53_4_unanimity: GmbhgGovernanceInputDto,
}

const fn empty_series_dto() -> WaterfallSeriesInputDto {
    WaterfallSeriesInputDto {
        shares: 0,
        invested_cents: 0,
        pref_multiple_bps: 10_000,
        seniority_rank: 0,
        pref_kind: 0,
        cap_multiple_bps: 0,
        anti_dilution_kind: 0,
        issue_price_cents: 0,
    }
}

const fn base_paradox_dto(exit_proceeds_cents: i64, vsop_cliff_hurdle: bool) -> WaterfallInputDto {
    WaterfallInputDto {
        exit_proceeds_cents,
        common_shares: 800_000,
        vsop_units: 200_000,
        vsop_strike_cents_per_unit: 4_400,
        vsop_hurdle_exit_cents: 4_400_000_000,
        vsop_cliff_hurdle,
        vsop_cliff_bps: 1_500,
        down_round_active: false,
        down_round_price_cents: 0,
        down_round_new_money_cents: 0,
        s0: WaterfallSeriesInputDto {
            shares: 200_000,
            invested_cents: 500_000_000,
            pref_multiple_bps: 10_000,
            seniority_rank: 0,
            pref_kind: 0,
            cap_multiple_bps: 0,
            anti_dilution_kind: 0,
            issue_price_cents: 2_500,
        },
        s1: empty_series_dto(),
        s2: empty_series_dto(),
        s3: empty_series_dto(),
    }
}

#[wasm_bindgen]
pub fn eval_waterfall_nash_2026_json(input_json: &str) -> String {
    let dto: WaterfallInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid WaterfallInput JSON: {e}")),
    };
    let out: WaterfallOutputDto = match try_eval_waterfall_nash_2026(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn eval_gmbhg_governance_2026_json(input_json: &str) -> String {
    let dto: GmbhgGovernanceInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid GmbhgGovernanceInput JSON: {e}")),
    };
    let out: GmbhgGovernanceOutputDto = match try_eval_gmbhg_governance_2026(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn scan_waterfall_breakpoints_2026_json(input_json: &str) -> String {
    let dto: WaterfallBreakpointScanInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid WaterfallBreakpointScanInput JSON: {e}")),
    };
    let out: WaterfallBreakpointScanOutputDto = match try_scan_waterfall_breakpoints_2026(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn default_presets_b4_json() -> String {
    let presets = PresetsB4Response {
        paradox_41m: base_paradox_dto(4_100_000_000, true),
        paradox_45m: base_paradox_dto(4_500_000_000, true),
        gessi_cure_45m: base_paradox_dto(4_500_000_000, false),
        downround_full_ratchet: WaterfallInputDto {
            exit_proceeds_cents: 3_000_000_000,
            common_shares: 800_000,
            vsop_units: 100_000,
            vsop_strike_cents_per_unit: 0,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            down_round_active: true,
            down_round_price_cents: 500,
            down_round_new_money_cents: 500_000_000,
            s0: WaterfallSeriesInputDto {
                shares: 200_000,
                invested_cents: 400_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 0,
                cap_multiple_bps: 0,
                anti_dilution_kind: 3,
                issue_price_cents: 2_000,
            },
            s1: empty_series_dto(),
            s2: empty_series_dto(),
            s3: empty_series_dto(),
        },
        participating_capped_waterfall: WaterfallInputDto {
            exit_proceeds_cents: 10_000_000_000,
            common_shares: 500_000,
            vsop_units: 100_000,
            vsop_strike_cents_per_unit: 2_000,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            down_round_active: false,
            down_round_price_cents: 0,
            down_round_new_money_cents: 0,
            s0: WaterfallSeriesInputDto {
                shares: 150_000,
                invested_cents: 300_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 2,
                pref_kind: 2,
                cap_multiple_bps: 20_000,
                anti_dilution_kind: 0,
                issue_price_cents: 2_000,
            },
            s1: WaterfallSeriesInputDto {
                shares: 150_000,
                invested_cents: 500_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 1,
                pref_kind: 2,
                cap_multiple_bps: 30_000,
                anti_dilution_kind: 0,
                issue_price_cents: 3_333,
            },
            s2: WaterfallSeriesInputDto {
                shares: 100_000,
                invested_cents: 400_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 1,
                cap_multiple_bps: 0,
                anti_dilution_kind: 0,
                issue_price_cents: 4_000,
            },
            s3: WaterfallSeriesInputDto {
                shares: 100_000,
                invested_cents: 1_500_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 0,
                cap_multiple_bps: 0,
                anti_dilution_kind: 0,
                issue_price_cents: 15_000,
            },
        },
        gov_47_4_flip: GmbhgGovernanceInputDto {
            resolution_kind: 1,
            eligible_shares_total: 10_000,
            votes_yes: 2_600,
            votes_no: 7_400,
            votes_abstain: 0,
            conflicted_yes_47_4: 200,
            conflicted_no_47_4: 6_800,
            conflicted_abstain_47_4: 0,
            charter_supermajority_bps: 0,
            affected_minority_no_53_4: 0,
            sha_veto_triggered: false,
            notarized_53_3: true,
            treuepflicht_abuse_kleene: 0,
        },
        gov_53_4_unanimity: GmbhgGovernanceInputDto {
            resolution_kind: 3,
            eligible_shares_total: 10_000,
            votes_yes: 9_000,
            votes_no: 1_000,
            votes_abstain: 0,
            conflicted_yes_47_4: 0,
            conflicted_no_47_4: 0,
            conflicted_abstain_47_4: 0,
            charter_supermajority_bps: 0,
            affected_minority_no_53_4: 1,
            sha_veto_triggered: false,
            notarized_53_3: true,
            treuepflicht_abuse_kleene: 0,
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
    fn test_wasm_b4_endpoints_and_presets() {
        assert_eq!(version(), "normvm-wasm-banger4 0.1.0");

        let presets_str = default_presets_b4_json();
        let presets: serde_json::Value = serde_json::from_str(&presets_str).unwrap();

        let p41_in = presets["paradox_41m"].to_string();
        let p41_out: serde_json::Value =
            serde_json::from_str(&eval_waterfall_nash_2026_json(&p41_in)).unwrap();
        assert_eq!(p41_out["selected_mask"], 1);
        assert_eq!(p41_out["common_payout_cents"], 3_280_000_000i64);

        let p45_in = presets["paradox_45m"].to_string();
        let p45_out: serde_json::Value =
            serde_json::from_str(&eval_waterfall_nash_2026_json(&p45_in)).unwrap();
        assert_eq!(p45_out["common_payout_cents"], 3_060_000_000i64);

        let gessi_in = presets["gessi_cure_45m"].to_string();
        let gessi_out: serde_json::Value =
            serde_json::from_str(&eval_waterfall_nash_2026_json(&gessi_in)).unwrap();
        assert_eq!(gessi_out["common_payout_cents"], 3_586_666_668i64);

        let dr_in = presets["downround_full_ratchet"].to_string();
        let dr_out: serde_json::Value =
            serde_json::from_str(&eval_waterfall_nash_2026_json(&dr_in)).unwrap();
        assert_eq!(dr_out["s0_adj_shares"], 800_000);

        let cap_in = presets["participating_capped_waterfall"].to_string();
        let cap_out: serde_json::Value =
            serde_json::from_str(&eval_waterfall_nash_2026_json(&cap_in)).unwrap();
        assert_eq!(cap_out["s1_payout_cents"], 1_500_000_000i64);

        let gov18_in = presets["gov_47_4_flip"].to_string();
        let gov18_out: serde_json::Value =
            serde_json::from_str(&eval_gmbhg_governance_2026_json(&gov18_in)).unwrap();
        assert_eq!(gov18_out["yes_share_bps"], 8_000);
        assert_eq!(gov18_out["resolution_passes_low"], true);

        let gov21_in = presets["gov_53_4_unanimity"].to_string();
        let gov21_out: serde_json::Value =
            serde_json::from_str(&eval_gmbhg_governance_2026_json(&gov21_in)).unwrap();
        assert_eq!(gov21_out["unanimity_53_4_met"], false);
        assert_eq!(gov21_out["resolution_passes_low"], false);

        let scan_req = serde_json::json!({
            "base_input": presets["paradox_41m"],
            "start_exit_cents": 4_000_000_000i64,
            "end_exit_cents": 5_000_000_000i64,
            "steps": 11,
            "extra_critical_exits": [4_100_000_000i64, 4_500_000_000i64]
        })
        .to_string();
        let scan_out: serde_json::Value =
            serde_json::from_str(&scan_waterfall_breakpoints_2026_json(&scan_req)).unwrap();
        assert_eq!(scan_out["non_monotonic_founder_detected"], true);
        assert_eq!(scan_out["paradox_exit_lo_cents"], 4_399_999_999i64);
        assert_eq!(scan_out["paradox_exit_hi_cents"], 4_400_000_000i64);
    }
}
