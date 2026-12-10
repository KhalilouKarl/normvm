// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::vec::Vec;

use crate::domain::{
    check_range, DomainError, MAX_BPS, MAX_GOVERNANCE_VOTES, MAX_MONETARY_CENTS, MAX_MULTIPLE_BPS,
    MAX_SHARE_COUNT,
};

pub const BPS_SCALE: i64 = 10_000;
pub const MAX_SERIES_SLOTS: usize = 4;
pub const MAX_SENIORITY_RANK: i64 = 3;
pub const GMBHG_47_1_STRICT_MAJORITY_TAG_BPS: i64 = 5_001;
pub const GMBHG_53_2_SUPERMAJORITY_BPS: i64 = 7_500;
pub const BREAKPOINT_SCAN_MIN_STEPS: usize = 2;
pub const BREAKPOINT_SCAN_MAX_STEPS: usize = 128;
pub const BREAKPOINT_SCAN_MAX_EXTRA_EXITS: usize = 16;

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum PrefKind {
    NonParticipating = 0,
    ParticipatingUncapped = 1,
    ParticipatingCapped = 2,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum AntiDilutionKind {
    None = 0,
    Bbwa = 1,
    Nbwa = 2,
    FullRatchet = 3,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum GmbhgResolutionKind {
    SimpleMajority47_1 = 0,
    CharterAmendment53_2 = 1,
    Dissolution60_1_2 = 2,
    BurdenIncrease53_4 = 3,
    CapitalIncrease55 = 4,
}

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
pub struct WaterfallSeriesInput {
    pub shares: i64,
    pub invested_cents: i64,
    pub pref_multiple_bps: i64,
    pub seniority_rank: i64,
    pub pref_kind: i64,
    pub cap_multiple_bps: i64,
    pub anti_dilution_kind: i64,
    pub issue_price_cents: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct WaterfallInput {
    pub exit_proceeds_cents: i64,
    pub common_shares: i64,
    pub vsop_units: i64,
    pub vsop_strike_cents_per_unit: i64,
    pub vsop_hurdle_exit_cents: i64,
    pub vsop_cliff_hurdle: bool,
    pub vsop_cliff_bps: i64,
    pub down_round_active: bool,
    pub down_round_price_cents: i64,
    pub down_round_new_money_cents: i64,
    pub s0: WaterfallSeriesInput,
    pub s1: WaterfallSeriesInput,
    pub s2: WaterfallSeriesInput,
    pub s3: WaterfallSeriesInput,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct WaterfallOutput {
    pub selected_mask: i64,
    pub nash_count: i64,
    pub no_pure_nash: bool,
    pub common_payout_cents: i64,
    pub vsop_payout_cents: i64,
    pub s0_payout_cents: i64,
    pub s1_payout_cents: i64,
    pub s2_payout_cents: i64,
    pub s3_payout_cents: i64,
    pub s0_adj_shares: i64,
    pub s1_adj_shares: i64,
    pub s2_adj_shares: i64,
    pub s3_adj_shares: i64,
    pub nash_founder_min_cents: i64,
    pub nash_founder_max_cents: i64,
    pub total_distributed_cents: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct GmbhgGovernanceInput {
    pub resolution_kind: i64,
    pub eligible_shares_total: i64,
    pub votes_yes: i64,
    pub votes_no: i64,
    pub votes_abstain: i64,
    pub conflicted_yes_47_4: i64,
    pub conflicted_no_47_4: i64,
    pub conflicted_abstain_47_4: i64,
    pub charter_supermajority_bps: i64,
    pub affected_minority_no_53_4: i64,
    pub sha_veto_triggered: bool,
    pub notarized_53_3: bool,
    pub treuepflicht_abuse_kleene: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct GmbhgGovernanceOutput {
    pub eligible_votes_yes: i64,
    pub eligible_votes_no: i64,
    pub eligible_votes_cast: i64,
    pub excluded_conflicted_votes_47_4: i64,
    pub yes_share_bps: i64,
    pub required_bps: i64,
    pub statutory_majority_met: bool,
    pub unanimity_53_4_met: bool,
    pub notarial_form_ok: bool,
    pub resolution_passes_low: bool,
    pub resolution_passes_high: bool,
    pub penumbra_active: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct WaterfallBreakpointScanInput {
    pub base_input: WaterfallInput,
    pub start_exit_cents: i64,
    pub end_exit_cents: i64,
    pub steps: i64,
    pub extra_critical_exits: Vec<i64>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct WaterfallBreakpointPoint {
    pub exit_proceeds_cents: i64,
    pub selected_mask: i64,
    pub nash_count: i64,
    pub common_payout_cents: i64,
    pub nash_founder_min_cents: i64,
    pub nash_founder_max_cents: i64,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct WaterfallBreakpointScanOutput {
    pub points: Vec<WaterfallBreakpointPoint>,
    pub non_monotonic_founder_detected: bool,
    pub paradox_exit_lo_cents: i64,
    pub paradox_exit_hi_cents: i64,
    pub paradox_founder_loss_cents: i64,
    pub multi_nash_detected: bool,
}

#[inline]
pub const fn nonneg_div(val: i128, d: i128) -> i128 {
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
const fn max_i128(a: i128, b: i128) -> i128 {
    if a > b {
        a
    } else {
        b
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

#[inline]
const fn mul_div_nonneg_i128(a: i128, b: i128, d: i128) -> i128 {
    if a <= 0 || b <= 0 || d <= 0 {
        return 0;
    }
    match a.checked_mul(b) {
        Some(prod) => prod / d,
        None => {
            // Exact fallback when a * b exceeds i128::MAX: split a = q * d + r
            let q = a / d;
            let r = a % d;
            let hi = q.saturating_mul(b);
            let lo = match r.checked_mul(b) {
                Some(rb) => rb / d,
                None => {
                    let qb = b / d;
                    let rb = b % d;
                    r.saturating_mul(qb)
                        .saturating_add(r.saturating_mul(rb) / d)
                }
            };
            hi.saturating_add(lo)
        }
    }
}

/// Validate a single `WaterfallSeriesInput` against safe domain bounds.
pub const fn validate_waterfall_series_input(s: &WaterfallSeriesInput) -> Result<(), DomainError> {
    if let Err(e) = check_range("series.shares", s.shares, 0, MAX_SHARE_COUNT) {
        return Err(e);
    }
    if let Err(e) = check_range("series.invested_cents", s.invested_cents, 0, MAX_MONETARY_CENTS) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "series.pref_multiple_bps",
        s.pref_multiple_bps,
        0,
        MAX_MULTIPLE_BPS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("series.seniority_rank", s.seniority_rank, 0, MAX_SENIORITY_RANK) {
        return Err(e);
    }
    if let Err(e) = check_range("series.pref_kind", s.pref_kind, 0, 2) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "series.cap_multiple_bps",
        s.cap_multiple_bps,
        0,
        MAX_MULTIPLE_BPS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("series.anti_dilution_kind", s.anti_dilution_kind, 0, 3) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "series.issue_price_cents",
        s.issue_price_cents,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    Ok(())
}

/// Validate `WaterfallInput` against safe monetary, share, and basis-point bounds.
pub const fn validate_waterfall_input(input: &WaterfallInput) -> Result<(), DomainError> {
    if let Err(e) = check_range(
        "exit_proceeds_cents",
        input.exit_proceeds_cents,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("common_shares", input.common_shares, 0, MAX_SHARE_COUNT) {
        return Err(e);
    }
    if let Err(e) = check_range("vsop_units", input.vsop_units, 0, MAX_SHARE_COUNT) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "vsop_strike_cents_per_unit",
        input.vsop_strike_cents_per_unit,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "vsop_hurdle_exit_cents",
        input.vsop_hurdle_exit_cents,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("vsop_cliff_bps", input.vsop_cliff_bps, 0, MAX_BPS) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "down_round_price_cents",
        input.down_round_price_cents,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "down_round_new_money_cents",
        input.down_round_new_money_cents,
        0,
        MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = validate_waterfall_series_input(&input.s0) {
        return Err(e);
    }
    if let Err(e) = validate_waterfall_series_input(&input.s1) {
        return Err(e);
    }
    if let Err(e) = validate_waterfall_series_input(&input.s2) {
        return Err(e);
    }
    if let Err(e) = validate_waterfall_series_input(&input.s3) {
        return Err(e);
    }
    Ok(())
}

/// Validate `GmbhgGovernanceInput` against safe vote count and basis-point bounds.
pub const fn validate_gmbhg_governance_input(
    input: &GmbhgGovernanceInput,
) -> Result<(), DomainError> {
    if let Err(e) = check_range("resolution_kind", input.resolution_kind, 0, 4) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "eligible_shares_total",
        input.eligible_shares_total,
        0,
        MAX_GOVERNANCE_VOTES,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("votes_yes", input.votes_yes, 0, MAX_GOVERNANCE_VOTES) {
        return Err(e);
    }
    if let Err(e) = check_range("votes_no", input.votes_no, 0, MAX_GOVERNANCE_VOTES) {
        return Err(e);
    }
    if let Err(e) = check_range("votes_abstain", input.votes_abstain, 0, MAX_GOVERNANCE_VOTES) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "conflicted_yes_47_4",
        input.conflicted_yes_47_4,
        0,
        MAX_GOVERNANCE_VOTES,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "conflicted_no_47_4",
        input.conflicted_no_47_4,
        0,
        MAX_GOVERNANCE_VOTES,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "conflicted_abstain_47_4",
        input.conflicted_abstain_47_4,
        0,
        MAX_GOVERNANCE_VOTES,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "charter_supermajority_bps",
        input.charter_supermajority_bps,
        0,
        MAX_BPS,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "affected_minority_no_53_4",
        input.affected_minority_no_53_4,
        0,
        MAX_GOVERNANCE_VOTES,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "treuepflicht_abuse_kleene",
        input.treuepflicht_abuse_kleene,
        0,
        2,
    ) {
        return Err(e);
    }
    Ok(())
}

/// Validate `WaterfallBreakpointScanInput` against safe bounds.
pub fn validate_waterfall_scan_input(
    input: &WaterfallBreakpointScanInput,
) -> Result<(), DomainError> {
    validate_waterfall_input(&input.base_input)?;
    check_range("start_exit_cents", input.start_exit_cents, 0, MAX_MONETARY_CENTS)?;
    check_range("end_exit_cents", input.end_exit_cents, 0, MAX_MONETARY_CENTS)?;
    check_range("steps", input.steps, 1, 10_000)?;
    for &extra in &input.extra_critical_exits {
        check_range("extra_critical_exits", extra, 0, MAX_MONETARY_CENTS)?;
    }
    Ok(())
}

#[derive(Clone, Copy)]
struct MaskEval {
    common_payout: i128,
    vsop_payout: i128,
    series_payout: [i128; 4],
    total_series_payout: i128,
}

const fn compute_adj_shares(
    input: &WaterfallInput,
    series: &[WaterfallSeriesInput; 4],
) -> [i128; 4] {
    let mut adj = [0i128; 4];
    let common_nonneg = max0(input.common_shares as i128);
    let vsop_nonneg = max0(input.vsop_units as i128);
    let series_sum = max0(series[0].shares as i128)
        + max0(series[1].shares as i128)
        + max0(series[2].shares as i128)
        + max0(series[3].shares as i128);
    let broad_base = common_nonneg + series_sum + vsop_nonneg;
    let narrow_base = series_sum;
    let down_price = input.down_round_price_cents as i128;
    let new_money = input.down_round_new_money_cents as i128;

    let mut i = 0;
    while i < 4 {
        let s = series[i];
        let s_shares = max0(s.shares as i128);
        let issue_price = s.issue_price_cents as i128;
        let invested = s.invested_cents as i128;

        let active_down =
            input.down_round_active && down_price > 0 && s_shares > 0 && issue_price > down_price;

        adj[i] = if !active_down {
            s_shares
        } else {
            match s.anti_dilution_kind {
                3 => {
                    // FullRatchet
                    max_i128(s_shares, nonneg_div(invested, down_price))
                }
                1 => {
                    // BBWA
                    let a = broad_base;
                    let b = nonneg_div(new_money, issue_price);
                    let c = nonneg_div(new_money, down_price);
                    let denom = max_i128(1, a.saturating_add(c));
                    let raw_price = mul_div_nonneg_i128(issue_price, a.saturating_add(b), denom);
                    let adj_price = clamp_i128(raw_price, down_price, issue_price);
                    max_i128(s_shares, nonneg_div(invested, max_i128(1, adj_price)))
                }
                2 => {
                    // NBWA
                    let a = narrow_base;
                    if a > 0 {
                        let b = nonneg_div(new_money, issue_price);
                        let c = nonneg_div(new_money, down_price);
                        let denom = max_i128(1, a.saturating_add(c));
                        let raw_price =
                            mul_div_nonneg_i128(issue_price, a.saturating_add(b), denom);
                        let adj_price = clamp_i128(raw_price, down_price, issue_price);
                        max_i128(s_shares, nonneg_div(invested, max_i128(1, adj_price)))
                    } else {
                        s_shares
                    }
                }
                _ => s_shares,
            }
        };
        i += 1;
    }
    adj
}

const fn eval_mask(
    input: &WaterfallInput,
    series: &[WaterfallSeriesInput; 4],
    adj_shares: &[i128; 4],
    mask: u8,
) -> MaskEval {
    let proceeds = max0(input.exit_proceeds_cents as i128);
    let mut rem = proceeds;
    let mut pref_paid = [0i128; 4];

    // Step B: Seniority-ranked preference claims (r = 0..=3)
    let mut r: i64 = 0;
    while r <= MAX_SENIORITY_RANK {
        let mut claim = [0i128; 4];
        let mut sum_claim = 0i128;
        let mut i = 0;
        while i < 4 {
            let converted = ((mask >> i) & 1) == 1;
            if adj_shares[i] > 0 && !converted && series[i].seniority_rank == r {
                let c = mul_div_nonneg_i128(
                    max0(series[i].invested_cents as i128),
                    max0(series[i].pref_multiple_bps as i128),
                    BPS_SCALE as i128,
                );
                claim[i] = c;
                sum_claim = sum_claim.saturating_add(c);
            }
            i += 1;
        }
        if sum_claim > 0 {
            if rem >= sum_claim {
                let mut i = 0;
                while i < 4 {
                    pref_paid[i] = pref_paid[i].saturating_add(claim[i]);
                    i += 1;
                }
                rem -= sum_claim;
            } else {
                let mut paid = [0i128; 4];
                let mut sum_paid = 0i128;
                let mut first_pos: usize = 4;
                let mut i = 0;
                while i < 4 {
                    if claim[i] > 0 {
                        if first_pos == 4 {
                            first_pos = i;
                        }
                        let p = mul_div_nonneg_i128(rem, claim[i], sum_claim);
                        paid[i] = p;
                        sum_paid = sum_paid.saturating_add(p);
                    }
                    i += 1;
                }
                let dust = rem.saturating_sub(sum_paid);
                if first_pos < 4 {
                    paid[first_pos] = paid[first_pos].saturating_add(dust);
                }
                let mut i = 0;
                while i < 4 {
                    pref_paid[i] = pref_paid[i].saturating_add(paid[i]);
                    i += 1;
                }
                rem = 0;
            }
        }
        r += 1;
    }

    // Active / Capped flags for Step C1 & Step C2
    let common_eff = max_i128(1, input.common_shares as i128);
    let mut active = [false; 4];
    let mut capped = [false; 4];
    let mut headroom = [0i128; 4];
    let mut active_shares_sum = 0i128;

    let mut i = 0;
    while i < 4 {
        let converted = ((mask >> i) & 1) == 1;
        let pk = series[i].pref_kind;
        let is_active = adj_shares[i] > 0 && (converted || pk == 1 || pk == 2);
        active[i] = is_active;
        if is_active {
            active_shares_sum += adj_shares[i];
        }
        let is_capped = !converted && pk == 2;
        capped[i] = is_capped;
        if is_capped {
            let cap_total = mul_div_nonneg_i128(
                max0(series[i].invested_cents as i128),
                max0(series[i].cap_multiple_bps as i128),
                BPS_SCALE as i128,
            );
            headroom[i] = max0(cap_total.saturating_sub(pref_paid[i]));
        }
        i += 1;
    }

    // Step C1: VSOP Cliff Hurdle vs. Continuous-Strike GESSI Cure
    let vsop_pay = if input.vsop_cliff_hurdle {
        if (input.exit_proceeds_cents as i128) >= (input.vsop_hurdle_exit_cents as i128) {
            let cliff_bps = clamp_i128(input.vsop_cliff_bps as i128, 0, BPS_SCALE as i128);
            min_i128(rem, mul_div_nonneg_i128(proceeds, cliff_bps, BPS_SCALE as i128))
        } else {
            0
        }
    } else {
        let e = common_eff.saturating_add(active_shares_sum);
        let v = max0(input.vsop_units as i128);
        let k = max0(input.vsop_strike_cents_per_unit as i128);
        if v == 0 {
            0
        } else {
            let strike_total = e.saturating_mul(k);
            let excess = max0(rem.saturating_sub(strike_total));
            min_i128(rem, mul_div_nonneg_i128(v, excess, e.saturating_add(v)))
        }
    };
    rem = rem.saturating_sub(vsop_pay);

    // Step C2: Exact 4-pass Water-Filling
    let mut saturated = [false; 4];
    let mut i = 0;
    while i < 4 {
        saturated[i] = !active[i] || (capped[i] && headroom[i] == 0);
        i += 1;
    }

    let mut c2_paid = [0i128; 4];
    let mut pass = 0;
    while pass < 4 {
        let mut w = common_eff;
        let mut i = 0;
        while i < 4 {
            if active[i] && !saturated[i] {
                w = w.saturating_add(adj_shares[i]);
            }
            i += 1;
        }
        let mut candidates = [false; 4];
        let mut any_cand = false;
        let mut h_sum = 0i128;
        let mut i = 0;
        while i < 4 {
            if active[i]
                && !saturated[i]
                && capped[i]
                && mul_div_nonneg_i128(rem, adj_shares[i], w) >= headroom[i]
            {
                candidates[i] = true;
                any_cand = true;
                h_sum = h_sum.saturating_add(headroom[i]);
            }
            i += 1;
        }
        if !any_cand {
            break;
        }
        if h_sum <= rem {
            let mut i = 0;
            while i < 4 {
                if candidates[i] {
                    c2_paid[i] = c2_paid[i].saturating_add(headroom[i]);
                    saturated[i] = true;
                }
                i += 1;
            }
            rem = rem.saturating_sub(h_sum);
        } else {
            break;
        }
        pass += 1;
    }

    // Final pro-rata pass
    let mut w = common_eff;
    let mut i = 0;
    while i < 4 {
        if active[i] && !saturated[i] {
            w = w.saturating_add(adj_shares[i]);
        }
        i += 1;
    }
    let mut sum_add = 0i128;
    let mut i = 0;
    while i < 4 {
        if active[i] && !saturated[i] {
            let mut add_i = mul_div_nonneg_i128(rem, adj_shares[i], w);
            if capped[i] && add_i > headroom[i] {
                add_i = headroom[i];
            }
            c2_paid[i] = c2_paid[i].saturating_add(add_i);
            sum_add = sum_add.saturating_add(add_i);
        }
        i += 1;
    }
    let common_payout = rem.saturating_sub(sum_add);

    let series_payout = [
        pref_paid[0] + c2_paid[0],
        pref_paid[1] + c2_paid[1],
        pref_paid[2] + c2_paid[2],
        pref_paid[3] + c2_paid[3],
    ];
    let total_series_payout =
        series_payout[0] + series_payout[1] + series_payout[2] + series_payout[3];

    MaskEval {
        common_payout,
        vsop_payout: vsop_pay,
        series_payout,
        total_series_payout,
    }
}

/// Validated wrapper around `eval_waterfall_nash_2026`.
pub const fn try_eval_waterfall_nash_2026(
    input: WaterfallInput,
) -> Result<WaterfallOutput, DomainError> {
    if let Err(e) = validate_waterfall_input(&input) {
        return Err(e);
    }
    Ok(eval_waterfall_nash_2026(input))
}

pub const fn eval_waterfall_nash_2026(input: WaterfallInput) -> WaterfallOutput {
    let series = [input.s0, input.s1, input.s2, input.s3];
    let adj_shares = compute_adj_shares(&input, &series);

    let mut is_strategic = [false; 4];
    let mut i = 0;
    while i < 4 {
        let pk = series[i].pref_kind;
        is_strategic[i] = adj_shares[i] > 0 && (pk == 0 || pk == 2);
        i += 1;
    }

    let zero_eval = MaskEval {
        common_payout: 0,
        vsop_payout: 0,
        series_payout: [0; 4],
        total_series_payout: 0,
    };
    let mut evals = [zero_eval; 16];
    let mut valid = [false; 16];

    let mut m: usize = 0;
    while m < 16 {
        let mut ok = true;
        let mut i = 0;
        while i < 4 {
            if !is_strategic[i] && ((m >> i) & 1) == 1 {
                ok = false;
            }
            i += 1;
        }
        valid[m] = ok;
        if ok {
            evals[m] = eval_mask(&input, &series, &adj_shares, m as u8);
        }
        m += 1;
    }

    let mut nash_count: i64 = 0;
    let mut best_ne_mask: Option<usize> = None;
    let mut best_ne_sum: i128 = -1;
    let mut best_any_mask: usize = 0;
    let mut best_any_sum: i128 = -1;
    let mut nash_founder_min: i128 = i128::MAX;
    let mut nash_founder_max: i128 = i128::MIN;

    let mut m: usize = 0;
    while m < 16 {
        if valid[m] {
            let ev = evals[m];
            if ev.total_series_payout > best_any_sum {
                best_any_sum = ev.total_series_payout;
                best_any_mask = m;
            }

            let mut is_ne = true;
            let mut i = 0;
            while i < 4 {
                if is_strategic[i] {
                    let alt = m ^ (1 << i);
                    if ev.series_payout[i] < evals[alt].series_payout[i] {
                        is_ne = false;
                        break;
                    }
                }
                i += 1;
            }

            if is_ne {
                nash_count += 1;
                if ev.common_payout < nash_founder_min {
                    nash_founder_min = ev.common_payout;
                }
                if ev.common_payout > nash_founder_max {
                    nash_founder_max = ev.common_payout;
                }
                if best_ne_mask.is_none() || ev.total_series_payout > best_ne_sum {
                    best_ne_sum = ev.total_series_payout;
                    best_ne_mask = Some(m);
                }
            }
        }
        m += 1;
    }

    let (selected_mask, no_pure_nash, founder_min, founder_max) = match best_ne_mask {
        Some(ne_m) => (ne_m, false, nash_founder_min, nash_founder_max),
        None => {
            let f = evals[best_any_mask].common_payout;
            (best_any_mask, true, f, f)
        }
    };

    let chosen = evals[selected_mask];
    let total_distributed = chosen.common_payout + chosen.vsop_payout + chosen.total_series_payout;

    WaterfallOutput {
        selected_mask: selected_mask as i64,
        nash_count,
        no_pure_nash,
        common_payout_cents: sat_i64(chosen.common_payout),
        vsop_payout_cents: sat_i64(chosen.vsop_payout),
        s0_payout_cents: sat_i64(chosen.series_payout[0]),
        s1_payout_cents: sat_i64(chosen.series_payout[1]),
        s2_payout_cents: sat_i64(chosen.series_payout[2]),
        s3_payout_cents: sat_i64(chosen.series_payout[3]),
        s0_adj_shares: sat_i64(adj_shares[0]),
        s1_adj_shares: sat_i64(adj_shares[1]),
        s2_adj_shares: sat_i64(adj_shares[2]),
        s3_adj_shares: sat_i64(adj_shares[3]),
        nash_founder_min_cents: sat_i64(founder_min),
        nash_founder_max_cents: sat_i64(founder_max),
        total_distributed_cents: sat_i64(total_distributed),
    }
}

/// Validated wrapper around `eval_gmbhg_governance_2026`.
pub const fn try_eval_gmbhg_governance_2026(
    input: GmbhgGovernanceInput,
) -> Result<GmbhgGovernanceOutput, DomainError> {
    if let Err(e) = validate_gmbhg_governance_input(&input) {
        return Err(e);
    }
    Ok(eval_gmbhg_governance_2026(input))
}

pub const fn eval_gmbhg_governance_2026(input: GmbhgGovernanceInput) -> GmbhgGovernanceOutput {
    let vy = max0(input.votes_yes as i128);
    let vn = max0(input.votes_no as i128);
    let va = max0(input.votes_abstain as i128);

    let cy = clamp_i128(input.conflicted_yes_47_4 as i128, 0, vy);
    let cn = clamp_i128(input.conflicted_no_47_4 as i128, 0, vn);
    let ca = clamp_i128(input.conflicted_abstain_47_4 as i128, 0, va);

    let eligible_votes_yes = vy - cy;
    let eligible_votes_no = vn - cn;
    let eligible_votes_cast = eligible_votes_yes + eligible_votes_no;
    let excluded_conflicted_votes_47_4 = cy + cn + ca;

    let yes_share_bps = if eligible_votes_cast > 0 {
        nonneg_div(eligible_votes_yes * (BPS_SCALE as i128), eligible_votes_cast)
    } else {
        0
    };

    let (required_bps, threshold_ok) = if input.resolution_kind == 0 {
        if input.charter_supermajority_bps <= 5_000 {
            (
                GMBHG_47_1_STRICT_MAJORITY_TAG_BPS as i128,
                eligible_votes_yes * 2 > eligible_votes_cast,
            )
        } else {
            let req = min_i128(BPS_SCALE as i128, input.charter_supermajority_bps as i128);
            (
                req,
                eligible_votes_yes * (BPS_SCALE as i128) >= eligible_votes_cast * req,
            )
        }
    } else {
        let req = clamp_i128(
            input.charter_supermajority_bps as i128,
            GMBHG_53_2_SUPERMAJORITY_BPS as i128,
            BPS_SCALE as i128,
        );
        (
            req,
            eligible_votes_yes * (BPS_SCALE as i128) >= eligible_votes_cast * req,
        )
    };

    let notarial_form_ok = match input.resolution_kind {
        1 | 3 | 4 => input.notarized_53_3,
        _ => true,
    };
    let unanimity_53_4_met = if input.resolution_kind == 3 {
        input.affected_minority_no_53_4 == 0
    } else {
        true
    };
    let statutory_majority_met =
        (eligible_votes_cast > 0) && threshold_ok && notarial_form_ok && unanimity_53_4_met;

    let (veto_blocks_low, veto_blocks_high) = if !input.sha_veto_triggered {
        (false, false)
    } else {
        match Kleene3::from_i64(input.treuepflicht_abuse_kleene) {
            Kleene3::CoreTrue => (false, false),
            Kleene3::Penumbra => (true, false),
            Kleene3::CoreFalse => (true, true),
        }
    };

    let resolution_passes_low = statutory_majority_met && !veto_blocks_low;
    let resolution_passes_high = statutory_majority_met && !veto_blocks_high;
    let penumbra_active = resolution_passes_low != resolution_passes_high;

    GmbhgGovernanceOutput {
        eligible_votes_yes: sat_i64(eligible_votes_yes),
        eligible_votes_no: sat_i64(eligible_votes_no),
        eligible_votes_cast: sat_i64(eligible_votes_cast),
        excluded_conflicted_votes_47_4: sat_i64(excluded_conflicted_votes_47_4),
        yes_share_bps: sat_i64(yes_share_bps),
        required_bps: sat_i64(required_bps),
        statutory_majority_met,
        unanimity_53_4_met,
        notarial_form_ok,
        resolution_passes_low,
        resolution_passes_high,
        penumbra_active,
    }
}

/// Validated wrapper around `scan_waterfall_breakpoints_2026`.
pub fn try_scan_waterfall_breakpoints_2026(
    input: WaterfallBreakpointScanInput,
) -> Result<WaterfallBreakpointScanOutput, DomainError> {
    validate_waterfall_scan_input(&input)?;
    Ok(scan_waterfall_breakpoints_2026(input))
}

pub fn scan_waterfall_breakpoints_2026(
    input: WaterfallBreakpointScanInput,
) -> WaterfallBreakpointScanOutput {
    let steps = clamp_i128(
        input.steps as i128,
        BREAKPOINT_SCAN_MIN_STEPS as i128,
        BREAKPOINT_SCAN_MAX_STEPS as i128,
    ) as usize;
    let lo = max0(min_i128(
        input.start_exit_cents as i128,
        input.end_exit_cents as i128,
    ));
    let hi = max_i128(
        lo,
        max_i128(
            input.start_exit_cents as i128,
            input.end_exit_cents as i128,
        ),
    );

    let mut exits: Vec<i64> = Vec::with_capacity(steps + BREAKPOINT_SCAN_MAX_EXTRA_EXITS + 3);
    let span = hi - lo;
    let denom = (steps - 1) as i128;
    for k in 0..steps {
        let e = lo + nonneg_div(span * (k as i128), denom);
        exits.push(sat_i64(e));
    }

    for &extra in input
        .extra_critical_exits
        .iter()
        .filter(|&&x| x >= 0)
        .take(BREAKPOINT_SCAN_MAX_EXTRA_EXITS)
    {
        exits.push(extra);
    }

    if input.base_input.vsop_cliff_hurdle && input.base_input.vsop_hurdle_exit_cents >= 0 {
        let h = input.base_input.vsop_hurdle_exit_cents;
        exits.push(if h > 0 { h - 1 } else { 0 });
        exits.push(h);
        exits.push(h.saturating_add(1));
    }

    exits.sort_unstable();
    exits.dedup();

    let mut points = Vec::with_capacity(exits.len());
    let mut best_founder_so_far: i64 = 0;
    let mut best_exit_so_far: i64 = 0;
    let mut paradox_exit_lo_cents: i64 = 0;
    let mut paradox_exit_hi_cents: i64 = 0;
    let mut paradox_founder_loss_cents: i64 = 0;
    let mut multi_nash_detected = false;

    for (idx, exit_cents) in exits.into_iter().enumerate() {
        let mut wf_in = input.base_input;
        wf_in.exit_proceeds_cents = exit_cents;
        let out = eval_waterfall_nash_2026(wf_in);

        if out.nash_count > 1 {
            multi_nash_detected = true;
        }

        if idx == 0 {
            best_founder_so_far = out.common_payout_cents;
            best_exit_so_far = exit_cents;
        } else {
            if out.common_payout_cents < best_founder_so_far {
                let drop = best_founder_so_far - out.common_payout_cents;
                if drop > paradox_founder_loss_cents {
                    paradox_founder_loss_cents = drop;
                    paradox_exit_lo_cents = best_exit_so_far;
                    paradox_exit_hi_cents = exit_cents;
                }
            }
            if out.common_payout_cents > best_founder_so_far {
                best_founder_so_far = out.common_payout_cents;
                best_exit_so_far = exit_cents;
            }
        }

        points.push(WaterfallBreakpointPoint {
            exit_proceeds_cents: exit_cents,
            selected_mask: out.selected_mask,
            nash_count: out.nash_count,
            common_payout_cents: out.common_payout_cents,
            nash_founder_min_cents: out.nash_founder_min_cents,
            nash_founder_max_cents: out.nash_founder_max_cents,
        });
    }

    let non_monotonic_founder_detected = paradox_founder_loss_cents > 0;

    WaterfallBreakpointScanOutput {
        points,
        non_monotonic_founder_detected,
        paradox_exit_lo_cents,
        paradox_exit_hi_cents,
        paradox_founder_loss_cents,
        multi_nash_detected,
    }
}

#[cfg(test)]
mod tests {
    extern crate std;
    use super::*;
    use alloc::vec;
    use std::time::Instant;

    const fn empty_series() -> WaterfallSeriesInput {
        WaterfallSeriesInput {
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

    const fn base_waterfall() -> WaterfallInput {
        WaterfallInput {
            exit_proceeds_cents: 4_100_000_000,
            common_shares: 800_000,
            vsop_units: 200_000,
            vsop_strike_cents_per_unit: 4_400,
            vsop_hurdle_exit_cents: 4_400_000_000,
            vsop_cliff_hurdle: true,
            vsop_cliff_bps: 1_500,
            down_round_active: false,
            down_round_price_cents: 0,
            down_round_new_money_cents: 0,
            s0: WaterfallSeriesInput {
                shares: 200_000,
                invested_cents: 500_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 0,
                cap_multiple_bps: 0,
                anti_dilution_kind: 0,
                issue_price_cents: 2_500,
            },
            s1: empty_series(),
            s2: empty_series(),
            s3: empty_series(),
        }
    }

    const fn base_gov() -> GmbhgGovernanceInput {
        GmbhgGovernanceInput {
            resolution_kind: 0,
            eligible_shares_total: 10_000,
            votes_yes: 4_500,
            votes_no: 4_000,
            votes_abstain: 1_500,
            conflicted_yes_47_4: 0,
            conflicted_no_47_4: 0,
            conflicted_abstain_47_4: 0,
            charter_supermajority_bps: 0,
            affected_minority_no_53_4: 0,
            sha_veto_triggered: false,
            notarized_53_3: false,
            treuepflicht_abuse_kleene: 0,
        }
    }

    #[test]
    fn test_b4_01_through_b4_09_waterfall_mechanics() {
        // B4-01: €41M below €44M VSOP cliff hurdle
        let b01 = eval_waterfall_nash_2026(base_waterfall());
        assert_eq!(b01.selected_mask, 1);
        assert_eq!(b01.nash_count, 1);
        assert!(!b01.no_pure_nash);
        assert_eq!(b01.common_payout_cents, 3_280_000_000);
        assert_eq!(b01.vsop_payout_cents, 0);
        assert_eq!(b01.s0_payout_cents, 820_000_000);
        assert_eq!(b01.total_distributed_cents, 4_100_000_000);

        // B4-02: €45M above €44M VSOP cliff hurdle (paradox drop)
        let b02 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 4_500_000_000,
            ..base_waterfall()
        });
        assert_eq!(b02.selected_mask, 1);
        assert_eq!(b02.common_payout_cents, 3_060_000_000);
        assert_eq!(b02.vsop_payout_cents, 675_000_000);
        assert_eq!(b02.s0_payout_cents, 765_000_000);
        assert!(b02.common_payout_cents < b01.common_payout_cents);

        // B4-03: 1-Click GESSI Cure
        let b03 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 4_500_000_000,
            vsop_cliff_hurdle: false,
            ..base_waterfall()
        });
        assert_eq!(b03.selected_mask, 1);
        assert_eq!(b03.common_payout_cents, 3_586_666_668);
        assert_eq!(b03.vsop_payout_cents, 16_666_666);
        assert_eq!(b03.s0_payout_cents, 896_666_666);
        assert_eq!(b03.total_distributed_cents, 4_500_000_000);

        // B4-04: Seniority rank shortfall
        let b04 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 1_500_000_000,
            common_shares: 600_000,
            vsop_units: 0,
            vsop_strike_cents_per_unit: 0,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: WaterfallSeriesInput {
                shares: 200_000,
                invested_cents: 1_000_000_000,
                seniority_rank: 0,
                issue_price_cents: 5_000,
                ..empty_series()
            },
            s1: WaterfallSeriesInput {
                shares: 200_000,
                invested_cents: 1_000_000_000,
                seniority_rank: 1,
                issue_price_cents: 5_000,
                ..empty_series()
            },
            ..base_waterfall()
        });
        assert_eq!(b04.selected_mask, 0);
        assert_eq!(b04.s0_payout_cents, 1_000_000_000);
        assert_eq!(b04.s1_payout_cents, 500_000_000);
        assert_eq!(b04.common_payout_cents, 0);

        // B4-05: Pari passu dust assignment
        let eq_series = WaterfallSeriesInput {
            shares: 100_000,
            invested_cents: 700_000_000,
            seniority_rank: 0,
            issue_price_cents: 7_000,
            ..empty_series()
        };
        let b05 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 1_000_000_000,
            common_shares: 700_000,
            vsop_units: 0,
            vsop_strike_cents_per_unit: 0,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: eq_series,
            s1: eq_series,
            s2: eq_series,
            s3: empty_series(),
            ..base_waterfall()
        });
        assert_eq!(b05.s0_payout_cents, 333_333_334);
        assert_eq!(b05.s1_payout_cents, 333_333_333);
        assert_eq!(b05.s2_payout_cents, 333_333_333);
        assert_eq!(b05.total_distributed_cents, 1_000_000_000);

        // B4-06: 4-tier seniority
        let b06 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 4_000_000_000,
            common_shares: 500_000,
            vsop_units: 0,
            vsop_strike_cents_per_unit: 0,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 1_000_000_000,
                pref_multiple_bps: 20_000,
                seniority_rank: 0,
                issue_price_cents: 10_000,
                ..empty_series()
            },
            s1: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 800_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 1,
                issue_price_cents: 8_000,
                ..empty_series()
            },
            s2: WaterfallSeriesInput {
                shares: 200_000,
                invested_cents: 200_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 2,
                issue_price_cents: 1_000,
                ..empty_series()
            },
            s3: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 300_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 3,
                issue_price_cents: 3_000,
                ..empty_series()
            },
            ..base_waterfall()
        });
        assert_eq!(b06.selected_mask, 4);
        assert_eq!(b06.common_payout_cents, 642_857_143);
        assert_eq!(b06.s2_payout_cents, 257_142_857);

        // B4-07: Participating uncapped
        let b07 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 2_500_000_000,
            vsop_units: 0,
            vsop_strike_cents_per_unit: 0,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: WaterfallSeriesInput {
                pref_kind: 1,
                ..base_waterfall().s0
            },
            ..base_waterfall()
        });
        assert_eq!(b07.selected_mask, 0);
        assert_eq!(b07.s0_payout_cents, 900_000_000);
        assert_eq!(b07.common_payout_cents, 1_600_000_000);

        // B4-08: Participating capped water-filling
        let b08 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 5_000_000_000,
            common_shares: 600_000,
            vsop_units: 0,
            vsop_strike_cents_per_unit: 0,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: WaterfallSeriesInput {
                shares: 200_000,
                invested_cents: 500_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 2,
                cap_multiple_bps: 25_000,
                issue_price_cents: 2_500,
                ..empty_series()
            },
            s1: WaterfallSeriesInput {
                shares: 200_000,
                invested_cents: 500_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 1,
                pref_kind: 1,
                issue_price_cents: 2_500,
                ..empty_series()
            },
            ..base_waterfall()
        });
        assert_eq!(b08.common_payout_cents, 2_437_500_000);
        assert_eq!(b08.s0_payout_cents, 1_250_000_000);
        assert_eq!(b08.s1_payout_cents, 1_312_500_000);

        // B4-09: Participating capped crossover & 0-headroom saturation
        let b09 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 8_000_000_000,
            common_shares: 700_000,
            vsop_units: 0,
            vsop_strike_cents_per_unit: 0,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: WaterfallSeriesInput {
                shares: 250_000,
                invested_cents: 500_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 2,
                cap_multiple_bps: 20_000,
                issue_price_cents: 2_000,
                ..empty_series()
            },
            s1: WaterfallSeriesInput {
                shares: 50_000,
                invested_cents: 400_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 2,
                cap_multiple_bps: 10_000,
                issue_price_cents: 8_000,
                ..empty_series()
            },
            ..base_waterfall()
        });
        assert_eq!(b09.selected_mask, 1);
        assert_eq!(b09.nash_count, 2);
        assert_eq!(b09.s0_payout_cents, 2_000_000_000);
        assert_eq!(b09.s1_payout_cents, 400_000_000);
    }

    #[test]
    fn test_b4_10_through_b4_16_antidilution_nash_and_conservation() {
        let base_dr = WaterfallInput {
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
            s0: WaterfallSeriesInput {
                shares: 200_000,
                invested_cents: 400_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 0,
                cap_multiple_bps: 0,
                anti_dilution_kind: 1,
                issue_price_cents: 2_000,
            },
            s1: empty_series(),
            s2: empty_series(),
            s3: empty_series(),
        };

        // B4-10: BBWA
        let b10 = eval_waterfall_nash_2026(base_dr);
        assert_eq!(b10.s0_adj_shares, 311_284);
        assert_eq!(b10.common_payout_cents, 1_981_368_532);
        assert_eq!(b10.vsop_payout_cents, 247_671_066);
        assert_eq!(b10.s0_payout_cents, 770_960_402);

        // B4-11: NBWA
        let b11 = eval_waterfall_nash_2026(WaterfallInput {
            s0: WaterfallSeriesInput {
                anti_dilution_kind: 2,
                ..base_dr.s0
            },
            ..base_dr
        });
        assert_eq!(b11.s0_adj_shares, 533_333);
        assert_eq!(b11.common_payout_cents, 1_674_418_995);

        // B4-12: FullRatchet
        let b12 = eval_waterfall_nash_2026(WaterfallInput {
            s0: WaterfallSeriesInput {
                anti_dilution_kind: 3,
                ..base_dr.s0
            },
            ..base_dr
        });
        assert_eq!(b12.s0_adj_shares, 800_000);
        assert_eq!(b12.common_payout_cents, 1_411_764_706);

        // B4-13: Coupled 4-series
        let b13 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 6_000_000_000,
            common_shares: 500_000,
            vsop_units: 0,
            vsop_strike_cents_per_unit: 0,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: WaterfallSeriesInput {
                shares: 150_000,
                invested_cents: 150_000_000,
                seniority_rank: 3,
                issue_price_cents: 1_000,
                ..empty_series()
            },
            s1: WaterfallSeriesInput {
                shares: 150_000,
                invested_cents: 300_000_000,
                seniority_rank: 2,
                issue_price_cents: 2_000,
                ..empty_series()
            },
            s2: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 800_000_000,
                pref_multiple_bps: 20_000,
                seniority_rank: 1,
                issue_price_cents: 8_000,
                ..empty_series()
            },
            s3: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 1_000_000_000,
                pref_multiple_bps: 15_000,
                seniority_rank: 0,
                issue_price_cents: 10_000,
                ..empty_series()
            },
            ..base_waterfall()
        });
        assert_eq!(b13.selected_mask, 3);
        assert_eq!(b13.common_payout_cents, 1_812_500_000);
        assert_eq!(b13.total_distributed_cents, 6_000_000_000);

        // B4-14: Multi-NE regime
        let b14 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 5_300_000_000,
            common_shares: 600_000,
            vsop_units: 200_000,
            vsop_strike_cents_per_unit: 1_500,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: WaterfallSeriesInput {
                shares: 300_000,
                invested_cents: 800_000_000,
                seniority_rank: 0,
                pref_kind: 0,
                cap_multiple_bps: 20_000,
                issue_price_cents: 2_666,
                ..empty_series()
            },
            s1: WaterfallSeriesInput {
                shares: 300_000,
                invested_cents: 600_000_000,
                seniority_rank: 1,
                pref_kind: 2,
                cap_multiple_bps: 20_000,
                issue_price_cents: 2_000,
                ..empty_series()
            },
            ..base_waterfall()
        });
        assert_eq!(b14.selected_mask, 1);
        assert_eq!(b14.nash_count, 2);
        assert_eq!(b14.nash_founder_min_cents, 2_400_000_000);
        assert_eq!(b14.nash_founder_max_cents, 2_457_142_858);

        // B4-15: 4-series coupled water-filling + GESSI
        let b15 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 10_000_000_000,
            common_shares: 500_000,
            vsop_units: 100_000,
            vsop_strike_cents_per_unit: 2_000,
            vsop_hurdle_exit_cents: 0,
            vsop_cliff_hurdle: false,
            vsop_cliff_bps: 0,
            s0: WaterfallSeriesInput {
                shares: 150_000,
                invested_cents: 300_000_000,
                seniority_rank: 2,
                pref_kind: 2,
                cap_multiple_bps: 20_000,
                issue_price_cents: 2_000,
                ..empty_series()
            },
            s1: WaterfallSeriesInput {
                shares: 150_000,
                invested_cents: 500_000_000,
                seniority_rank: 1,
                pref_kind: 2,
                cap_multiple_bps: 30_000,
                issue_price_cents: 3_333,
                ..empty_series()
            },
            s2: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 400_000_000,
                seniority_rank: 0,
                pref_kind: 1,
                issue_price_cents: 4_000,
                ..empty_series()
            },
            s3: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 1_500_000_000,
                seniority_rank: 0,
                pref_kind: 0,
                issue_price_cents: 15_000,
                ..empty_series()
            },
            ..base_waterfall()
        });
        assert_eq!(b15.selected_mask, 1);
        assert_eq!(b15.common_payout_cents, 4_013_333_334);
        assert_eq!(b15.vsop_payout_cents, 580_000_000);
        assert_eq!(b15.s0_payout_cents, 1_204_000_000);
        assert_eq!(b15.s1_payout_cents, 1_500_000_000);
        assert_eq!(b15.s2_payout_cents, 1_202_666_666);
        assert_eq!(b15.s3_payout_cents, 1_500_000_000);

        // B4-16: Zero-proceeds conservation + sweep conservation
        let b16 = eval_waterfall_nash_2026(WaterfallInput {
            exit_proceeds_cents: 0,
            ..base_waterfall()
        });
        assert_eq!(b16.total_distributed_cents, 0);
        assert_eq!(b16.selected_mask, 0);
        assert_eq!(b16.nash_count, 2);

        for exit in [-100i64, 0, 1, 500_000_000, 4_399_999_999, 4_400_000_000, 10_000_000_000] {
            let out = eval_waterfall_nash_2026(WaterfallInput {
                exit_proceeds_cents: exit,
                ..b15_input_clone()
            });
            let expected_total = if exit > 0 { exit } else { 0 };
            assert_eq!(out.total_distributed_cents, expected_total);
            assert_eq!(
                out.common_payout_cents
                    + out.vsop_payout_cents
                    + out.s0_payout_cents
                    + out.s1_payout_cents
                    + out.s2_payout_cents
                    + out.s3_payout_cents,
                expected_total
            );
        }
    }

    const fn b15_input_clone() -> WaterfallInput {
        WaterfallInput {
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
            s0: WaterfallSeriesInput {
                shares: 150_000,
                invested_cents: 300_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 2,
                pref_kind: 2,
                cap_multiple_bps: 20_000,
                anti_dilution_kind: 0,
                issue_price_cents: 2_000,
            },
            s1: WaterfallSeriesInput {
                shares: 150_000,
                invested_cents: 500_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 1,
                pref_kind: 2,
                cap_multiple_bps: 30_000,
                anti_dilution_kind: 0,
                issue_price_cents: 3_333,
            },
            s2: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 400_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 1,
                cap_multiple_bps: 0,
                anti_dilution_kind: 0,
                issue_price_cents: 4_000,
            },
            s3: WaterfallSeriesInput {
                shares: 100_000,
                invested_cents: 1_500_000_000,
                pref_multiple_bps: 10_000,
                seniority_rank: 0,
                pref_kind: 0,
                cap_multiple_bps: 0,
                anti_dilution_kind: 0,
                issue_price_cents: 15_000,
            },
        }
    }

    #[test]
    fn test_b4_17_through_b4_24_gmbhg_governance() {
        // B4-17: § 47(1) simple majority excluding abstentions
        let b17 = eval_gmbhg_governance_2026(base_gov());
        assert_eq!(b17.eligible_votes_cast, 8_500);
        assert_eq!(b17.yes_share_bps, 5_294);
        assert_eq!(b17.required_bps, 5_001);
        assert!(b17.statutory_majority_met);
        assert!(b17.resolution_passes_low);

        // B4-18: § 47(4) Stimmverbot flip
        let b18 = eval_gmbhg_governance_2026(GmbhgGovernanceInput {
            resolution_kind: 1,
            votes_yes: 2_600,
            votes_no: 7_400,
            votes_abstain: 0,
            conflicted_yes_47_4: 200,
            conflicted_no_47_4: 6_800,
            notarized_53_3: true,
            ..base_gov()
        });
        assert_eq!(b18.eligible_votes_yes, 2_400);
        assert_eq!(b18.eligible_votes_no, 600);
        assert_eq!(b18.excluded_conflicted_votes_47_4, 7_000);
        assert_eq!(b18.yes_share_bps, 8_000);
        assert!(b18.resolution_passes_low);

        // B4-19: § 53(2) exact 75.00%
        let b19 = eval_gmbhg_governance_2026(GmbhgGovernanceInput {
            resolution_kind: 1,
            votes_yes: 7_500,
            votes_no: 2_500,
            votes_abstain: 0,
            notarized_53_3: true,
            ..base_gov()
        });
        assert!(b19.statutory_majority_met);

        // B4-20: § 53(2) 74.99% fails
        let b20 = eval_gmbhg_governance_2026(GmbhgGovernanceInput {
            resolution_kind: 1,
            votes_yes: 7_499,
            votes_no: 2_501,
            votes_abstain: 0,
            notarized_53_3: true,
            ..base_gov()
        });
        assert!(!b20.statutory_majority_met);

        // B4-21: § 53(4) unanimity block
        let b21 = eval_gmbhg_governance_2026(GmbhgGovernanceInput {
            resolution_kind: 3,
            votes_yes: 9_000,
            votes_no: 1_000,
            votes_abstain: 0,
            affected_minority_no_53_4: 1,
            notarized_53_3: true,
            ..base_gov()
        });
        assert!(!b21.unanimity_53_4_met);
        assert!(!b21.statutory_majority_met);

        // B4-22: §§ 53(3), 55 missing notarization
        let b22 = eval_gmbhg_governance_2026(GmbhgGovernanceInput {
            resolution_kind: 4,
            votes_yes: 8_500,
            votes_no: 1_500,
            votes_abstain: 0,
            notarized_53_3: false,
            ..base_gov()
        });
        assert!(!b22.notarial_form_ok);
        assert!(!b22.statutory_majority_met);

        // B4-23: § 60(1) Nr. 2 + Girmes Penumbra
        let b23 = eval_gmbhg_governance_2026(GmbhgGovernanceInput {
            resolution_kind: 2,
            votes_yes: 8_000,
            votes_no: 2_000,
            votes_abstain: 0,
            sha_veto_triggered: true,
            treuepflicht_abuse_kleene: 1,
            ..base_gov()
        });
        assert!(b23.statutory_majority_met);
        assert!(!b23.resolution_passes_low);
        assert!(b23.resolution_passes_high);
        assert!(b23.penumbra_active);

        // B4-24: § 53(2) + Girmes CoreTrue override
        let b24 = eval_gmbhg_governance_2026(GmbhgGovernanceInput {
            resolution_kind: 1,
            votes_yes: 8_000,
            votes_no: 2_000,
            votes_abstain: 0,
            sha_veto_triggered: true,
            notarized_53_3: true,
            treuepflicht_abuse_kleene: 2,
            ..base_gov()
        });
        assert!(b24.resolution_passes_low);
        assert!(b24.resolution_passes_high);
        assert!(!b24.penumbra_active);
    }

    #[test]
    fn test_scan_waterfall_breakpoints_paradox_and_gessi_cure() {
        let scan_paradox = scan_waterfall_breakpoints_2026(WaterfallBreakpointScanInput {
            base_input: base_waterfall(),
            start_exit_cents: 4_000_000_000,
            end_exit_cents: 5_000_000_000,
            steps: 11,
            extra_critical_exits: vec![4_100_000_000, 4_500_000_000],
        });
        assert!(scan_paradox.non_monotonic_founder_detected);
        assert_eq!(scan_paradox.paradox_exit_lo_cents, 4_399_999_999);
        assert_eq!(scan_paradox.paradox_exit_hi_cents, 4_400_000_000);
        assert!(scan_paradox.paradox_founder_loss_cents > 500_000_000);

        let scan_cured = scan_waterfall_breakpoints_2026(WaterfallBreakpointScanInput {
            base_input: WaterfallInput {
                vsop_cliff_hurdle: false,
                ..base_waterfall()
            },
            start_exit_cents: 4_000_000_000,
            end_exit_cents: 5_000_000_000,
            steps: 11,
            extra_critical_exits: vec![4_100_000_000, 4_500_000_000],
        });
        assert!(!scan_cured.non_monotonic_founder_detected);
        assert_eq!(scan_cured.paradox_founder_loss_cents, 0);
    }

    #[test]
    fn test_b4_analytical_latency_under_50us() {
        let wf_in = b15_input_clone();
        let t0 = Instant::now();
        let mut acc: i64 = 0;
        for _ in 0..10_000 {
            let out = eval_waterfall_nash_2026(std::hint::black_box(wf_in));
            acc = acc.wrapping_add(out.common_payout_cents);
        }
        let wf_avg_ns = t0.elapsed().as_nanos() / 10_000;
        std::hint::black_box(acc);
        assert!(
            wf_avg_ns < 50_000,
            "eval_waterfall_nash_2026 avg latency {wf_avg_ns} ns exceeded 50 us"
        );

        let gov_in = GmbhgGovernanceInput {
            resolution_kind: 1,
            eligible_shares_total: 10_000,
            votes_yes: 8_000,
            votes_no: 2_000,
            votes_abstain: 0,
            conflicted_yes_47_4: 200,
            conflicted_no_47_4: 100,
            conflicted_abstain_47_4: 0,
            charter_supermajority_bps: 7_500,
            affected_minority_no_53_4: 0,
            sha_veto_triggered: true,
            notarized_53_3: true,
            treuepflicht_abuse_kleene: 1,
        };
        let t1 = Instant::now();
        let mut g_acc: i64 = 0;
        for _ in 0..10_000 {
            let out = eval_gmbhg_governance_2026(std::hint::black_box(gov_in));
            g_acc = g_acc.wrapping_add(out.yes_share_bps);
        }
        let gov_avg_ns = t1.elapsed().as_nanos() / 10_000;
        std::hint::black_box(g_acc);
        assert!(
            gov_avg_ns < 50_000,
            "eval_gmbhg_governance_2026 avg latency {gov_avg_ns} ns exceeded 50 us"
        );
    }
}
