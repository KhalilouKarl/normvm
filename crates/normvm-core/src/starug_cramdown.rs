// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

//! StaRUG §§ 25-28 & InsO §§ 244-245 Cram-Down Polytope Engine (`#![no_std]`).
//! Mirrors `lean/NormVM/StaRUGCramDown2026.lean` bit-for-bit using exact `i128` arithmetic.

use crate::norm_ir::verify_farkas_cert_flat;

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(u8)]
pub enum ClassRole {
    SeniorBank = 0,
    TradeCreditors = 1,
    TaxOfficeAO222 = 2,
    SocialSecuritySGB4_76 = 3,
    EquityHolders = 4,
}

impl ClassRole {
    #[inline(always)]
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            0 => Some(Self::SeniorBank),
            1 => Some(Self::TradeCreditors),
            2 => Some(Self::TaxOfficeAO222),
            3 => Some(Self::SocialSecuritySGB4_76),
            4 => Some(Self::EquityHolders),
            _ => None,
        }
    }
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct ClassPlanState {
    pub role: ClassRole,
    pub rank: u32,
    pub claim_cents: i128,
    pub liquidation_payout_cents: i128,
    pub plan_payout_cents: i128,
    pub yes_votes: u64,
    pub total_votes: u64,
    pub yes_heads: u64,
    pub total_heads: u64,
    pub new_value_contribution_cents: i128,
    pub maturity_deferral_months: u32,
    pub is_withheld_trust_tax: bool,
    pub sgb76_hardship_and_safe: bool,
    pub indispensable_5y_covenant: bool,
    pub sachgerecht_equal_rank: bool,
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct CramDownEvalResult {
    pub approved: bool,
    pub unanimous: bool,
    pub cram_down_applied: bool,
    pub accepting_groups: usize,
    pub total_groups: usize,
    pub ao222_ok: bool,
    pub sgb76_ok: bool,
    pub no_worse_off_ok: bool,
    pub group_majority_ok: bool,
    pub non_equity_accept_ok: bool,
    pub absolute_priority_ok: bool,
    pub total_liquidation_cents: i128,
    pub total_plan_payout_cents: i128,
}

#[inline(always)]
pub const fn starug_group_accepts(c: &ClassPlanState) -> bool {
    c.total_votes > 0 && (c.yes_votes as u128) * 4 >= (c.total_votes as u128) * 3
}

#[inline(always)]
pub const fn inso_group_accepts(c: &ClassPlanState) -> bool {
    match c.role {
        ClassRole::EquityHolders => {
            c.total_votes > 0 && (c.yes_votes as u128) * 2 > (c.total_votes as u128)
        }
        _ => {
            c.total_heads > 0
                && c.total_votes > 0
                && (c.yes_heads as u128) * 2 > (c.total_heads as u128)
                && (c.yes_votes as u128) * 2 > (c.total_votes as u128)
        }
    }
}

#[inline(always)]
pub const fn ao222_deferral_permitted(c: &ClassPlanState) -> bool {
    if matches!(c.role, ClassRole::TaxOfficeAO222) && c.is_withheld_trust_tax {
        c.maturity_deferral_months == 0 && c.plan_payout_cents >= c.claim_cents
    } else {
        true
    }
}

#[inline(always)]
pub const fn sgb76_deferral_permitted(c: &ClassPlanState) -> bool {
    if matches!(c.role, ClassRole::SocialSecuritySGB4_76)
        && (c.maturity_deferral_months > 0 || c.plan_payout_cents < c.claim_cents)
    {
        c.sgb76_hardship_and_safe
    } else {
        true
    }
}

#[inline(always)]
pub const fn class_not_worse_off(c: &ClassPlanState) -> bool {
    c.plan_payout_cents >= c.liquidation_payout_cents
}

#[inline(always)]
fn any_creditor_over_paid(classes: &[ClassPlanState]) -> bool {
    let mut i = 0;
    while i < classes.len() {
        let c = &classes[i];
        if !matches!(c.role, ClassRole::EquityHolders) && c.plan_payout_cents > c.claim_cents {
            return true;
        }
        i += 1;
    }
    false
}

#[inline(always)]
fn total_rank_votes(classes: &[ClassPlanState], target_rank: u32) -> u128 {
    let mut sum = 0u128;
    let mut i = 0;
    while i < classes.len() {
        let c = &classes[i];
        if !matches!(c.role, ClassRole::EquityHolders) && c.rank == target_rank {
            sum += c.total_votes as u128;
        }
        i += 1;
    }
    sum
}

#[inline(always)]
fn starug_dissenter_apr_ok(classes: &[ClassPlanState], d: &ClassPlanState) -> bool {
    let no_over = !any_creditor_over_paid(classes);
    if !no_over {
        return false;
    }
    if matches!(d.role, ClassRole::EquityHolders) {
        let mut i = 0;
        while i < classes.len() {
            let e = &classes[i];
            if matches!(e.role, ClassRole::EquityHolders) && e.rank == d.rank {
                if e.plan_payout_cents > e.new_value_contribution_cents
                    && !e.indispensable_5y_covenant
                {
                    return false;
                }
            }
            i += 1;
        }
        return true;
    }

    let minor_impairment = d.plan_payout_cents >= d.claim_cents && d.maturity_deferral_months <= 18;
    let mut i = 0;
    while i < classes.len() {
        let j = &classes[i];
        if j.rank > d.rank {
            let ok = j.plan_payout_cents <= j.new_value_contribution_cents
                || (matches!(j.role, ClassRole::EquityHolders) && j.indispensable_5y_covenant)
                || minor_impairment;
            if !ok {
                return false;
            }
        }
        i += 1;
    }

    let rank_votes = total_rank_votes(classes, d.rank);
    let mut k = 0;
    while k < classes.len() {
        let e = &classes[k];
        if !matches!(e.role, ClassRole::EquityHolders)
            && e.rank == d.rank
            && d.claim_cents > 0
            && e.claim_cents > 0
        {
            let lhs = match e.plan_payout_cents.checked_mul(d.claim_cents) {
                Some(v) => v,
                None => return false,
            };
            let rhs = match d.plan_payout_cents.checked_mul(e.claim_cents) {
                Some(v) => v,
                None => return false,
            };
            if lhs > rhs {
                let ok_sach = e.sachgerecht_equal_rank
                    && d.sachgerecht_equal_rank
                    && (d.total_votes as u128) * 2 <= rank_votes;
                if !ok_sach {
                    return false;
                }
            }
        }
        k += 1;
    }
    true
}

#[inline(always)]
fn inso_dissenter_apr_ok(classes: &[ClassPlanState], d: &ClassPlanState) -> bool {
    if any_creditor_over_paid(classes) {
        return false;
    }
    if matches!(d.role, ClassRole::EquityHolders) {
        return true;
    }
    let mut i = 0;
    while i < classes.len() {
        let j = &classes[i];
        if j.rank > d.rank {
            let ok = j.plan_payout_cents <= j.new_value_contribution_cents
                || (matches!(j.role, ClassRole::EquityHolders) && j.indispensable_5y_covenant);
            if !ok {
                return false;
            }
        }
        i += 1;
    }
    let mut k = 0;
    while k < classes.len() {
        let e = &classes[k];
        if !matches!(e.role, ClassRole::EquityHolders)
            && e.rank == d.rank
            && d.claim_cents > 0
            && e.claim_cents > 0
        {
            let lhs = match e.plan_payout_cents.checked_mul(d.claim_cents) {
                Some(v) => v,
                None => return false,
            };
            let rhs = match d.plan_payout_cents.checked_mul(e.claim_cents) {
                Some(v) => v,
                None => return false,
            };
            if lhs > rhs {
                return false;
            }
        }
        k += 1;
    }
    true
}

#[inline(always)]
pub fn eval_starug_cramdown(classes: &[ClassPlanState]) -> CramDownEvalResult {
    let n = classes.len();
    let mut accept_count = 0usize;
    let mut ao_ok = true;
    let mut sgb_ok = true;
    let mut worse_ok = true;
    let mut non_eq_ok = false;
    let mut apr_ok = true;
    let mut liq_sum = 0i128;
    let mut plan_sum = 0i128;

    let mut i = 0;
    while i < n {
        let c = &classes[i];
        let acc = starug_group_accepts(c);
        if acc {
            accept_count += 1;
            if !matches!(c.role, ClassRole::EquityHolders) {
                non_eq_ok = true;
            }
        } else {
            if !class_not_worse_off(c) {
                worse_ok = false;
            }
            if !starug_dissenter_apr_ok(classes, c) {
                apr_ok = false;
            }
        }
        if !ao222_deferral_permitted(c) {
            ao_ok = false;
        }
        if !sgb76_deferral_permitted(c) {
            sgb_ok = false;
        }
        liq_sum += c.liquidation_payout_cents;
        plan_sum += c.plan_payout_cents;
        i += 1;
    }

    let non_equity_accept_ok = n > 0 && non_eq_ok;
    let maj_ok = if n == 0 {
        false
    } else if n == 2 {
        accept_count >= 1
    } else {
        accept_count * 2 > n
    };
    let unan = n > 0 && accept_count == n;
    let cram_ok = n > 0 && worse_ok && maj_ok && non_equity_accept_ok && apr_ok;
    let app = ao_ok && sgb_ok && (unan || cram_ok);

    CramDownEvalResult {
        approved: app,
        unanimous: unan,
        cram_down_applied: app && !unan,
        accepting_groups: accept_count,
        total_groups: n,
        ao222_ok: ao_ok,
        sgb76_ok: sgb_ok,
        no_worse_off_ok: worse_ok,
        group_majority_ok: maj_ok,
        non_equity_accept_ok,
        absolute_priority_ok: apr_ok,
        total_liquidation_cents: liq_sum,
        total_plan_payout_cents: plan_sum,
    }
}

#[inline(always)]
pub fn eval_inso245_cramdown(classes: &[ClassPlanState]) -> CramDownEvalResult {
    let n = classes.len();
    let mut accept_count = 0usize;
    let mut ao_ok = true;
    let mut sgb_ok = true;
    let mut worse_ok = true;
    let mut non_eq_ok = false;
    let mut apr_ok = true;
    let mut liq_sum = 0i128;
    let mut plan_sum = 0i128;

    let mut i = 0;
    while i < n {
        let c = &classes[i];
        let acc = inso_group_accepts(c);
        if acc {
            accept_count += 1;
            if !matches!(c.role, ClassRole::EquityHolders) {
                non_eq_ok = true;
            }
        } else {
            if !class_not_worse_off(c) {
                worse_ok = false;
            }
            if !inso_dissenter_apr_ok(classes, c) {
                apr_ok = false;
            }
        }
        if !ao222_deferral_permitted(c) {
            ao_ok = false;
        }
        if !sgb76_deferral_permitted(c) {
            sgb_ok = false;
        }
        liq_sum += c.liquidation_payout_cents;
        plan_sum += c.plan_payout_cents;
        i += 1;
    }

    let non_equity_accept_ok = n > 0 && non_eq_ok;
    let maj_ok = n > 0 && accept_count * 2 > n;
    let unan = n > 0 && accept_count == n;
    let cram_ok = n > 0 && worse_ok && maj_ok && apr_ok;
    let app = ao_ok && sgb_ok && (unan || cram_ok);

    CramDownEvalResult {
        approved: app,
        unanimous: unan,
        cram_down_applied: app && !unan,
        accepting_groups: accept_count,
        total_groups: n,
        ao222_ok: ao_ok,
        sgb76_ok: sgb_ok,
        no_worse_off_ok: worse_ok,
        group_majority_ok: maj_ok,
        non_equity_accept_ok,
        absolute_priority_ok: apr_ok,
        total_liquidation_cents: liq_sum,
        total_plan_payout_cents: plan_sum,
    }
}

#[inline(always)]
pub fn verify_cramdown_farkas_robust(
    rows: usize,
    cols: usize,
    a_flat: &[i128],
    b: &[i128],
    c: &[i128],
    lam: &[i128],
    k_scale: i128,
    tau: i128,
) -> bool {
    verify_farkas_cert_flat(rows, cols, a_flat, b, c, lam, k_scale, tau)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::norm_ir::{lex_dominates, LexLoss};

    fn sample_5party_plan() -> [ClassPlanState; 5] {
        [
            ClassPlanState {
                role: ClassRole::SeniorBank,
                rank: 0,
                claim_cents: 50_000_000,
                liquidation_payout_cents: 2_000_000,
                plan_payout_cents: 38_000_000,
                yes_votes: 8_000,
                total_votes: 10_000,
                yes_heads: 2,
                total_heads: 2,
                new_value_contribution_cents: 0,
                maturity_deferral_months: 0,
                is_withheld_trust_tax: false,
                sgb76_hardship_and_safe: false,
                indispensable_5y_covenant: false,
                sachgerecht_equal_rank: false,
            },
            ClassPlanState {
                role: ClassRole::TradeCreditors,
                rank: 1,
                claim_cents: 30_000_000,
                liquidation_payout_cents: 1_200_000,
                plan_payout_cents: 9_000_000,
                yes_votes: 7_600,
                total_votes: 10_000,
                yes_heads: 15,
                total_heads: 20,
                new_value_contribution_cents: 0,
                maturity_deferral_months: 6,
                is_withheld_trust_tax: false,
                sgb76_hardship_and_safe: false,
                indispensable_5y_covenant: false,
                sachgerecht_equal_rank: true,
            },
            ClassPlanState {
                role: ClassRole::TaxOfficeAO222,
                rank: 1,
                claim_cents: 10_000_000,
                liquidation_payout_cents: 400_000,
                plan_payout_cents: 3_000_000,
                yes_votes: 0,
                total_votes: 10_000,
                yes_heads: 0,
                total_heads: 1,
                new_value_contribution_cents: 0,
                maturity_deferral_months: 0,
                is_withheld_trust_tax: false,
                sgb76_hardship_and_safe: false,
                indispensable_5y_covenant: false,
                sachgerecht_equal_rank: true,
            },
            ClassPlanState {
                role: ClassRole::SocialSecuritySGB4_76,
                rank: 1,
                claim_cents: 5_000_000,
                liquidation_payout_cents: 200_000,
                plan_payout_cents: 1_500_000,
                yes_votes: 8_000,
                total_votes: 10_000,
                yes_heads: 1,
                total_heads: 1,
                new_value_contribution_cents: 0,
                maturity_deferral_months: 6,
                is_withheld_trust_tax: false,
                sgb76_hardship_and_safe: true,
                indispensable_5y_covenant: false,
                sachgerecht_equal_rank: true,
            },
            ClassPlanState {
                role: ClassRole::EquityHolders,
                rank: 2,
                claim_cents: 5_000_000,
                liquidation_payout_cents: 0,
                plan_payout_cents: 500_000,
                yes_votes: 0,
                total_votes: 10_000,
                yes_heads: 0,
                total_heads: 2,
                new_value_contribution_cents: 1_000_000,
                maturity_deferral_months: 0,
                is_withheld_trust_tax: false,
                sgb76_hardship_and_safe: false,
                indispensable_5y_covenant: true,
                sachgerecht_equal_rank: false,
            },
        ]
    }

    #[test]
    fn test_starug_5party_cramdown_and_boundaries() {
        let mut plan = sample_5party_plan();
        let res = eval_starug_cramdown(&plan);
        assert!(res.approved);
        assert!(res.cram_down_applied);
        assert_eq!(res.accepting_groups, 3);

        // Lexicographic dominance vs 4% liquidation
        let plan_loss = LexLoss {
            crim: 0,
            pers: 0,
            neg_net_value: -res.total_plan_payout_cents,
            proc: 10,
        };
        let liq_loss = LexLoss {
            crim: 0,
            pers: 0,
            neg_net_value: -res.total_liquidation_cents,
            proc: 0,
        };
        assert!(lex_dominates(plan_loss, liq_loss));

        // 75% exact voting cliff: 7499 vs 7500
        let mut edge = plan[0];
        edge.yes_votes = 7_499;
        assert!(!starug_group_accepts(&edge));
        edge.yes_votes = 7_500;
        assert!(starug_group_accepts(&edge));

        // AO § 222 S. 3-4 withheld tax block
        plan[2].is_withheld_trust_tax = true;
        plan[2].maturity_deferral_months = 1;
        let blocked = eval_starug_cramdown(&plan);
        assert!(!blocked.approved);
        assert!(!blocked.ao222_ok);
    }

    #[test]
    fn test_inso245_and_equity_only_rejection_and_farkas() {
        let mut plan = sample_5party_plan();
        let inso_res = eval_inso245_cramdown(&plan);
        assert!(inso_res.approved);
        assert!(inso_res.cram_down_applied);

        // Only equity accepts -> § 26(1) Nr. 3 blocks cramdown
        plan[0].yes_votes = 0;
        plan[1].yes_votes = 0;
        plan[3].yes_votes = 0;
        plan[4].yes_votes = 10_000;
        let eq_only = eval_starug_cramdown(&plan);
        assert!(!eq_only.approved);
        assert!(!eq_only.non_equity_accept_ok);

        // Farkas certification for valuation uncertainty
        assert!(verify_cramdown_farkas_robust(
            3,
            2,
            &[1, 1, 1, 0, 0, 1],
            &[100_000, 70_000, 60_000],
            &[2, 3],
            &[2, 0, 1],
            1,
            260_000
        ));
    }
}
