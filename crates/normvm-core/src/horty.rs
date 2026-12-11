// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::vec::Vec;
use core::fmt;

pub const FACTOR_BITMASK_MAX: i64 = 1_073_741_823;
pub const MAX_HORTY_CASES: usize = 1024;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum HortyInputError {
    TooManyCases { count: usize, max: usize },
}

impl fmt::Display for HortyInputError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match *self {
            HortyInputError::TooManyCases { count, max } => {
                write!(f, "horty case count {count} exceeds limit {max}")
            }
        }
    }
}

pub fn validate_horty_input(input: &HortyQueryInput) -> Result<(), HortyInputError> {
    if input.cases.len() > MAX_HORTY_CASES {
        return Err(HortyInputError::TooManyCases {
            count: input.cases.len(),
            max: MAX_HORTY_CASES,
        });
    }
    Ok(())
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum PrecedentVerdict {
    Safe = 0,
    Liable = 1,
}

impl PrecedentVerdict {
    #[inline]
    pub const fn from_i64(v: i64) -> Self {
        if v == 0 {
            PrecedentVerdict::Safe
        } else {
            PrecedentVerdict::Liable
        }
    }

    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum HortyClassification {
    AFortioriSafe = 0,
    AFortioriLiable = 1,
    PrecedentConflict = 2,
    ContestedPenumbra = 3,
}

impl HortyClassification {
    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct PrecedentCase {
    pub case_id: i64,
    pub pro_mask: i64,
    pub con_mask: i64,
    pub verdict: i64,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct HortyQueryInput {
    pub cases: Vec<PrecedentCase>,
    pub query_pro_mask: i64,
    pub query_con_mask: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct HortyQueryOutput {
    pub classification: i64,
    pub supporting_safe_count: i64,
    pub supporting_liable_count: i64,
    pub delta_reachable: bool,
    pub delta_best_case_id: i64,
    pub delta_add_pro_mask: i64,
    pub delta_rem_con_mask: i64,
    pub delta_cost: i64,
}

#[inline]
pub const fn norm_u64(x: i64) -> u64 {
    if x > 0 {
        x as u64
    } else {
        0
    }
}

#[inline]
pub const fn is_subset(a: u64, b: u64) -> bool {
    (a & b) == a
}

#[inline]
fn any_liable(cases: &[PrecedentCase], pro: u64, con: u64) -> bool {
    cases.iter().any(|c| {
        PrecedentVerdict::from_i64(c.verdict) == PrecedentVerdict::Liable
            && is_subset(pro, norm_u64(c.pro_mask))
            && is_subset(norm_u64(c.con_mask), con)
    })
}

pub fn eval_horty_slice(
    cases: &[PrecedentCase],
    query_pro_mask: i64,
    query_con_mask: i64,
) -> HortyQueryOutput {
    let pro = norm_u64(query_pro_mask);
    let con = norm_u64(query_con_mask);

    let mut safe_cnt: i64 = 0;
    let mut liable_cnt: i64 = 0;
    let mut best_supporting_safe_id: Option<u64> = None;

    for c in cases {
        let c_id = norm_u64(c.case_id);
        let c_pro = norm_u64(c.pro_mask);
        let c_con = norm_u64(c.con_mask);

        match PrecedentVerdict::from_i64(c.verdict) {
            PrecedentVerdict::Safe => {
                if is_subset(c_pro, pro) && is_subset(con, c_con) {
                    safe_cnt += 1;
                    if best_supporting_safe_id.map_or(true, |best| c_id < best) {
                        best_supporting_safe_id = Some(c_id);
                    }
                }
            }
            PrecedentVerdict::Liable => {
                if is_subset(pro, c_pro) && is_subset(c_con, con) {
                    liable_cnt += 1;
                }
            }
        }
    }

    let classification = match (safe_cnt > 0, liable_cnt > 0) {
        (true, false) => HortyClassification::AFortioriSafe,
        (false, true) => HortyClassification::AFortioriLiable,
        (true, true) => HortyClassification::PrecedentConflict,
        (false, false) => HortyClassification::ContestedPenumbra,
    };

    if classification == HortyClassification::AFortioriSafe {
        return HortyQueryOutput {
            classification: classification.to_i64(),
            supporting_safe_count: safe_cnt,
            supporting_liable_count: liable_cnt,
            delta_reachable: true,
            delta_best_case_id: best_supporting_safe_id.unwrap_or(0) as i64,
            delta_add_pro_mask: 0,
            delta_rem_con_mask: 0,
            delta_cost: 0,
        };
    }

    let mut best: Option<(u64, u64, u64, u64)> = None;
    for c in cases {
        if PrecedentVerdict::from_i64(c.verdict) != PrecedentVerdict::Safe {
            continue;
        }
        let c_id = norm_u64(c.case_id);
        let c_pro = norm_u64(c.pro_mask);
        let c_con = norm_u64(c.con_mask);

        let add_pro = c_pro - (c_pro & pro);
        let rem_con = con - (con & c_con);
        let new_pro = pro | add_pro;
        let new_con = con - rem_con;

        if any_liable(cases, new_pro, new_con) {
            continue;
        }

        let cost = (add_pro.count_ones() + rem_con.count_ones()) as u64;
        let better = match best {
            None => true,
            Some((b_cost, b_id, _, _)) => (cost, c_id) < (b_cost, b_id),
        };
        if better {
            best = Some((cost, c_id, add_pro, rem_con));
        }
    }

    match best {
        Some((cost, c_id, add_pro, rem_con)) => HortyQueryOutput {
            classification: classification.to_i64(),
            supporting_safe_count: safe_cnt,
            supporting_liable_count: liable_cnt,
            delta_reachable: true,
            delta_best_case_id: c_id as i64,
            delta_add_pro_mask: add_pro as i64,
            delta_rem_con_mask: rem_con as i64,
            delta_cost: cost as i64,
        },
        None => HortyQueryOutput {
            classification: classification.to_i64(),
            supporting_safe_count: safe_cnt,
            supporting_liable_count: liable_cnt,
            delta_reachable: false,
            delta_best_case_id: 0,
            delta_add_pro_mask: 0,
            delta_rem_con_mask: 0,
            delta_cost: 0,
        },
    }
}

pub fn eval_horty_query(input: &HortyQueryInput) -> HortyQueryOutput {
    eval_horty_slice(&input.cases, input.query_pro_mask, input.query_con_mask)
}

#[cfg(test)]
mod tests {
    use super::*;
    use alloc::vec;

    #[test]
    fn test_a_fortiori_safe_cost_zero_tiebreak() {
        let cases = vec![
            PrecedentCase {
                case_id: 20,
                pro_mask: 0b0011,
                con_mask: 0b0100,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 5,
                pro_mask: 0b0001,
                con_mask: 0b1100,
                verdict: 0,
            },
        ];
        let out = eval_horty_query(&HortyQueryInput {
            cases,
            query_pro_mask: 0b0111,
            query_con_mask: 0b0100,
        });
        assert_eq!(out.classification, HortyClassification::AFortioriSafe.to_i64());
        assert_eq!(out.supporting_safe_count, 2);
        assert_eq!(out.supporting_liable_count, 0);
        assert!(out.delta_reachable);
        assert_eq!(out.delta_best_case_id, 5);
        assert_eq!(out.delta_add_pro_mask, 0);
        assert_eq!(out.delta_rem_con_mask, 0);
        assert_eq!(out.delta_cost, 0);
    }

    #[test]
    fn test_a_fortiori_liable_and_unreachable_delta() {
        let cases = vec![PrecedentCase {
            case_id: 1,
            pro_mask: 0b1111,
            con_mask: 0b0001,
            verdict: 1,
        }];
        let out = eval_horty_query(&HortyQueryInput {
            cases,
            query_pro_mask: 0b0011,
            query_con_mask: 0b0011,
        });
        assert_eq!(out.classification, HortyClassification::AFortioriLiable.to_i64());
        assert_eq!(out.supporting_safe_count, 0);
        assert_eq!(out.supporting_liable_count, 1);
        assert!(!out.delta_reachable);
        assert_eq!(out.delta_best_case_id, 0);
        assert_eq!(out.delta_cost, 0);
    }

    #[test]
    fn test_precedent_conflict_and_conflict_avoiding_delta() {
        // Case 1 (Safe): pro=0b0001, con=0b0010 -> supports query (0b0001, 0b0010)
        // Case 2 (Liable): pro=0b0011, con=0b0000 -> also supports query (0b0001, 0b0010) => Conflict!
        // Case 3 (Safe): pro=0b0101, con=0b0000 -> requires adding 0b0100 and removing 0b0010 => cost 2.
        // Note new_pro = 0b0101 is NOT subset of Case 2's 0b0011, so !any_liable holds!
        let cases = vec![
            PrecedentCase {
                case_id: 1,
                pro_mask: 0b0001,
                con_mask: 0b0010,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 2,
                pro_mask: 0b0011,
                con_mask: 0b0000,
                verdict: 1,
            },
            PrecedentCase {
                case_id: 3,
                pro_mask: 0b0101,
                con_mask: 0b0000,
                verdict: 0,
            },
        ];
        let out = eval_horty_query(&HortyQueryInput {
            cases,
            query_pro_mask: 0b0001,
            query_con_mask: 0b0010,
        });
        assert_eq!(out.classification, HortyClassification::PrecedentConflict.to_i64());
        assert_eq!(out.supporting_safe_count, 1);
        assert_eq!(out.supporting_liable_count, 1);
        assert!(out.delta_reachable);
        assert_eq!(out.delta_best_case_id, 3);
        assert_eq!(out.delta_add_pro_mask, 0b0100);
        assert_eq!(out.delta_rem_con_mask, 0b0010);
        assert_eq!(out.delta_cost, 2);
    }

    #[test]
    fn test_contested_penumbra_min_delta() {
        // Query: pro=0b0001, con=0b0100
        // Safe Case 10: pro=0b0011, con=0b0100 -> add_pro=0b0010, rem_con=0 (cost 1)
        // Safe Case 11: pro=0b1001, con=0b0000 -> add_pro=0b1000, rem_con=0b0100 (cost 2)
        // Liable Case 99: pro=0b0010, con=0b1000 -> incomparable to query
        let cases = vec![
            PrecedentCase {
                case_id: 10,
                pro_mask: 0b0011,
                con_mask: 0b0100,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 99,
                pro_mask: 0b0010,
                con_mask: 0b1000,
                verdict: 1,
            },
            PrecedentCase {
                case_id: 11,
                pro_mask: 0b1001,
                con_mask: 0b0000,
                verdict: 0,
            },
        ];
        let out = eval_horty_query(&HortyQueryInput {
            cases,
            query_pro_mask: 0b0001,
            query_con_mask: 0b0100,
        });
        assert_eq!(out.classification, HortyClassification::ContestedPenumbra.to_i64());
        assert_eq!(out.supporting_safe_count, 0);
        assert_eq!(out.supporting_liable_count, 0);
        assert!(out.delta_reachable);
        assert_eq!(out.delta_best_case_id, 10);
        assert_eq!(out.delta_add_pro_mask, 0b0010);
        assert_eq!(out.delta_rem_con_mask, 0);
        assert_eq!(out.delta_cost, 1);
    }

    #[test]
    fn test_a_fortiori_liable_escapes_via_conflict_avoiding_delta() {
        // Query: pro=0b0001, con=0b0100
        // Liable Case 99: pro=0b0011, con=0b0000 -> supports query (AFortioriLiable)
        // Safe Case 10: pro=0b0011, con=0b0100 -> cost 1, but new=(0b0011, 0b0100) still hit by Case 99!
        // Safe Case 11: pro=0b1001, con=0b0000 -> cost 2, new=(0b1001, 0b0000) avoids Case 99!
        let cases = vec![
            PrecedentCase {
                case_id: 10,
                pro_mask: 0b0011,
                con_mask: 0b0100,
                verdict: 0,
            },
            PrecedentCase {
                case_id: 99,
                pro_mask: 0b0011,
                con_mask: 0b0000,
                verdict: 1,
            },
            PrecedentCase {
                case_id: 11,
                pro_mask: 0b1001,
                con_mask: 0b0000,
                verdict: 0,
            },
        ];
        let out = eval_horty_query(&HortyQueryInput {
            cases,
            query_pro_mask: 0b0001,
            query_con_mask: 0b0100,
        });
        assert_eq!(out.classification, HortyClassification::AFortioriLiable.to_i64());
        assert_eq!(out.supporting_safe_count, 0);
        assert_eq!(out.supporting_liable_count, 1);
        assert!(out.delta_reachable);
        assert_eq!(out.delta_best_case_id, 11);
        assert_eq!(out.delta_add_pro_mask, 0b1000);
        assert_eq!(out.delta_rem_con_mask, 0b0100);
        assert_eq!(out.delta_cost, 2);
    }

    #[test]
    fn test_validate_horty_input_bounds() {
        let cases_at_limit: Vec<PrecedentCase> = (0..MAX_HORTY_CASES)
            .map(|i| PrecedentCase {
                case_id: i as i64 + 1,
                pro_mask: 0b0001,
                con_mask: 0b0010,
                verdict: 0,
            })
            .collect();
        let ok_query = HortyQueryInput {
            cases: cases_at_limit,
            query_pro_mask: 0b0001,
            query_con_mask: 0b0010,
        };
        assert_eq!(validate_horty_input(&ok_query), Ok(()));

        let mut over_limit = ok_query;
        over_limit.cases.push(PrecedentCase {
            case_id: 9999,
            pro_mask: 0b0001,
            con_mask: 0b0010,
            verdict: 0,
        });
        assert_eq!(
            validate_horty_input(&over_limit),
            Err(HortyInputError::TooManyCases {
                count: MAX_HORTY_CASES + 1,
                max: MAX_HORTY_CASES,
            })
        );
    }
}
