// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

//! Canonical NormVM 2.1 Intermediate Calculus (`NormIR`) Reference Kernel.
//!
//! Pure `#![no_std]`, zero floats (`f32`/`f64`), zero heap allocation in hot paths,
//! `#[inline(always)]` flat DAG evaluation, and exact RV32IM zkVM alignment invariants.

pub const SCALE_EURO: u32 = 1;
pub const SCALE_CENT: u32 = 100;
pub const SCALE_BPS: u32 = 10_000;
pub const SCALE_TABSTG_MILLI_CENT: u32 = 100_000;
/// Council Regulation (EC) No 974/98 fixed DM conversion factor (1 EUR = 1.95583 DEM).
pub const SCALE_DM_EUR_EC974_98: i128 = 195_583;

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(u8)]
pub enum RoundMode {
    FloorEuro = 0,
    Floor100Euro = 1,
    HalfUpCent = 2,
    HalfEvenCent = 3,
    /// Catala ↓ (BGB § 188(2) month-end clamp)
    DateClampDown = 4,
    /// Catala ↑
    DateClampUp = 5,
    /// Catala ⊥ (compile-time non-associativity detector)
    DateStrictAbort = 6,
}

impl RoundMode {
    #[inline(always)]
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            0 => Some(Self::FloorEuro),
            1 => Some(Self::Floor100Euro),
            2 => Some(Self::HalfUpCent),
            3 => Some(Self::HalfEvenCent),
            4 => Some(Self::DateClampDown),
            5 => Some(Self::DateClampUp),
            6 => Some(Self::DateStrictAbort),
            _ => None,
        }
    }
}

/// Exact 128-bit two's-complement fixed-point arithmetic (`BitVec 128` semantics).
#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(transparent)]
pub struct ScaledInt<const DENOM: u32> {
    pub raw: i128,
}

#[inline(always)]
pub fn div_round_i128(n: i128, d: i128, mode: RoundMode) -> Option<i128> {
    if d <= 0 {
        return None;
    }
    match mode {
        RoundMode::FloorEuro => n.checked_div_euclid(d),
        RoundMode::Floor100Euro => {
            let q = n.checked_div_euclid(d)?;
            let b = q.checked_div_euclid(100)?;
            b.checked_mul(100)
        }
        RoundMode::HalfUpCent => {
            let na = n.unsigned_abs();
            let da = d.unsigned_abs();
            let q0 = na / da;
            let rem = na % da;
            let half_up = if da & 1 == 0 {
                rem >= da / 2
            } else {
                rem > da / 2
            };
            let mag = if half_up { q0.checked_add(1)? } else { q0 };
            signed_from_u128(mag, n < 0)
        }
        RoundMode::HalfEvenCent => {
            let na = n.unsigned_abs();
            let da = d.unsigned_abs();
            let q0 = na / da;
            let rem = na % da;
            let half = da / 2;
            let mag = if da & 1 == 0 {
                if rem > half {
                    q0.checked_add(1)?
                } else if rem < half {
                    q0
                } else if q0 & 1 == 1 {
                    q0.checked_add(1)?
                } else {
                    q0
                }
            } else if rem > half {
                q0.checked_add(1)?
            } else {
                q0
            };
            signed_from_u128(mag, n < 0)
        }
        RoundMode::DateClampDown | RoundMode::DateClampUp | RoundMode::DateStrictAbort => None,
    }
}

#[inline(always)]
fn signed_from_u128(mag: u128, neg: bool) -> Option<i128> {
    if neg {
        if mag == (1_u128 << 127) {
            Some(i128::MIN)
        } else {
            let pos = i128::try_from(mag).ok()?;
            pos.checked_neg()
        }
    } else {
        i128::try_from(mag).ok()
    }
}

impl<const DENOM: u32> ScaledInt<DENOM> {
    #[inline(always)]
    pub const fn new(raw: i128) -> Self {
        Self { raw }
    }

    #[inline(always)]
    pub fn checked_add(self, rhs: Self) -> Option<Self> {
        Some(Self {
            raw: self.raw.checked_add(rhs.raw)?,
        })
    }

    #[inline(always)]
    pub fn checked_sub(self, rhs: Self) -> Option<Self> {
        Some(Self {
            raw: self.raw.checked_sub(rhs.raw)?,
        })
    }

    #[inline(always)]
    pub fn checked_mul_i128(self, k: i128) -> Option<Self> {
        Some(Self {
            raw: self.raw.checked_mul(k)?,
        })
    }

    #[inline(always)]
    pub fn div_round(self, divisor: i128, mode: RoundMode) -> Option<Self> {
        Some(Self {
            raw: div_round_i128(self.raw, divisor, mode)?,
        })
    }

    #[inline(always)]
    pub fn rescale<const D2: u32>(self, mode: RoundMode) -> Option<ScaledInt<D2>> {
        if DENOM == 0 || D2 == 0 {
            return None;
        }
        let prod = self.raw.checked_mul(D2 as i128)?;
        let q = div_round_i128(prod, DENOM as i128, mode)?;
        Some(ScaledInt { raw: q })
    }
}

#[inline(always)]
pub fn eur_cent_to_dm_pfennig(eur: ScaledInt<100>, mode: RoundMode) -> Option<ScaledInt<100>> {
    let prod = eur.raw.checked_mul(SCALE_DM_EUR_EC974_98)?;
    let q = div_round_i128(prod, 100_000, mode)?;
    Some(ScaledInt { raw: q })
}

#[inline(always)]
pub fn dm_pfennig_to_eur_cent(dm: ScaledInt<100>, mode: RoundMode) -> Option<ScaledInt<100>> {
    let prod = dm.raw.checked_mul(100_000)?;
    let q = div_round_i128(prod, SCALE_DM_EUR_EC974_98, mode)?;
    Some(ScaledInt { raw: q })
}

// ============================================================================
// Pure Gregorian Date & Catala 3-Mode Calendar Semantics + SGB IV § 23 Abs. 1
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct YmdDate {
    pub year: u32,
    pub month: u8,
    pub day: u8,
}

#[inline(always)]
pub const fn is_leap_year(y: u32) -> bool {
    (y % 4 == 0) && ((y % 100 != 0) || (y % 400 == 0))
}

#[inline(always)]
pub const fn days_in_month(y: u32, m: u8) -> u8 {
    match m {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 => {
            if is_leap_year(y) {
                29
            } else {
                28
            }
        }
        _ => 0,
    }
}

#[inline(always)]
pub const fn is_valid_ymd(d: YmdDate) -> bool {
    d.month >= 1 && d.month <= 12 && d.day >= 1 && d.day <= days_in_month(d.year, d.month)
}

#[inline(always)]
pub const fn ymd_to_epoch_days(d: YmdDate) -> i64 {
    let y = (d.year as i64) - if d.month <= 2 { 1 } else { 0 };
    let era = (if y >= 0 { y } else { y - 399 }).div_euclid(400);
    let yoe = y - era * 400;
    let m_adj = (d.month as i64) + if d.month > 2 { -3 } else { 9 };
    let doy = (153 * m_adj + 2).div_euclid(5) + (d.day as i64) - 1;
    let doe = yoe * 365 + yoe.div_euclid(4) - yoe.div_euclid(100) + doy;
    era * 146_097 + doe - 719_468
}

/// 0 = Monday .. 6 = Sunday.
#[inline(always)]
pub const fn day_of_week(d: YmdDate) -> u8 {
    (ymd_to_epoch_days(d) + 3).rem_euclid(7) as u8
}

#[inline(always)]
pub fn add_months_3mode(d: YmdDate, months: i64, mode: RoundMode) -> Option<YmdDate> {
    if !is_valid_ymd(d) {
        return None;
    }
    let total_months = (d.year as i128) * 12 + ((d.month - 1) as i128) + (months as i128);
    if total_months < 0 {
        return None;
    }
    let target_y_i = total_months.div_euclid(12);
    let target_y = u32::try_from(target_y_i).ok()?;
    let target_m = (total_months.rem_euclid(12) as u8) + 1;
    let max_d = days_in_month(target_y, target_m);
    if d.day <= max_d {
        return Some(YmdDate {
            year: target_y,
            month: target_m,
            day: d.day,
        });
    }
    match mode {
        RoundMode::DateClampDown => Some(YmdDate {
            year: target_y,
            month: target_m,
            day: max_d,
        }),
        RoundMode::DateClampUp => {
            if target_m == 12 {
                Some(YmdDate {
                    year: target_y.checked_add(1)?,
                    month: 1,
                    day: 1,
                })
            } else {
                Some(YmdDate {
                    year: target_y,
                    month: target_m + 1,
                    day: 1,
                })
            }
        }
        RoundMode::DateStrictAbort => None,
        _ => None,
    }
}

#[inline(always)]
pub fn detect_date_non_associativity(d: YmdDate, m1: i64, m2: i64, mode: RoundMode) -> bool {
    let seq = add_months_3mode(d, m1, mode).and_then(|d1| add_months_3mode(d1, m2, mode));
    let combined = match m1.checked_add(m2) {
        Some(total) => add_months_3mode(d, total, mode),
        None => return true,
    };
    seq != combined
}

#[inline(always)]
pub const fn is_bank_holiday_bit(day: u8, holiday_mask: u32) -> bool {
    if day == 0 || day > 31 {
        false
    } else {
        ((holiday_mask >> (day - 1)) & 1) == 1
    }
}

#[inline(always)]
pub const fn is_bank_working_day(year: u32, month: u8, day: u8, holiday_mask: u32) -> bool {
    let ymd = YmdDate { year, month, day };
    is_valid_ymd(ymd) && (day_of_week(ymd) < 5) && !is_bank_holiday_bit(day, holiday_mask)
}

/// SGB IV § 23 Abs. 1 S. 2: drittletzter Bankarbeitstag of month.
#[inline(always)]
pub fn sgb4_sec23_due_day(year: u32, month: u8, holiday_mask: u32) -> Option<YmdDate> {
    let max_d = days_in_month(year, month);
    if max_d == 0 {
        return None;
    }
    let mut d = max_d;
    let mut count = 0u8;
    while d >= 1 {
        if is_bank_working_day(year, month, d, holiday_mask) {
            count += 1;
            if count == 3 {
                return Some(YmdDate {
                    year,
                    month,
                    day: d,
                });
            }
        }
        d -= 1;
    }
    None
}

// ============================================================================
// Evidentiary Lattice, Rosenberg Polarity & Theorem 1 (Horty Extreme Completion)
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(u8)]
pub enum EvidentiaryFact {
    ProvenTrue = 0,
    ProvenFalse = 1,
    NonLiquet = 2,
}

impl EvidentiaryFact {
    #[inline(always)]
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            0 => Some(Self::ProvenTrue),
            1 => Some(Self::ProvenFalse),
            2 => Some(Self::NonLiquet),
            _ => None,
        }
    }
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(u8)]
pub enum FactorPolarity {
    ProClaimant = 0,
    ProDefense = 1,
}

impl FactorPolarity {
    #[inline(always)]
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            0 => Some(Self::ProClaimant),
            1 => Some(Self::ProDefense),
            _ => None,
        }
    }
}

#[inline(always)]
pub const fn rosenberg_resolve(fact: EvidentiaryFact, pol: FactorPolarity) -> bool {
    match (fact, pol) {
        (EvidentiaryFact::ProvenTrue, _) => true,
        (EvidentiaryFact::ProvenFalse, _) => false,
        (EvidentiaryFact::NonLiquet, FactorPolarity::ProClaimant) => false,
        (EvidentiaryFact::NonLiquet, FactorPolarity::ProDefense) => true,
    }
}

#[inline(always)]
pub const fn min_completion_val(fact: EvidentiaryFact, pol: FactorPolarity) -> bool {
    match (fact, pol) {
        (EvidentiaryFact::ProvenTrue, _) => true,
        (EvidentiaryFact::ProvenFalse, _) => false,
        (EvidentiaryFact::NonLiquet, FactorPolarity::ProClaimant) => false,
        (EvidentiaryFact::NonLiquet, FactorPolarity::ProDefense) => true,
    }
}

#[inline(always)]
pub const fn max_completion_val(fact: EvidentiaryFact, pol: FactorPolarity) -> bool {
    match (fact, pol) {
        (EvidentiaryFact::ProvenTrue, _) => true,
        (EvidentiaryFact::ProvenFalse, _) => false,
        (EvidentiaryFact::NonLiquet, FactorPolarity::ProClaimant) => true,
        (EvidentiaryFact::NonLiquet, FactorPolarity::ProDefense) => false,
    }
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(u8)]
pub enum HortyVerdict {
    AFortioriClaimantWins = 0,
    AFortioriDefenseWins = 1,
    ContestedPenumbra = 2,
}

#[inline(always)]
pub fn horty_extreme_decide<F>(
    eval_rule: F,
    facts: &[EvidentiaryFact],
    pols: &[FactorPolarity],
) -> Option<HortyVerdict>
where
    F: Fn(&[bool]) -> bool,
{
    if facts.len() != pols.len() || facts.len() > 64 {
        return None;
    }
    let mut min_buf = [false; 64];
    let mut max_buf = [false; 64];
    let n = facts.len();
    let mut i = 0;
    while i < n {
        min_buf[i] = min_completion_val(facts[i], pols[i]);
        max_buf[i] = max_completion_val(facts[i], pols[i]);
        i += 1;
    }
    let lo = eval_rule(&min_buf[..n]);
    let hi = eval_rule(&max_buf[..n]);
    Some(match (lo, hi) {
        (true, true) => HortyVerdict::AFortioriClaimantWins,
        (false, false) => HortyVerdict::AFortioriDefenseWins,
        _ => HortyVerdict::ContestedPenumbra,
    })
}

/// Evaluates monotone threshold rule for Horty tests & fuzzing:
/// score = sum(1 if b_i == true && ProClaimant; else 0) + sum(1 if b_i == false && ProDefense; else 0) >= threshold.
#[inline(always)]
pub fn eval_monotone_polar_threshold(
    bits: &[bool],
    pols: &[FactorPolarity],
    threshold: i32,
) -> bool {
    if bits.len() != pols.len() {
        return false;
    }
    let mut score = 0i32;
    let mut i = 0;
    while i < bits.len() {
        let fav = match pols[i] {
            FactorPolarity::ProClaimant => bits[i],
            FactorPolarity::ProDefense => !bits[i],
        };
        if fav {
            score += 1;
        }
        i += 1;
    }
    score >= threshold
}

#[inline(always)]
pub fn verify_inverse_precedent_cone(
    weights: &[i128],
    deltas_flat: &[i128],
    num_cases: usize,
    eps: i128,
) -> bool {
    let dim = weights.len();
    if eps <= 0 || dim == 0 || deltas_flat.len() != num_cases.saturating_mul(dim) {
        return false;
    }
    let mut j = 0;
    while j < dim {
        if weights[j] <= 0 {
            return false;
        }
        j += 1;
    }
    let mut r = 0;
    while r < num_cases {
        let mut dot = 0i128;
        let base = r * dim;
        let mut col = 0;
        while col < dim {
            let term = match weights[col].checked_mul(deltas_flat[base + col]) {
                Some(v) => v,
                None => return false,
            };
            dot = match dot.checked_add(term) {
                Some(v) => v,
                None => return false,
            };
            col += 1;
        }
        if dot < eps {
            return false;
        }
        r += 1;
    }
    true
}

// ============================================================================
// Four-Valued Institutional Validity, CTD Chains & Cross-Statute Morphisms
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub enum InstitutionalValidity {
    Valid,
    RechtswidrigWirksam {
        contest_days: u64,
        sgb_x44_retro_years: u8,
        vertrauensschutz_45: bool,
    },
    SchwebendUnwirksam {
        ratifiable_ex_tunc: bool,
    },
    Nichtig,
}

impl InstitutionalValidity {
    #[inline(always)]
    pub const fn is_currently_binding(self) -> bool {
        match self {
            Self::Valid | Self::RechtswidrigWirksam { .. } => true,
            Self::SchwebendUnwirksam { .. } | Self::Nichtig => false,
        }
    }

    #[inline(always)]
    pub const fn ratify(self, ratified: bool) -> Self {
        match (self, ratified) {
            (
                Self::SchwebendUnwirksam {
                    ratifiable_ex_tunc: true,
                },
                true,
            ) => Self::Valid,
            (other, _) => other,
        }
    }
}

/// Evaluates arbitrary-length Governatori Contrary-to-Duty (⊗) chain in O(N).
#[inline(always)]
pub fn eval_reparational_steps(zero: i128, duties_satisfied: &[bool], terminal_sanction: i128) -> i128 {
    let mut i = 0;
    while i < duties_satisfied.len() {
        if duties_satisfied[i] {
            return zero;
        }
        i += 1;
    }
    terminal_sanction
}

#[inline(always)]
pub const fn eval_reparational_ctd_3step(
    zero: i128,
    primary_ok: bool,
    secondary_ok: bool,
    tertiary_ok: bool,
    terminal_sanction: i128,
) -> i128 {
    if primary_ok || secondary_ok || tertiary_ok {
        zero
    } else {
        terminal_sanction
    }
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct NormMorphismMeta<'a> {
    pub src_statute_id: &'a str,
    pub dst_statute_id: &'a str,
    pub temporal_window: &'a str,
    pub unit_aggregation: &'a str,
    pub round_adapter: RoundMode,
}

// ============================================================================
// Tri-Temporal Constitutional Status, Rückwirkung & Art. 103(2) GG / § 2(3) StGB
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub enum ConstitutionalStatus {
    ValidAndApplicable,
    UnconstitutionalExTuncNull,
    UnconstitutionalButTemporarilyApplicable { until_date: u64 },
    EchteRueckwirkungSuspect { promulgated_at: u64 },
}

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct TriTemporalCoord {
    pub t_fact: u64,
    pub t_bgbl: u64,
    pub t_eval: u64,
    pub t_organ_exit: u64,
}

impl TriTemporalCoord {
    #[inline(always)]
    pub const fn is_organ_active_at_fact(self) -> bool {
        self.t_fact <= self.t_organ_exit
    }

    #[inline(always)]
    pub const fn is_echte_rueckwirkung(self, retro_target_from: u64) -> bool {
        self.t_fact < self.t_bgbl && retro_target_from <= self.t_fact
    }
}

#[inline(always)]
pub const fn lex_mitior_effective_sanction(
    sanction_at_fact: i128,
    sanction_at_interim: i128,
    sanction_at_eval: i128,
) -> i128 {
    let m1 = if sanction_at_fact <= sanction_at_interim {
        sanction_at_fact
    } else {
        sanction_at_interim
    };
    if m1 <= sanction_at_eval {
        m1
    } else {
        sanction_at_eval
    }
}

// ============================================================================
// Theorem 2: Piecewise-Farkas Certificate Verifier
// ============================================================================

#[inline(always)]
pub fn verify_farkas_cert_flat(
    rows: usize,
    cols: usize,
    a_flat: &[i128],
    b: &[i128],
    c: &[i128],
    lam: &[i128],
    k_scale: i128,
    tau: i128,
) -> bool {
    if k_scale <= 0
        || b.len() != rows
        || lam.len() != rows
        || c.len() != cols
        || a_flat.len() != rows.saturating_mul(cols)
    {
        return false;
    }
    let mut r = 0;
    while r < rows {
        if lam[r] < 0 {
            return false;
        }
        r += 1;
    }
    let mut col = 0;
    while col < cols {
        let mut lhs = 0i128;
        let mut row = 0;
        while row < rows {
            let term = match lam[row].checked_mul(a_flat[row * cols + col]) {
                Some(v) => v,
                None => return false,
            };
            lhs = match lhs.checked_add(term) {
                Some(v) => v,
                None => return false,
            };
            row += 1;
        }
        let rhs = match k_scale.checked_mul(c[col]) {
            Some(v) => v,
            None => return false,
        };
        if lhs != rhs {
            return false;
        }
        col += 1;
    }
    let mut lam_dot_b = 0i128;
    let mut i = 0;
    while i < rows {
        let term = match lam[i].checked_mul(b[i]) {
            Some(v) => v,
            None => return false,
        };
        lam_dot_b = match lam_dot_b.checked_add(term) {
            Some(v) => v,
            None => return false,
        };
        i += 1;
    }
    let k_tau = match k_scale.checked_mul(tau) {
        Some(v) => v,
        None => return false,
    };
    lam_dot_b <= k_tau
}

// ============================================================================
// Theorem 3: Lexicographic Dominance Ordering
// ============================================================================

#[derive(Copy, Clone, Debug, Eq, PartialEq)]
pub struct LexLoss {
    pub crim: i128,
    pub pers: i128,
    pub neg_net_value: i128,
    pub proc: i128,
}

#[inline(always)]
pub const fn lex_dominates(a: LexLoss, b: LexLoss) -> bool {
    if a.crim < b.crim {
        true
    } else if a.crim != b.crim {
        false
    } else if a.pers < b.pers {
        true
    } else if a.pers != b.pers {
        false
    } else if a.neg_net_value < b.neg_net_value {
        true
    } else if a.neg_net_value != b.neg_net_value {
        false
    } else {
        a.proc < b.proc
    }
}

// ============================================================================
// RV32IM Hardware Invariants: 64-Byte SHA-256 Block & < 64 KB Static Arena
// ============================================================================

/// Four-feed accounting reconciliation leaf aligned to a single 64-byte SHA-256 block:
/// (1) bank `EBICS camt.053`, (2) `EN 16931` E-Rechnung, (3) `SV-Meldeportal`, (4) `DATEV/SAP GoBD`.
#[derive(Copy, Clone, Debug, Eq, PartialEq)]
#[repr(C, align(64))]
pub struct AccountingFeedBlock {
    pub camt053_cash_cents: i128,
    pub erechnung_due_cents: i128,
    pub sv_notice_cents: i128,
    pub gobd_ledger_cents: i128,
}

const _: () = assert!(
    core::mem::size_of::<AccountingFeedBlock>() == 64
        && core::mem::align_of::<AccountingFeedBlock>() == 64
);

impl AccountingFeedBlock {
    pub const ZERO: Self = Self {
        camt053_cash_cents: 0,
        erechnung_due_cents: 0,
        sv_notice_cents: 0,
        gobd_ledger_cents: 0,
    };
}

/// Zero-heap static compliance arena pre-faulting < 64 KB contiguous `.bss`.
#[repr(C, align(64))]
pub struct StaticComplianceArena {
    pub blocks: [AccountingFeedBlock; 512],
    pub active_len: u32,
    pub _reserved: u32,
    pub verdict_bits: [u64; 7],
}

const _: () = assert!(core::mem::size_of::<StaticComplianceArena>() < 65_536);

impl StaticComplianceArena {
    pub const fn new() -> Self {
        Self {
            blocks: [AccountingFeedBlock::ZERO; 512],
            active_len: 0,
            _reserved: 0,
            verdict_bits: [0; 7],
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::norm_ir_generated::*;

    #[test]
    fn test_scaled_int_ec974_98_and_overflow() {
        let max_v = ScaledInt::<100>::new(i128::MAX);
        assert_eq!(max_v.checked_add(ScaledInt::new(1)), None);
        assert_eq!(ScaledInt::<100>::new(i128::MIN).checked_sub(ScaledInt::new(1)), None);

        let dm = eur_cent_to_dm_pfennig(ScaledInt::<100>::new(100_00), RoundMode::HalfUpCent).unwrap();
        assert_eq!(dm.raw, 195_58);

        let back = dm_pfennig_to_eur_cent(ScaledInt::<100>::new(195_58), RoundMode::HalfUpCent).unwrap();
        assert_eq!(back.raw, 100_00);

        let floor100 = ScaledInt::<1>::new(12_399).div_round(1, RoundMode::Floor100Euro).unwrap();
        assert_eq!(floor100.raw, 12_300);

        let half_even = ScaledInt::<1>::new(5).div_round(2, RoundMode::HalfEvenCent).unwrap();
        assert_eq!(half_even.raw, 2);
        let half_even_odd = ScaledInt::<1>::new(7).div_round(2, RoundMode::HalfEvenCent).unwrap();
        assert_eq!(half_even_odd.raw, 4);
    }

    #[test]
    fn test_catala_3mode_date_non_associativity_and_sgb4() {
        let jan31 = YmdDate {
            year: 2026,
            month: 1,
            day: 31,
        };
        assert!(detect_date_non_associativity(jan31, 1, 1, RoundMode::DateClampDown));
        assert_eq!(add_months_3mode(jan31, 1, RoundMode::DateStrictAbort), None);
        assert_eq!(
            add_months_3mode(jan31, 1, RoundMode::DateClampUp),
            Some(YmdDate {
                year: 2026,
                month: 3,
                day: 1
            })
        );
        assert_eq!(
            sgb4_sec23_due_day(2026, 5, 0),
            Some(YmdDate {
                year: 2026,
                month: 5,
                day: 27
            })
        );
    }

    #[test]
    fn test_horty_cone_validity_ctd_tritemporal_farkas_lex_and_codegen() {
        let facts = [
            EvidentiaryFact::ProvenTrue,
            EvidentiaryFact::NonLiquet,
            EvidentiaryFact::ProvenFalse,
        ];
        let pols = [
            FactorPolarity::ProClaimant,
            FactorPolarity::ProDefense,
            FactorPolarity::ProDefense,
        ];
        let ver_claimant =
            horty_extreme_decide(|b| eval_monotone_polar_threshold(b, &pols, 2), &facts, &pols)
                .unwrap();
        assert_eq!(ver_claimant, HortyVerdict::AFortioriClaimantWins);
        let ver_penumbra =
            horty_extreme_decide(|b| eval_monotone_polar_threshold(b, &pols, 3), &facts, &pols)
                .unwrap();
        assert_eq!(ver_penumbra, HortyVerdict::ContestedPenumbra);
        let def_facts = [
            EvidentiaryFact::ProvenFalse,
            EvidentiaryFact::NonLiquet,
            EvidentiaryFact::ProvenTrue,
        ];
        let ver_defense =
            horty_extreme_decide(|b| eval_monotone_polar_threshold(b, &pols, 2), &def_facts, &pols)
                .unwrap();
        assert_eq!(ver_defense, HortyVerdict::AFortioriDefenseWins);

        let weights = [3i128, 5];
        let deltas = [1i128, 1, 2, -1];
        assert!(verify_inverse_precedent_cone(&weights, &deltas, 2, 1));
        assert!(!verify_inverse_precedent_cone(&[0, 5], &deltas, 2, 1));

        let schw = InstitutionalValidity::SchwebendUnwirksam {
            ratifiable_ex_tunc: true,
        };
        assert!(!schw.is_currently_binding());
        assert!(schw.ratify(true).is_currently_binding());

        let rw = InstitutionalValidity::RechtswidrigWirksam {
            contest_days: 30,
            sgb_x44_retro_years: 4,
            vertrauensschutz_45: true,
        };
        assert!(rw.is_currently_binding());

        let coord = TriTemporalCoord {
            t_fact: 20_261_025,
            t_bgbl: 20_261_125,
            t_eval: 20_261_201,
            t_organ_exit: 20_261_031,
        };
        assert!(coord.is_organ_active_at_fact());
        assert!(coord.is_echte_rueckwirkung(20_261_021));
        assert_eq!(lex_mitior_effective_sanction(500, 0, 500), 0);

        let z_loss = LexLoss {
            crim: 0,
            pers: 500_000,
            neg_net_value: -100,
            proc: 9,
        };
        let p_loss = LexLoss {
            crim: 1,
            pers: 0,
            neg_net_value: -999_999,
            proc: 0,
        };
        assert!(lex_dominates(z_loss, p_loss));

        assert_eq!(gen_eval_tabstg_sample_tax_milli_cent(20, 900_000), TABSTG_SAMPLE_EXPECTED_TAX_MC);
        assert_eq!(gen_eval_sgb4_sample_due_day(), Some(YmdDate { year: 2026, month: 5, day: 27 }));
        assert_eq!(gen_eval_stgb_266a_ctd(false, true, false), 0);
        assert_eq!(gen_eval_stgb_266a_ctd(false, false, false), STGB_266A_BASE_SANCTION);
        assert!(gen_verify_inso_farkas_cert());
        assert!(gen_verify_inso_non_vacuity());
    }
}
