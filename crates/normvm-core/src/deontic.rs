// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::vec::Vec;
use core::fmt;

pub const MAX_CONTESTED_DIM_K: i64 = 8;
pub const MAX_DEONTIC_RULES: usize = 256;
pub const MAX_DEFEATS_PER_RULE: usize = 64;
pub const DEFAULT_AS_OF_YMD: i64 = 20_261_209;
pub const DEFAULT_VALID_FROM_YMD: i64 = 0;
pub const DEFAULT_VALID_TO_YMD: i64 = 99_991_231;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum DeonticInputError {
    TooManyRules {
        count: usize,
        max: usize,
    },
    TooManyDefeats {
        rule_index: usize,
        rule_id: i64,
        count: usize,
        max: usize,
    },
}

impl fmt::Display for DeonticInputError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match *self {
            DeonticInputError::TooManyRules { count, max } => {
                write!(f, "deontic rule count {count} exceeds limit {max}")
            }
            DeonticInputError::TooManyDefeats {
                rule_index,
                rule_id,
                count,
                max,
            } => write!(
                f,
                "defeats count {count} for rule index {rule_index} (rule_id={rule_id}) exceeds limit {max}"
            ),
        }
    }
}

pub fn validate_deontic_input(input: &DeonticQueryInput) -> Result<(), DeonticInputError> {
    if input.rules.len() > MAX_DEONTIC_RULES {
        return Err(DeonticInputError::TooManyRules {
            count: input.rules.len(),
            max: MAX_DEONTIC_RULES,
        });
    }
    for (rule_index, rule) in input.rules.iter().enumerate() {
        if rule.defeats.len() > MAX_DEFEATS_PER_RULE {
            return Err(DeonticInputError::TooManyDefeats {
                rule_index,
                rule_id: rule.rule_id,
                count: rule.defeats.len(),
                max: MAX_DEFEATS_PER_RULE,
            });
        }
    }
    Ok(())
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Modality {
    Fact = 0,
    Obligated = 1,
    Permitted = 2,
    Forbidden = 3,
    Power = 4,
    Liability = 5,
}

impl Modality {
    #[inline]
    pub const fn from_i64(v: i64) -> Self {
        match v {
            1 => Modality::Obligated,
            2 => Modality::Permitted,
            3 => Modality::Forbidden,
            4 => Modality::Power,
            5 => Modality::Liability,
            _ => Modality::Fact,
        }
    }

    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum BurdenBearer {
    #[default]
    Claimant = 0,
    Respondent = 1,
    CourtExOfficio = 2,
}

impl BurdenBearer {
    #[inline]
    pub const fn from_i64(v: i64) -> Self {
        match v {
            1 => BurdenBearer::Respondent,
            2 => BurdenBearer::CourtExOfficio,
            _ => BurdenBearer::Claimant,
        }
    }

    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum EpistemicMode {
    #[default]
    Advisory = 0,
    NonLiquetZPO = 1,
}

impl EpistemicMode {
    #[inline]
    pub const fn from_i64(v: i64) -> Self {
        match v {
            1 => EpistemicMode::NonLiquetZPO,
            _ => EpistemicMode::Advisory,
        }
    }

    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub enum RuleLayer {
    #[default]
    LayerALiteral = 0,
    LayerBRichterrecht = 1,
    LayerCContract = 2,
}

impl RuleLayer {
    #[inline]
    pub const fn from_i64(v: i64) -> Self {
        match v {
            1 => RuleLayer::LayerBRichterrecht,
            2 => RuleLayer::LayerCContract,
            _ => RuleLayer::LayerALiteral,
        }
    }

    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum EpistemicVal {
    KnownFalse = 0,
    MissingFact = 1,
    Contested = 2,
    KnownTrue = 3,
}

impl EpistemicVal {
    #[inline]
    pub const fn from_i64(v: i64) -> Self {
        match v {
            1 => EpistemicVal::MissingFact,
            2 => EpistemicVal::Contested,
            3 => EpistemicVal::KnownTrue,
            _ => EpistemicVal::KnownFalse,
        }
    }

    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum TriggerStatus {
    Inactive = 0,
    Contested = 1,
    Strict = 2,
}

impl TriggerStatus {
    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum RuleOutcome {
    NotTriggered = 0,
    Defeated = 1,
    ContestedSurvival = 2,
    Undefeated = 3,
}

impl RuleOutcome {
    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct NormRule {
    pub rule_id: i64,
    pub modality: i64,
    pub target_action: i64,
    pub priority_rank: i64,
    pub defeats: Vec<i64>,
    pub is_contested_bridge: bool,
    pub premise_kind: i64,
    pub premise_env_id: i64,
    pub beneficiary: BurdenBearer,
    pub premise_burden: BurdenBearer,
    pub rule_layer: RuleLayer,
    pub valid_from_ymd: i64,
    pub valid_to_ymd: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct EvalContext {
    pub mode: EpistemicMode,
    pub as_of_ymd: i64,
    pub enable_layer_b: bool,
    pub enable_layer_c: bool,
}

impl Default for EvalContext {
    fn default() -> Self {
        Self {
            mode: EpistemicMode::Advisory,
            as_of_ymd: DEFAULT_AS_OF_YMD,
            enable_layer_b: true,
            enable_layer_c: true,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Default)]
pub struct DeonticActionStatus {
    pub strict_obligated: bool,
    pub possible_obligated: bool,
    pub strict_permitted: bool,
    pub possible_permitted: bool,
    pub strict_forbidden: bool,
    pub possible_forbidden: bool,
    pub strict_liability: bool,
    pub possible_liability: bool,
    pub normative_deadlock_strict: bool,
    pub normative_deadlock_possible: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct DeonticQueryInput {
    pub rules: Vec<NormRule>,
    pub do_action: i64,
    pub omit_action: i64,
    pub contested_dim_k: i64,
    pub epistemic_mode: EpistemicMode,
    pub as_of_ymd: i64,
    pub enable_layer_b: bool,
    pub enable_layer_c: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct DeonticQueryOutput {
    pub rule_outcomes: Vec<i64>,
    pub do_status: DeonticActionStatus,
    pub omit_status: DeonticActionStatus,
    pub double_bind_strict: bool,
    pub double_bind_possible: bool,
    pub total_corners_count: i64,
    pub safe_corners_do_count: i64,
    pub universally_safe_do: bool,
}

#[inline]
const fn norm_nonneg(x: i64) -> i64 {
    if x > 0 {
        x
    } else {
        0
    }
}

#[inline]
pub const fn opposes(m1: Modality, m2: Modality) -> bool {
    matches!(
        (m1, m2),
        (Modality::Obligated, Modality::Forbidden)
            | (Modality::Forbidden, Modality::Obligated)
            | (Modality::Permitted, Modality::Forbidden)
            | (Modality::Forbidden, Modality::Permitted)
    )
}

#[inline]
pub const fn is_rule_active_in_ctx(ctx: EvalContext, r: &NormRule) -> bool {
    if (matches!(r.rule_layer, RuleLayer::LayerBRichterrecht) && !ctx.enable_layer_b)
        || (matches!(r.rule_layer, RuleLayer::LayerCContract) && !ctx.enable_layer_c)
    {
        return false;
    }
    let as_of = norm_nonneg(ctx.as_of_ymd);
    let vf = norm_nonneg(r.valid_from_ymd);
    let vt = norm_nonneg(r.valid_to_ymd);
    as_of >= vf && as_of <= vt
}

#[inline]
pub const fn trigger_status_of(premise_kind: i64, is_contested_bridge: bool) -> TriggerStatus {
    match EpistemicVal::from_i64(premise_kind) {
        EpistemicVal::KnownFalse => TriggerStatus::Inactive,
        EpistemicVal::MissingFact | EpistemicVal::Contested => TriggerStatus::Contested,
        EpistemicVal::KnownTrue => {
            if is_contested_bridge {
                TriggerStatus::Contested
            } else {
                TriggerStatus::Strict
            }
        }
    }
}

#[inline]
pub const fn trigger_status_in(mode: EpistemicMode, r: &NormRule) -> TriggerStatus {
    match EpistemicVal::from_i64(r.premise_kind) {
        EpistemicVal::KnownFalse => TriggerStatus::Inactive,
        EpistemicVal::Contested => TriggerStatus::Contested,
        EpistemicVal::KnownTrue => {
            if r.is_contested_bridge {
                TriggerStatus::Contested
            } else {
                TriggerStatus::Strict
            }
        }
        EpistemicVal::MissingFact => {
            if matches!(mode, EpistemicMode::NonLiquetZPO)
                && (r.premise_burden as u8) == (r.beneficiary as u8)
            {
                TriggerStatus::Inactive
            } else {
                TriggerStatus::Contested
            }
        }
    }
}

#[inline]
pub const fn trigger_status_ctx(ctx: EvalContext, r: &NormRule) -> TriggerStatus {
    if !is_rule_active_in_ctx(ctx, r) {
        TriggerStatus::Inactive
    } else {
        trigger_status_in(ctx.mode, r)
    }
}

#[inline]
pub fn defeats_rule(r2: &NormRule, r1: &NormRule) -> bool {
    let id1 = norm_nonneg(r1.rule_id);
    let id2 = norm_nonneg(r2.rule_id);
    if id2 == id1 {
        return false;
    }
    if r2.defeats.iter().any(|&d| norm_nonneg(d) == id1) {
        return true;
    }
    let act1 = norm_nonneg(r1.target_action);
    let act2 = norm_nonneg(r2.target_action);
    if act2 != act1 {
        return false;
    }
    let m1 = Modality::from_i64(r1.modality);
    let m2 = Modality::from_i64(r2.modality);
    if !opposes(m2, m1) {
        return false;
    }
    norm_nonneg(r2.priority_rank) > norm_nonneg(r1.priority_rank)
}

pub fn eval_rule_outcome_ctx(ctx: EvalContext, rules: &[NormRule], r1: &NormRule) -> RuleOutcome {
    let st = trigger_status_ctx(ctx, r1);
    if st == TriggerStatus::Inactive {
        RuleOutcome::NotTriggered
    } else if rules
        .iter()
        .any(|r2| trigger_status_ctx(ctx, r2) == TriggerStatus::Strict && defeats_rule(r2, r1))
    {
        RuleOutcome::Defeated
    } else if st == TriggerStatus::Contested {
        RuleOutcome::ContestedSurvival
    } else if rules
        .iter()
        .any(|r2| trigger_status_ctx(ctx, r2) == TriggerStatus::Contested && defeats_rule(r2, r1))
    {
        RuleOutcome::ContestedSurvival
    } else {
        RuleOutcome::Undefeated
    }
}

pub fn eval_rule_outcome_in(mode: EpistemicMode, rules: &[NormRule], r1: &NormRule) -> RuleOutcome {
    let st = trigger_status_in(mode, r1);
    if st == TriggerStatus::Inactive {
        RuleOutcome::NotTriggered
    } else if rules
        .iter()
        .any(|r2| trigger_status_in(mode, r2) == TriggerStatus::Strict && defeats_rule(r2, r1))
    {
        RuleOutcome::Defeated
    } else if st == TriggerStatus::Contested {
        RuleOutcome::ContestedSurvival
    } else if rules
        .iter()
        .any(|r2| trigger_status_in(mode, r2) == TriggerStatus::Contested && defeats_rule(r2, r1))
    {
        RuleOutcome::ContestedSurvival
    } else {
        RuleOutcome::Undefeated
    }
}

fn precompute_defeaters(rules: &[NormRule]) -> Vec<Vec<usize>> {
    let mut defeaters = Vec::with_capacity(rules.len());
    for r1 in rules {
        let mut incoming = Vec::new();
        for (j, r2) in rules.iter().enumerate() {
            if defeats_rule(r2, r1) {
                incoming.push(j);
            }
        }
        defeaters.push(incoming);
    }
    defeaters
}

fn eval_outcomes_with_defeaters(
    defeaters: &[Vec<usize>],
    triggers: &[TriggerStatus],
    out_outcomes: &mut Vec<RuleOutcome>,
) {
    out_outcomes.clear();
    out_outcomes.reserve(defeaters.len());
    for (i, incoming) in defeaters.iter().enumerate() {
        let st = triggers[i];
        let outcome = if st == TriggerStatus::Inactive {
            RuleOutcome::NotTriggered
        } else if incoming
            .iter()
            .any(|&j| triggers[j] == TriggerStatus::Strict)
        {
            RuleOutcome::Defeated
        } else if st == TriggerStatus::Contested {
            RuleOutcome::ContestedSurvival
        } else if incoming
            .iter()
            .any(|&j| triggers[j] == TriggerStatus::Contested)
        {
            RuleOutcome::ContestedSurvival
        } else {
            RuleOutcome::Undefeated
        };
        out_outcomes.push(outcome);
    }
}

fn eval_outcomes_with_triggers(
    rules: &[NormRule],
    triggers: &[TriggerStatus],
    out_outcomes: &mut Vec<RuleOutcome>,
) {
    out_outcomes.clear();
    out_outcomes.reserve(rules.len());
    for (i, r1) in rules.iter().enumerate() {
        let st = triggers[i];
        let outcome = if st == TriggerStatus::Inactive {
            RuleOutcome::NotTriggered
        } else if rules
            .iter()
            .enumerate()
            .any(|(j, r2)| triggers[j] == TriggerStatus::Strict && defeats_rule(r2, r1))
        {
            RuleOutcome::Defeated
        } else if st == TriggerStatus::Contested {
            RuleOutcome::ContestedSurvival
        } else if rules
            .iter()
            .enumerate()
            .any(|(j, r2)| triggers[j] == TriggerStatus::Contested && defeats_rule(r2, r1))
        {
            RuleOutcome::ContestedSurvival
        } else {
            RuleOutcome::Undefeated
        };
        out_outcomes.push(outcome);
    }
}

#[inline]
fn eval_rule_outcome_from_defeaters(
    st: TriggerStatus,
    triggers: &[TriggerStatus],
    defeaters: &[usize],
) -> RuleOutcome {
    if st == TriggerStatus::Inactive {
        return RuleOutcome::NotTriggered;
    }
    let mut has_contested_defeater = false;
    for &j in defeaters {
        match triggers[j] {
            TriggerStatus::Strict => return RuleOutcome::Defeated,
            TriggerStatus::Contested => has_contested_defeater = true,
            TriggerStatus::Inactive => {}
        }
    }
    if st == TriggerStatus::Contested || has_contested_defeater {
        RuleOutcome::ContestedSurvival
    } else {
        RuleOutcome::Undefeated
    }
}

fn eval_outcomes_with_defeat_graph(
    triggers: &[TriggerStatus],
    defeater_offsets: &[usize],
    defeater_indices: &[usize],
    out_outcomes: &mut Vec<RuleOutcome>,
) {
    out_outcomes.clear();
    out_outcomes.reserve(triggers.len());
    for (i, &st) in triggers.iter().enumerate() {
        let defeaters = &defeater_indices[defeater_offsets[i]..defeater_offsets[i + 1]];
        out_outcomes.push(eval_rule_outcome_from_defeaters(st, triggers, defeaters));
    }
}

pub fn eval_deontic_action(
    rules: &[NormRule],
    outcomes: &[RuleOutcome],
    action: i64,
) -> DeonticActionStatus {
    let act = norm_nonneg(action);
    let mut status = DeonticActionStatus::default();

    for (r, &out) in rules.iter().zip(outcomes.iter()) {
        if norm_nonneg(r.target_action) != act {
            continue;
        }
        let is_undefeated = out == RuleOutcome::Undefeated;
        let is_possible = out == RuleOutcome::Undefeated || out == RuleOutcome::ContestedSurvival;
        if !is_possible {
            continue;
        }
        match Modality::from_i64(r.modality) {
            Modality::Obligated => {
                if is_undefeated {
                    status.strict_obligated = true;
                }
                status.possible_obligated = true;
            }
            Modality::Permitted => {
                if is_undefeated {
                    status.strict_permitted = true;
                }
                status.possible_permitted = true;
            }
            Modality::Forbidden => {
                if is_undefeated {
                    status.strict_forbidden = true;
                }
                status.possible_forbidden = true;
            }
            Modality::Liability => {
                if is_undefeated {
                    status.strict_liability = true;
                }
                status.possible_liability = true;
            }
            Modality::Fact | Modality::Power => {}
        }
    }

    status.normative_deadlock_strict = status.strict_obligated && status.strict_forbidden;
    status.normative_deadlock_possible = status.possible_obligated && status.possible_forbidden;
    status
}

pub fn eval_deontic_action_in(
    mode: EpistemicMode,
    rules: &[NormRule],
    action: i64,
) -> DeonticActionStatus {
    let triggers: Vec<TriggerStatus> = rules.iter().map(|r| trigger_status_in(mode, r)).collect();
    let mut outcomes = Vec::with_capacity(rules.len());
    eval_outcomes_with_triggers(rules, &triggers, &mut outcomes);
    eval_deontic_action(rules, &outcomes, action)
}

pub fn eval_deontic_action_ctx(
    ctx: EvalContext,
    rules: &[NormRule],
    action: i64,
) -> DeonticActionStatus {
    let triggers: Vec<TriggerStatus> = rules.iter().map(|r| trigger_status_ctx(ctx, r)).collect();
    let mut outcomes = Vec::with_capacity(rules.len());
    eval_outcomes_with_triggers(rules, &triggers, &mut outcomes);
    eval_deontic_action(rules, &outcomes, action)
}

pub fn eval_deontic_query(input: &DeonticQueryInput) -> DeonticQueryOutput {
    let k = if input.contested_dim_k <= 0 {
        0
    } else if input.contested_dim_k > MAX_CONTESTED_DIM_K {
        MAX_CONTESTED_DIM_K
    } else {
        input.contested_dim_k
    };

    let ctx = EvalContext {
        mode: input.epistemic_mode,
        as_of_ymd: input.as_of_ymd,
        enable_layer_b: input.enable_layer_b,
        enable_layer_c: input.enable_layer_c,
    };

    let rules = &input.rules;
    let n = rules.len();
    let do_action_norm = norm_nonneg(input.do_action);

    let mut active = Vec::with_capacity(n);
    let mut base_triggers = Vec::with_capacity(n);
    let mut resolvable_env_bit: Vec<Option<u32>> = Vec::with_capacity(n);
    let mut do_action_indices = Vec::new();

    for (i, r) in rules.iter().enumerate() {
        let is_active = is_rule_active_in_ctx(ctx, r);
        active.push(is_active);
        if is_active {
            base_triggers.push(trigger_status_in(ctx.mode, r));
            let pk = EpistemicVal::from_i64(r.premise_kind);
            let is_resolvable = matches!(pk, EpistemicVal::MissingFact | EpistemicVal::Contested)
                || (pk == EpistemicVal::KnownTrue && r.is_contested_bridge);
            let env_id = norm_nonneg(r.premise_env_id);
            if is_resolvable && env_id < k {
                resolvable_env_bit.push(Some(env_id as u32));
            } else {
                resolvable_env_bit.push(None);
            }
            if norm_nonneg(r.target_action) == do_action_norm {
                do_action_indices.push(i);
            }
        } else {
            base_triggers.push(TriggerStatus::Inactive);
            resolvable_env_bit.push(None);
        }
    }

    let mut defeater_offsets = Vec::with_capacity(n + 1);
    let mut defeater_indices = Vec::new();
    defeater_offsets.push(0);
    for (i, r1) in rules.iter().enumerate() {
        if active[i] {
            for (j, r2) in rules.iter().enumerate() {
                if active[j] && defeats_rule(r2, r1) {
                    defeater_indices.push(j);
                }
            }
        }
        defeater_offsets.push(defeater_indices.len());
    }

    let mut base_outcomes = Vec::with_capacity(n);
    eval_outcomes_with_defeat_graph(
        &base_triggers,
        &defeater_offsets,
        &defeater_indices,
        &mut base_outcomes,
    );

    let rule_outcomes: Vec<i64> = base_outcomes.iter().map(|&o| o.to_i64()).collect();
    let do_status = eval_deontic_action(rules, &base_outcomes, input.do_action);
    let omit_status = eval_deontic_action(rules, &base_outcomes, input.omit_action);
    let double_bind_strict = do_status.strict_liability && omit_status.strict_liability;
    let double_bind_possible = do_status.possible_liability && omit_status.possible_liability;

    let total_corners_count: i64 = 1i64 << k;
    let mut safe_corners_do_count: i64 = 0;

    let mut corner_triggers = Vec::with_capacity(n);

    for mask in 0..total_corners_count {
        corner_triggers.clear();
        for i in 0..n {
            let st = match resolvable_env_bit[i] {
                Some(bit_idx) => {
                    if ((mask >> bit_idx) & 1) == 1 {
                        TriggerStatus::Strict
                    } else {
                        TriggerStatus::Inactive
                    }
                }
                None => base_triggers[i],
            };
            corner_triggers.push(st);
        }

        let mut strict_obligated = false;
        let mut strict_forbidden = false;
        let mut strict_liability = false;
        for &i in &do_action_indices {
            let modality = Modality::from_i64(rules[i].modality);
            if !matches!(
                modality,
                Modality::Obligated | Modality::Forbidden | Modality::Liability
            ) {
                continue;
            }
            let defeaters = &defeater_indices[defeater_offsets[i]..defeater_offsets[i + 1]];
            if eval_rule_outcome_from_defeaters(corner_triggers[i], &corner_triggers, defeaters)
                == RuleOutcome::Undefeated
            {
                match modality {
                    Modality::Obligated => strict_obligated = true,
                    Modality::Forbidden => strict_forbidden = true,
                    Modality::Liability => strict_liability = true,
                    _ => {}
                }
                if strict_liability || (strict_obligated && strict_forbidden) {
                    break;
                }
            }
        }
        if !strict_liability && !(strict_obligated && strict_forbidden) {
            safe_corners_do_count += 1;
        }
    }

    let universally_safe_do = safe_corners_do_count == total_corners_count;

    DeonticQueryOutput {
        rule_outcomes,
        do_status,
        omit_status,
        double_bind_strict,
        double_bind_possible,
        total_corners_count,
        safe_corners_do_count,
        universally_safe_do,
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub(crate) struct StaticNormRule {
    pub rule_id: i64,
    pub modality: i64,
    pub target_action: i64,
    pub priority_rank: i64,
    pub defeats: &'static [i64],
    pub is_contested_bridge: bool,
    pub premise_kind: i64,
    pub premise_env_id: i64,
    pub beneficiary: BurdenBearer,
    pub premise_burden: BurdenBearer,
    pub rule_layer: RuleLayer,
    pub valid_from_ymd: i64,
    pub valid_to_ymd: i64,
}

#[inline]
const fn is_static_rule_active_in_ctx(ctx: EvalContext, r: &StaticNormRule) -> bool {
    if (matches!(r.rule_layer, RuleLayer::LayerBRichterrecht) && !ctx.enable_layer_b)
        || (matches!(r.rule_layer, RuleLayer::LayerCContract) && !ctx.enable_layer_c)
    {
        return false;
    }
    let as_of = norm_nonneg(ctx.as_of_ymd);
    let vf = norm_nonneg(r.valid_from_ymd);
    let vt = norm_nonneg(r.valid_to_ymd);
    as_of >= vf && as_of <= vt
}

#[inline]
const fn trigger_status_in_static(mode: EpistemicMode, r: &StaticNormRule) -> TriggerStatus {
    match EpistemicVal::from_i64(r.premise_kind) {
        EpistemicVal::KnownFalse => TriggerStatus::Inactive,
        EpistemicVal::Contested => TriggerStatus::Contested,
        EpistemicVal::KnownTrue => {
            if r.is_contested_bridge {
                TriggerStatus::Contested
            } else {
                TriggerStatus::Strict
            }
        }
        EpistemicVal::MissingFact => {
            if matches!(mode, EpistemicMode::NonLiquetZPO)
                && (r.premise_burden as u8) == (r.beneficiary as u8)
            {
                TriggerStatus::Inactive
            } else {
                TriggerStatus::Contested
            }
        }
    }
}

#[inline]
const fn trigger_status_ctx_static(ctx: EvalContext, r: &StaticNormRule) -> TriggerStatus {
    if !is_static_rule_active_in_ctx(ctx, r) {
        TriggerStatus::Inactive
    } else {
        trigger_status_in_static(ctx.mode, r)
    }
}

#[inline]
fn defeats_static_rule(r2: &StaticNormRule, r1: &StaticNormRule) -> bool {
    let id1 = norm_nonneg(r1.rule_id);
    let id2 = norm_nonneg(r2.rule_id);
    if id2 == id1 {
        return false;
    }
    if r2.defeats.iter().any(|&d| norm_nonneg(d) == id1) {
        return true;
    }
    let act1 = norm_nonneg(r1.target_action);
    let act2 = norm_nonneg(r2.target_action);
    if act2 != act1 {
        return false;
    }
    let m1 = Modality::from_i64(r1.modality);
    let m2 = Modality::from_i64(r2.modality);
    if !opposes(m2, m1) {
        return false;
    }
    norm_nonneg(r2.priority_rank) > norm_nonneg(r1.priority_rank)
}

#[inline]
pub(crate) fn eval_static_outcomes_ctx<const N: usize>(
    ctx: EvalContext,
    rules: &[StaticNormRule; N],
) -> [RuleOutcome; N] {
    let mut triggers = [TriggerStatus::Inactive; N];
    let mut i = 0;
    while i < N {
        triggers[i] = trigger_status_ctx_static(ctx, &rules[i]);
        i += 1;
    }

    let mut outcomes = [RuleOutcome::NotTriggered; N];
    let mut idx = 0;
    while idx < N {
        let r1 = &rules[idx];
        let st = triggers[idx];
        outcomes[idx] = if st == TriggerStatus::Inactive {
            RuleOutcome::NotTriggered
        } else {
            let mut defeated = false;
            let mut j = 0;
            while j < N {
                if triggers[j] == TriggerStatus::Strict && defeats_static_rule(&rules[j], r1) {
                    defeated = true;
                    break;
                }
                j += 1;
            }
            if defeated {
                RuleOutcome::Defeated
            } else if st == TriggerStatus::Contested {
                RuleOutcome::ContestedSurvival
            } else {
                let mut contested_defeater = false;
                let mut j = 0;
                while j < N {
                    if triggers[j] == TriggerStatus::Contested
                        && defeats_static_rule(&rules[j], r1)
                    {
                        contested_defeater = true;
                        break;
                    }
                    j += 1;
                }
                if contested_defeater {
                    RuleOutcome::ContestedSurvival
                } else {
                    RuleOutcome::Undefeated
                }
            }
        };
        idx += 1;
    }

    outcomes
}

#[inline]
pub(crate) fn eval_static_deontic_action<const N: usize>(
    rules: &[StaticNormRule; N],
    outcomes: &[RuleOutcome; N],
    action: i64,
) -> DeonticActionStatus {
    let act = norm_nonneg(action);
    let mut status = DeonticActionStatus::default();

    let mut i = 0;
    while i < N {
        let r = &rules[i];
        let out = outcomes[i];
        i += 1;
        if norm_nonneg(r.target_action) != act {
            continue;
        }
        let is_undefeated = out == RuleOutcome::Undefeated;
        let is_possible = out == RuleOutcome::Undefeated || out == RuleOutcome::ContestedSurvival;
        if !is_possible {
            continue;
        }
        match Modality::from_i64(r.modality) {
            Modality::Obligated => {
                if is_undefeated {
                    status.strict_obligated = true;
                }
                status.possible_obligated = true;
            }
            Modality::Permitted => {
                if is_undefeated {
                    status.strict_permitted = true;
                }
                status.possible_permitted = true;
            }
            Modality::Forbidden => {
                if is_undefeated {
                    status.strict_forbidden = true;
                }
                status.possible_forbidden = true;
            }
            Modality::Liability => {
                if is_undefeated {
                    status.strict_liability = true;
                }
                status.possible_liability = true;
            }
            Modality::Fact | Modality::Power => {}
        }
    }

    status.normative_deadlock_strict = status.strict_obligated && status.strict_forbidden;
    status.normative_deadlock_possible = status.possible_obligated && status.possible_forbidden;
    status
}

/// Three-valued Kleene statutory verdict preventing scope laundering between silence and prohibition.
#[repr(i8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum StatutoryVerdict {
    Negated = -1,
    Silent = 0,
    Holds = 1,
}

impl StatutoryVerdict {
    #[inline]
    pub const fn to_i64(self) -> i64 {
        self as i64
    }

    #[inline]
    pub const fn from_i64(v: i64) -> Self {
        match v {
            1 => StatutoryVerdict::Holds,
            -1 => StatutoryVerdict::Negated,
            _ => StatutoryVerdict::Silent,
        }
    }
}

#[inline]
pub const fn kleene_not(v: StatutoryVerdict) -> StatutoryVerdict {
    match v {
        StatutoryVerdict::Silent => StatutoryVerdict::Silent,
        StatutoryVerdict::Holds => StatutoryVerdict::Negated,
        StatutoryVerdict::Negated => StatutoryVerdict::Holds,
    }
}

#[inline]
pub const fn kleene_and(a: StatutoryVerdict, b: StatutoryVerdict) -> StatutoryVerdict {
    match (a, b) {
        (StatutoryVerdict::Negated, _) | (_, StatutoryVerdict::Negated) => StatutoryVerdict::Negated,
        (StatutoryVerdict::Holds, StatutoryVerdict::Holds) => StatutoryVerdict::Holds,
        _ => StatutoryVerdict::Silent,
    }
}

#[inline]
pub const fn kleene_or(a: StatutoryVerdict, b: StatutoryVerdict) -> StatutoryVerdict {
    match (a, b) {
        (StatutoryVerdict::Holds, _) | (_, StatutoryVerdict::Holds) => StatutoryVerdict::Holds,
        (StatutoryVerdict::Negated, StatutoryVerdict::Negated) => StatutoryVerdict::Negated,
        _ => StatutoryVerdict::Silent,
    }
}

#[inline]
pub const fn eval_action_verdict(st: &DeonticActionStatus) -> StatutoryVerdict {
    if st.strict_forbidden || st.strict_liability {
        StatutoryVerdict::Negated
    } else if st.strict_permitted || st.strict_obligated {
        StatutoryVerdict::Holds
    } else {
        StatutoryVerdict::Silent
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use alloc::vec;

    fn mk_rule(
        rule_id: i64,
        modality: Modality,
        target_action: i64,
        priority_rank: i64,
        defeats: Vec<i64>,
        is_contested_bridge: bool,
        premise_kind: EpistemicVal,
        premise_env_id: i64,
    ) -> NormRule {
        NormRule {
            rule_id,
            modality: modality.to_i64(),
            target_action,
            priority_rank,
            defeats,
            is_contested_bridge,
            premise_kind: premise_kind.to_i64(),
            premise_env_id,
            beneficiary: BurdenBearer::Claimant,
            premise_burden: BurdenBearer::Claimant,
            rule_layer: RuleLayer::LayerALiteral,
            valid_from_ymd: DEFAULT_VALID_FROM_YMD,
            valid_to_ymd: DEFAULT_VALID_TO_YMD,
        }
    }

    fn mk_rule_burden(
        rule_id: i64,
        modality: Modality,
        target_action: i64,
        priority_rank: i64,
        defeats: Vec<i64>,
        is_contested_bridge: bool,
        premise_kind: EpistemicVal,
        premise_env_id: i64,
        beneficiary: BurdenBearer,
        premise_burden: BurdenBearer,
    ) -> NormRule {
        NormRule {
            rule_id,
            modality: modality.to_i64(),
            target_action,
            priority_rank,
            defeats,
            is_contested_bridge,
            premise_kind: premise_kind.to_i64(),
            premise_env_id,
            beneficiary,
            premise_burden,
            rule_layer: RuleLayer::LayerALiteral,
            valid_from_ymd: DEFAULT_VALID_FROM_YMD,
            valid_to_ymd: DEFAULT_VALID_TO_YMD,
        }
    }

    fn mk_query(
        rules: Vec<NormRule>,
        do_action: i64,
        omit_action: i64,
        contested_dim_k: i64,
        epistemic_mode: EpistemicMode,
    ) -> DeonticQueryInput {
        DeonticQueryInput {
            rules,
            do_action,
            omit_action,
            contested_dim_k,
            epistemic_mode,
            as_of_ymd: DEFAULT_AS_OF_YMD,
            enable_layer_b: true,
            enable_layer_c: true,
        }
    }

    #[test]
    fn test_explicit_and_priority_defeat() {
        let r1 = mk_rule(1, Modality::Forbidden, 10, 1, vec![], false, EpistemicVal::KnownTrue, -1);
        let r2 = mk_rule(2, Modality::Permitted, 10, 2, vec![], false, EpistemicVal::KnownTrue, -1);
        let r3 = mk_rule(3, Modality::Obligated, 20, 5, vec![], false, EpistemicVal::KnownTrue, -1);
        let r4 = mk_rule(4, Modality::Fact, 99, 1, vec![3], false, EpistemicVal::KnownTrue, -1);

        let out = eval_deontic_query(&mk_query(
            vec![r1, r2, r3, r4],
            10,
            20,
            0,
            EpistemicMode::Advisory,
        ));

        assert_eq!(
            out.rule_outcomes,
            vec![
                RuleOutcome::Defeated.to_i64(),
                RuleOutcome::Undefeated.to_i64(),
                RuleOutcome::Defeated.to_i64(),
                RuleOutcome::Undefeated.to_i64(),
            ]
        );
        assert!(!out.do_status.strict_forbidden);
        assert!(out.do_status.strict_permitted);
        assert!(!out.omit_status.strict_obligated);
        assert_eq!(out.total_corners_count, 1);
        assert_eq!(out.safe_corners_do_count, 1);
        assert!(out.universally_safe_do);
    }

    #[test]
    fn test_contested_defeater_yields_contested_survival() {
        let r1 = mk_rule(1, Modality::Forbidden, 1, 1, vec![], false, EpistemicVal::KnownTrue, -1);
        let r2 = mk_rule(2, Modality::Permitted, 1, 2, vec![1], true, EpistemicVal::KnownTrue, 0);

        let out = eval_deontic_query(&mk_query(vec![r1, r2], 1, 2, 1, EpistemicMode::Advisory));

        assert_eq!(
            out.rule_outcomes,
            vec![
                RuleOutcome::ContestedSurvival.to_i64(),
                RuleOutcome::ContestedSurvival.to_i64(),
            ]
        );
        assert!(!out.do_status.strict_forbidden);
        assert!(out.do_status.possible_forbidden);
        assert!(!out.do_status.strict_permitted);
        assert!(out.do_status.possible_permitted);
        assert_eq!(out.total_corners_count, 2);
        assert_eq!(out.safe_corners_do_count, 2);
        assert!(out.universally_safe_do);
    }

    #[test]
    fn test_missing_fact_and_deadlock() {
        let r1 = mk_rule(1, Modality::Obligated, 7, 1, vec![], false, EpistemicVal::KnownTrue, -1);
        let r2 = mk_rule(2, Modality::Forbidden, 7, 1, vec![], false, EpistemicVal::KnownTrue, -1);
        let r3 = mk_rule(3, Modality::Liability, 7, 1, vec![], false, EpistemicVal::MissingFact, 0);

        let out = eval_deontic_query(&mk_query(
            vec![r1, r2, r3],
            7,
            8,
            1,
            EpistemicMode::Advisory,
        ));

        assert_eq!(
            out.rule_outcomes,
            vec![
                RuleOutcome::Undefeated.to_i64(),
                RuleOutcome::Undefeated.to_i64(),
                RuleOutcome::ContestedSurvival.to_i64(),
            ]
        );
        assert!(out.do_status.normative_deadlock_strict);
        assert!(out.do_status.normative_deadlock_possible);
        assert!(!out.do_status.strict_liability);
        assert!(out.do_status.possible_liability);
        assert_eq!(out.safe_corners_do_count, 0);
        assert!(!out.universally_safe_do);
    }

    #[test]
    fn test_double_bind_and_corner_specialization() {
        let r_do_liab = mk_rule(1, Modality::Liability, 1, 1, vec![], false, EpistemicVal::Contested, 0);
        let r_shield = mk_rule(2, Modality::Fact, 1, 2, vec![1], false, EpistemicVal::Contested, 1);
        let r_omit_liab = mk_rule(3, Modality::Liability, 2, 1, vec![], false, EpistemicVal::KnownTrue, -1);

        let out = eval_deontic_query(&mk_query(
            vec![r_do_liab, r_shield, r_omit_liab],
            1,
            2,
            2,
            EpistemicMode::Advisory,
        ));

        assert!(!out.double_bind_strict);
        assert!(out.double_bind_possible);
        assert_eq!(out.total_corners_count, 4);
        assert_eq!(out.safe_corners_do_count, 3);
        assert!(!out.universally_safe_do);
    }

    #[test]
    fn test_negative_normalization_and_max_k_clamping() {
        // premise_env_id = 99 >= k (8) stays Contested in all 256 corners.
        let r_far_env = mk_rule(-5, Modality::Liability, -3, -1, vec![], false, EpistemicVal::MissingFact, 99);
        let r_bad_kind = NormRule {
            rule_id: 2,
            modality: 99,
            target_action: 0,
            priority_rank: 0,
            defeats: vec![-9],
            is_contested_bridge: false,
            premise_kind: 42,
            premise_env_id: 0,
            beneficiary: BurdenBearer::from_i64(99),
            premise_burden: BurdenBearer::from_i64(-1),
            rule_layer: RuleLayer::from_i64(99),
            valid_from_ymd: -100,
            valid_to_ymd: DEFAULT_VALID_TO_YMD,
        };
        let out = eval_deontic_query(&mk_query(
            vec![r_far_env, r_bad_kind],
            -1,
            9,
            12,
            EpistemicMode::Advisory,
        ));
        assert_eq!(out.total_corners_count, 256);
        assert_eq!(
            out.rule_outcomes,
            vec![
                RuleOutcome::ContestedSurvival.to_i64(),
                RuleOutcome::NotTriggered.to_i64(),
            ]
        );
        assert_eq!(out.safe_corners_do_count, 256);
        assert!(out.universally_safe_do);
    }

    #[test]
    fn test_non_liquet_claimant_failure() {
        let r_claim = mk_rule_burden(
            1,
            Modality::Liability,
            10,
            1,
            vec![],
            false,
            EpistemicVal::MissingFact,
            -1,
            BurdenBearer::Claimant,
            BurdenBearer::Claimant,
        );
        let out = eval_deontic_query(&mk_query(
            vec![r_claim],
            10,
            20,
            0,
            EpistemicMode::NonLiquetZPO,
        ));
        assert_eq!(out.rule_outcomes, vec![RuleOutcome::NotTriggered.to_i64()]);
        assert!(!out.do_status.strict_liability);
        assert!(!out.do_status.possible_liability);
        assert_eq!(out.safe_corners_do_count, 1);
        assert!(out.universally_safe_do);
    }

    #[test]
    fn test_non_liquet_unproven_respondent_exception_leaves_claim_undefeated() {
        let r_claim = mk_rule_burden(
            1,
            Modality::Liability,
            10,
            1,
            vec![],
            false,
            EpistemicVal::KnownTrue,
            -1,
            BurdenBearer::Claimant,
            BurdenBearer::Claimant,
        );
        let r_exc = mk_rule_burden(
            2,
            Modality::Fact,
            10,
            2,
            vec![1],
            false,
            EpistemicVal::MissingFact,
            -1,
            BurdenBearer::Respondent,
            BurdenBearer::Respondent,
        );
        let out = eval_deontic_query(&mk_query(
            vec![r_claim, r_exc],
            10,
            20,
            0,
            EpistemicMode::NonLiquetZPO,
        ));
        assert_eq!(
            out.rule_outcomes,
            vec![
                RuleOutcome::Undefeated.to_i64(),
                RuleOutcome::NotTriggered.to_i64(),
            ]
        );
        assert!(out.do_status.strict_liability);
        assert!(out.do_status.possible_liability);
        assert_eq!(out.safe_corners_do_count, 0);
        assert!(!out.universally_safe_do);
    }

    #[test]
    fn test_non_liquet_court_ex_officio_stays_contested() {
        let r_ex_officio = mk_rule_burden(
            1,
            Modality::Forbidden,
            5,
            1,
            vec![],
            false,
            EpistemicVal::MissingFact,
            -1,
            BurdenBearer::Claimant,
            BurdenBearer::CourtExOfficio,
        );
        let out = eval_deontic_query(&mk_query(
            vec![r_ex_officio],
            5,
            6,
            0,
            EpistemicMode::NonLiquetZPO,
        ));
        assert_eq!(
            out.rule_outcomes,
            vec![RuleOutcome::ContestedSurvival.to_i64()]
        );
        assert!(!out.do_status.strict_forbidden);
        assert!(out.do_status.possible_forbidden);
    }

    #[test]
    fn test_advisory_vs_non_liquet_divergence_and_eval_in() {
        let r_claim = mk_rule_burden(
            1,
            Modality::Liability,
            10,
            1,
            vec![],
            false,
            EpistemicVal::KnownTrue,
            -1,
            BurdenBearer::Claimant,
            BurdenBearer::Claimant,
        );
        let r_exc = mk_rule_burden(
            2,
            Modality::Fact,
            10,
            2,
            vec![1],
            false,
            EpistemicVal::MissingFact,
            -1,
            BurdenBearer::Respondent,
            BurdenBearer::Respondent,
        );
        let rules = vec![r_claim, r_exc];

        let adv_out = eval_deontic_query(&mk_query(
            rules.clone(),
            10,
            20,
            0,
            EpistemicMode::Advisory,
        ));
        let zpo_out = eval_deontic_query(&mk_query(
            rules.clone(),
            10,
            20,
            0,
            EpistemicMode::NonLiquetZPO,
        ));

        assert_eq!(
            adv_out.rule_outcomes,
            vec![
                RuleOutcome::ContestedSurvival.to_i64(),
                RuleOutcome::ContestedSurvival.to_i64(),
            ]
        );
        assert_eq!(
            zpo_out.rule_outcomes,
            vec![
                RuleOutcome::Undefeated.to_i64(),
                RuleOutcome::NotTriggered.to_i64(),
            ]
        );
        assert!(!adv_out.do_status.strict_liability);
        assert!(zpo_out.do_status.strict_liability);
        assert_eq!(
            eval_rule_outcome_in(EpistemicMode::NonLiquetZPO, &rules, &rules[0]),
            RuleOutcome::Undefeated
        );
        assert_eq!(
            eval_deontic_action_in(EpistemicMode::NonLiquetZPO, &rules, 10),
            zpo_out.do_status
        );
    }

    #[test]
    fn test_bitemporal_cutoff_20201231_vs_20210101() {
        let mut r_old = mk_rule(1, Modality::Forbidden, 10, 1, vec![], false, EpistemicVal::KnownTrue, -1);
        r_old.valid_from_ymd = 0;
        r_old.valid_to_ymd = 20_201_231;

        let mut r_new = mk_rule(2, Modality::Permitted, 10, 1, vec![], false, EpistemicVal::Contested, 0);
        r_new.valid_from_ymd = 20_210_101;
        r_new.valid_to_ymd = DEFAULT_VALID_TO_YMD;

        let out_old = eval_deontic_query(&DeonticQueryInput {
            rules: vec![r_old.clone(), r_new.clone()],
            do_action: 10,
            omit_action: 20,
            contested_dim_k: 1,
            epistemic_mode: EpistemicMode::Advisory,
            as_of_ymd: 20_201_231,
            enable_layer_b: true,
            enable_layer_c: true,
        });
        assert_eq!(
            out_old.rule_outcomes,
            vec![
                RuleOutcome::Undefeated.to_i64(),
                RuleOutcome::NotTriggered.to_i64(),
            ]
        );
        assert!(out_old.do_status.strict_forbidden);
        assert!(!out_old.do_status.possible_permitted);
        // r_new is gated Inactive by valid_from_ymd even across 2^k corner specialization!
        assert_eq!(out_old.safe_corners_do_count, 2);

        let out_new = eval_deontic_query(&DeonticQueryInput {
            rules: vec![r_old, r_new],
            do_action: 10,
            omit_action: 20,
            contested_dim_k: 1,
            epistemic_mode: EpistemicMode::Advisory,
            as_of_ymd: 20_210_101,
            enable_layer_b: true,
            enable_layer_c: true,
        });
        assert_eq!(
            out_new.rule_outcomes,
            vec![
                RuleOutcome::NotTriggered.to_i64(),
                RuleOutcome::ContestedSurvival.to_i64(),
            ]
        );
        assert!(!out_new.do_status.possible_forbidden);
        assert!(out_new.do_status.possible_permitted);
    }

    #[test]
    fn test_layer_a_isolation_disable_layer_b() {
        let r_lit = mk_rule(1, Modality::Obligated, 10, 5, vec![], false, EpistemicVal::KnownTrue, -1);
        let mut r_court = mk_rule(2, Modality::Permitted, 10, 10, vec![1], false, EpistemicVal::KnownTrue, -1);
        r_court.rule_layer = RuleLayer::LayerBRichterrecht;

        let out_isolated = eval_deontic_query(&DeonticQueryInput {
            rules: vec![r_lit.clone(), r_court.clone()],
            do_action: 10,
            omit_action: 20,
            contested_dim_k: 0,
            epistemic_mode: EpistemicMode::Advisory,
            as_of_ymd: DEFAULT_AS_OF_YMD,
            enable_layer_b: false,
            enable_layer_c: true,
        });
        assert_eq!(
            out_isolated.rule_outcomes,
            vec![
                RuleOutcome::Undefeated.to_i64(),
                RuleOutcome::NotTriggered.to_i64(),
            ]
        );
        assert!(out_isolated.do_status.strict_obligated);
        assert!(!out_isolated.do_status.possible_permitted);

        let out_with_b = eval_deontic_query(&DeonticQueryInput {
            rules: vec![r_lit, r_court],
            do_action: 10,
            omit_action: 20,
            contested_dim_k: 0,
            epistemic_mode: EpistemicMode::Advisory,
            as_of_ymd: DEFAULT_AS_OF_YMD,
            enable_layer_b: true,
            enable_layer_c: true,
        });
        assert_eq!(
            out_with_b.rule_outcomes,
            vec![
                RuleOutcome::Defeated.to_i64(),
                RuleOutcome::Undefeated.to_i64(),
            ]
        );
        assert!(!out_with_b.do_status.strict_obligated);
        assert!(out_with_b.do_status.strict_permitted);
    }

    #[test]
    fn test_layer_a_defeats_layer_c_and_layer_c_overrides_dispositive_default() {
        // Mandatory statutory LayerA rule defeats conflicting LayerCContract rule.
        let r_mandatory = mk_rule(1, Modality::Forbidden, 10, 100, vec![2], false, EpistemicVal::KnownTrue, -1);
        let mut r_contract_blocked = mk_rule(2, Modality::Permitted, 10, 50, vec![], false, EpistemicVal::KnownTrue, -1);
        r_contract_blocked.rule_layer = RuleLayer::LayerCContract;

        // Dispositive statutory LayerA default (priority 10) is overridden by LayerCContract (priority 50).
        let r_dispositive = mk_rule(3, Modality::Forbidden, 20, 10, vec![], false, EpistemicVal::KnownTrue, -1);
        let mut r_contract_override = mk_rule(4, Modality::Permitted, 20, 50, vec![3], false, EpistemicVal::KnownTrue, -1);
        r_contract_override.rule_layer = RuleLayer::LayerCContract;

        let out = eval_deontic_query(&mk_query(
            vec![r_mandatory, r_contract_blocked, r_dispositive, r_contract_override],
            10,
            20,
            0,
            EpistemicMode::Advisory,
        ));
        assert_eq!(
            out.rule_outcomes,
            vec![
                RuleOutcome::Undefeated.to_i64(),
                RuleOutcome::Defeated.to_i64(),
                RuleOutcome::Defeated.to_i64(),
                RuleOutcome::Undefeated.to_i64(),
            ]
        );
        assert!(out.do_status.strict_forbidden);
        assert!(!out.do_status.strict_permitted);
        assert!(!out.omit_status.strict_forbidden);
        assert!(out.omit_status.strict_permitted);
    }

    #[test]
    fn test_statutory_verdict_kleene_and_silence() {
        let vals = [
            StatutoryVerdict::Silent,
            StatutoryVerdict::Holds,
            StatutoryVerdict::Negated,
        ];
        for &a in &vals {
            assert_eq!(kleene_not(kleene_not(a)), a);
            assert_eq!(kleene_and(StatutoryVerdict::Negated, a), StatutoryVerdict::Negated);
            assert_eq!(kleene_or(StatutoryVerdict::Holds, a), StatutoryVerdict::Holds);
            for &b in &vals {
                assert_eq!(kleene_and(a, b), kleene_and(b, a));
                assert_eq!(kleene_or(a, b), kleene_or(b, a));
            }
        }
        let silent_status = DeonticActionStatus::default();
        assert_eq!(eval_action_verdict(&silent_status), StatutoryVerdict::Silent);
        let mut holds_status = DeonticActionStatus::default();
        holds_status.strict_obligated = true;
        assert_eq!(eval_action_verdict(&holds_status), StatutoryVerdict::Holds);
        let mut negated_status = holds_status;
        negated_status.strict_forbidden = true;
        assert_eq!(eval_action_verdict(&negated_status), StatutoryVerdict::Negated);
    }

    fn reference_eval_deontic_query(input: &DeonticQueryInput) -> DeonticQueryOutput {
        let k = if input.contested_dim_k <= 0 {
            0
        } else if input.contested_dim_k > MAX_CONTESTED_DIM_K {
            MAX_CONTESTED_DIM_K
        } else {
            input.contested_dim_k
        };

        let ctx = EvalContext {
            mode: input.epistemic_mode,
            as_of_ymd: input.as_of_ymd,
            enable_layer_b: input.enable_layer_b,
            enable_layer_c: input.enable_layer_c,
        };

        let base_triggers: Vec<TriggerStatus> = input
            .rules
            .iter()
            .map(|r| trigger_status_ctx(ctx, r))
            .collect();
        let mut base_outcomes = Vec::with_capacity(input.rules.len());
        eval_outcomes_with_triggers(&input.rules, &base_triggers, &mut base_outcomes);

        let rule_outcomes: Vec<i64> = base_outcomes.iter().map(|&o| o.to_i64()).collect();
        let do_status = eval_deontic_action(&input.rules, &base_outcomes, input.do_action);
        let omit_status = eval_deontic_action(&input.rules, &base_outcomes, input.omit_action);
        let double_bind_strict = do_status.strict_liability && omit_status.strict_liability;
        let double_bind_possible = do_status.possible_liability && omit_status.possible_liability;

        let total_corners_count: i64 = 1i64 << k;
        let mut safe_corners_do_count: i64 = 0;

        let mut corner_triggers = Vec::with_capacity(input.rules.len());
        let mut corner_outcomes = Vec::with_capacity(input.rules.len());

        for mask in 0..total_corners_count {
            corner_triggers.clear();
            for r in &input.rules {
                let st = if !is_rule_active_in_ctx(ctx, r) {
                    TriggerStatus::Inactive
                } else {
                    let pk = EpistemicVal::from_i64(r.premise_kind);
                    let is_resolvable =
                        matches!(pk, EpistemicVal::MissingFact | EpistemicVal::Contested)
                            || (pk == EpistemicVal::KnownTrue && r.is_contested_bridge);
                    let env_id = norm_nonneg(r.premise_env_id);
                    if is_resolvable && env_id < k {
                        let bit = (mask >> env_id) & 1;
                        if bit == 1 {
                            TriggerStatus::Strict
                        } else {
                            TriggerStatus::Inactive
                        }
                    } else {
                        trigger_status_ctx(ctx, r)
                    }
                };
                corner_triggers.push(st);
            }

            eval_outcomes_with_triggers(&input.rules, &corner_triggers, &mut corner_outcomes);
            let corner_do = eval_deontic_action(&input.rules, &corner_outcomes, input.do_action);
            if !corner_do.strict_liability && !corner_do.normative_deadlock_strict {
                safe_corners_do_count += 1;
            }
        }

        let universally_safe_do = safe_corners_do_count == total_corners_count;

        DeonticQueryOutput {
            rule_outcomes,
            do_status,
            omit_status,
            double_bind_strict,
            double_bind_possible,
            total_corners_count,
            safe_corners_do_count,
            universally_safe_do,
        }
    }

    #[test]
    fn test_precomputed_defeat_graph_parity_modes_layers_bitemporal_and_k8() {
        let mut rules = Vec::new();
        for i in 0..32i64 {
            let modality = match i % 6 {
                0 => Modality::Obligated,
                1 => Modality::Forbidden,
                2 => Modality::Permitted,
                3 => Modality::Liability,
                4 => Modality::Power,
                _ => Modality::Fact,
            };
            let target_action = match i % 4 {
                0 => 10,
                1 => 20,
                2 => -3,
                _ => 0,
            };
            let premise_kind = match i % 5 {
                0 => EpistemicVal::KnownTrue,
                1 => EpistemicVal::Contested,
                2 => EpistemicVal::MissingFact,
                3 => EpistemicVal::KnownFalse,
                _ => EpistemicVal::KnownTrue,
            };
            let is_contested_bridge = i % 5 == 4;
            let premise_env_id = match i % 6 {
                0 => i % 8,
                1 => (i + 3) % 8,
                2 => 10, // >= k
                3 => -2, // negative -> normalized to 0
                4 => 7,
                _ => 0,
            };
            let rule_layer = match i % 3 {
                0 => RuleLayer::LayerALiteral,
                1 => RuleLayer::LayerBRichterrecht,
                _ => RuleLayer::LayerCContract,
            };
            let (valid_from_ymd, valid_to_ymd) = match i % 4 {
                0 => (0, 20_201_231),
                1 => (20_210_101, DEFAULT_VALID_TO_YMD),
                2 => (20_200_101, 20_251_231),
                _ => (-50, DEFAULT_VALID_TO_YMD),
            };
            // Include duplicate rule_ids and negative rule_ids/defeats
            let rule_id = if i == 15 { 5 } else if i == 16 { -4 } else { i + 1 };
            let defeats = vec![((i + 3) % 32) + 1, ((i + 11) % 32) + 1, -1];
            rules.push(NormRule {
                rule_id,
                modality: modality.to_i64(),
                target_action,
                priority_rank: (i % 7) - 1,
                defeats,
                is_contested_bridge,
                premise_kind: premise_kind.to_i64(),
                premise_env_id,
                beneficiary: BurdenBearer::from_i64(i % 3),
                premise_burden: BurdenBearer::from_i64((i / 3) % 3),
                rule_layer,
                valid_from_ymd,
                valid_to_ymd,
            });
        }

        for &mode in &[EpistemicMode::Advisory, EpistemicMode::NonLiquetZPO] {
            for &as_of_ymd in &[20_201_231, 20_210_101, DEFAULT_AS_OF_YMD] {
                for &enable_layer_b in &[false, true] {
                    for &enable_layer_c in &[false, true] {
                        for &contested_dim_k in &[-1, 0, 3, 8, 11] {
                            for &do_action in &[10, 0, -5] {
                                let input = DeonticQueryInput {
                                    rules: rules.clone(),
                                    do_action,
                                    omit_action: 20,
                                    contested_dim_k,
                                    epistemic_mode: mode,
                                    as_of_ymd,
                                    enable_layer_b,
                                    enable_layer_c,
                                };
                                assert_eq!(
                                    eval_deontic_query(&input),
                                    reference_eval_deontic_query(&input),
                                    "mismatch for mode={mode:?} as_of={as_of_ymd} lb={enable_layer_b} lc={enable_layer_c} k={contested_dim_k} do={do_action}"
                                );
                            }
                        }
                    }
                }
            }
        }
    }

    #[test]
    fn test_validate_deontic_input_bounds() {
        let rules_at_limit: Vec<NormRule> = (0..MAX_DEONTIC_RULES)
            .map(|i| {
                mk_rule(
                    i as i64 + 1,
                    Modality::Forbidden,
                    1,
                    1,
                    (0..MAX_DEFEATS_PER_RULE).map(|d| d as i64 + 1000).collect(),
                    false,
                    EpistemicVal::KnownTrue,
                    -1,
                )
            })
            .collect();
        let ok_query = mk_query(rules_at_limit, 1, 2, 0, EpistemicMode::Advisory);
        assert_eq!(validate_deontic_input(&ok_query), Ok(()));

        let mut too_many_rules = ok_query.clone();
        too_many_rules.rules.push(mk_rule(
            9999,
            Modality::Forbidden,
            1,
            1,
            vec![],
            false,
            EpistemicVal::KnownTrue,
            -1,
        ));
        assert_eq!(
            validate_deontic_input(&too_many_rules),
            Err(DeonticInputError::TooManyRules {
                count: MAX_DEONTIC_RULES + 1,
                max: MAX_DEONTIC_RULES,
            })
        );

        let mut too_many_defeats = mk_query(
            vec![mk_rule(
                42,
                Modality::Forbidden,
                1,
                1,
                (0..=MAX_DEFEATS_PER_RULE).map(|d| d as i64 + 100).collect(),
                false,
                EpistemicVal::KnownTrue,
                -1,
            )],
            1,
            2,
            0,
            EpistemicMode::Advisory,
        );
        assert_eq!(
            validate_deontic_input(&too_many_defeats),
            Err(DeonticInputError::TooManyDefeats {
                rule_index: 0,
                rule_id: 42,
                count: MAX_DEFEATS_PER_RULE + 1,
                max: MAX_DEFEATS_PER_RULE,
            })
        );
        too_many_defeats.rules[0].defeats.pop();
        assert_eq!(validate_deontic_input(&too_many_defeats), Ok(()));
    }

    #[test]
    fn test_precomputed_defeaters_parity_with_direct_scan() {
        let rules = vec![
            mk_rule(1, Modality::Forbidden, 10, 1, vec![], false, EpistemicVal::KnownTrue, 0),
            mk_rule(2, Modality::Permitted, 10, 2, vec![], true, EpistemicVal::KnownTrue, 1),
            mk_rule(3, Modality::Obligated, 10, 3, vec![1], false, EpistemicVal::Contested, 2),
            mk_rule(4, Modality::Liability, 10, 1, vec![], false, EpistemicVal::MissingFact, 3),
            mk_rule(5, Modality::Fact, 99, 1, vec![4], false, EpistemicVal::KnownTrue, 0),
            mk_rule(6, Modality::Forbidden, 10, 5, vec![], false, EpistemicVal::KnownFalse, -1),
        ];
        let defeaters = precompute_defeaters(&rules);
        let statuses = [
            TriggerStatus::Inactive,
            TriggerStatus::Contested,
            TriggerStatus::Strict,
        ];
        let mut expected = Vec::new();
        let mut actual = Vec::new();

        for s0 in statuses {
            for s1 in statuses {
                for s2 in statuses {
                    for s3 in statuses {
                        for s4 in statuses {
                            for s5 in statuses {
                                let triggers = [s0, s1, s2, s3, s4, s5];
                                eval_outcomes_with_triggers(&rules, &triggers, &mut expected);
                                eval_outcomes_with_defeaters(&defeaters, &triggers, &mut actual);
                                assert_eq!(actual, expected, "mismatch for triggers {triggers:?}");
                            }
                        }
                    }
                }
            }
        }
    }

    #[test]
    fn test_precomputed_defeat_graph_parity_empty_and_k8_large() {
        let empty = mk_query(vec![], 10, 20, 8, EpistemicMode::Advisory);
        assert_eq!(eval_deontic_query(&empty), reference_eval_deontic_query(&empty));

        let empty_zpo = mk_query(vec![], 10, 20, 0, EpistemicMode::NonLiquetZPO);
        assert_eq!(
            eval_deontic_query(&empty_zpo),
            reference_eval_deontic_query(&empty_zpo)
        );

        let mut large_rules = Vec::with_capacity(64);
        for i in 0..64i64 {
            let modality = Modality::from_i64((i % 5) + 1);
            let target_action = if i % 3 == 0 { 10 } else { 20 + (i % 4) };
            let defeats = (0..6i64).map(|d| ((i + 1 + d * 5) % 64) + 1).collect();
            let premise_kind = match i % 3 {
                0 => EpistemicVal::Contested,
                1 => EpistemicVal::MissingFact,
                _ => EpistemicVal::KnownTrue,
            };
            let is_contested_bridge = i % 6 == 2;
            let premise_env_id = if premise_kind == EpistemicVal::KnownTrue && !is_contested_bridge
            {
                -1
            } else {
                i % 8
            };
            large_rules.push(mk_rule_burden(
                i + 1,
                modality,
                target_action,
                (i % 9) + 1,
                defeats,
                is_contested_bridge,
                premise_kind,
                premise_env_id,
                BurdenBearer::from_i64(i % 3),
                BurdenBearer::from_i64((i + 1) % 3),
            ));
        }
        for &mode in &[EpistemicMode::Advisory, EpistemicMode::NonLiquetZPO] {
            let query = mk_query(large_rules.clone(), 10, 20, 8, mode);
            assert_eq!(
                eval_deontic_query(&query),
                reference_eval_deontic_query(&query)
            );
        }
    }
}
