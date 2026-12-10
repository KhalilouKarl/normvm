// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use std::hint::black_box;
use std::time::Instant;

use normvm_core::{
    step, try_find_min_cost_cure, try_step, validate_einheits_kg_state, Action, EinheitsKGState,
};
use pyo3::exceptions::PyValueError;
use pyo3::prelude::*;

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
    Ok(())
}
