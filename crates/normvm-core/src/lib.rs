// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

#![no_std]
#![deny(clippy::float_arithmetic)]
extern crate alloc;

pub mod domain;
pub mod deadlines_bgb;
pub mod tax_transfer;
pub mod erbstg_2026;
pub mod cliffmap_2026;
pub mod corp_ebilanz_2026;
pub mod xjustiz_ebnf;
pub mod waterfall_de;
pub mod deontic;
pub mod horty;
pub mod cluster1_inso;
pub mod cluster2_deal;
pub mod cluster3_eu_reg;
pub mod norm_ir;
pub mod norm_ir_generated;
pub mod starug_cramdown;
pub mod inso_doctrine_2026;
pub mod cluster4_capital;
pub mod cluster5_proc;
pub mod sgb2_reform_2026;
pub mod provenance;
pub mod statutes;
pub mod tatbestand;

pub use domain::DomainError;

pub const COST_ENTKOPPLUNG_PREVENTIVE_CENTS: i64 = 50_000;
pub const COST_NOTGF_29BGB_CENTS: i64 = 250_000;
pub const MAX_CURE_DEPTH: usize = 6;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct EinheitsKGState {
    pub gf_count: i64,
    pub gf_cooperative: bool,
    pub gf_exempt_181_gmbh: bool,
    pub gmbh_exempt_181_kg: bool,
    pub kg_kommanditist_vollmacht: bool,
    pub notgf_active: bool,
    pub contract_executed: bool,
    pub pending_deal_cents: i64,
    pub total_cost_cents: i64,
}

impl EinheitsKGState {
    #[inline]
    pub const fn is_cured(&self) -> bool {
        self.contract_executed && self.gf_count >= 1 && self.gf_cooperative
    }

    pub const fn healthy_default() -> Self {
        Self {
            gf_count: 1,
            gf_cooperative: true,
            gf_exempt_181_gmbh: false,
            gmbh_exempt_181_kg: false,
            kg_kommanditist_vollmacht: false,
            notgf_active: false,
            contract_executed: false,
            pending_deal_cents: 500_000_000,
            total_cost_cents: 0,
        }
    }

    pub const fn fuehrungslos_deadlock() -> Self {
        Self {
            gf_count: 0,
            gf_cooperative: false,
            gf_exempt_181_gmbh: false,
            gmbh_exempt_181_kg: false,
            kg_kommanditist_vollmacht: false,
            notgf_active: false,
            contract_executed: false,
            pending_deal_cents: 500_000_000,
            total_cost_cents: 0,
        }
    }

    pub const fn single_level_181() -> Self {
        Self {
            gf_count: 1,
            gf_cooperative: true,
            gf_exempt_181_gmbh: true,
            gmbh_exempt_181_kg: false,
            kg_kommanditist_vollmacht: false,
            notgf_active: false,
            contract_executed: false,
            pending_deal_cents: 500_000_000,
            total_cost_cents: 0,
        }
    }

    pub const fn hostile_gf() -> Self {
        Self {
            gf_count: 1,
            gf_cooperative: false,
            gf_exempt_181_gmbh: false,
            gmbh_exempt_181_kg: false,
            kg_kommanditist_vollmacht: false,
            notgf_active: false,
            contract_executed: false,
            pending_deal_cents: 500_000_000,
            total_cost_cents: 0,
        }
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum Action {
    AttemptKommanditistOrganicVote = 0,
    AttemptPassiveRep35Abs1S2ActiveVote = 1,
    AttemptSelfExemption181 = 2,
    ExecuteKGGmbHContract = 3,
    DismissHostileGF = 4,
    AppointGFViaVollmacht = 5,
    InstallEntkopplungsklausel = 6,
    PetitionNotgeschaeftsfuehrer29BGB = 7,
    ResignSoleGF = 8,
}

impl Action {
    pub const ALL: [Action; 9] = [
        Action::AttemptKommanditistOrganicVote,
        Action::AttemptPassiveRep35Abs1S2ActiveVote,
        Action::AttemptSelfExemption181,
        Action::ExecuteKGGmbHContract,
        Action::DismissHostileGF,
        Action::AppointGFViaVollmacht,
        Action::InstallEntkopplungsklausel,
        Action::PetitionNotgeschaeftsfuehrer29BGB,
        Action::ResignSoleGF,
    ];

    #[inline]
    pub const fn from_id(id: u8) -> Option<Self> {
        match id {
            0 => Some(Action::AttemptKommanditistOrganicVote),
            1 => Some(Action::AttemptPassiveRep35Abs1S2ActiveVote),
            2 => Some(Action::AttemptSelfExemption181),
            3 => Some(Action::ExecuteKGGmbHContract),
            4 => Some(Action::DismissHostileGF),
            5 => Some(Action::AppointGFViaVollmacht),
            6 => Some(Action::InstallEntkopplungsklausel),
            7 => Some(Action::PetitionNotgeschaeftsfuehrer29BGB),
            8 => Some(Action::ResignSoleGF),
            _ => None,
        }
    }

    #[inline]
    pub const fn id(self) -> u8 {
        self as u8
    }

    #[inline]
    pub const fn name(self) -> &'static str {
        match self {
            Action::AttemptKommanditistOrganicVote => "AttemptKommanditistOrganicVote",
            Action::AttemptPassiveRep35Abs1S2ActiveVote => "AttemptPassiveRep35Abs1S2ActiveVote",
            Action::AttemptSelfExemption181 => "AttemptSelfExemption181",
            Action::ExecuteKGGmbHContract => "ExecuteKGGmbHContract",
            Action::DismissHostileGF => "DismissHostileGF",
            Action::AppointGFViaVollmacht => "AppointGFViaVollmacht",
            Action::InstallEntkopplungsklausel => "InstallEntkopplungsklausel",
            Action::PetitionNotgeschaeftsfuehrer29BGB => "PetitionNotgeschaeftsfuehrer29BGB",
            Action::ResignSoleGF => "ResignSoleGF",
        }
    }

    #[inline]
    pub const fn citation(self) -> &'static str {
        match self {
            Action::AttemptKommanditistOrganicVote => "§ 170 HGB",
            Action::AttemptPassiveRep35Abs1S2ActiveVote => "§ 35 Abs. 1 S. 2 GmbHG",
            Action::AttemptSelfExemption181 => "§ 181 Alt. 1 BGB (BGH II ZB 10/11)",
            Action::ExecuteKGGmbHContract => "§§ 161 Abs. 2, 124 HGB n.F.; § 181 Alt. 2 BGB",
            Action::DismissHostileGF => "§ 46 Nr. 5 GmbHG; BGHZ 173, 1",
            Action::AppointGFViaVollmacht => "§ 46 Nr. 5 GmbHG; § 167 BGB; BGHZ 173, 1",
            Action::InstallEntkopplungsklausel => "§§ 164, 167 BGB; BGHZ 173, 1; § 181 BGB",
            Action::PetitionNotgeschaeftsfuehrer29BGB => "§ 29 BGB analog",
            Action::ResignSoleGF => "§ 38 GmbHG (Amtsniederlegung zur Unzeit / Führungslosigkeit)",
        }
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum LegalError {
    Illegal170HGB = 0,
    Illegal35Abs1S2PassivOnly = 1,
    Illegal181SelfExemption = 2,
    DeadlockFuehrungslos = 3,
    DeadlockHostileGF = 4,
    Blocked181Mehrvertretung = 5,
    NoValidVollmacht = 6,
    NoUrgencyFor29BGB = 7,
}

impl LegalError {
    #[inline]
    pub const fn from_id(id: u8) -> Option<Self> {
        match id {
            0 => Some(LegalError::Illegal170HGB),
            1 => Some(LegalError::Illegal35Abs1S2PassivOnly),
            2 => Some(LegalError::Illegal181SelfExemption),
            3 => Some(LegalError::DeadlockFuehrungslos),
            4 => Some(LegalError::DeadlockHostileGF),
            5 => Some(LegalError::Blocked181Mehrvertretung),
            6 => Some(LegalError::NoValidVollmacht),
            7 => Some(LegalError::NoUrgencyFor29BGB),
            _ => None,
        }
    }

    #[inline]
    pub const fn id(self) -> u8 {
        self as u8
    }

    #[inline]
    pub const fn name(self) -> &'static str {
        match self {
            LegalError::Illegal170HGB => "Illegal170HGB",
            LegalError::Illegal35Abs1S2PassivOnly => "Illegal35Abs1S2PassivOnly",
            LegalError::Illegal181SelfExemption => "Illegal181SelfExemption",
            LegalError::DeadlockFuehrungslos => "DeadlockFuehrungslos",
            LegalError::DeadlockHostileGF => "DeadlockHostileGF",
            LegalError::Blocked181Mehrvertretung => "Blocked181Mehrvertretung",
            LegalError::NoValidVollmacht => "NoValidVollmacht",
            LegalError::NoUrgencyFor29BGB => "NoUrgencyFor29BGB",
        }
    }

    #[inline]
    pub const fn citation(self) -> &'static str {
        match self {
            LegalError::Illegal170HGB => "§ 170 HGB",
            LegalError::Illegal35Abs1S2PassivOnly => "§ 35 Abs. 1 S. 2 GmbHG",
            LegalError::Illegal181SelfExemption => "§ 181 Alt. 1 BGB (BGH II ZB 10/11)",
            LegalError::DeadlockFuehrungslos => "§ 35 Abs. 1 S. 2 GmbHG; §§ 161 Abs. 2, 124 HGB n.F.",
            LegalError::DeadlockHostileGF => "§ 46 Nr. 5 GmbHG; §§ 161 Abs. 2, 124 HGB n.F.",
            LegalError::Blocked181Mehrvertretung => "§ 181 Alt. 2 BGB",
            LegalError::NoValidVollmacht => "§ 167 BGB; BGHZ 173, 1",
            LegalError::NoUrgencyFor29BGB => "§ 29 BGB analog (Subsidiarität)",
        }
    }
}

#[inline]
pub const fn step(s: EinheitsKGState, a: Action) -> Result<EinheitsKGState, LegalError> {
    match a {
        Action::AttemptKommanditistOrganicVote => Err(LegalError::Illegal170HGB),
        Action::AttemptPassiveRep35Abs1S2ActiveVote => Err(LegalError::Illegal35Abs1S2PassivOnly),
        Action::AttemptSelfExemption181 => {
            if s.gf_count <= 0 && !s.notgf_active {
                Err(LegalError::DeadlockFuehrungslos)
            } else if !s.gf_exempt_181_gmbh {
                Err(LegalError::Illegal181SelfExemption)
            } else if !s.gf_cooperative && !s.notgf_active {
                Err(LegalError::DeadlockHostileGF)
            } else {
                Ok(s)
            }
        }
        Action::ExecuteKGGmbHContract => {
            if s.gf_count <= 0 && !s.notgf_active {
                Err(LegalError::DeadlockFuehrungslos)
            } else if !s.gf_cooperative && !s.notgf_active {
                Err(LegalError::DeadlockHostileGF)
            } else if !(s.gf_exempt_181_gmbh && s.gmbh_exempt_181_kg) {
                Err(LegalError::Blocked181Mehrvertretung)
            } else {
                Ok(EinheitsKGState {
                    contract_executed: true,
                    ..s
                })
            }
        }
        Action::DismissHostileGF => {
            if s.kg_kommanditist_vollmacht || s.notgf_active {
                Ok(EinheitsKGState {
                    gf_count: 1,
                    gf_cooperative: true,
                    notgf_active: false,
                    ..s
                })
            } else if s.gf_count <= 0 {
                Err(LegalError::DeadlockFuehrungslos)
            } else if !s.gf_cooperative {
                Err(LegalError::DeadlockHostileGF)
            } else {
                Ok(EinheitsKGState {
                    gf_count: 1,
                    gf_cooperative: true,
                    ..s
                })
            }
        }
        Action::AppointGFViaVollmacht => {
            if s.kg_kommanditist_vollmacht {
                Ok(EinheitsKGState {
                    gf_count: s.gf_count.saturating_add(1),
                    gf_cooperative: true,
                    ..s
                })
            } else if s.gf_count <= 0 && !s.notgf_active {
                Err(LegalError::DeadlockFuehrungslos)
            } else {
                Err(LegalError::NoValidVollmacht)
            }
        }
        Action::InstallEntkopplungsklausel => {
            if s.gf_count <= 0 && !s.notgf_active {
                Err(LegalError::DeadlockFuehrungslos)
            } else if !s.gf_cooperative && !s.notgf_active {
                Err(LegalError::DeadlockHostileGF)
            } else {
                Ok(EinheitsKGState {
                    kg_kommanditist_vollmacht: true,
                    gf_exempt_181_gmbh: true,
                    gmbh_exempt_181_kg: true,
                    total_cost_cents: s
                        .total_cost_cents
                        .saturating_add(COST_ENTKOPPLUNG_PREVENTIVE_CENTS),
                    ..s
                })
            }
        }
        Action::PetitionNotgeschaeftsfuehrer29BGB => {
            if s.gf_count > 0 && s.gf_cooperative {
                Err(LegalError::NoUrgencyFor29BGB)
            } else if s.notgf_active {
                Ok(s)
            } else {
                Ok(EinheitsKGState {
                    notgf_active: true,
                    total_cost_cents: s.total_cost_cents.saturating_add(COST_NOTGF_29BGB_CENTS),
                    ..s
                })
            }
        }
        Action::ResignSoleGF => Ok(EinheitsKGState {
            gf_count: 0,
            gf_cooperative: false,
            notgf_active: false,
            ..s
        }),
    }
}

#[inline]
pub const fn validate_einheits_kg_state(s: &EinheitsKGState) -> Result<(), DomainError> {
    if let Err(e) = domain::check_range("gf_count", s.gf_count, domain::MIN_GF_COUNT, domain::MAX_GF_COUNT) {
        return Err(e);
    }
    if let Err(e) = domain::check_range(
        "pending_deal_cents",
        s.pending_deal_cents,
        0,
        domain::MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    if let Err(e) = domain::check_range(
        "total_cost_cents",
        s.total_cost_cents,
        0,
        domain::MAX_MONETARY_CENTS,
    ) {
        return Err(e);
    }
    Ok(())
}

/// Validated, overflow-checked transition step for the Einheits-KG state machine.
#[inline]
pub const fn try_step(
    s: EinheitsKGState,
    a: Action,
) -> Result<Result<EinheitsKGState, LegalError>, DomainError> {
    if let Err(e) = validate_einheits_kg_state(&s) {
        return Err(e);
    }
    match a {
        Action::AppointGFViaVollmacht if s.kg_kommanditist_vollmacht => {
            let Some(next_gf) = s.gf_count.checked_add(1) else {
                return Err(DomainError::ArithmeticOverflow {
                    context: "einheits_kg.gf_count",
                });
            };
            if let Err(e) = domain::check_range("gf_count", next_gf, domain::MIN_GF_COUNT, domain::MAX_GF_COUNT) {
                return Err(e);
            }
            Ok(Ok(EinheitsKGState {
                gf_count: next_gf,
                gf_cooperative: true,
                ..s
            }))
        }
        Action::InstallEntkopplungsklausel
            if !(s.gf_count <= 0 && !s.notgf_active) && (s.gf_cooperative || s.notgf_active) =>
        {
            let Some(next_cost) = s.total_cost_cents.checked_add(COST_ENTKOPPLUNG_PREVENTIVE_CENTS) else {
                return Err(DomainError::ArithmeticOverflow {
                    context: "einheits_kg.total_cost_cents",
                });
            };
            if let Err(e) = domain::check_range("total_cost_cents", next_cost, 0, domain::MAX_MONETARY_CENTS) {
                return Err(e);
            }
            Ok(Ok(EinheitsKGState {
                kg_kommanditist_vollmacht: true,
                gf_exempt_181_gmbh: true,
                gmbh_exempt_181_kg: true,
                total_cost_cents: next_cost,
                ..s
            }))
        }
        Action::PetitionNotgeschaeftsfuehrer29BGB
            if !(s.gf_count > 0 && s.gf_cooperative) && !s.notgf_active =>
        {
            let Some(next_cost) = s.total_cost_cents.checked_add(COST_NOTGF_29BGB_CENTS) else {
                return Err(DomainError::ArithmeticOverflow {
                    context: "einheits_kg.total_cost_cents",
                });
            };
            if let Err(e) = domain::check_range("total_cost_cents", next_cost, 0, domain::MAX_MONETARY_CENTS) {
                return Err(e);
            }
            Ok(Ok(EinheitsKGState {
                notgf_active: true,
                total_cost_cents: next_cost,
                ..s
            }))
        }
        _ => Ok(step(s, a)),
    }
}

/// Validated, overflow-checked trace execution for the Einheits-KG state machine.
#[inline]
pub fn try_run_trace(
    mut s: EinheitsKGState,
    actions: &[Action],
) -> Result<Result<EinheitsKGState, LegalError>, DomainError> {
    validate_einheits_kg_state(&s)?;
    for &a in actions {
        match try_step(s, a)? {
            Ok(next) => s = next,
            Err(err) => return Ok(Err(err)),
        }
    }
    Ok(Ok(s))
}

/// Validated wrapper around `find_min_cost_cure` that rejects out-of-domain states.
#[inline]
pub fn try_find_min_cost_cure(
    s: EinheitsKGState,
    max_depth: usize,
) -> Result<Option<([Action; 6], usize, EinheitsKGState)>, DomainError> {
    validate_einheits_kg_state(&s)?;
    Ok(find_min_cost_cure(s, max_depth))
}

#[inline]
pub fn run_trace(mut s: EinheitsKGState, actions: &[Action]) -> Result<EinheitsKGState, LegalError> {
    for &a in actions {
        s = step(s, a)?;
    }
    Ok(s)
}

#[inline]
fn state_key(s: &EinheitsKGState) -> usize {
    ((s.gf_count > 0) as usize)
        | ((s.gf_cooperative as usize) << 1)
        | ((s.gf_exempt_181_gmbh as usize) << 2)
        | ((s.gmbh_exempt_181_kg as usize) << 3)
        | ((s.kg_kommanditist_vollmacht as usize) << 4)
        | ((s.notgf_active as usize) << 5)
        | ((s.contract_executed as usize) << 6)
}

#[inline]
fn is_lex_smaller(a: &[Action; 6], b: &[Action; 6], len: usize) -> bool {
    let mut i = 0;
    while i < len {
        let ai = a[i].id();
        let bi = b[i].id();
        if ai != bi {
            return ai < bi;
        }
        i += 1;
    }
    false
}

#[inline]
fn is_better_cure(
    cand_state: &EinheitsKGState,
    cand_len: usize,
    cand_seq: &[Action; 6],
    best: &Option<([Action; 6], usize, EinheitsKGState)>,
) -> bool {
    match best {
        None => true,
        Some((best_seq, best_len, best_state)) => {
            if cand_state.total_cost_cents != best_state.total_cost_cents {
                cand_state.total_cost_cents < best_state.total_cost_cents
            } else if cand_len != *best_len {
                cand_len < *best_len
            } else {
                is_lex_smaller(cand_seq, best_seq, cand_len)
            }
        }
    }
}

/// Zero-heap bounded iterative deepening DFS cure solver.
///
/// Finds a valid action sequence of length `<= min(max_depth, 6)` ending in
/// `contract_executed == true && gf_count >= 1 && gf_cooperative == true`
/// that minimizes `(final.total_cost_cents, seq_len)`, breaking ties deterministically
/// on lexicographical action IDs.
pub fn find_min_cost_cure(
    s: EinheitsKGState,
    max_depth: usize,
) -> Option<([Action; 6], usize, EinheitsKGState)> {
    const CANDIDATE_ACTIONS: [Action; 6] = [
        Action::ExecuteKGGmbHContract,
        Action::DismissHostileGF,
        Action::AppointGFViaVollmacht,
        Action::InstallEntkopplungsklausel,
        Action::PetitionNotgeschaeftsfuehrer29BGB,
        Action::ResignSoleGF,
    ];

    let limit = if max_depth > MAX_CURE_DEPTH {
        MAX_CURE_DEPTH
    } else {
        max_depth
    };

    if s.is_cured() {
        return Some(([Action::AttemptKommanditistOrganicVote; 6], 0, s));
    }

    let mut best: Option<([Action; 6], usize, EinheitsKGState)> = None;
    let mut seq = [Action::AttemptKommanditistOrganicVote; 6];

    #[allow(clippy::too_many_arguments)]
    fn dfs(
        cur: EinheitsKGState,
        depth: usize,
        depth_limit: usize,
        seq: &mut [Action; 6],
        best: &mut Option<([Action; 6], usize, EinheitsKGState)>,
        min_cost: &mut [[i64; 7]; 128],
    ) {
        if let Some((_, best_len, best_state)) = best {
            if cur.total_cost_cents > best_state.total_cost_cents {
                return;
            }
            if cur.total_cost_cents == best_state.total_cost_cents && depth_limit >= *best_len {
                return;
            }
        }

        if cur.is_cured() {
            if is_better_cure(&cur, depth, seq, best) {
                let mut clean_seq = [Action::AttemptKommanditistOrganicVote; 6];
                let mut i = 0;
                while i < depth {
                    clean_seq[i] = seq[i];
                    i += 1;
                }
                *best = Some((clean_seq, depth, cur));
            }
            return;
        }

        if depth == depth_limit {
            return;
        }

        if cur.gf_count >= 0 {
            let key = state_key(&cur);
            let mut d = 0;
            while d <= depth {
                if min_cost[key][d] <= cur.total_cost_cents {
                    return;
                }
                d += 1;
            }
            min_cost[key][depth] = cur.total_cost_cents;
        }

        for &a in &CANDIDATE_ACTIONS {
            if let Ok(next) = step(cur, a) {
                if next == cur {
                    continue;
                }
                seq[depth] = a;
                dfs(next, depth + 1, depth_limit, seq, best, min_cost);
            }
        }
    }

    let mut depth_limit = 1;
    while depth_limit <= limit {
        if let Some((_, _, best_state)) = best {
            if best_state.total_cost_cents <= s.total_cost_cents {
                break;
            }
        }
        let mut min_cost = [[i64::MAX; 7]; 128];
        dfs(s, 0, depth_limit, &mut seq, &mut best, &mut min_cost);
        depth_limit += 1;
    }

    best
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_action_and_error_metadata() {
        for (idx, &a) in Action::ALL.iter().enumerate() {
            assert_eq!(a.id() as usize, idx);
            assert_eq!(Action::from_id(idx as u8), Some(a));
            assert!(!a.name().is_empty());
            assert!(!a.citation().is_empty());
        }
        assert_eq!(Action::from_id(9), None);

        for id in 0u8..=7 {
            let err = LegalError::from_id(id).expect("valid error id");
            assert_eq!(err.id(), id);
            assert!(!err.name().is_empty());
            assert!(!err.citation().is_empty());
        }
        assert_eq!(LegalError::from_id(8), None);
    }

    #[test]
    fn test_golden_fixtures_gf01_through_gf16() {
        // GF-01: Healthy default: Kommanditist organic vote forbidden under § 170 HGB
        assert_eq!(
            run_trace(
                EinheitsKGState::healthy_default(),
                &[Action::AttemptKommanditistOrganicVote]
            ),
            Err(LegalError::Illegal170HGB)
        );

        // GF-02: Deadlocked: Kommanditist organic vote still forbidden under § 170 HGB
        assert_eq!(
            run_trace(
                EinheitsKGState::fuehrungslos_deadlock(),
                &[Action::AttemptKommanditistOrganicVote]
            ),
            Err(LegalError::Illegal170HGB)
        );

        // GF-03: Deadlocked even with Entkopplungsklausel: organic Kommanditist vote remains void
        assert_eq!(
            run_trace(
                EinheitsKGState {
                    kg_kommanditist_vollmacht: true,
                    ..EinheitsKGState::fuehrungslos_deadlock()
                },
                &[Action::AttemptKommanditistOrganicVote]
            ),
            Err(LegalError::Illegal170HGB)
        );

        // GF-04: Deadlocked: § 35 Abs. 1 S. 2 GmbHG grants Passivvertretung only
        assert_eq!(
            run_trace(
                EinheitsKGState::fuehrungslos_deadlock(),
                &[Action::AttemptPassiveRep35Abs1S2ActiveVote]
            ),
            Err(LegalError::Illegal35Abs1S2PassivOnly)
        );

        // GF-05: Active non-exempt GF cannot grant self-exemption from § 181 BGB
        assert_eq!(
            run_trace(
                EinheitsKGState::healthy_default(),
                &[Action::AttemptSelfExemption181]
            ),
            Err(LegalError::Illegal181SelfExemption)
        );

        // GF-06: Deadlocked: attempting § 181 self-exemption when führungslos hits DeadlockFuehrungslos
        assert_eq!(
            run_trace(
                EinheitsKGState::fuehrungslos_deadlock(),
                &[Action::AttemptSelfExemption181]
            ),
            Err(LegalError::DeadlockFuehrungslos)
        );

        // GF-07: Single-level § 181 exemption (GmbH only) is blocked by Mehrvertretung at KG level
        assert_eq!(
            run_trace(
                EinheitsKGState::single_level_181(),
                &[Action::ExecuteKGGmbHContract]
            ),
            Err(LegalError::Blocked181Mehrvertretung)
        );

        // GF-08: Single-level § 181 exemption (KG only) is blocked by Mehrvertretung at GmbH level
        assert_eq!(
            run_trace(
                EinheitsKGState {
                    gmbh_exempt_181_kg: true,
                    ..EinheitsKGState::healthy_default()
                },
                &[Action::ExecuteKGGmbHContract]
            ),
            Err(LegalError::Blocked181Mehrvertretung)
        );

        // GF-09: Double § 181 exemption (GmbH + KG) permits contract execution at zero extra cost
        let gf09 = run_trace(
            EinheitsKGState {
                gf_exempt_181_gmbh: true,
                gmbh_exempt_181_kg: true,
                ..EinheitsKGState::healthy_default()
            },
            &[Action::ExecuteKGGmbHContract],
        )
        .expect("GF-09 should succeed");
        assert!(gf09.contract_executed);
        assert_eq!(gf09.total_cost_cents, 0);

        // GF-10: Deadlocked: cannot install Entkopplungsklausel after Führungslosigkeit
        assert_eq!(
            run_trace(
                EinheitsKGState::fuehrungslos_deadlock(),
                &[Action::InstallEntkopplungsklausel]
            ),
            Err(LegalError::DeadlockFuehrungslos)
        );

        // GF-11: Deadlocked without Vollmacht: appointing GF via Vollmacht hits DeadlockFuehrungslos
        assert_eq!(
            run_trace(
                EinheitsKGState::fuehrungslos_deadlock(),
                &[Action::AppointGFViaVollmacht]
            ),
            Err(LegalError::DeadlockFuehrungslos)
        );

        // GF-12: Hostile GF refuses to dismiss himself without Entkopplungsklausel or NotGF
        assert_eq!(
            run_trace(
                EinheitsKGState::hostile_gf(),
                &[Action::DismissHostileGF]
            ),
            Err(LegalError::DeadlockHostileGF)
        );

        // GF-13: Healthy cooperative GF present: § 29 BGB analog petition fails for lack of urgency
        assert_eq!(
            run_trace(
                EinheitsKGState::healthy_default(),
                &[Action::PetitionNotgeschaeftsfuehrer29BGB]
            ),
            Err(LegalError::NoUrgencyFor29BGB)
        );

        // GF-14: Ex-post rescue from führungslos deadlock via § 29 BGB NotGF + Entkopplung + AppointGF + Execute
        let gf14 = run_trace(
            EinheitsKGState::fuehrungslos_deadlock(),
            &[
                Action::PetitionNotgeschaeftsfuehrer29BGB,
                Action::InstallEntkopplungsklausel,
                Action::AppointGFViaVollmacht,
                Action::ExecuteKGGmbHContract,
            ],
        )
        .expect("GF-14 should succeed");
        assert_eq!(
            gf14,
            EinheitsKGState {
                gf_count: 1,
                gf_cooperative: true,
                gf_exempt_181_gmbh: true,
                gmbh_exempt_181_kg: true,
                kg_kommanditist_vollmacht: true,
                notgf_active: true,
                contract_executed: true,
                pending_deal_cents: 500_000_000,
                total_cost_cents: 300_000,
            }
        );

        // GF-15: Preventive BGHZ 173, 1 Entkopplungsklausel survives sole GF resignation shock
        let gf15 = run_trace(
            EinheitsKGState::healthy_default(),
            &[
                Action::InstallEntkopplungsklausel,
                Action::ResignSoleGF,
                Action::AppointGFViaVollmacht,
                Action::ExecuteKGGmbHContract,
            ],
        )
        .expect("GF-15 should succeed");
        assert_eq!(
            gf15,
            EinheitsKGState {
                gf_count: 1,
                gf_cooperative: true,
                gf_exempt_181_gmbh: true,
                gmbh_exempt_181_kg: true,
                kg_kommanditist_vollmacht: true,
                notgf_active: false,
                contract_executed: true,
                pending_deal_cents: 500_000_000,
                total_cost_cents: 50_000,
            }
        );

        // GF-16: Hostile GF dismissed and deal executed at €0 extra cost thanks to pre-existing Entkopplung
        let gf16 = run_trace(
            EinheitsKGState {
                gf_count: 1,
                gf_cooperative: false,
                gf_exempt_181_gmbh: true,
                gmbh_exempt_181_kg: true,
                kg_kommanditist_vollmacht: true,
                ..EinheitsKGState::healthy_default()
            },
            &[Action::DismissHostileGF, Action::ExecuteKGGmbHContract],
        )
        .expect("GF-16 should succeed");
        assert_eq!(
            gf16,
            EinheitsKGState {
                gf_count: 1,
                gf_cooperative: true,
                gf_exempt_181_gmbh: true,
                gmbh_exempt_181_kg: true,
                kg_kommanditist_vollmacht: true,
                notgf_active: false,
                contract_executed: true,
                pending_deal_cents: 500_000_000,
                total_cost_cents: 0,
            }
        );
    }

    #[test]
    fn test_cure_finder_presets_and_edge_cases() {
        // Already cured -> depth 0
        let cured = EinheitsKGState {
            gf_exempt_181_gmbh: true,
            gmbh_exempt_181_kg: true,
            contract_executed: true,
            ..EinheitsKGState::healthy_default()
        };
        let (_, len, final_s) = find_min_cost_cure(cured, 6).expect("already cured");
        assert_eq!(len, 0);
        assert_eq!(final_s, cured);

        // Healthy default -> [InstallEntkopplungsklausel, ExecuteKGGmbHContract], cost 50_000
        let (seq, len, final_s) =
            find_min_cost_cure(EinheitsKGState::healthy_default(), 6).expect("healthy cure");
        assert_eq!(len, 2);
        assert_eq!(
            &seq[..len],
            &[
                Action::InstallEntkopplungsklausel,
                Action::ExecuteKGGmbHContract
            ]
        );
        assert!(final_s.is_cured());
        assert_eq!(final_s.total_cost_cents, 50_000);

        // Single level 181 -> [InstallEntkopplungsklausel, ExecuteKGGmbHContract], cost 50_000
        let (seq, len, final_s) =
            find_min_cost_cure(EinheitsKGState::single_level_181(), 6).expect("single 181 cure");
        assert_eq!(len, 2);
        assert_eq!(
            &seq[..len],
            &[
                Action::InstallEntkopplungsklausel,
                Action::ExecuteKGGmbHContract
            ]
        );
        assert_eq!(final_s.total_cost_cents, 50_000);

        // Hostile GF -> [PetitionNotGF (7), DismissHostileGF (4), InstallEntkopplung (6), Execute (3)], cost 300_000
        let (seq, len, final_s) =
            find_min_cost_cure(EinheitsKGState::hostile_gf(), 6).expect("hostile cure");
        assert_eq!(len, 4);
        assert_eq!(
            &seq[..len],
            &[
                Action::PetitionNotgeschaeftsfuehrer29BGB,
                Action::DismissHostileGF,
                Action::InstallEntkopplungsklausel,
                Action::ExecuteKGGmbHContract
            ]
        );
        assert!(final_s.is_cured());
        assert_eq!(final_s.total_cost_cents, 300_000);
        assert_eq!(run_trace(EinheitsKGState::hostile_gf(), &seq[..len]), Ok(final_s));

        // Fuehrungslos deadlock -> [PetitionNotGF (7), DismissHostileGF (4), InstallEntkopplung (6), Execute (3)], cost 300_000
        let (seq, len, final_s) =
            find_min_cost_cure(EinheitsKGState::fuehrungslos_deadlock(), 6).expect("deadlock cure");
        assert_eq!(len, 4);
        assert_eq!(
            &seq[..len],
            &[
                Action::PetitionNotgeschaeftsfuehrer29BGB,
                Action::DismissHostileGF,
                Action::InstallEntkopplungsklausel,
                Action::ExecuteKGGmbHContract
            ]
        );
        assert!(final_s.is_cured());
        assert_eq!(final_s.total_cost_cents, 300_000);
        assert_eq!(
            run_trace(EinheitsKGState::fuehrungslos_deadlock(), &seq[..len]),
            Ok(final_s)
        );

        // Depth too small -> None
        assert_eq!(
            find_min_cost_cure(EinheitsKGState::fuehrungslos_deadlock(), 3),
            None
        );
    }

    fn brute_force_cure(
        s: EinheitsKGState,
        max_depth: usize,
    ) -> Option<([Action; 6], usize, EinheitsKGState)> {
        let mut best: Option<([Action; 6], usize, EinheitsKGState)> = None;
        fn rec(
            cur: EinheitsKGState,
            depth: usize,
            max_depth: usize,
            seq: &mut [Action; 6],
            best: &mut Option<([Action; 6], usize, EinheitsKGState)>,
        ) {
            if cur.is_cured() && is_better_cure(&cur, depth, seq, best) {
                let mut clean_seq = [Action::AttemptKommanditistOrganicVote; 6];
                clean_seq[..depth].copy_from_slice(&seq[..depth]);
                *best = Some((clean_seq, depth, cur));
            }
            if depth == max_depth {
                return;
            }
            for &a in &Action::ALL {
                if let Ok(next) = step(cur, a) {
                    seq[depth] = a;
                    rec(next, depth + 1, max_depth, seq, best);
                }
            }
        }
        let mut seq = [Action::AttemptKommanditistOrganicVote; 6];
        rec(s, 0, max_depth.min(6), &mut seq, &mut best);
        best
    }

    #[test]
    fn test_cure_finder_matches_brute_force_on_all_boolean_states() {
        for mask in 0u8..128 {
            let s = EinheitsKGState {
                gf_count: if mask & 1 != 0 { 1 } else { 0 },
                gf_cooperative: mask & 2 != 0,
                gf_exempt_181_gmbh: mask & 4 != 0,
                gmbh_exempt_181_kg: mask & 8 != 0,
                kg_kommanditist_vollmacht: mask & 16 != 0,
                notgf_active: mask & 32 != 0,
                contract_executed: mask & 64 != 0,
                pending_deal_cents: 500_000_000,
                total_cost_cents: 0,
            };
            let fast = find_min_cost_cure(s, 4);
            let exact = brute_force_cure(s, 4);
            assert_eq!(fast, exact, "mismatch on mask {mask}");
        }
    }
}
