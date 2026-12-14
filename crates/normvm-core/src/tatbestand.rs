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
    DivisionByZero,
    InvalidTier3Hook,
    InvalidSpec,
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

    #[test]
    fn v2_supervaluation_solves_kleene_tautology_trap() {
        // triggers always; holds = (o || !o) where o is Tier-2 Penumbra.
        // Naive Kleene yields Penumbra, but exact supervaluation proves Holds across ALL 2 corners (causally_irrelevant = true)!
        let spec = TatbestandSpecV2 {
            element_is_bool: vec![true],
            trigger: None,
            holds: BoolExprV2::Any(vec![
                BoolExprV2::Var(0),
                BoolExprV2::Not(Box::new(BoolExprV2::Var(0))),
            ]),
            remedies: vec![],
            tier3_hook: None,
        };
        let out = eval_tatbestand_v2(&spec, &[FactValueV2::Bool(KleeneBool::Penumbra)]).unwrap();
        assert_eq!(out.kleene_verdict_mask, VERDICT_BIT_HOLDS | VERDICT_BIT_NEGATED);
        assert_eq!(out.exact_verdict_mask, VERDICT_BIT_HOLDS);
        assert!(out.exact_supervaluation);
        assert!(out.causally_irrelevant);
        assert_eq!(out.decisive_penumbra_mask, 0);
        assert_eq!(out.irrelevant_penumbra_mask, 1);
        assert_eq!(out.minimal_holds_implicants, vec![(0, 0)]);
    }

    #[test]
    fn v2_decisive_vs_irrelevant_penumbra_and_prime_implicants() {
        // Trigger: elem 0 (tier1 bool)
        // Holds: elem 0 && (elem 1 || elem 2), where elem 1 & elem 2 are Tier-2 penumbra and elem 3 is an unused/masked Penumbra inside (elem 0 && elem 3) || !elem 0?
        // Simpler: elem 0 (tier1), elem 1 (penumbra), elem 2 (penumbra), elem 3 (penumbra gated by false elem 4).
        // Case A: elem 0 = true, elem 1 = Penumbra, elem 2 = Penumbra, elem 3 = Penumbra, elem 4 = false -> elem 3 irrelevant, {elem 1} and {elem 2} are minimal prime implicants!
        // Case B: elem 0 = false -> Silent, causally_irrelevant = true ("kann dahinstehen")!
        let spec = TatbestandSpecV2 {
            element_is_bool: vec![true, true, true, true, true],
            trigger: Some(BoolExprV2::Var(0)),
            holds: BoolExprV2::All(vec![
                BoolExprV2::Var(0),
                BoolExprV2::Any(vec![
                    BoolExprV2::Var(1),
                    BoolExprV2::Var(2),
                    BoolExprV2::All(vec![BoolExprV2::Var(3), BoolExprV2::Var(4)]),
                ]),
            ]),
            remedies: vec![],
            tier3_hook: None,
        };

        let out_active = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::Bool(KleeneBool::CoreFalse),
            ],
        )
        .unwrap();
        assert_eq!(out_active.exact_verdict_mask, VERDICT_BIT_HOLDS | VERDICT_BIT_NEGATED);
        assert!(!out_active.causally_irrelevant);
        assert_eq!(out_active.decisive_penumbra_mask, (1 << 1) | (1 << 2));
        assert_eq!(out_active.irrelevant_penumbra_mask, 1 << 3);
        assert_eq!(out_active.minimal_holds_implicants, vec![(1 << 1, 0), (1 << 2, 0)]);

        let out_silent = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreFalse),
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::Bool(KleeneBool::CoreFalse),
            ],
        )
        .unwrap();
        assert_eq!(out_silent.exact_verdict_mask, VERDICT_BIT_SILENT);
        assert!(out_silent.causally_irrelevant);
        assert_eq!(out_silent.decisive_penumbra_mask, 0);
        assert_eq!(out_silent.irrelevant_penumbra_mask, (1 << 1) | (1 << 2) | (1 << 3));
    }

    #[test]
    fn v2_remedy_ops_envelopes_and_div_by_zero() {
        // Compensation capped at min(3 * monthly_salary, max(100_000, salary_floor_div)):
        // elem 0 = bool claim_valid (Penumbra), elem 1 = monthly_salary, elem 2 = divisor
        let remedy = RemedySpecV2 {
            when_holds: IntExprV2::Min(
                Box::new(IntExprV2::Mul(Box::new(IntExprV2::Const(3)), Box::new(IntExprV2::Var(1)))),
                Box::new(IntExprV2::Max(
                    Box::new(IntExprV2::DivFloor(Box::new(IntExprV2::Var(1)), Box::new(IntExprV2::Var(2)))),
                    Box::new(IntExprV2::DivHalfUp(Box::new(IntExprV2::Const(15)), Box::new(IntExprV2::Const(2)))),
                )),
            ),
            when_negated: Some(IntExprV2::Const(0)),
        };
        let spec = TatbestandSpecV2 {
            element_is_bool: vec![true, false, false],
            trigger: None,
            holds: BoolExprV2::Var(0),
            remedies: vec![remedy],
            tier3_hook: None,
        };
        // Wait: salary = 1000, div = 2 -> div_floor = 500, div_half_up(15, 2) = 8, max = 500, min(3000, 500) = 500; if Penumbra on claim_valid -> envelope [0, 500]!
        let out = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::Int(1000),
                FactValueV2::Int(2),
            ],
        )
        .unwrap();
        assert_eq!(out.remedy_envelopes, vec![(0, 500)]);

        // Range input on salary [100, 1000] with div=200 -> div_floor in [0, 5], max(_, 8) = 8, min([300,3000], 8) = [8, 8]!
        let out_range = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::IntRange(IntInterval { lo: 100, hi: 1000 }),
                FactValueV2::Int(200),
            ],
        )
        .unwrap();
        assert_eq!(out_range.remedy_envelopes, vec![(8, 8)]);

        // Division by zero caught explicitly
        let err = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Int(1000),
                FactValueV2::Int(0),
            ],
        )
        .unwrap_err();
        assert_eq!(err, TatbestandError::DivisionByZero);
    }

    #[test]
    fn v2_tier3_atypik_rosenberg_horty_farkas() {
        use crate::horty::{HortyClassification, PrecedentCase};

        let spec = TatbestandSpecV2 {
            element_is_bool: vec![true, true, true, true, true],
            trigger: Some(BoolExprV2::Var(0)),
            holds: BoolExprV2::All(vec![BoolExprV2::Var(0), BoolExprV2::Var(1)]),
            remedies: vec![],
            tier3_hook: Some(Tier3HookV2 {
                atypik_ventil_idx: Some(4),
                rosenberg: Some((1, 2, 3)),
                horty: Some(HortyHookV2 {
                    cases: vec![PrecedentCase {
                        case_id: 1,
                        pro_mask: 0b01,
                        con_mask: 0b00,
                        verdict: 0,
                    }],
                    pro_indices: vec![(0, 0)],
                    con_indices: vec![],
                }),
                farkas_cone: Some(FarkasConeV2 {
                    a_rows: vec![vec![1, 0], vec![-1, 1]],
                    b: vec![5, 0],
                    c: vec![0, 1],
                    lam: vec![1, 1],
                    k: 1,
                    tau: 5,
                }),
            }),
        };

        // 1. Atypik-Ventil inactive (False) -> Rosenberg presumption (elem 2 = True, rebuttal = False) -> Holds, Horty AFortioriSafe, Farkas verified!
        let ok = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Missing,
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreFalse),
                FactValueV2::Bool(KleeneBool::CoreFalse),
            ],
        )
        .unwrap();
        assert!(!ok.atypik_routed_to_human);
        let t3 = ok.tier3_result.unwrap();
        assert_eq!(t3.rosenberg_verdict, Some(StatutoryVerdict::Holds));
        assert_eq!(t3.horty_classification, Some(HortyClassification::AFortioriSafe.to_i64()));
        assert_eq!(t3.farkas_cone_verified, Some(true));

        // 2. Atypik-Ventil contested/alleged -> routes sovereign verdict to Silent + atypik_routed_to_human = true!
        let atyp = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreFalse),
                FactValueV2::Bool(KleeneBool::CoreFalse),
                FactValueV2::Bool(KleeneBool::Penumbra),
            ],
        )
        .unwrap();
        assert!(atyp.atypik_routed_to_human);
        assert_eq!(atyp.exact_verdict_mask, VERDICT_BIT_SILENT);
        assert_eq!(atyp.kleene_verdict_mask, VERDICT_BIT_SILENT);
    }

    #[test]
    fn test_v2_int_range_no_false_irrelevance() {
        let spec = TatbestandSpecV2 {
            element_is_bool: vec![true, false],
            trigger: None,
            holds: BoolExprV2::Any(vec![
                BoolExprV2::All(vec![
                    BoolExprV2::Var(0),
                    BoolExprV2::Cmp(CmpOp::Lt, IntExprV2::Var(1), IntExprV2::Const(50)),
                ]),
                BoolExprV2::Cmp(CmpOp::Ge, IntExprV2::Var(1), IntExprV2::Const(50)),
            ]),
            remedies: Vec::new(),
            tier3_hook: None,
        };
        let out = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::IntRange(IntInterval { lo: 0, hi: 100 }),
            ],
        )
        .unwrap();
        assert!(!out.exact_supervaluation);
        assert_eq!(out.decisive_penumbra_mask, 1);
        assert_eq!(out.irrelevant_penumbra_mask, 0);
    }

    #[test]
    fn test_v2_norm_graph_bgb280_276_286_and_depth_limit() {
        // Prerequisite A (§ 276 BGB Verschulden): 1 bool (penumbra capable)
        let s276 = TatbestandSpecV2 {
            element_is_bool: vec![true],
            trigger: None,
            holds: BoolExprV2::Var(0),
            remedies: Vec::new(),
            tier3_hook: None,
        };
        // Exclusion bar B (§ 280 Abs. 1 S. 2 Exculpation): Excludes link -> !holds
        let exculp = TatbestandSpecV2 {
            element_is_bool: vec![true],
            trigger: None,
            holds: BoolExprV2::Var(0),
            remedies: Vec::new(),
            tier3_hook: None,
        };
        // Root (§ 280 BGB): [schuldverhaeltnis, pflichtverletzung, vertretenmuessen(ref s276), nicht_ausgeschlossen(ref Excludes exculp)]
        let s280 = TatbestandSpecV2 {
            element_is_bool: vec![true, true, true, true],
            trigger: Some(BoolExprV2::Var(0)),
            holds: BoolExprV2::All(vec![
                BoolExprV2::Var(0),
                BoolExprV2::Var(1),
                BoolExprV2::Var(2),
                BoolExprV2::Var(3),
            ]),
            remedies: Vec::new(),
            tier3_hook: None,
        };

        // 1. Crisp Holds when § 276 holds and exculpation does NOT hold
        let res_holds = eval_norm_graph_v2(
            &s280,
            &[
                NormRefBindingV2 {
                    bind_elem_idx: 2,
                    relation: NormRefRelation::Requires,
                    target_spec: s276.clone(),
                    target_facts: vec![FactValueV2::Bool(KleeneBool::CoreTrue)],
                    nested_refs: Vec::new(),
                },
                NormRefBindingV2 {
                    bind_elem_idx: 3,
                    relation: NormRefRelation::Excludes,
                    target_spec: exculp.clone(),
                    target_facts: vec![FactValueV2::Bool(KleeneBool::CoreFalse)],
                    nested_refs: Vec::new(),
                },
            ],
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreFalse), // overridden by s276 binding
                FactValueV2::Bool(KleeneBool::CoreFalse), // overridden by exculp binding
            ],
        )
        .unwrap();
        assert_eq!(res_holds.root.exact_verdict_mask, VERDICT_BIT_HOLDS);
        assert_eq!(res_holds.resolved_ref_envelopes.len(), 2);

        // 2. Prerequisite Negated -> root Negated
        let res_neg = eval_norm_graph_v2(
            &s280,
            &[NormRefBindingV2 {
                bind_elem_idx: 2,
                relation: NormRefRelation::Requires,
                target_spec: s276.clone(),
                target_facts: vec![FactValueV2::Bool(KleeneBool::CoreFalse)],
                nested_refs: Vec::new(),
            }],
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue), // overridden to CoreFalse
                FactValueV2::Bool(KleeneBool::CoreTrue),
            ],
        )
        .unwrap();
        assert_eq!(res_neg.root.exact_verdict_mask, VERDICT_BIT_NEGATED);

        // 3. Prerequisite Penumbra -> root Penumbra envelope (Holds | Negated)
        let res_pen = eval_norm_graph_v2(
            &s280,
            &[NormRefBindingV2 {
                bind_elem_idx: 2,
                relation: NormRefRelation::Requires,
                target_spec: s276.clone(),
                target_facts: vec![FactValueV2::Bool(KleeneBool::Penumbra)],
                nested_refs: Vec::new(),
            }],
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
            ],
        )
        .unwrap();
        assert_eq!(res_pen.root.exact_verdict_mask, VERDICT_BIT_HOLDS | VERDICT_BIT_NEGATED);

        // 4. Depth > MAX_NORM_REF_DEPTH must fail closed with TooDeep
        let mut deep = NormRefBindingV2 {
            bind_elem_idx: 0,
            relation: NormRefRelation::Requires,
            target_spec: s276.clone(),
            target_facts: vec![FactValueV2::Bool(KleeneBool::CoreTrue)],
            nested_refs: Vec::new(),
        };
        for _ in 0..MAX_NORM_REF_DEPTH {
            deep = NormRefBindingV2 {
                bind_elem_idx: 0,
                relation: NormRefRelation::Requires,
                target_spec: s276.clone(),
                target_facts: vec![FactValueV2::Bool(KleeneBool::CoreTrue)],
                nested_refs: vec![deep],
            };
        }
        let err = eval_norm_graph_v2(
            &s276,
            &[deep],
            &[FactValueV2::Bool(KleeneBool::CoreTrue)],
        )
        .unwrap_err();
        assert_eq!(err, TatbestandError::TooDeep);

        // 5. RT-04a: child atypik_routed_to_human=true under Excludes injects Penumbra & propagates atypik to root
        let child_atypik = TatbestandSpecV2 {
            element_is_bool: vec![true],
            trigger: None,
            holds: BoolExprV2::Var(0),
            remedies: Vec::new(),
            tier3_hook: Some(Tier3HookV2 {
                atypik_ventil_idx: Some(0),
                rosenberg: None,
                horty: None,
                farkas_cone: None,
            }),
        };
        let res_atyp = eval_norm_graph_v2(
            &s280,
            &[NormRefBindingV2 {
                bind_elem_idx: 3,
                relation: NormRefRelation::Excludes,
                target_spec: child_atypik.clone(),
                target_facts: vec![FactValueV2::Bool(KleeneBool::CoreTrue)],
                nested_refs: Vec::new(),
            }],
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreFalse),
            ],
        )
        .unwrap();
        assert_eq!(res_atyp.resolved_ref_envelopes[0].2, KleeneBool::Penumbra);
        assert!(res_atyp.root.atypik_routed_to_human);
        assert_eq!(res_atyp.root.exact_verdict_mask, VERDICT_BIT_HOLDS | VERDICT_BIT_NEGATED);

        // 6. RT-04b: duplicate bind_elem_idx rejected with InvalidSpec
        let err_dup = eval_norm_graph_v2(
            &s280,
            &[
                NormRefBindingV2 {
                    bind_elem_idx: 2,
                    relation: NormRefRelation::Requires,
                    target_spec: s276.clone(),
                    target_facts: vec![FactValueV2::Bool(KleeneBool::CoreTrue)],
                    nested_refs: Vec::new(),
                },
                NormRefBindingV2 {
                    bind_elem_idx: 2,
                    relation: NormRefRelation::Requires,
                    target_spec: s276.clone(),
                    target_facts: vec![FactValueV2::Bool(KleeneBool::CoreFalse)],
                    nested_refs: Vec::new(),
                },
            ],
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Bool(KleeneBool::CoreTrue),
            ],
        )
        .unwrap_err();
        assert_eq!(err_dup, TatbestandError::InvalidSpec);

        // 7. RT-04c: Quantifies binding propagates child remedy envelope into parent integer element
        let child_quant = TatbestandSpecV2 {
            element_is_bool: vec![true],
            trigger: None,
            holds: BoolExprV2::Var(0),
            remedies: vec![RemedySpecV2 {
                when_holds: IntExprV2::Const(5000),
                when_negated: None,
            }],
            tier3_hook: None,
        };
        let parent_quant = TatbestandSpecV2 {
            element_is_bool: vec![true, false],
            trigger: Some(BoolExprV2::Var(0)),
            holds: BoolExprV2::All(vec![
                BoolExprV2::Var(0),
                BoolExprV2::Cmp(CmpOp::Ge, IntExprV2::Var(1), IntExprV2::Const(5000)),
            ]),
            remedies: Vec::new(),
            tier3_hook: None,
        };
        let res_q = eval_norm_graph_v2(
            &parent_quant,
            &[NormRefBindingV2 {
                bind_elem_idx: 1,
                relation: NormRefRelation::Quantifies,
                target_spec: child_quant,
                target_facts: vec![FactValueV2::Bool(KleeneBool::CoreTrue)],
                nested_refs: Vec::new(),
            }],
            &[FactValueV2::Bool(KleeneBool::CoreTrue), FactValueV2::Int(0)],
        )
        .unwrap();
        assert_eq!(res_q.root.exact_verdict_mask, VERDICT_BIT_HOLDS);
    }

    #[test]
    fn test_v2_guarded_division_no_spurious_div_zero() {
        let spec = TatbestandSpecV2 {
            element_is_bool: vec![true, false],
            trigger: Some(BoolExprV2::Var(0)),
            holds: BoolExprV2::All(vec![
                BoolExprV2::Var(0),
                BoolExprV2::Cmp(CmpOp::Gt, IntExprV2::Var(1), IntExprV2::Const(0)),
            ]),
            remedies: vec![RemedySpecV2 {
                when_holds: IntExprV2::DivFloor(Box::new(IntExprV2::Const(100)), Box::new(IntExprV2::Var(1))),
                when_negated: None,
            }],
            tier3_hook: None,
        };
        let out_silent = eval_tatbestand_v2(
            &spec,
            &[FactValueV2::Bool(KleeneBool::CoreFalse), FactValueV2::Int(0)],
        )
        .unwrap();
        assert_eq!(out_silent.exact_verdict_mask, VERDICT_BIT_SILENT);
        assert_eq!(out_silent.remedy_envelopes, vec![(0, 0)]);

        let out_neg = eval_tatbestand_v2(
            &spec,
            &[FactValueV2::Bool(KleeneBool::CoreTrue), FactValueV2::Int(0)],
        )
        .unwrap();
        assert_eq!(out_neg.exact_verdict_mask, VERDICT_BIT_NEGATED);
        assert_eq!(out_neg.remedy_envelopes, vec![(0, 0)]);

        let out_holds = eval_tatbestand_v2(
            &spec,
            &[FactValueV2::Bool(KleeneBool::CoreTrue), FactValueV2::Int(4)],
        )
        .unwrap();
        assert_eq!(out_holds.exact_verdict_mask, VERDICT_BIT_HOLDS);
        assert_eq!(out_holds.remedy_envelopes, vec![(25, 25)]);
    }

    fn ref_bruteforce_prime_implicants(trues: &[bool], penumbra_idxs: &[usize]) -> Vec<(u64, u64)> {
        let k = penumbra_idxs.len();
        if k == 0 {
            return if trues.first().copied().unwrap_or(false) {
                vec![(0, 0)]
            } else {
                Vec::new()
            };
        }
        let n_corners = 1usize << k;
        assert_eq!(trues.len(), n_corners);

        let is_implicant = |care: u16, pos: u16| -> bool {
            for (m, &is_t) in trues.iter().enumerate() {
                if ((m as u16) & care) == pos && !is_t {
                    return false;
                }
            }
            true
        };

        let mut out: Vec<(u64, u64)> = Vec::new();
        let full_care: u16 = ((1u32 << k) - 1) as u16;
        for care in 0..=full_care {
            // Enumerate all submasks `pos` of `care`
            let mut pos = care;
            loop {
                if is_implicant(care, pos) {
                    // Prime iff no single bit of `care` can be dropped while staying an implicant
                    let mut is_prime = true;
                    let mut bits = care;
                    while bits != 0 {
                        let bit = 1u16 << bits.trailing_zeros();
                        bits ^= bit;
                        if is_implicant(care & !bit, pos & !bit) {
                            is_prime = false;
                            break;
                        }
                    }
                    if is_prime {
                        let mut pos_global: u64 = 0;
                        let mut neg_global: u64 = 0;
                        for (j, &elem_idx) in penumbra_idxs.iter().enumerate() {
                            if ((care >> j) & 1) != 0 {
                                if ((pos >> j) & 1) != 0 {
                                    pos_global |= 1u64 << elem_idx;
                                } else {
                                    neg_global |= 1u64 << elem_idx;
                                }
                            }
                        }
                        out.push((pos_global, neg_global));
                    }
                }
                if pos == 0 {
                    break;
                }
                pos = (pos - 1) & care;
            }
        }
        out.sort_unstable();
        out
    }

    #[test]
    fn test_v2_holds_guarded_divisor_narrows_range_and_missing() {
        let spec = TatbestandSpecV2 {
            element_is_bool: vec![true, false, false],
            trigger: Some(BoolExprV2::Var(0)),
            holds: BoolExprV2::All(vec![
                BoolExprV2::Var(0),
                BoolExprV2::Cmp(CmpOp::Gt, IntExprV2::Var(2), IntExprV2::Const(0)),
            ]),
            remedies: vec![RemedySpecV2 {
                when_holds: IntExprV2::DivFloor(
                    Box::new(IntExprV2::Var(1)),
                    Box::new(IntExprV2::Var(2)),
                ),
                when_negated: None,
            }],
            tier3_hook: None,
        };
        let out_range = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::Penumbra),
                FactValueV2::Int(100),
                FactValueV2::IntRange(IntInterval { lo: 0, hi: 10 }),
            ],
        )
        .expect("gt(d, 0) guard must narrow [0, 10] to [1, 10] without div-by-zero");
        assert_eq!(out_range.remedy_envelopes, vec![(0, 100)]);

        let out_crisp_trig = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Int(100),
                FactValueV2::IntRange(IntInterval { lo: 0, hi: 10 }),
            ],
        )
        .expect("gt(d, 0) guard with CoreTrue trigger must yield [(0, 100)] including Negated at d=0");
        assert_eq!(out_crisp_trig.remedy_envelopes, vec![(0, 100)]);

        let out_pos_only = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Int(100),
                FactValueV2::IntRange(IntInterval { lo: 1, hi: 10 }),
            ],
        )
        .expect("d in [1, 10] excludes Negated and yields [(10, 100)]");
        assert_eq!(out_pos_only.remedy_envelopes, vec![(10, 100)]);

        let out_missing = eval_tatbestand_v2(
            &spec,
            &[
                FactValueV2::Bool(KleeneBool::CoreTrue),
                FactValueV2::Int(100),
                FactValueV2::IntRange(IntInterval { lo: 0, hi: 100_000 }),
            ],
        )
        .expect("gt(d, 0) guard must narrow Missing integer domain >= 1 without div-by-zero");
        assert_eq!(out_missing.remedy_envelopes, vec![(0, 100)]);
    }

    #[test]
    fn test_v2_child_atypik_propagates_silent_and_preserves_quantifies_fact() {
        let child = TatbestandSpecV2 {
            element_is_bool: vec![true, true],
            trigger: None,
            holds: BoolExprV2::Var(1),
            remedies: vec![RemedySpecV2 {
                when_holds: IntExprV2::Const(5000),
                when_negated: Some(IntExprV2::Const(100)),
            }],
            tier3_hook: Some(Tier3HookV2 {
                atypik_ventil_idx: Some(0),
                rosenberg: None,
                horty: None,
                farkas_cone: None,
            }),
        };
        let parent = TatbestandSpecV2 {
            element_is_bool: vec![true, false],
            trigger: Some(BoolExprV2::Var(0)),
            holds: BoolExprV2::Cmp(CmpOp::Eq, IntExprV2::Var(1), IntExprV2::Const(0)),
            remedies: vec![RemedySpecV2 {
                when_holds: IntExprV2::Const(777),
                when_negated: None,
            }],
            tier3_hook: None,
        };
        let res = eval_norm_graph_v2(
            &parent,
            &[NormRefBindingV2 {
                bind_elem_idx: 1,
                relation: NormRefRelation::Quantifies,
                target_spec: child,
                target_facts: vec![
                    FactValueV2::Bool(KleeneBool::CoreTrue),
                    FactValueV2::Bool(KleeneBool::CoreTrue),
                ],
                nested_refs: Vec::new(),
            }],
            &[FactValueV2::Bool(KleeneBool::CoreTrue), FactValueV2::Int(5000)],
        )
        .expect("child atypik Quantifies propagation should succeed cleanly");
        assert!(res.root.atypik_routed_to_human);
        assert_eq!(res.root.exact_verdict_mask, VERDICT_BIT_SILENT);
        assert_eq!(res.root.kleene_verdict_mask, VERDICT_BIT_SILENT);
        assert!(res.root.causally_irrelevant);
        assert!(res.root.minimal_holds_implicants.is_empty());
        assert_eq!(res.root.remedy_envelopes, vec![(0, 0)]);
    }

    #[test]
    fn qm_prime_implicants_exhaustive_k0_to_k8() {
        // k = 0 edge cases
        assert_eq!(qm_prime_implicants(&[], &[]), Vec::<(u64, u64)>::new());
        assert_eq!(qm_prime_implicants(&[false], &[]), Vec::<(u64, u64)>::new());
        assert_eq!(qm_prime_implicants(&[true], &[]), vec![(0, 0)]);

        for k in 1..=MAX_EXACT_PENUMBRA {
            let n = 1usize << k;
            // Non-trivial global element indices to verify bit mapping
            let idxs: Vec<usize> = (0..k).map(|i| i * 3 + 1).collect();

            // 1. All-false (empty)
            let all_false = vec![false; n];
            assert_eq!(qm_prime_implicants(&all_false, &idxs), Vec::<(u64, u64)>::new());

            // 2. All-true (tautology fast-path)
            let all_true = vec![true; n];
            assert_eq!(qm_prime_implicants(&all_true, &idxs), vec![(0, 0)]);

            // 3. All(p0..p_{k-1}): only corner (n - 1) is true
            let mut all_vars = vec![false; n];
            all_vars[n - 1] = true;
            let expected_all_pos: u64 = idxs.iter().fold(0u64, |acc, &idx| acc | (1u64 << idx));
            assert_eq!(qm_prime_implicants(&all_vars, &idxs), vec![(expected_all_pos, 0)]);

            // 4. Single all-false corner (corner 0 is true)
            let mut only_zero = vec![false; n];
            only_zero[0] = true;
            assert_eq!(qm_prime_implicants(&only_zero, &idxs), vec![(0, expected_all_pos)]);

            // 5. Any(p0..p_{k-1}): every corner except 0 is true
            let mut any_vars = vec![true; n];
            any_vars[0] = false;
            let mut expected_any: Vec<(u64, u64)> =
                idxs.iter().map(|&idx| (1u64 << idx, 0)).collect();
            expected_any.sort_unstable();
            assert_eq!(qm_prime_implicants(&any_vars, &idxs), expected_any);
        }
    }

    #[test]
    fn qm_prime_implicants_mixed_and_cap_exceeded() {
        // Mixed(252 true) at k = 8: Any(p0..p5) with p6, p7 irrelevant
        let k = 8usize;
        let facts = vec![FactValueV2::Bool(KleeneBool::Penumbra); k];
        let mixed_spec = TatbestandSpecV2 {
            element_is_bool: vec![true; k],
            trigger: None,
            holds: BoolExprV2::Any((0..6).map(BoolExprV2::Var).collect()),
            remedies: vec![],
            tier3_hook: None,
        };
        let out = eval_tatbestand_v2(&mixed_spec, &facts).unwrap();
        assert_eq!(out.exact_verdict_mask, VERDICT_BIT_HOLDS | VERDICT_BIT_NEGATED);
        let expected_mixed: Vec<(u64, u64)> = (0..6).map(|i| (1u64 << i, 0)).collect();
        assert_eq!(out.minimal_holds_implicants, expected_mixed);

        // Formula exceeding MAX_PRIME_IMPLICANTS = 32:
        // At k = 6, popcount(m) in {2, 3} has C(6,2)*4 = 60 prime implicants.
        let idxs6: Vec<usize> = (0..6).collect();
        let trues6: Vec<bool> = (0..(1usize << 6))
            .map(|m| matches!(m.count_ones(), 2 | 3))
            .collect();
        let ref6 = ref_bruteforce_prime_implicants(&trues6, &idxs6);
        assert!(ref6.len() > MAX_PRIME_IMPLICANTS);
        let qm6 = qm_prime_implicants(&trues6, &idxs6);
        assert_eq!(qm6.len(), MAX_PRIME_IMPLICANTS);
        assert_eq!(qm6, qm_prime_implicants(&trues6, &idxs6)); // deterministic
        for w in qm6.windows(2) {
            assert!(w[0] < w[1], "implicants must be strictly sorted and unique");
        }
        for imp in &qm6 {
            assert!(ref6.binary_search(imp).is_ok(), "returned cube must be a true prime implicant");
        }

        // At k = 8, odd parity has 128 single-corner prime implicants (far above 32).
        let idxs8: Vec<usize> = (0..8).collect();
        let parity8: Vec<bool> = (0..(1usize << 8)).map(|m| (m.count_ones() & 1) == 1).collect();
        let qm8 = qm_prime_implicants(&parity8, &idxs8);
        assert_eq!(qm8.len(), MAX_PRIME_IMPLICANTS);
        assert_eq!(qm8, qm_prime_implicants(&parity8, &idxs8));
        for w in qm8.windows(2) {
            assert!(w[0] < w[1]);
        }
        for &(pos, neg) in &qm8 {
            assert_eq!(pos & neg, 0);
            assert_eq!((pos | neg), 0xFF);
            assert_eq!((pos.count_ones() & 1), 1);
        }

        // Exercise binary_search_by_key fallback path (k > MAX_EXACT_PENUMBRA)
        let k9 = MAX_EXACT_PENUMBRA + 1;
        let idxs9: Vec<usize> = (0..k9).collect();
        let mut any9 = vec![true; 1usize << k9];
        any9[0] = false;
        let expected_any9: Vec<(u64, u64)> = (0..k9).map(|i| (1u64 << i, 0)).collect();
        assert_eq!(qm_prime_implicants(&any9, &idxs9), expected_any9);
    }

    #[test]
    fn qm_prime_implicants_matches_bruteforce_reference_k_le_6() {
        let mut seed: u64 = 0x9E37_79B9_7F4A_7C15;
        let mut next_u64 = || -> u64 {
            seed ^= seed << 13;
            seed ^= seed >> 7;
            seed ^= seed << 17;
            seed
        };

        for k in 0..=6usize {
            let n = 1usize << k;
            let idxs: Vec<usize> = (0..k).map(|i| i * 2 + 3).collect();
            let trials = if k <= 4 { 60 } else { 30 };
            for trial in 0..trials {
                // Vary true-density across trials (sparse, balanced, dense)
                let threshold = ((trial * 13) % 100) as u64;
                let trues: Vec<bool> = (0..n).map(|_| (next_u64() % 100) < threshold).collect();

                let expected = ref_bruteforce_prime_implicants(&trues, &idxs);
                let actual = qm_prime_implicants(&trues, &idxs);
                let actual_repeat = qm_prime_implicants(&trues, &idxs);
                assert_eq!(actual, actual_repeat, "output must be deterministic");

                for w in actual.windows(2) {
                    assert!(w[0] < w[1], "output must be strictly sorted and deduplicated");
                }

                if expected.len() <= MAX_PRIME_IMPLICANTS {
                    assert_eq!(actual, expected, "mismatch for k={k} trial={trial}");
                } else {
                    assert_eq!(actual.len(), MAX_PRIME_IMPLICANTS);
                    for imp in &actual {
                        assert!(
                            expected.binary_search(imp).is_ok(),
                            "non-prime implicant {imp:?} for k={k} trial={trial}"
                        );
                    }
                }
            }
        }
    }
}

// ============================================================================
// NormVM Tatbestand Protocol v2 — 3-Valued Kleene/Supervaluation + Abductive
// Prime Implicants + Interval/Numeric Remedies + Tier-3 Balancing/Burden Hooks
// ============================================================================

pub const MAX_EXACT_PENUMBRA: usize = 8;
pub const MAX_PRIME_IMPLICANTS: usize = 32;

pub const VERDICT_BIT_HOLDS: u8 = 1 << 0;
pub const VERDICT_BIT_NEGATED: u8 = 1 << 1;
pub const VERDICT_BIT_SILENT: u8 = 1 << 2;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum KleeneBool {
    CoreFalse,
    CoreTrue,
    Penumbra,
}

impl KleeneBool {
    #[inline]
    pub const fn not(self) -> Self {
        match self {
            Self::CoreFalse => Self::CoreTrue,
            Self::CoreTrue => Self::CoreFalse,
            Self::Penumbra => Self::Penumbra,
        }
    }

    #[inline]
    pub const fn and(self, rhs: Self) -> Self {
        match (self, rhs) {
            (Self::CoreFalse, _) | (_, Self::CoreFalse) => Self::CoreFalse,
            (Self::CoreTrue, Self::CoreTrue) => Self::CoreTrue,
            _ => Self::Penumbra,
        }
    }

    #[inline]
    pub const fn or(self, rhs: Self) -> Self {
        match (self, rhs) {
            (Self::CoreTrue, _) | (_, Self::CoreTrue) => Self::CoreTrue,
            (Self::CoreFalse, Self::CoreFalse) => Self::CoreFalse,
            _ => Self::Penumbra,
        }
    }

    #[inline]
    pub const fn to_mask(engaged: Self, holds: Self) -> u8 {
        let can_silent = matches!(engaged, Self::CoreFalse | Self::Penumbra);
        let can_engage = matches!(engaged, Self::CoreTrue | Self::Penumbra);
        let can_hold = matches!(holds, Self::CoreTrue | Self::Penumbra);
        let can_neg = matches!(holds, Self::CoreFalse | Self::Penumbra);
        let mut mask = 0u8;
        if can_silent {
            mask |= VERDICT_BIT_SILENT;
        }
        if can_engage && can_hold {
            mask |= VERDICT_BIT_HOLDS;
        }
        if can_engage && can_neg {
            mask |= VERDICT_BIT_NEGATED;
        }
        mask
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct IntInterval {
    pub lo: i128,
    pub hi: i128,
}

#[inline]
fn div_half_up_i128(n: i128, d: i128) -> Result<i128, TatbestandError> {
    if d == 0 {
        return Err(TatbestandError::DivisionByZero);
    }
    let neg = (n < 0) ^ (d < 0);
    let na = n.unsigned_abs();
    let da = d.unsigned_abs();
    let q0 = na / da;
    let rem = na % da;
    let half_up = if da & 1 == 0 { rem >= da / 2 } else { rem > da / 2 };
    let mag = if half_up {
        q0.checked_add(1).ok_or(TatbestandError::Overflow)?
    } else {
        q0
    };
    if neg {
        if mag == (1_u128 << 127) {
            Ok(i128::MIN)
        } else {
            let pos = i128::try_from(mag).map_err(|_| TatbestandError::Overflow)?;
            pos.checked_neg().ok_or(TatbestandError::Overflow)
        }
    } else {
        i128::try_from(mag).map_err(|_| TatbestandError::Overflow)
    }
}

impl IntInterval {
    #[inline]
    pub const fn point(v: i128) -> Self {
        Self { lo: v, hi: v }
    }

    pub fn add(self, rhs: Self) -> Result<Self, TatbestandError> {
        Ok(Self {
            lo: self.lo.checked_add(rhs.lo).ok_or(TatbestandError::Overflow)?,
            hi: self.hi.checked_add(rhs.hi).ok_or(TatbestandError::Overflow)?,
        })
    }

    pub fn sub(self, rhs: Self) -> Result<Self, TatbestandError> {
        Ok(Self {
            lo: self.lo.checked_sub(rhs.hi).ok_or(TatbestandError::Overflow)?,
            hi: self.hi.checked_sub(rhs.lo).ok_or(TatbestandError::Overflow)?,
        })
    }

    pub fn mul(self, rhs: Self) -> Result<Self, TatbestandError> {
        let corners = [
            self.lo.checked_mul(rhs.lo).ok_or(TatbestandError::Overflow)?,
            self.lo.checked_mul(rhs.hi).ok_or(TatbestandError::Overflow)?,
            self.hi.checked_mul(rhs.lo).ok_or(TatbestandError::Overflow)?,
            self.hi.checked_mul(rhs.hi).ok_or(TatbestandError::Overflow)?,
        ];
        Ok(Self {
            lo: *corners.iter().min().expect("4 items"),
            hi: *corners.iter().max().expect("4 items"),
        })
    }

    pub fn div_floor(self, rhs: Self) -> Result<Self, TatbestandError> {
        if rhs.lo <= 0 && rhs.hi >= 0 {
            return Err(TatbestandError::DivisionByZero);
        }
        let corners = [
            self.lo.checked_div_euclid(rhs.lo).ok_or(TatbestandError::Overflow)?,
            self.lo.checked_div_euclid(rhs.hi).ok_or(TatbestandError::Overflow)?,
            self.hi.checked_div_euclid(rhs.lo).ok_or(TatbestandError::Overflow)?,
            self.hi.checked_div_euclid(rhs.hi).ok_or(TatbestandError::Overflow)?,
        ];
        Ok(Self {
            lo: *corners.iter().min().expect("4 items"),
            hi: *corners.iter().max().expect("4 items"),
        })
    }

    pub fn div_half_up(self, rhs: Self) -> Result<Self, TatbestandError> {
        if rhs.lo <= 0 && rhs.hi >= 0 {
            return Err(TatbestandError::DivisionByZero);
        }
        let corners = [
            div_half_up_i128(self.lo, rhs.lo)?,
            div_half_up_i128(self.lo, rhs.hi)?,
            div_half_up_i128(self.hi, rhs.lo)?,
            div_half_up_i128(self.hi, rhs.hi)?,
        ];
        Ok(Self {
            lo: *corners.iter().min().expect("4 items"),
            hi: *corners.iter().max().expect("4 items"),
        })
    }

    #[inline]
    pub fn min_iv(self, rhs: Self) -> Self {
        Self { lo: self.lo.min(rhs.lo), hi: self.hi.min(rhs.hi) }
    }

    #[inline]
    pub fn max_iv(self, rhs: Self) -> Self {
        Self { lo: self.lo.max(rhs.lo), hi: self.hi.max(rhs.hi) }
    }

    #[inline]
    pub fn cmp(op: CmpOp, a: Self, b: Self) -> KleeneBool {
        match op {
            CmpOp::Lt => {
                if a.hi < b.lo {
                    KleeneBool::CoreTrue
                } else if a.lo >= b.hi {
                    KleeneBool::CoreFalse
                } else {
                    KleeneBool::Penumbra
                }
            }
            CmpOp::Le => {
                if a.hi <= b.lo {
                    KleeneBool::CoreTrue
                } else if a.lo > b.hi {
                    KleeneBool::CoreFalse
                } else {
                    KleeneBool::Penumbra
                }
            }
            CmpOp::Gt => {
                if a.lo > b.hi {
                    KleeneBool::CoreTrue
                } else if a.hi <= b.lo {
                    KleeneBool::CoreFalse
                } else {
                    KleeneBool::Penumbra
                }
            }
            CmpOp::Ge => {
                if a.lo >= b.hi {
                    KleeneBool::CoreTrue
                } else if a.hi < b.lo {
                    KleeneBool::CoreFalse
                } else {
                    KleeneBool::Penumbra
                }
            }
            CmpOp::Eq => {
                if a.lo == a.hi && b.lo == b.hi && a.lo == b.lo {
                    KleeneBool::CoreTrue
                } else if a.hi < b.lo || b.hi < a.lo {
                    KleeneBool::CoreFalse
                } else {
                    KleeneBool::Penumbra
                }
            }
            CmpOp::Ne => Self::cmp(CmpOp::Eq, a, b).not(),
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FactValueV2 {
    Bool(KleeneBool),
    Int(i128),
    IntRange(IntInterval),
    Missing,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum IntExprV2 {
    Var(usize),
    Const(i128),
    Add(Box<IntExprV2>, Box<IntExprV2>),
    Sub(Box<IntExprV2>, Box<IntExprV2>),
    Mul(Box<IntExprV2>, Box<IntExprV2>),
    DivFloor(Box<IntExprV2>, Box<IntExprV2>),
    DivHalfUp(Box<IntExprV2>, Box<IntExprV2>),
    Min(Box<IntExprV2>, Box<IntExprV2>),
    Max(Box<IntExprV2>, Box<IntExprV2>),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum BoolExprV2 {
    Var(usize),
    Const(bool),
    Not(Box<BoolExprV2>),
    All(Vec<BoolExprV2>),
    Any(Vec<BoolExprV2>),
    Cmp(CmpOp, IntExprV2, IntExprV2),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemedySpecV2 {
    pub when_holds: IntExprV2,
    pub when_negated: Option<IntExprV2>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HortyHookV2 {
    pub cases: Vec<crate::horty::PrecedentCase>,
    pub pro_indices: Vec<(usize, u32)>,
    pub con_indices: Vec<(usize, u32)>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FarkasConeV2 {
    pub a_rows: Vec<Vec<i128>>,
    pub b: Vec<i128>,
    pub c: Vec<i128>,
    pub lam: Vec<i128>,
    pub k: i128,
    pub tau: i128,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Tier3HookV2 {
    pub atypik_ventil_idx: Option<usize>,
    pub rosenberg: Option<(usize, usize, usize)>,
    pub horty: Option<HortyHookV2>,
    pub farkas_cone: Option<FarkasConeV2>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Tier3ResultV2 {
    pub atypik_routed_to_human: bool,
    pub rosenberg_verdict: Option<StatutoryVerdict>,
    pub horty_classification: Option<i64>,
    pub horty_supporting_safe: Option<i64>,
    pub horty_supporting_liable: Option<i64>,
    pub farkas_cone_verified: Option<bool>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TatbestandSpecV2 {
    pub element_is_bool: Vec<bool>,
    pub trigger: Option<BoolExprV2>,
    pub holds: BoolExprV2,
    pub remedies: Vec<RemedySpecV2>,
    pub tier3_hook: Option<Tier3HookV2>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TatbestandV2Outcome {
    pub kleene_verdict_mask: u8,
    pub exact_verdict_mask: u8,
    pub exact_supervaluation: bool,
    pub causally_irrelevant: bool,
    pub decisive_penumbra_mask: u64,
    pub irrelevant_penumbra_mask: u64,
    pub minimal_holds_implicants: Vec<(u64, u64)>,
    pub remedy_envelopes: Vec<(i128, i128)>,
    pub atypik_routed_to_human: bool,
    pub tier3_result: Option<Tier3ResultV2>,
}

fn check_int_v2(e: &IntExprV2, spec_bool: &[bool], depth: usize, nodes: &mut usize) -> Result<(), TatbestandError> {
    if depth > MAX_DEPTH {
        return Err(TatbestandError::TooDeep);
    }
    *nodes += 1;
    if *nodes > MAX_NODES {
        return Err(TatbestandError::TooLarge);
    }
    match e {
        IntExprV2::Var(i) => match spec_bool.get(*i) {
            None => Err(TatbestandError::UnknownElement(*i)),
            Some(true) => Err(TatbestandError::TypeMismatch(*i)),
            Some(false) => Ok(()),
        },
        IntExprV2::Const(_) => Ok(()),
        IntExprV2::Add(a, b)
        | IntExprV2::Sub(a, b)
        | IntExprV2::Mul(a, b)
        | IntExprV2::DivFloor(a, b)
        | IntExprV2::DivHalfUp(a, b)
        | IntExprV2::Min(a, b)
        | IntExprV2::Max(a, b) => {
            check_int_v2(a, spec_bool, depth + 1, nodes)?;
            check_int_v2(b, spec_bool, depth + 1, nodes)
        }
    }
}

fn check_bool_v2(e: &BoolExprV2, spec_bool: &[bool], depth: usize, nodes: &mut usize) -> Result<(), TatbestandError> {
    if depth > MAX_DEPTH {
        return Err(TatbestandError::TooDeep);
    }
    *nodes += 1;
    if *nodes > MAX_NODES {
        return Err(TatbestandError::TooLarge);
    }
    match e {
        BoolExprV2::Var(i) => match spec_bool.get(*i) {
            None => Err(TatbestandError::UnknownElement(*i)),
            Some(false) => Err(TatbestandError::TypeMismatch(*i)),
            Some(true) => Ok(()),
        },
        BoolExprV2::Const(_) => Ok(()),
        BoolExprV2::Not(x) => check_bool_v2(x, spec_bool, depth + 1, nodes),
        BoolExprV2::All(xs) | BoolExprV2::Any(xs) => {
            if xs.is_empty() {
                return Err(TatbestandError::EmptyJunction);
            }
            for x in xs {
                check_bool_v2(x, spec_bool, depth + 1, nodes)?;
            }
            Ok(())
        }
        BoolExprV2::Cmp(_, a, b) => {
            check_int_v2(a, spec_bool, depth + 1, nodes)?;
            check_int_v2(b, spec_bool, depth + 1, nodes)
        }
    }
}

fn chk_bool_idx(idx: usize, spec_bool: &[bool]) -> Result<(), TatbestandError> {
    match spec_bool.get(idx) {
        None => Err(TatbestandError::UnknownElement(idx)),
        Some(false) => Err(TatbestandError::TypeMismatch(idx)),
        Some(true) => Ok(()),
    }
}

fn eval_bool_under_facts_ivs(
    e: &BoolExprV2,
    facts: &[FactValueV2],
    ivs: &[Option<IntInterval>],
) -> KleeneBool {
    match e {
        BoolExprV2::Var(i) => match facts.get(*i) {
            Some(FactValueV2::Bool(k)) => *k,
            _ => KleeneBool::Penumbra,
        },
        BoolExprV2::Const(true) => KleeneBool::CoreTrue,
        BoolExprV2::Const(false) => KleeneBool::CoreFalse,
        BoolExprV2::Not(x) => eval_bool_under_facts_ivs(x, facts, ivs).not(),
        BoolExprV2::All(xs) => xs
            .iter()
            .fold(KleeneBool::CoreTrue, |acc, x| acc.and(eval_bool_under_facts_ivs(x, facts, ivs))),
        BoolExprV2::Any(xs) => xs
            .iter()
            .fold(KleeneBool::CoreFalse, |acc, x| acc.or(eval_bool_under_facts_ivs(x, facts, ivs))),
        BoolExprV2::Cmp(op, a, b) => {
            if let (Ok(ai), Ok(bi)) = (eval_int_v2_iv(a, ivs), eval_int_v2_iv(b, ivs)) {
                IntInterval::cmp(*op, ai, bi)
            } else {
                KleeneBool::Penumbra
            }
        }
    }
}

fn flip_cmp_op(op: CmpOp) -> CmpOp {
    match op {
        CmpOp::Lt => CmpOp::Gt,
        CmpOp::Le => CmpOp::Ge,
        CmpOp::Gt => CmpOp::Lt,
        CmpOp::Ge => CmpOp::Le,
        CmpOp::Eq => CmpOp::Eq,
        CmpOp::Ne => CmpOp::Ne,
    }
}

fn negate_cmp_op(op: CmpOp) -> CmpOp {
    match op {
        CmpOp::Lt => CmpOp::Ge,
        CmpOp::Le => CmpOp::Gt,
        CmpOp::Gt => CmpOp::Le,
        CmpOp::Ge => CmpOp::Lt,
        CmpOp::Eq => CmpOp::Ne,
        CmpOp::Ne => CmpOp::Eq,
    }
}

fn unwrap_var_shift(e: &IntExprV2) -> Option<(usize, i128)> {
    match e {
        IntExprV2::Var(i) => Some((*i, 0)),
        IntExprV2::Add(a, b) => match (a.as_ref(), b.as_ref()) {
            (IntExprV2::Var(i), IntExprV2::Const(k)) | (IntExprV2::Const(k), IntExprV2::Var(i)) => Some((*i, *k)),
            _ => None,
        },
        IntExprV2::Sub(a, b) => match (a.as_ref(), b.as_ref()) {
            (IntExprV2::Var(i), IntExprV2::Const(k)) => k.checked_neg().map(|nk| (*i, nk)),
            _ => None,
        },
        _ => None,
    }
}

fn apply_cmp_tighten(op: CmpOp, lhs: &IntExprV2, rhs: &IntExprV2, ivs: &mut [Option<IntInterval>]) {
    if let (Some((idx, shift)), Ok(riv_raw)) = (unwrap_var_shift(lhs), eval_int_v2_iv(rhs, ivs)) {
        let Some(Some(cur)) = ivs.get_mut(idx) else {
            return;
        };
        let lo_bound = riv_raw.lo.saturating_sub(shift);
        let hi_bound = riv_raw.hi.saturating_sub(shift);
        match op {
            CmpOp::Gt => {
                let nlo = cur.lo.max(lo_bound.saturating_add(1));
                if nlo <= cur.hi {
                    cur.lo = nlo;
                }
            }
            CmpOp::Ge => {
                let nlo = cur.lo.max(lo_bound);
                if nlo <= cur.hi {
                    cur.lo = nlo;
                }
            }
            CmpOp::Lt => {
                let nhi = cur.hi.min(hi_bound.saturating_sub(1));
                if cur.lo <= nhi {
                    cur.hi = nhi;
                }
            }
            CmpOp::Le => {
                let nhi = cur.hi.min(hi_bound);
                if cur.lo <= nhi {
                    cur.hi = nhi;
                }
            }
            CmpOp::Eq => {
                let nlo = cur.lo.max(lo_bound);
                let nhi = cur.hi.min(hi_bound);
                if nlo <= nhi {
                    cur.lo = nlo;
                    cur.hi = nhi;
                }
            }
            CmpOp::Ne => {
                if lo_bound == hi_bound {
                    if cur.lo == lo_bound && lo_bound < cur.hi {
                        cur.lo = lo_bound.saturating_add(1);
                    } else if cur.hi == hi_bound && cur.lo < hi_bound {
                        cur.hi = hi_bound.saturating_sub(1);
                    }
                }
            }
        }
    }
}

fn narrow_expr_ivs(
    e: &BoolExprV2,
    target_true: bool,
    facts: &[FactValueV2],
    ivs: &mut [Option<IntInterval>],
) {
    match (e, target_true) {
        (BoolExprV2::Not(inner), _) => narrow_expr_ivs(inner, !target_true, facts, ivs),
        (BoolExprV2::All(xs), true) | (BoolExprV2::Any(xs), false) => {
            for x in xs {
                narrow_expr_ivs(x, target_true, facts, ivs);
            }
        }
        (BoolExprV2::Any(xs), true) | (BoolExprV2::All(xs), false) => {
            let mut branches: Vec<Vec<Option<IntInterval>>> = Vec::new();
            for x in xs {
                let kv = eval_bool_under_facts_ivs(x, facts, ivs);
                let feasible = if target_true {
                    kv != KleeneBool::CoreFalse
                } else {
                    kv != KleeneBool::CoreTrue
                };
                if feasible {
                    let mut sub = ivs.to_vec();
                    narrow_expr_ivs(x, target_true, facts, &mut sub);
                    branches.push(sub);
                }
            }
            if branches.len() == 1 {
                ivs.copy_from_slice(&branches[0]);
            } else if branches.len() > 1 {
                for (idx, iv_opt) in ivs.iter_mut().enumerate() {
                    if let Some(iv) = iv_opt {
                        let mut lo: Option<i128> = None;
                        let mut hi: Option<i128> = None;
                        for b in &branches {
                            if let Some(biv) = b[idx] {
                                lo = Some(lo.map_or(biv.lo, |m| m.min(biv.lo)));
                                hi = Some(hi.map_or(biv.hi, |m| m.max(biv.hi)));
                            }
                        }
                        if let (Some(bl), Some(bh)) = (lo, hi) {
                            iv.lo = bl.max(iv.lo);
                            iv.hi = bh.min(iv.hi);
                        }
                    }
                }
            }
        }
        (BoolExprV2::Cmp(op, a, b), true) => {
            apply_cmp_tighten(*op, a, b, ivs);
            apply_cmp_tighten(flip_cmp_op(*op), b, a, ivs);
        }
        (BoolExprV2::Cmp(op, a, b), false) => {
            let nop = negate_cmp_op(*op);
            apply_cmp_tighten(nop, a, b, ivs);
            apply_cmp_tighten(flip_cmp_op(nop), b, a, ivs);
        }
        _ => {}
    }
}

fn narrow_ivs_for_verdict(
    trigger: Option<&BoolExprV2>,
    holds: &BoolExprV2,
    want_holds: bool,
    facts: &[FactValueV2],
    base_ivs: &[Option<IntInterval>],
) -> Vec<Option<IntInterval>> {
    let mut out = base_ivs.to_vec();
    for _ in 0..3 {
        let prev = out.clone();
        if let Some(t) = trigger {
            narrow_expr_ivs(t, true, facts, &mut out);
        }
        narrow_expr_ivs(holds, want_holds, facts, &mut out);
        if out == prev {
            break;
        }
    }
    out
}

pub fn validate_spec_v2(spec: &TatbestandSpecV2) -> Result<(), TatbestandError> {
    if spec.element_is_bool.is_empty() || spec.element_is_bool.len() > MAX_ELEMENTS {
        return Err(TatbestandError::TooManyElements);
    }
    let mut nodes = 0usize;
    if let Some(t) = &spec.trigger {
        check_bool_v2(t, &spec.element_is_bool, 0, &mut nodes)?;
    }
    check_bool_v2(&spec.holds, &spec.element_is_bool, 0, &mut nodes)?;
    for r in &spec.remedies {
        check_int_v2(&r.when_holds, &spec.element_is_bool, 0, &mut nodes)?;
        if let Some(neg) = &r.when_negated {
            check_int_v2(neg, &spec.element_is_bool, 0, &mut nodes)?;
        }
    }
    if let Some(t3) = &spec.tier3_hook {
        if let Some(idx) = t3.atypik_ventil_idx {
            chk_bool_idx(idx, &spec.element_is_bool)?;
        }
        if let Some((c, p, r)) = t3.rosenberg {
            chk_bool_idx(c, &spec.element_is_bool)?;
            chk_bool_idx(p, &spec.element_is_bool)?;
            chk_bool_idx(r, &spec.element_is_bool)?;
        }
        if let Some(hk) = &t3.horty {
            const MAX_HORTY_HOOK_CASES: usize = 1024;
            if hk.cases.len() > MAX_HORTY_HOOK_CASES {
                return Err(TatbestandError::InvalidTier3Hook);
            }
            for &(idx, bit) in hk.pro_indices.iter().chain(hk.con_indices.iter()) {
                chk_bool_idx(idx, &spec.element_is_bool)?;
                if bit >= 30 {
                    return Err(TatbestandError::InvalidTier3Hook);
                }
            }
        }
        if let Some(fk) = &t3.farkas_cone {
            if fk.a_rows.len() != fk.b.len() || fk.a_rows.len() != fk.lam.len() || fk.c.is_empty() {
                return Err(TatbestandError::InvalidTier3Hook);
            }
            if fk.a_rows.iter().any(|row| row.len() != fk.c.len()) {
                return Err(TatbestandError::InvalidTier3Hook);
            }
        }
    }
    Ok(())
}

fn eval_int_v2_iv(e: &IntExprV2, ivs: &[Option<IntInterval>]) -> Result<IntInterval, TatbestandError> {
    match e {
        IntExprV2::Var(i) => match ivs.get(*i).copied().flatten() {
            Some(iv) => Ok(iv),
            None => match ivs.get(*i) {
                None => Err(TatbestandError::UnknownElement(*i)),
                Some(None) => Err(TatbestandError::TypeMismatch(*i)),
                Some(Some(_)) => unreachable!(),
            },
        },
        IntExprV2::Const(c) => Ok(IntInterval::point(*c)),
        IntExprV2::Add(a, b) => eval_int_v2_iv(a, ivs)?.add(eval_int_v2_iv(b, ivs)?),
        IntExprV2::Sub(a, b) => eval_int_v2_iv(a, ivs)?.sub(eval_int_v2_iv(b, ivs)?),
        IntExprV2::Mul(a, b) => eval_int_v2_iv(a, ivs)?.mul(eval_int_v2_iv(b, ivs)?),
        IntExprV2::DivFloor(a, b) => eval_int_v2_iv(a, ivs)?.div_floor(eval_int_v2_iv(b, ivs)?),
        IntExprV2::DivHalfUp(a, b) => eval_int_v2_iv(a, ivs)?.div_half_up(eval_int_v2_iv(b, ivs)?),
        IntExprV2::Min(a, b) => Ok(eval_int_v2_iv(a, ivs)?.min_iv(eval_int_v2_iv(b, ivs)?)),
        IntExprV2::Max(a, b) => Ok(eval_int_v2_iv(a, ivs)?.max_iv(eval_int_v2_iv(b, ivs)?)),
    }
}

fn eval_bool_v2_kleene(
    e: &BoolExprV2,
    kbools: &[KleeneBool],
    ivs: &[Option<IntInterval>],
) -> Result<KleeneBool, TatbestandError> {
    match e {
        BoolExprV2::Var(i) => kbools.get(*i).copied().ok_or(TatbestandError::UnknownElement(*i)),
        BoolExprV2::Const(b) => Ok(if *b { KleeneBool::CoreTrue } else { KleeneBool::CoreFalse }),
        BoolExprV2::Not(x) => Ok(eval_bool_v2_kleene(x, kbools, ivs)?.not()),
        BoolExprV2::All(xs) => {
            let mut acc = KleeneBool::CoreTrue;
            for x in xs {
                acc = acc.and(eval_bool_v2_kleene(x, kbools, ivs)?);
            }
            Ok(acc)
        }
        BoolExprV2::Any(xs) => {
            let mut acc = KleeneBool::CoreFalse;
            for x in xs {
                acc = acc.or(eval_bool_v2_kleene(x, kbools, ivs)?);
            }
            Ok(acc)
        }
        BoolExprV2::Cmp(op, a, b) => {
            Ok(IntInterval::cmp(*op, eval_int_v2_iv(a, ivs)?, eval_int_v2_iv(b, ivs)?))
        }
    }
}

fn verify_farkas_cone_v2(fk: &FarkasConeV2) -> Result<bool, TatbestandError> {
    if fk.k <= 0 || fk.lam.iter().any(|&l| l < 0) {
        return Ok(false);
    }
    for (j, &cj) in fk.c.iter().enumerate() {
        let mut weighted_col: i128 = 0;
        for (i, row) in fk.a_rows.iter().enumerate() {
            let prod = fk.lam[i].checked_mul(row[j]).ok_or(TatbestandError::Overflow)?;
            weighted_col = weighted_col.checked_add(prod).ok_or(TatbestandError::Overflow)?;
        }
        let target = fk.k.checked_mul(cj).ok_or(TatbestandError::Overflow)?;
        if weighted_col != target {
            return Ok(false);
        }
    }
    let mut lhs: i128 = 0;
    for (&l, &bi) in fk.lam.iter().zip(fk.b.iter()) {
        let prod = l.checked_mul(bi).ok_or(TatbestandError::Overflow)?;
        lhs = lhs.checked_add(prod).ok_or(TatbestandError::Overflow)?;
    }
    let rhs = fk.k.checked_mul(fk.tau).ok_or(TatbestandError::Overflow)?;
    Ok(lhs <= rhs)
}

fn qm_prime_implicants(trues: &[bool], penumbra_idxs: &[usize]) -> Vec<(u64, u64)> {
    let k = penumbra_idxs.len();
    if k == 0 {
        return if trues.first().copied().unwrap_or(false) {
            alloc::vec![(0, 0)]
        } else {
            Vec::new()
        };
    }
    let full_care: u16 = ((1u32 << k) - 1) as u16;
    let mut current: Vec<(u16, u16)> = trues
        .iter()
        .enumerate()
        .filter_map(|(m, &is_t)| if is_t { Some((full_care, m as u16)) } else { None })
        .collect();
    if current.is_empty() {
        return Vec::new();
    }
    let expected_corners = 1usize << k;
    if trues.len() == expected_corners && current.len() == expected_corners {
        return alloc::vec![(0, 0)];
    }

    let mut primes: Vec<(u16, u16)> = Vec::new();
    let mut used: Vec<bool> = Vec::new();
    let mut next: Vec<(u16, u16)> = Vec::new();
    let mut pos_to_idx = [u16::MAX; 1usize << MAX_EXACT_PENUMBRA];
    let use_direct_table = k <= MAX_EXACT_PENUMBRA;

    while !current.is_empty() {
        let n = current.len();
        used.clear();
        used.resize(n, false);
        next.clear();

        let mut group_start = 0;
        while group_start < n {
            let care = current[group_start].0;
            let mut group_end = group_start + 1;
            while group_end < n && current[group_end].0 == care {
                group_end += 1;
            }
            let dropped = !care & full_care;
            if use_direct_table {
                for (i, &(_, p)) in current[group_start..group_end].iter().enumerate() {
                    pos_to_idx[p as usize] = (group_start + i) as u16;
                }
                let mut care_bits = care;
                while care_bits != 0 {
                    let bit = 1u16 << care_bits.trailing_zeros();
                    care_bits ^= bit;
                    let canonical = (dropped & (bit - 1)) == 0;
                    let new_care = care & !bit;
                    for i in group_start..group_end {
                        let p = current[i].1;
                        if (p & bit) == 0 {
                            let j = pos_to_idx[(p | bit) as usize];
                            if j != u16::MAX {
                                used[i] = true;
                                used[j as usize] = true;
                                if canonical {
                                    next.push((new_care, p));
                                }
                            }
                        }
                    }
                }
                for &(_, p) in &current[group_start..group_end] {
                    pos_to_idx[p as usize] = u16::MAX;
                }
            } else {
                let mut care_bits = care;
                while care_bits != 0 {
                    let bit = 1u16 << care_bits.trailing_zeros();
                    care_bits ^= bit;
                    let canonical = (dropped & (bit - 1)) == 0;
                    let new_care = care & !bit;
                    for i in group_start..group_end {
                        let p = current[i].1;
                        if (p & bit) == 0 {
                            let partner_p = p | bit;
                            if let Ok(offset) = current[(i + 1)..group_end]
                                .binary_search_by_key(&partner_p, |&(_, pos)| pos)
                            {
                                let j = i + 1 + offset;
                                used[i] = true;
                                used[j] = true;
                                if canonical {
                                    next.push((new_care, p));
                                }
                            }
                        }
                    }
                }
            }
            group_start = group_end;
        }
        for i in 0..n {
            if !used[i] {
                primes.push(current[i]);
            }
        }
        core::mem::swap(&mut current, &mut next);
    }

    let mut out: Vec<(u64, u64)> = Vec::with_capacity(primes.len().min(MAX_PRIME_IMPLICANTS));
    for (care, pos) in primes {
        let mut pos_global: u64 = 0;
        let mut neg_global: u64 = 0;
        for (j, &elem_idx) in penumbra_idxs.iter().enumerate() {
            if ((care >> j) & 1) != 0 {
                if ((pos >> j) & 1) != 0 {
                    pos_global |= 1u64 << elem_idx;
                } else {
                    neg_global |= 1u64 << elem_idx;
                }
            }
        }
        out.push((pos_global, neg_global));
        if out.len() >= MAX_PRIME_IMPLICANTS {
            break;
        }
    }
    out.sort_unstable();
    out
}

#[inline]
fn to_deontic_epistemic(f: FactValueV2) -> crate::deontic::EpistemicVal {
    match f {
        FactValueV2::Bool(KleeneBool::CoreFalse) => crate::deontic::EpistemicVal::KnownFalse,
        FactValueV2::Bool(KleeneBool::CoreTrue) => crate::deontic::EpistemicVal::KnownTrue,
        FactValueV2::Bool(KleeneBool::Penumbra) => crate::deontic::EpistemicVal::Contested,
        FactValueV2::Missing => crate::deontic::EpistemicVal::MissingFact,
        _ => crate::deontic::EpistemicVal::MissingFact,
    }
}

pub fn eval_tatbestand_v2(
    spec: &TatbestandSpecV2,
    facts: &[FactValueV2],
) -> Result<TatbestandV2Outcome, TatbestandError> {
    validate_spec_v2(spec)?;
    if facts.len() != spec.element_is_bool.len() {
        return Err(TatbestandError::FactCountMismatch);
    }

    let mut kbools: Vec<KleeneBool> = Vec::with_capacity(facts.len());
    let mut ivs: Vec<Option<IntInterval>> = Vec::with_capacity(facts.len());
    let mut penumbra_idxs: Vec<usize> = Vec::new();
    let mut has_int_range = false;

    for (i, (&f, &is_bool)) in facts.iter().zip(spec.element_is_bool.iter()).enumerate() {
        match (f, is_bool) {
            (FactValueV2::Bool(kb), true) => {
                if kb == KleeneBool::Penumbra {
                    penumbra_idxs.push(i);
                }
                kbools.push(kb);
                ivs.push(None);
            }
            (FactValueV2::Missing, true) => {
                penumbra_idxs.push(i);
                kbools.push(KleeneBool::Penumbra);
                ivs.push(None);
            }
            (FactValueV2::Int(v), false) => {
                kbools.push(KleeneBool::CoreFalse);
                ivs.push(Some(IntInterval::point(v)));
            }
            (FactValueV2::IntRange(iv), false) => {
                if iv.lo > iv.hi {
                    return Err(TatbestandError::TypeMismatch(i));
                }
                if iv.lo != iv.hi {
                    has_int_range = true;
                }
                kbools.push(KleeneBool::CoreFalse);
                ivs.push(Some(iv));
            }
            _ => return Err(TatbestandError::TypeMismatch(i)),
        }
    }

    // Step 1: Fast Kleene 3-valued pass
    let k_eng = match &spec.trigger {
        None => KleeneBool::CoreTrue,
        Some(t) => eval_bool_v2_kleene(t, &kbools, &ivs)?,
    };
    let k_hld = eval_bool_v2_kleene(&spec.holds, &kbools, &ivs)?;
    let kleene_verdict_mask = KleeneBool::to_mask(k_eng, k_hld);

    // Step 2: Exact supervaluation over 2^K penumbra booleans (when K <= 8 and no uncorrelatable int ranges)
    let run_bool_sweep = penumbra_idxs.len() <= MAX_EXACT_PENUMBRA;
    let exact_supervaluation = run_bool_sweep && !has_int_range;
    let mut exact_verdict_mask: u8 = 0;
    let mut decisive_penumbra_mask: u64 = 0;
    let mut irrelevant_penumbra_mask: u64 = 0;
    let mut minimal_holds_implicants: Vec<(u64, u64)> = Vec::new();

    if run_bool_sweep {
        let k = penumbra_idxs.len();
        let n_corners = 1usize << k;
        let mut corner_masks: Vec<u8> = Vec::with_capacity(n_corners);
        let mut trues_for_qm: Vec<bool> = Vec::with_capacity(n_corners);
        let mut corner_kb = kbools.clone();

        for m in 0..n_corners {
            for (bit, &idx) in penumbra_idxs.iter().enumerate() {
                corner_kb[idx] = if ((m >> bit) & 1) != 0 {
                    KleeneBool::CoreTrue
                } else {
                    KleeneBool::CoreFalse
                };
            }
            let c_eng = match &spec.trigger {
                None => KleeneBool::CoreTrue,
                Some(t) => eval_bool_v2_kleene(t, &corner_kb, &ivs)?,
            };
            let c_hld = eval_bool_v2_kleene(&spec.holds, &corner_kb, &ivs)?;
            let vmask = KleeneBool::to_mask(c_eng, c_hld);
            exact_verdict_mask |= vmask;
            corner_masks.push(vmask);
            trues_for_qm.push(vmask == VERDICT_BIT_HOLDS);
        }

        for (bit, &idx) in penumbra_idxs.iter().enumerate() {
            let mut is_decisive = false;
            for m in 0..n_corners {
                if ((m >> bit) & 1) == 0 {
                    let partner = m | (1usize << bit);
                    if exact_supervaluation {
                        if corner_masks[m] != corner_masks[partner] {
                            is_decisive = true;
                            break;
                        }
                    } else if corner_masks[m] != corner_masks[partner]
                        || corner_masks[m].count_ones() != 1
                    {
                        is_decisive = true;
                        break;
                    }
                }
            }
            if is_decisive {
                decisive_penumbra_mask |= 1u64 << idx;
            } else {
                irrelevant_penumbra_mask |= 1u64 << idx;
            }
        }

        if (exact_verdict_mask & VERDICT_BIT_HOLDS) != 0 && !has_int_range {
            minimal_holds_implicants = qm_prime_implicants(&trues_for_qm, &penumbra_idxs);
        }
    } else {
        exact_verdict_mask = kleene_verdict_mask;
        for &idx in &penumbra_idxs {
            decisive_penumbra_mask |= 1u64 << idx;
        }
    }

    // Step 3: Optional Tier-3 hook evaluation
    let mut atypik_routed_to_human = false;
    let mut out_kleene_mask = kleene_verdict_mask;
    let mut out_exact_mask = exact_verdict_mask;
    let tier3_result = if let Some(t3) = &spec.tier3_hook {
        if let Some(a_idx) = t3.atypik_ventil_idx {
            if !matches!(facts[a_idx], FactValueV2::Bool(KleeneBool::CoreFalse)) {
                atypik_routed_to_human = true;
                out_kleene_mask = VERDICT_BIT_SILENT;
                out_exact_mask = VERDICT_BIT_SILENT;
                decisive_penumbra_mask = 0;
                irrelevant_penumbra_mask = 0;
                for &idx in &penumbra_idxs {
                    irrelevant_penumbra_mask |= 1u64 << idx;
                }
                minimal_holds_implicants.clear();
            }
        }
        let rosenberg_verdict = t3.rosenberg.map(|(c, p, r)| {
            let tc = to_deontic_epistemic(facts[c]);
            let tp = to_deontic_epistemic(facts[p]);
            let tr = to_deontic_epistemic(facts[r]);
            if matches!(tr, crate::deontic::EpistemicVal::KnownTrue) {
                StatutoryVerdict::Negated
            } else if matches!(tp, crate::deontic::EpistemicVal::KnownTrue)
                || matches!(tc, crate::deontic::EpistemicVal::KnownTrue)
            {
                StatutoryVerdict::Holds
            } else {
                StatutoryVerdict::Negated
            }
        });
        let (horty_classification, horty_supporting_safe, horty_supporting_liable) =
            if let Some(hk) = &t3.horty {
                let mut pro: i64 = 0;
                let mut con: i64 = 0;
                for &(idx, bit) in &hk.pro_indices {
                    if matches!(facts[idx], FactValueV2::Bool(KleeneBool::CoreTrue)) {
                        pro |= 1i64 << bit;
                    }
                }
                for &(idx, bit) in &hk.con_indices {
                    if matches!(facts[idx], FactValueV2::Bool(KleeneBool::CoreTrue)) {
                        con |= 1i64 << bit;
                    }
                }
                let ho = crate::horty::eval_horty_query(&crate::horty::HortyQueryInput {
                    cases: hk.cases.clone(),
                    query_pro_mask: pro,
                    query_con_mask: con,
                });
                (
                    Some(ho.classification),
                    Some(ho.supporting_safe_count),
                    Some(ho.supporting_liable_count),
                )
            } else {
                (None, None, None)
            };
        let farkas_cone_verified = match &t3.farkas_cone {
            Some(fk) => Some(verify_farkas_cone_v2(fk)?),
            None => None,
        };
        Some(Tier3ResultV2 {
            atypik_routed_to_human,
            rosenberg_verdict,
            horty_classification,
            horty_supporting_safe,
            horty_supporting_liable,
            farkas_cone_verified,
        })
    } else {
        None
    };

    // Step 4: Lazy remedy exposure envelopes across reachable verdicts (RT-03)
    let holds_ivs = if !spec.remedies.is_empty() && (out_exact_mask & VERDICT_BIT_HOLDS) != 0 {
        Some(narrow_ivs_for_verdict(
            spec.trigger.as_ref(),
            &spec.holds,
            true,
            facts,
            &ivs,
        ))
    } else {
        None
    };
    let neg_ivs = if spec.remedies.iter().any(|r| r.when_negated.is_some())
        && (out_exact_mask & VERDICT_BIT_NEGATED) != 0
    {
        Some(narrow_ivs_for_verdict(
            spec.trigger.as_ref(),
            &spec.holds,
            false,
            facts,
            &ivs,
        ))
    } else {
        None
    };
    let mut remedy_envelopes: Vec<(i128, i128)> = Vec::with_capacity(spec.remedies.len());
    for r in &spec.remedies {
        let mut lo_opt: Option<i128> = None;
        let mut hi_opt: Option<i128> = None;
        let mut push_iv = |iv: IntInterval| {
            lo_opt = Some(lo_opt.map_or(iv.lo, |m| m.min(iv.lo)));
            hi_opt = Some(hi_opt.map_or(iv.hi, |m| m.max(iv.hi)));
        };
        if (out_exact_mask & VERDICT_BIT_HOLDS) != 0 {
            let hiv = eval_int_v2_iv(&r.when_holds, holds_ivs.as_deref().unwrap_or(&ivs))?;
            push_iv(hiv);
        }
        if (out_exact_mask & VERDICT_BIT_NEGATED) != 0 {
            let niv = match &r.when_negated {
                Some(expr) => eval_int_v2_iv(expr, neg_ivs.as_deref().unwrap_or(&ivs))?,
                None => IntInterval::point(0),
            };
            push_iv(niv);
        }
        if (out_exact_mask & VERDICT_BIT_SILENT) != 0 {
            push_iv(IntInterval::point(0));
        }
        remedy_envelopes.push((lo_opt.unwrap_or(0), hi_opt.unwrap_or(0)));
    }

    let causally_irrelevant = out_exact_mask.count_ones() == 1;

    Ok(TatbestandV2Outcome {
        kleene_verdict_mask: out_kleene_mask,
        exact_verdict_mask: out_exact_mask,
        exact_supervaluation,
        causally_irrelevant,
        decisive_penumbra_mask,
        irrelevant_penumbra_mask,
        minimal_holds_implicants,
        remedy_envelopes,
        atypik_routed_to_human,
        tier3_result,
    })
}

pub const MAX_NORM_REF_DEPTH: usize = 4;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum NormRefRelation {
    Requires,
    Excludes,
    Modifies,
    Quantifies,
    Analogous,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct NormRefBindingV2 {
    pub bind_elem_idx: usize,
    pub relation: NormRefRelation,
    pub target_spec: TatbestandSpecV2,
    pub target_facts: Vec<FactValueV2>,
    pub nested_refs: Vec<NormRefBindingV2>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct NormGraphOutcomeV2 {
    pub root: TatbestandV2Outcome,
    pub resolved_ref_envelopes: Vec<(usize, u8, KleeneBool)>,
    pub resolved_ref_remedy_bounds: Vec<(usize, Option<(i128, i128)>)>,
}

#[inline]
pub const fn verdict_mask_to_kleene(mask: u8, child_atypik: bool, relation: NormRefRelation) -> KleeneBool {
    if child_atypik {
        return KleeneBool::Penumbra;
    }
    let base = if mask == VERDICT_BIT_HOLDS {
        KleeneBool::CoreTrue
    } else if (mask & VERDICT_BIT_HOLDS) == 0 {
        KleeneBool::CoreFalse
    } else {
        KleeneBool::Penumbra
    };
    match relation {
        NormRefRelation::Excludes => base.not(),
        NormRefRelation::Requires
        | NormRefRelation::Modifies
        | NormRefRelation::Quantifies
        | NormRefRelation::Analogous => base,
    }
}

fn eval_norm_graph_v2_inner(
    root: &TatbestandSpecV2,
    bindings: &[NormRefBindingV2],
    root_facts: &[FactValueV2],
    depth: usize,
) -> Result<NormGraphOutcomeV2, TatbestandError> {
    if depth > MAX_NORM_REF_DEPTH {
        return Err(TatbestandError::TooDeep);
    }
    validate_spec_v2(root)?;
    if root_facts.len() != root.element_is_bool.len() {
        return Err(TatbestandError::FactCountMismatch);
    }

    let mut patched_facts = root_facts.to_vec();
    let mut resolved_ref_envelopes = Vec::with_capacity(bindings.len());
    let mut resolved_ref_remedy_bounds = Vec::with_capacity(bindings.len());
    let mut seen_idxs: Vec<usize> = Vec::with_capacity(bindings.len());
    let mut any_child_atypik = false;
    let mut any_int_ref_atypik = false;

    for b in bindings {
        if seen_idxs.contains(&b.bind_elem_idx) {
            return Err(TatbestandError::InvalidSpec);
        }
        seen_idxs.push(b.bind_elem_idx);
        let is_bool = *root
            .element_is_bool
            .get(b.bind_elem_idx)
            .ok_or(TatbestandError::UnknownElement(b.bind_elem_idx))?;
        let child_out = eval_norm_graph_v2_inner(
            &b.target_spec,
            &b.nested_refs,
            &b.target_facts,
            depth + 1,
        )?;
        if child_out.root.atypik_routed_to_human {
            any_child_atypik = true;
        }
        let mask = child_out.root.exact_verdict_mask;
        let kb = verdict_mask_to_kleene(mask, child_out.root.atypik_routed_to_human, b.relation);
        if is_bool {
            patched_facts[b.bind_elem_idx] = FactValueV2::Bool(kb);
            resolved_ref_remedy_bounds.push((b.bind_elem_idx, None));
        } else if matches!(b.relation, NormRefRelation::Quantifies | NormRefRelation::Modifies)
            && !child_out.root.remedy_envelopes.is_empty()
        {
            if child_out.root.atypik_routed_to_human {
                any_int_ref_atypik = true;
                resolved_ref_remedy_bounds.push((b.bind_elem_idx, None));
            } else {
                let (lo, hi) = child_out.root.remedy_envelopes[0];
                patched_facts[b.bind_elem_idx] = if lo == hi {
                    FactValueV2::Int(lo)
                } else {
                    FactValueV2::IntRange(IntInterval { lo, hi })
                };
                resolved_ref_remedy_bounds.push((b.bind_elem_idx, Some((lo, hi))));
            }
        } else {
            return Err(TatbestandError::TypeMismatch(b.bind_elem_idx));
        }
        resolved_ref_envelopes.push((b.bind_elem_idx, mask, kb));
    }

    let mut root_out = if any_int_ref_atypik {
        match eval_tatbestand_v2(root, &patched_facts) {
            Ok(out) => out,
            Err(TatbestandError::DivisionByZero) => TatbestandV2Outcome {
                kleene_verdict_mask: VERDICT_BIT_SILENT,
                exact_verdict_mask: VERDICT_BIT_SILENT,
                exact_supervaluation: true,
                causally_irrelevant: true,
                decisive_penumbra_mask: 0,
                irrelevant_penumbra_mask: 0,
                minimal_holds_implicants: Vec::new(),
                remedy_envelopes: alloc::vec![(0, 0); root.remedies.len()],
                atypik_routed_to_human: true,
                tier3_result: None,
            },
            Err(e) => return Err(e),
        }
    } else {
        eval_tatbestand_v2(root, &patched_facts)?
    };
    if any_int_ref_atypik {
        root_out.kleene_verdict_mask = VERDICT_BIT_SILENT;
        root_out.exact_verdict_mask = VERDICT_BIT_SILENT;
        root_out.exact_supervaluation = true;
        root_out.causally_irrelevant = true;
        root_out.decisive_penumbra_mask = 0;
        root_out.minimal_holds_implicants.clear();
        root_out.remedy_envelopes.iter_mut().for_each(|e| *e = (0, 0));
    }
    if any_child_atypik {
        root_out.atypik_routed_to_human = true;
        if let Some(ref mut t3) = root_out.tier3_result {
            t3.atypik_routed_to_human = true;
        }
    }
    Ok(NormGraphOutcomeV2 {
        root: root_out,
        resolved_ref_envelopes,
        resolved_ref_remedy_bounds,
    })
}

pub fn eval_norm_graph_v2(
    root: &TatbestandSpecV2,
    bindings: &[NormRefBindingV2],
    root_facts: &[FactValueV2],
) -> Result<NormGraphOutcomeV2, TatbestandError> {
    eval_norm_graph_v2_inner(root, bindings, root_facts, 0)
}


