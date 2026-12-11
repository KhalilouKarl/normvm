// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

//! NormVM Tatbestand Protocol v1 — one trusted, law-agnostic evaluator for every cluster.
//!
//! A cluster declares its Tatbestand (statutory elements + Rechtsfolge trigger) as a tiny,
//! total, integer/boolean-only expression tree in `manifest.json → tatbestand`. This module
//! evaluates it into the 3-valued [`StatutoryVerdict`]:
//!
//! * `trigger` false  → `Silent`  (the norm is not engaged by the facts),
//! * `holds`   true   → `Holds`   (all statutory requirements are met),
//! * otherwise        → `Negated` (engaged, but a requirement fails / an exception bars it).
//!
//! The contributor's Lean 4 `lean_verdict_fn` must agree with this evaluator on every
//! vector of an exhaustive/boundary sweep (checked in CI by `scripts/verify_tatbestand.py`),
//! so no maintainer-written Rust is needed per law. No floats, checked integer arithmetic,
//! bounded depth and size: evaluation is total.

use alloc::boxed::Box;
use alloc::vec::Vec;

use crate::deontic::StatutoryVerdict;

/// Maximum nesting depth of an expression tree.
pub const MAX_DEPTH: usize = 48;
/// Maximum total node count of a specification (trigger + holds).
pub const MAX_NODES: usize = 4096;
/// Maximum number of declared statutory elements.
pub const MAX_ELEMENTS: usize = 64;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FactValue {
    Bool(bool),
    Int(i64),
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum CmpOp {
    Lt,
    Le,
    Eq,
    Ne,
    Ge,
    Gt,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum IntExpr {
    Var(usize),
    Const(i64),
    Add(Box<IntExpr>, Box<IntExpr>),
    Sub(Box<IntExpr>, Box<IntExpr>),
    Mul(Box<IntExpr>, Box<IntExpr>),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum BoolExpr {
    Var(usize),
    Const(bool),
    Not(Box<BoolExpr>),
    All(Vec<BoolExpr>),
    Any(Vec<BoolExpr>),
    Cmp(CmpOp, IntExpr, IntExpr),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TatbestandSpec {
    /// Element kinds: `true` = BOOL element, `false` = integer element.
    pub element_is_bool: Vec<bool>,
    /// `None` = the norm is always engaged (verdict is never `Silent`).
    pub trigger: Option<BoolExpr>,
    pub holds: BoolExpr,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TatbestandError {
    TooManyElements,
    TooDeep,
    TooLarge,
    UnknownElement(usize),
    TypeMismatch(usize),
    FactCountMismatch,
    Overflow,
    EmptyJunction,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct TatbestandOutcome {
    pub engaged: bool,
    pub holds: bool,
    pub verdict: StatutoryVerdict,
}

fn check_int(e: &IntExpr, spec_bool: &[bool], depth: usize, nodes: &mut usize) -> Result<(), TatbestandError> {
    if depth > MAX_DEPTH {
        return Err(TatbestandError::TooDeep);
    }
    *nodes += 1;
    if *nodes > MAX_NODES {
        return Err(TatbestandError::TooLarge);
    }
    match e {
        IntExpr::Var(i) => match spec_bool.get(*i) {
            None => Err(TatbestandError::UnknownElement(*i)),
            Some(true) => Err(TatbestandError::TypeMismatch(*i)),
            Some(false) => Ok(()),
        },
        IntExpr::Const(_) => Ok(()),
        IntExpr::Add(a, b) | IntExpr::Sub(a, b) | IntExpr::Mul(a, b) => {
            check_int(a, spec_bool, depth + 1, nodes)?;
            check_int(b, spec_bool, depth + 1, nodes)
        }
    }
}

fn check_bool(e: &BoolExpr, spec_bool: &[bool], depth: usize, nodes: &mut usize) -> Result<(), TatbestandError> {
    if depth > MAX_DEPTH {
        return Err(TatbestandError::TooDeep);
    }
    *nodes += 1;
    if *nodes > MAX_NODES {
        return Err(TatbestandError::TooLarge);
    }
    match e {
        BoolExpr::Var(i) => match spec_bool.get(*i) {
            None => Err(TatbestandError::UnknownElement(*i)),
            Some(false) => Err(TatbestandError::TypeMismatch(*i)),
            Some(true) => Ok(()),
        },
        BoolExpr::Const(_) => Ok(()),
        BoolExpr::Not(x) => check_bool(x, spec_bool, depth + 1, nodes),
        BoolExpr::All(xs) | BoolExpr::Any(xs) => {
            if xs.is_empty() {
                return Err(TatbestandError::EmptyJunction);
            }
            for x in xs {
                check_bool(x, spec_bool, depth + 1, nodes)?;
            }
            Ok(())
        }
        BoolExpr::Cmp(_, a, b) => {
            check_int(a, spec_bool, depth + 1, nodes)?;
            check_int(b, spec_bool, depth + 1, nodes)
        }
    }
}

/// Structural validation: element references, types, depth and size bounds.
pub fn validate_spec(spec: &TatbestandSpec) -> Result<(), TatbestandError> {
    if spec.element_is_bool.is_empty() || spec.element_is_bool.len() > MAX_ELEMENTS {
        return Err(TatbestandError::TooManyElements);
    }
    let mut nodes = 0usize;
    if let Some(t) = &spec.trigger {
        check_bool(t, &spec.element_is_bool, 0, &mut nodes)?;
    }
    check_bool(&spec.holds, &spec.element_is_bool, 0, &mut nodes)
}

fn eval_int(e: &IntExpr, facts: &[FactValue]) -> Result<i64, TatbestandError> {
    match e {
        IntExpr::Var(i) => match facts.get(*i) {
            Some(FactValue::Int(v)) => Ok(*v),
            Some(FactValue::Bool(_)) => Err(TatbestandError::TypeMismatch(*i)),
            None => Err(TatbestandError::UnknownElement(*i)),
        },
        IntExpr::Const(c) => Ok(*c),
        IntExpr::Add(a, b) => eval_int(a, facts)?
            .checked_add(eval_int(b, facts)?)
            .ok_or(TatbestandError::Overflow),
        IntExpr::Sub(a, b) => eval_int(a, facts)?
            .checked_sub(eval_int(b, facts)?)
            .ok_or(TatbestandError::Overflow),
        IntExpr::Mul(a, b) => eval_int(a, facts)?
            .checked_mul(eval_int(b, facts)?)
            .ok_or(TatbestandError::Overflow),
    }
}

fn eval_bool(e: &BoolExpr, facts: &[FactValue]) -> Result<bool, TatbestandError> {
    match e {
        BoolExpr::Var(i) => match facts.get(*i) {
            Some(FactValue::Bool(v)) => Ok(*v),
            Some(FactValue::Int(_)) => Err(TatbestandError::TypeMismatch(*i)),
            None => Err(TatbestandError::UnknownElement(*i)),
        },
        BoolExpr::Const(b) => Ok(*b),
        BoolExpr::Not(x) => Ok(!eval_bool(x, facts)?),
        // Evaluate every branch (no short-circuit) so type/overflow errors are never masked.
        BoolExpr::All(xs) => {
            let mut acc = true;
            for x in xs {
                acc &= eval_bool(x, facts)?;
            }
            Ok(acc)
        }
        BoolExpr::Any(xs) => {
            let mut acc = false;
            for x in xs {
                acc |= eval_bool(x, facts)?;
            }
            Ok(acc)
        }
        BoolExpr::Cmp(op, a, b) => {
            let (l, r) = (eval_int(a, facts)?, eval_int(b, facts)?);
            Ok(match op {
                CmpOp::Lt => l < r,
                CmpOp::Le => l <= r,
                CmpOp::Eq => l == r,
                CmpOp::Ne => l != r,
                CmpOp::Ge => l >= r,
                CmpOp::Gt => l > r,
            })
        }
    }
}

/// Evaluate a validated specification against one fact vector (positional, element order).
pub fn eval_tatbestand(spec: &TatbestandSpec, facts: &[FactValue]) -> Result<TatbestandOutcome, TatbestandError> {
    validate_spec(spec)?;
    if facts.len() != spec.element_is_bool.len() {
        return Err(TatbestandError::FactCountMismatch);
    }
    for (i, (f, is_bool)) in facts.iter().zip(spec.element_is_bool.iter()).enumerate() {
        let ok = matches!((f, is_bool), (FactValue::Bool(_), true) | (FactValue::Int(_), false));
        if !ok {
            return Err(TatbestandError::TypeMismatch(i));
        }
    }
    let engaged = match &spec.trigger {
        Some(t) => eval_bool(t, facts)?,
        None => true,
    };
    let holds = eval_bool(&spec.holds, facts)?;
    let verdict = if !engaged {
        StatutoryVerdict::Silent
    } else if holds {
        StatutoryVerdict::Holds
    } else {
        StatutoryVerdict::Negated
    };
    Ok(TatbestandOutcome { engaged, holds, verdict })
}

#[cfg(test)]
mod tests {
    use super::*;
    use alloc::vec;

    fn v(i: usize) -> BoolExpr {
        BoolExpr::Var(i)
    }

    /// § 35 VwVfG shape: E1 triggers, E1..E5 cumulative.
    fn s35() -> TatbestandSpec {
        TatbestandSpec {
            element_is_bool: vec![true; 5],
            trigger: Some(v(0)),
            holds: BoolExpr::All(vec![v(0), v(1), v(2), v(3), v(4)]),
        }
    }

    #[test]
    fn s35_three_states_exhaustive() {
        let spec = s35();
        for mask in 0u32..32 {
            let facts: Vec<FactValue> = (0..5).map(|i| FactValue::Bool(mask & (1 << i) != 0)).collect();
            let out = eval_tatbestand(&spec, &facts).unwrap();
            let expected = if mask & 1 == 0 {
                StatutoryVerdict::Silent
            } else if mask == 31 {
                StatutoryVerdict::Holds
            } else {
                StatutoryVerdict::Negated
            };
            assert_eq!(out.verdict, expected, "mask {mask}");
        }
    }

    #[test]
    fn integer_threshold_boundary() {
        // engaged iff claim > 0; holds iff claim_cents >= 50_000 and not excluded
        let spec = TatbestandSpec {
            element_is_bool: vec![false, true],
            trigger: Some(BoolExpr::Cmp(CmpOp::Gt, IntExpr::Var(0), IntExpr::Const(0))),
            holds: BoolExpr::All(vec![
                BoolExpr::Cmp(CmpOp::Ge, IntExpr::Var(0), IntExpr::Const(50_000)),
                BoolExpr::Not(Box::new(v(1))),
            ]),
        };
        let run = |c: i64, ex: bool| eval_tatbestand(&spec, &[FactValue::Int(c), FactValue::Bool(ex)]).unwrap().verdict;
        assert_eq!(run(0, false), StatutoryVerdict::Silent);
        assert_eq!(run(49_999, false), StatutoryVerdict::Negated);
        assert_eq!(run(50_000, false), StatutoryVerdict::Holds);
        assert_eq!(run(50_000, true), StatutoryVerdict::Negated);
    }

    #[test]
    fn rejects_bad_specs_and_facts() {
        let bad_ref = TatbestandSpec { element_is_bool: vec![true], trigger: None, holds: v(3) };
        assert_eq!(validate_spec(&bad_ref), Err(TatbestandError::UnknownElement(3)));
        let bad_type = TatbestandSpec {
            element_is_bool: vec![true],
            trigger: None,
            holds: BoolExpr::Cmp(CmpOp::Eq, IntExpr::Var(0), IntExpr::Const(1)),
        };
        assert_eq!(validate_spec(&bad_type), Err(TatbestandError::TypeMismatch(0)));
        let empty = TatbestandSpec { element_is_bool: vec![true], trigger: None, holds: BoolExpr::All(vec![]) };
        assert_eq!(validate_spec(&empty), Err(TatbestandError::EmptyJunction));
        let spec = s35();
        assert_eq!(
            eval_tatbestand(&spec, &[FactValue::Bool(true)]),
            Err(TatbestandError::FactCountMismatch)
        );
        let ovf = TatbestandSpec {
            element_is_bool: vec![false],
            trigger: None,
            holds: BoolExpr::Cmp(
                CmpOp::Gt,
                IntExpr::Mul(Box::new(IntExpr::Var(0)), Box::new(IntExpr::Const(i64::MAX))),
                IntExpr::Const(0),
            ),
        };
        assert_eq!(eval_tatbestand(&ovf, &[FactValue::Int(2)]), Err(TatbestandError::Overflow));
    }
}
