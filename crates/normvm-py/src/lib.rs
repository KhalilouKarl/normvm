// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use std::hint::black_box;
use std::time::Instant;

use normvm_core::cluster1_inso::{
    eval_director_insolvency_2026, synthesize_survival_plan_c1, DirectorInsolvencyInput,
};
use normvm_core::deontic::EpistemicVal;
use normvm_core::sgb2_reform_2026::{
    eval_sgb2_reform_2026 as core_eval_sgb2, eval_sgb2_reform_2026_patched, Sgb2ElternzeitInput,
};
use normvm_core::{
    step, try_find_min_cost_cure, try_step, validate_einheits_kg_state, Action, EinheitsKGState,
};
use pyo3::exceptions::PyValueError;
use pyo3::prelude::*;
use pyo3::types::PyDict;

pub type StateTuple = (i64, bool, bool, bool, bool, bool, bool, i64, i64);

#[inline]
fn tuple_to_state(t: StateTuple) -> EinheitsKGState {
    EinheitsKGState {
        gf_count: t.0,
        gf_cooperative: t.1,
        gf_exempt_181_gmbh: t.2,
        gmbh_exempt_181_kg: t.3,
        kg_kommanditist_vollmacht: t.4,
        notgf_active: t.5,
        contract_executed: t.6,
        pending_deal_cents: t.7,
        total_cost_cents: t.8,
    }
}

#[inline]
fn state_to_tuple(s: EinheitsKGState) -> StateTuple {
    (
        s.gf_count,
        s.gf_cooperative,
        s.gf_exempt_181_gmbh,
        s.gmbh_exempt_181_kg,
        s.kg_kommanditist_vollmacht,
        s.notgf_active,
        s.contract_executed,
        s.pending_deal_cents,
        s.total_cost_cents,
    )
}

#[inline]
fn default_c1_input() -> DirectorInsolvencyInput {
    DirectorInsolvencyInput {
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

/// Execute a single step from `state_tuple` with `action_id` (0..=8).
/// Returns `(True, next_state_tuple)` on success or `(False, error_id)` on legal error.
#[pyfunction]
fn step_ids(
    py: Python<'_>,
    state_tuple: StateTuple,
    action_id: u8,
) -> PyResult<(bool, PyObject)> {
    let action = Action::from_id(action_id)
        .ok_or_else(|| PyValueError::new_err(format!("invalid action_id: {action_id}")))?;
    let state = tuple_to_state(state_tuple);
    let step_res = try_step(state, action).map_err(|e| PyValueError::new_err(e.to_string()))?;
    match step_res {
        Ok(next) => Ok((true, state_to_tuple(next).into_py(py))),
        Err(err) => Ok((false, err.id().into_py(py))),
    }
}

/// Execute a trace of `action_ids` starting from `state_tuple`.
/// Returns `(True, final_state_tuple)` on success or `(False, error_id)` on first legal error.
#[pyfunction]
fn run_trace_ids(
    py: Python<'_>,
    state_tuple: StateTuple,
    action_ids: Vec<u8>,
) -> PyResult<(bool, PyObject)> {
    let mut state = tuple_to_state(state_tuple);
    validate_einheits_kg_state(&state).map_err(|e| PyValueError::new_err(e.to_string()))?;
    for aid in action_ids {
        let action = Action::from_id(aid)
            .ok_or_else(|| PyValueError::new_err(format!("invalid action_id: {aid}")))?;
        let step_res =
            try_step(state, action).map_err(|e| PyValueError::new_err(e.to_string()))?;
        match step_res {
            Ok(next) => state = next,
            Err(err) => return Ok((false, err.id().into_py(py))),
        }
    }
    Ok((true, state_to_tuple(state).into_py(py)))
}

/// Find minimum-cost bounded cure up to `max_depth` (<= 6).
/// Returns `None` if unreachable, or `(action_ids_list, final_state_tuple)`.
#[pyfunction]
#[pyo3(signature = (state_tuple, max_depth=6))]
fn find_cure_ids(
    state_tuple: StateTuple,
    max_depth: usize,
) -> PyResult<Option<(Vec<u8>, StateTuple)>> {
    let state = tuple_to_state(state_tuple);
    let cure =
        try_find_min_cost_cure(state, max_depth).map_err(|e| PyValueError::new_err(e.to_string()))?;
    Ok(cure.map(|(seq, len, final_state)| {
        let ids = seq[..len].iter().map(|a| a.id()).collect();
        (ids, state_to_tuple(final_state))
    }))
}

/// Evaluate Cluster 1 (InsO §§ 15a/15b/17/19 × StGB § 266a × AO § 69 × GmbHG) 32-corner minimax + survival synthesis.
#[pyfunction]
#[pyo3(signature = (
    due_obligations_cents=10_000_000,
    liquid_assets_3w_cents=8_500_000,
    liquidity_gap_duration_days=25,
    days_since_insolvency=10,
    sv_contribution_due_cents=2_000_000,
    tax_claim_due_cents=1_500_000,
    petition_filed=false,
    self_disclosure_266a6_filed=false,
    enable_layer_b=true,
    enable_layer_c=true,
    sorgfalt_epistemic=3,
    disclosure_266a6_epistemic=3
))]
#[allow(clippy::too_many_arguments)]
fn eval_cluster1_minimax(
    py: Python<'_>,
    due_obligations_cents: i64,
    liquid_assets_3w_cents: i64,
    liquidity_gap_duration_days: i64,
    days_since_insolvency: i64,
    sv_contribution_due_cents: i64,
    tax_claim_due_cents: i64,
    petition_filed: bool,
    self_disclosure_266a6_filed: bool,
    enable_layer_b: bool,
    enable_layer_c: bool,
    sorgfalt_epistemic: i64,
    disclosure_266a6_epistemic: i64,
) -> PyResult<Py<PyDict>> {
    let mut inp = default_c1_input();
    inp.due_obligations_cents = due_obligations_cents;
    inp.liquid_assets_3w_cents = liquid_assets_3w_cents;
    inp.liquidity_gap_duration_days = liquidity_gap_duration_days;
    inp.days_since_insolvency = days_since_insolvency;
    inp.sv_contribution_due_cents = sv_contribution_due_cents;
    inp.tax_claim_due_cents = tax_claim_due_cents;
    inp.petition_filed = petition_filed;
    inp.self_disclosure_266a6_filed = self_disclosure_266a6_filed;
    inp.enable_layer_b = enable_layer_b;
    inp.enable_layer_c = enable_layer_c;
    inp.sorgfalt_epistemic = sorgfalt_epistemic;
    inp.disclosure_266a6_epistemic = disclosure_266a6_epistemic;

    let out = eval_director_insolvency_2026(inp);
    let plan = synthesize_survival_plan_c1(inp);

    let d = PyDict::new_bound(py);
    d.set_item("liquidity_gap_cents", out.liquidity_gap_cents)?;
    d.set_item("liquidity_gap_bps", out.liquidity_gap_bps)?;
    d.set_item("illiquid_17", out.illiquid_17)?;
    d.set_item("insolvency_occurred", out.insolvency_occurred)?;
    d.set_item("safe_corners_sv_count", out.safe_corners_sv_count)?;
    d.set_item("double_bind_corners_count", out.double_bind_corners_count)?;
    d.set_item(
        "universally_safe_all_32_corners",
        out.universally_safe_all_32_corners,
    )?;
    d.set_item("sv_double_bind_strict", out.sv_double_bind_strict)?;
    d.set_item("sv_double_bind_possible", out.sv_double_bind_possible)?;
    d.set_item("horty_sorgfalt_cls", out.horty_sorgfalt_cls)?;
    d.set_item("horty_criminal_cls", out.horty_criminal_cls)?;
    d.set_item("survival_plan_found", plan.found)?;
    d.set_item("survival_action_mask", plan.action_mask)?;
    d.set_item("survival_cost_cents", plan.total_cost_cents)?;
    d.set_item("universally_safe_after", plan.universally_safe_after)?;
    Ok(d.unbind())
}

/// Evaluate 13. SGB II-Aenderungsgesetz (§ 10 × § 15 BEEG × § 31a × §§ 24/35a VwVfG) and patched output.
#[pyfunction]
#[pyo3(signature = (
    child_age_months=18,
    beeg_15_elternzeit_active=true,
    childcare_secured_ep=3,
    wichtiger_grund_ep=0,
    exceptional_hardship_31a3_ep=0,
    employer_part_time_available_ep=0,
    duty_breach_type=1,
    cured_or_committed_31a1_s2=false,
    personal_hearing_requested_31a2=false,
    regelsatz_cents=56_300,
    kdu_cents=75_000
))]
#[allow(clippy::too_many_arguments)]
fn eval_sgb2_reform_2026(
    py: Python<'_>,
    child_age_months: u64,
    beeg_15_elternzeit_active: bool,
    childcare_secured_ep: i64,
    wichtiger_grund_ep: i64,
    exceptional_hardship_31a3_ep: i64,
    employer_part_time_available_ep: i64,
    duty_breach_type: u8,
    cured_or_committed_31a1_s2: bool,
    personal_hearing_requested_31a2: bool,
    regelsatz_cents: i64,
    kdu_cents: i64,
) -> PyResult<Py<PyDict>> {
    let inp = Sgb2ElternzeitInput {
        child_age_months,
        beeg_15_elternzeit_active,
        childcare_secured_ep: EpistemicVal::from_i64(childcare_secured_ep),
        wichtiger_grund_ep: EpistemicVal::from_i64(wichtiger_grund_ep),
        exceptional_hardship_31a3_ep: EpistemicVal::from_i64(exceptional_hardship_31a3_ep),
        employer_part_time_available_ep: EpistemicVal::from_i64(employer_part_time_available_ep),
        duty_breach_type: duty_breach_type.min(2),
        cured_or_committed_31a1_s2,
        personal_hearing_requested_31a2,
        regelsatz_cents: regelsatz_cents.max(0),
        kdu_cents: kdu_cents.max(0),
    };
    let u = core_eval_sgb2(inp);
    let p = eval_sgb2_reform_2026_patched(inp);

    let d = PyDict::new_bound(py);
    d.set_item("zumutbarkeit_verdict", u.zumutbarkeit_verdict.to_i64())?;
    d.set_item("elternzeit_collision", u.elternzeit_collision)?;
    d.set_item("sanction_pct", u.sanction_pct)?;
    d.set_item("sanction_cents", u.sanction_cents)?;
    d.set_item("payable_regelsatz_cents", u.payable_regelsatz_cents)?;
    d.set_item("bridge_grant_euro_100_cents", u.bridge_grant_euro_100_cents)?;
    d.set_item("kdu_payable_cents", u.kdu_payable_cents)?;
    d.set_item("kdu_direct_to_landlord", u.kdu_direct_to_landlord)?;
    d.set_item("vwvfg_35a_automation_allowed", u.vwvfg_35a_automation_allowed)?;
    d.set_item(
        "vwvfg_24_fact_elicitation_required",
        u.vwvfg_24_fact_elicitation_required,
    )?;
    d.set_item("missing_facts_mask", u.missing_facts_mask)?;

    let pd = PyDict::new_bound(py);
    pd.set_item("zumutbarkeit_verdict", p.zumutbarkeit_verdict.to_i64())?;
    pd.set_item("elternzeit_collision", p.elternzeit_collision)?;
    pd.set_item("sanction_pct", p.sanction_pct)?;
    pd.set_item("sanction_cents", p.sanction_cents)?;
    pd.set_item("payable_regelsatz_cents", p.payable_regelsatz_cents)?;
    pd.set_item("vwvfg_35a_automation_allowed", p.vwvfg_35a_automation_allowed)?;
    pd.set_item(
        "vwvfg_24_fact_elicitation_required",
        p.vwvfg_24_fact_elicitation_required,
    )?;
    pd.set_item("missing_facts_mask", p.missing_facts_mask)?;
    d.set_item("patched", pd)?;
    Ok(d.unbind())
}

/// Run `n` Cluster-1 32-corner evaluations in native Rust and return `(elapsed_ns, total_safe_corners)`.
#[pyfunction]
fn benchmark_cluster1_steps(n: usize) -> (u128, i64) {
    let b0 = default_c1_input();
    let mut b1 = default_c1_input();
    b1.days_since_insolvency = 22;
    b1.petition_filed = true;
    let mut b2 = default_c1_input();
    b2.liquid_assets_3w_cents = 9_500_000;
    let mut b3 = default_c1_input();
    b3.self_disclosure_266a6_filed = true;
    let cases = [b0, b1, b2, b3];
    let mut acc = 0i64;
    let start = Instant::now();
    for i in 0..n {
        let mut inp = black_box(cases[i & 3]);
        inp.days_since_insolvency = (i % 35) as i64;
        let out = eval_director_insolvency_2026(inp);
        acc = acc.wrapping_add(black_box(out.safe_corners_sv_count));
    }
    let elapsed_ns = start.elapsed().as_nanos();
    (elapsed_ns, acc)
}

/// Run `n` transition steps in native Rust and return `(elapsed_ns, ok_count)`.
#[pyfunction]
fn benchmark_steps(n: usize) -> (u128, usize) {
    let states = [
        EinheitsKGState::healthy_default(),
        EinheitsKGState::fuehrungslos_deadlock(),
        EinheitsKGState::single_level_181(),
        EinheitsKGState::hostile_gf(),
    ];
    let mut ok_count = 0usize;
    let start = Instant::now();
    for i in 0..n {
        let s = black_box(states[i & 3]);
        let a = Action::ALL[i % Action::ALL.len()];
        if let Ok(next) = step(s, black_box(a)) {
            black_box(next);
            ok_count += 1;
        }
    }
    let elapsed_ns = start.elapsed().as_nanos();
    (elapsed_ns, ok_count)
}

#[pymodule]
fn normvm_py(m: &Bound<'_, PyModule>) -> PyResult<()> {
    m.add_function(wrap_pyfunction!(step_ids, m)?)?;
    m.add_function(wrap_pyfunction!(run_trace_ids, m)?)?;
    m.add_function(wrap_pyfunction!(find_cure_ids, m)?)?;
    m.add_function(wrap_pyfunction!(benchmark_steps, m)?)?;
    m.add_function(wrap_pyfunction!(eval_cluster1_minimax, m)?)?;
    m.add_function(wrap_pyfunction!(eval_sgb2_reform_2026, m)?)?;
    m.add_function(wrap_pyfunction!(benchmark_cluster1_steps, m)?)?;
    Ok(())
}
