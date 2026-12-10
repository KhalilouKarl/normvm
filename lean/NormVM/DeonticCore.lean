-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

namespace NormVM.DeonticCore

def normNonNeg (x : Int) : Nat :=
  Int.toNat (max 0 x)

inductive Modality where
  | fact       -- 0
  | obligated  -- 1
  | permitted  -- 2
  | forbidden  -- 3
  | power      -- 4
  | liability  -- 5
  deriving DecidableEq, Repr, Inhabited

def Modality.toInt : Modality → Int
  | .fact => 0
  | .obligated => 1
  | .permitted => 2
  | .forbidden => 3
  | .power => 4
  | .liability => 5

def Modality.ofInt : Int → Modality
  | 0 => .fact
  | 1 => .obligated
  | 2 => .permitted
  | 3 => .forbidden
  | 4 => .power
  | 5 => .liability
  | _ => .fact

def opposes : Modality → Modality → Bool
  | .obligated, .forbidden => true
  | .forbidden, .obligated => true
  | .permitted, .forbidden => true
  | .forbidden, .permitted => true
  | _, _ => false

inductive BurdenBearer where
  | claimant       -- 0
  | respondent     -- 1
  | courtExOfficio -- 2
  deriving DecidableEq, Repr, Inhabited

def BurdenBearer.toInt : BurdenBearer → Int
  | .claimant => 0
  | .respondent => 1
  | .courtExOfficio => 2

def BurdenBearer.ofInt : Int → BurdenBearer
  | 0 => .claimant
  | 1 => .respondent
  | 2 => .courtExOfficio
  | _ => .claimant

inductive EpistemicMode where
  | advisory     -- 0
  | nonLiquetZPO -- 1
  deriving DecidableEq, Repr, Inhabited

def EpistemicMode.toInt : EpistemicMode → Int
  | .advisory => 0
  | .nonLiquetZPO => 1

def EpistemicMode.ofInt : Int → EpistemicMode
  | 1 => .nonLiquetZPO
  | _ => .advisory

inductive RuleLayer where
  | layerALiteral      -- 0
  | layerBRichterrecht -- 1
  | layerCContract     -- 2
  deriving DecidableEq, Repr, Inhabited

def RuleLayer.toInt : RuleLayer → Int
  | .layerALiteral => 0
  | .layerBRichterrecht => 1
  | .layerCContract => 2

def RuleLayer.ofInt : Int → RuleLayer
  | 0 => .layerALiteral
  | 1 => .layerBRichterrecht
  | 2 => .layerCContract
  | _ => .layerALiteral

inductive EpistemicVal where
  | knownFalse
  | missingFact (factId : Nat) (burden : BurdenBearer := .claimant)
  | contested (envId : Nat)
  | knownTrue
  deriving DecidableEq, Repr, Inhabited

def EpistemicVal.ofInts (kind envId burdenInt : Int) : EpistemicVal :=
  let eid := normNonNeg envId
  let b := BurdenBearer.ofInt burdenInt
  match kind with
  | 0 => .knownFalse
  | 1 => .missingFact eid b
  | 2 => .contested eid
  | 3 => .knownTrue
  | _ => .knownFalse

inductive TriggerStatus where
  | inactive  -- 0
  | contested -- 1
  | strict    -- 2
  deriving DecidableEq, Repr, Inhabited

def TriggerStatus.toInt : TriggerStatus → Int
  | .inactive => 0
  | .contested => 1
  | .strict => 2

inductive RuleOutcome where
  | notTriggered      -- 0
  | defeated          -- 1
  | contestedSurvival -- 2
  | undefeated        -- 3
  deriving DecidableEq, Repr, Inhabited

def RuleOutcome.toInt : RuleOutcome → Int
  | .notTriggered => 0
  | .defeated => 1
  | .contestedSurvival => 2
  | .undefeated => 3

structure NormRule where
  ruleId : Nat
  modality : Modality
  targetAction : Nat
  priorityRank : Nat
  defeats : List Nat
  isContestedBridge : Bool
  premise : EpistemicVal
  premiseEnvId : Nat := 0
  beneficiary : BurdenBearer := .claimant
  ruleLayer : RuleLayer := .layerALiteral
  validFromYmd : Nat := 0
  validToYmd : Nat := 99991231
  deriving DecidableEq, Repr, Inhabited

structure DeonticActionStatus where
  strictObligated : Bool
  possibleObligated : Bool
  strictPermitted : Bool
  possiblePermitted : Bool
  strictForbidden : Bool
  possibleForbidden : Bool
  strictLiability : Bool
  possibleLiability : Bool
  normativeDeadlockStrict : Bool
  normativeDeadlockPossible : Bool
  deriving DecidableEq, Repr, Inhabited

structure DeonticQueryInput where
  rules : List NormRule
  doAction : Nat
  omitAction : Nat
  contestedDimK : Int
  epistemicMode : EpistemicMode := .advisory
  asOfYmd : Nat := 20261209
  enableLayerB : Bool := true
  enableLayerC : Bool := true
  deriving DecidableEq, Repr, Inhabited

structure DeonticQueryOutput where
  ruleOutcomes : List RuleOutcome
  doStatus : DeonticActionStatus
  omitStatus : DeonticActionStatus
  doubleBindStrict : Bool
  doubleBindPossible : Bool
  totalCornersCount : Nat
  safeCornersDoCount : Nat
  universallySafeDo : Bool
  deriving DecidableEq, Repr, Inhabited

structure EvalContext where
  mode : EpistemicMode := .advisory
  asOfYmd : Nat := 20261209
  enableLayerB : Bool := true
  enableLayerC : Bool := true
  deriving DecidableEq, Repr, Inhabited

def EvalContext.ofInput (inp : DeonticQueryInput) : EvalContext :=
  { mode := inp.epistemicMode
    asOfYmd := inp.asOfYmd
    enableLayerB := inp.enableLayerB
    enableLayerC := inp.enableLayerC }

def isRuleActiveInCtx (ctx : EvalContext) (r : NormRule) : Bool :=
  !(r.ruleLayer == .layerBRichterrecht && !ctx.enableLayerB) &&
  !(r.ruleLayer == .layerCContract && !ctx.enableLayerC) &&
  decide (ctx.asOfYmd ≥ r.validFromYmd) &&
  decide (ctx.asOfYmd ≤ r.validToYmd)

def triggerStatusCtx (ctx : EvalContext) (r : NormRule) : TriggerStatus :=
  if !isRuleActiveInCtx ctx r then
    .inactive
  else
    match r.premise with
    | .knownFalse => .inactive
    | .missingFact _ b =>
        if ctx.mode == .nonLiquetZPO && b == r.beneficiary then .inactive else .contested
    | .contested _ => .contested
    | .knownTrue => if r.isContestedBridge then .contested else .strict

def triggerStatusIn (mode : EpistemicMode) (r : NormRule) : TriggerStatus :=
  triggerStatusCtx { mode := mode } r

def triggerStatus (r : NormRule) : TriggerStatus :=
  triggerStatusIn .advisory r

def defeatsRule (r2 r1 : NormRule) : Bool :=
  (r2.ruleId != r1.ruleId) &&
    (r2.defeats.contains r1.ruleId ||
      (r2.targetAction == r1.targetAction &&
       opposes r2.modality r1.modality &&
       r2.priorityRank > r1.priorityRank))

def hasStrictDefeaterCtx (ctx : EvalContext) (rules : List NormRule) (r1 : NormRule) : Bool :=
  rules.any fun r2 => triggerStatusCtx ctx r2 == .strict && defeatsRule r2 r1

def hasContestedDefeaterCtx (ctx : EvalContext) (rules : List NormRule) (r1 : NormRule) : Bool :=
  rules.any fun r2 => triggerStatusCtx ctx r2 == .contested && defeatsRule r2 r1

def hasStrictDefeaterIn (mode : EpistemicMode) (rules : List NormRule) (r1 : NormRule) : Bool :=
  hasStrictDefeaterCtx { mode := mode } rules r1

def hasContestedDefeaterIn (mode : EpistemicMode) (rules : List NormRule) (r1 : NormRule) : Bool :=
  hasContestedDefeaterCtx { mode := mode } rules r1

def hasStrictDefeater (rules : List NormRule) (r1 : NormRule) : Bool :=
  hasStrictDefeaterIn .advisory rules r1

def hasContestedDefeater (rules : List NormRule) (r1 : NormRule) : Bool :=
  hasContestedDefeaterIn .advisory rules r1

def evalRuleOutcomeCtx (ctx : EvalContext) (rules : List NormRule) (r1 : NormRule) : RuleOutcome :=
  let st := triggerStatusCtx ctx r1
  if st == .inactive then
    .notTriggered
  else if hasStrictDefeaterCtx ctx rules r1 then
    .defeated
  else if st == .contested then
    .contestedSurvival
  else if hasContestedDefeaterCtx ctx rules r1 then
    .contestedSurvival
  else
    .undefeated

def evalRuleOutcomeIn (mode : EpistemicMode) (rules : List NormRule) (r1 : NormRule) : RuleOutcome :=
  evalRuleOutcomeCtx { mode := mode } rules r1

def evalRuleOutcome (rules : List NormRule) (r1 : NormRule) : RuleOutcome :=
  evalRuleOutcomeIn .advisory rules r1

def hasStrictModality (paired : List (NormRule × RuleOutcome)) (act : Nat) (m : Modality) : Bool :=
  paired.any fun (r, out) =>
    r.targetAction == act && r.modality == m && out == .undefeated

def hasPossibleModality (paired : List (NormRule × RuleOutcome)) (act : Nat) (m : Modality) : Bool :=
  paired.any fun (r, out) =>
    r.targetAction == act && r.modality == m &&
      (out == .contestedSurvival || out == .undefeated)

def evalDeonticActionFromOutcomes (paired : List (NormRule × RuleOutcome)) (act : Nat) :
    DeonticActionStatus :=
  let strictO := hasStrictModality paired act .obligated
  let possibleO := hasPossibleModality paired act .obligated
  let strictP := hasStrictModality paired act .permitted
  let possibleP := hasPossibleModality paired act .permitted
  let strictF := hasStrictModality paired act .forbidden
  let possibleF := hasPossibleModality paired act .forbidden
  let strictL := hasStrictModality paired act .liability
  let possibleL := hasPossibleModality paired act .liability
  { strictObligated := strictO
    possibleObligated := possibleO
    strictPermitted := strictP
    possiblePermitted := possibleP
    strictForbidden := strictF
    possibleForbidden := possibleF
    strictLiability := strictL
    possibleLiability := possibleL
    normativeDeadlockStrict := strictO && strictF
    normativeDeadlockPossible := possibleO && possibleF }

def evalDeonticActionCtx (ctx : EvalContext) (rules : List NormRule) (act : Nat) :
    DeonticActionStatus :=
  let paired := rules.map fun r => (r, evalRuleOutcomeCtx ctx rules r)
  evalDeonticActionFromOutcomes paired act

def evalDeonticActionIn (mode : EpistemicMode) (rules : List NormRule) (act : Nat) :
    DeonticActionStatus :=
  evalDeonticActionCtx { mode := mode } rules act

def evalDeonticAction (rules : List NormRule) (act : Nat) : DeonticActionStatus :=
  evalDeonticActionIn .advisory rules act

def ruleEnvId? (r : NormRule) : Option Nat :=
  match r.premise with
  | .missingFact fid _ => some fid
  | .contested eid => some eid
  | .knownTrue => if r.isContestedBridge then some r.premiseEnvId else none
  | .knownFalse => none

def specializeRule (k mask : Nat) (r : NormRule) : NormRule :=
  match ruleEnvId? r with
  | some eid =>
      if eid < k then
        let bit := Nat.testBit mask eid
        { r with
          premise := if bit then .knownTrue else .knownFalse
          isContestedBridge := false }
      else
        r
  | none => r

def specializeRuleInCtx (ctx : EvalContext) (k mask : Nat) (r : NormRule) : NormRule :=
  if !isRuleActiveInCtx ctx r then
    r
  else
    specializeRule k mask r

def specializeRulesInCtx (ctx : EvalContext) (rules : List NormRule) (k mask : Nat) : List NormRule :=
  rules.map (specializeRuleInCtx ctx k mask)

def countSafeCornersAux (ctx : EvalContext) (rules : List NormRule) (doAct k : Nat) :
    Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc =>
      let cRules := specializeRulesInCtx ctx rules k n
      let st := evalDeonticActionCtx ctx cRules doAct
      let safe := !st.strictLiability && !st.normativeDeadlockStrict
      countSafeCornersAux ctx rules doAct k n (if safe then acc + 1 else acc)

def evalDeonticQuery (inp : DeonticQueryInput) : DeonticQueryOutput :=
  let ctx := EvalContext.ofInput inp
  let outcomes := inp.rules.map (evalRuleOutcomeCtx ctx inp.rules)
  let paired := inp.rules.zip outcomes
  let doSt := evalDeonticActionFromOutcomes paired inp.doAction
  let omitSt := evalDeonticActionFromOutcomes paired inp.omitAction
  let dbStrict := doSt.strictLiability && omitSt.strictLiability
  let dbPossible := doSt.possibleLiability && omitSt.possibleLiability
  let k := min 8 (normNonNeg inp.contestedDimK)
  let totalCorners := 1 <<< k
  let safeCorners := countSafeCornersAux ctx inp.rules inp.doAction k totalCorners 0
  { ruleOutcomes := outcomes
    doStatus := doSt
    omitStatus := omitSt
    doubleBindStrict := dbStrict
    doubleBindPossible := dbPossible
    totalCornersCount := totalCorners
    safeCornersDoCount := safeCorners
    universallySafeDo := safeCorners == totalCorners }

-- Helper lemmas for universal meta-theorems

private theorem hasStrictModality_implies_hasPossibleModality
    (paired : List (NormRule × RuleOutcome)) (act : Nat) (m : Modality)
    (h : hasStrictModality paired act m = true) :
    hasPossibleModality paired act m = true := by
  induction paired with
  | nil => simp [hasStrictModality] at h
  | cons hd tl ih =>
      rcases hd with ⟨r, out⟩
      simp only [hasStrictModality, List.any_cons, Bool.or_eq_true, Bool.and_eq_true] at h
      simp only [hasPossibleModality, List.any_cons, Bool.or_eq_true, Bool.and_eq_true]
      rcases h with ⟨⟨hAct, hMod⟩, hOut⟩ | hTl
      · left
        refine ⟨⟨hAct, hMod⟩, ?_⟩
        right
        exact hOut
      · right
        exact ih hTl

-- Universal Meta-Theorem 1: Strict defeat blocks undefeated outcome
theorem strict_defeat_blocks_undefeated
    (rules : List NormRule) (r1 : NormRule)
    (h : evalRuleOutcome rules r1 = .undefeated) :
    ∀ r2 ∈ rules, ¬ (triggerStatus r2 = .strict ∧ defeatsRule r2 r1 = true) := by
  unfold evalRuleOutcome evalRuleOutcomeIn evalRuleOutcomeCtx at h
  by_cases hInact : triggerStatusCtx { mode := .advisory } r1 == .inactive
  · simp [hInact] at h
  · simp only [hInact, Bool.false_eq_true, ↓reduceIte] at h
    by_cases hStrict : hasStrictDefeaterCtx { mode := .advisory } rules r1 = true
    · simp [hStrict] at h
    · intro r2 hr2 ⟨hSt2, hDef⟩
      have hFalse : hasStrictDefeaterCtx { mode := .advisory } rules r1 = false :=
        Bool.eq_false_iff.mpr hStrict
      unfold hasStrictDefeaterCtx at hFalse
      have hAll := List.any_eq_false.mp hFalse r2 hr2
      unfold triggerStatus triggerStatusIn at hSt2
      simp [hSt2, hDef] at hAll

-- Universal Meta-Theorem 2: Defeat relation is irreflexive
theorem priority_defeat_irreflexive (r : NormRule) :
    defeatsRule r r = false := by
  simp [defeatsRule]

-- Universal Meta-Theorem 3: Priority defeat is asymmetric
theorem priority_defeat_asymmetric (r1 r2 : NormRule)
    (h : r2.targetAction == r1.targetAction ∧
         opposes r2.modality r1.modality = true ∧
         r2.priorityRank > r1.priorityRank) :
    ¬ (r1.priorityRank > r2.priorityRank) := by
  rcases h with ⟨_, _, hRank⟩
  omega

-- Universal Meta-Theorem 4: Strict normative deadlock implies possible normative deadlock
theorem strict_deadlock_implies_possible_deadlock
    (rules : List NormRule) (act : Nat)
    (h : (evalDeonticAction rules act).normativeDeadlockStrict = true) :
    (evalDeonticAction rules act).normativeDeadlockPossible = true := by
  unfold evalDeonticAction evalDeonticActionIn evalDeonticActionCtx evalDeonticActionFromOutcomes at h ⊢
  simp only [Bool.and_eq_true] at h ⊢
  exact ⟨hasStrictModality_implies_hasPossibleModality _ act .obligated h.1,
         hasStrictModality_implies_hasPossibleModality _ act .forbidden h.2⟩

-- Universal Meta-Theorem 5: Strict double-bind implies possible double-bind
theorem strict_double_bind_implies_possible_double_bind
    (inp : DeonticQueryInput)
    (h : (evalDeonticQuery inp).doubleBindStrict = true) :
    (evalDeonticQuery inp).doubleBindPossible = true := by
  unfold evalDeonticQuery evalDeonticActionFromOutcomes at h ⊢
  simp only [Bool.and_eq_true] at h ⊢
  exact ⟨hasStrictModality_implies_hasPossibleModality _ inp.doAction .liability h.1,
         hasStrictModality_implies_hasPossibleModality _ inp.omitAction .liability h.2⟩

-- Universal Meta-Theorem 6: Missing-fact rule is never strictly triggered or undefeated
theorem missing_fact_never_strict_or_undefeated
    (rules : List NormRule) (r : NormRule) (factId : Nat) (burden : BurdenBearer)
    (h : r.premise = .missingFact factId burden) :
    triggerStatus r ≠ .strict ∧ evalRuleOutcome rules r ≠ .undefeated := by
  by_cases hAct : isRuleActiveInCtx { mode := .advisory } r = true
  · have hSt : triggerStatus r = .contested := by
      simp [triggerStatus, triggerStatusIn, triggerStatusCtx, hAct, h]
    refine ⟨?_, ?_⟩
    · simp [hSt]
    · unfold evalRuleOutcome evalRuleOutcomeIn evalRuleOutcomeCtx
      change triggerStatus r = .contested at hSt
      unfold triggerStatus triggerStatusIn at hSt
      rw [hSt]
      have hNe : (TriggerStatus.contested == TriggerStatus.inactive) = false := by decide
      have hEq : (TriggerStatus.contested == TriggerStatus.contested) = true := by decide
      simp only [hNe, Bool.false_eq_true, ↓reduceIte, hEq]
      by_cases hSD : hasStrictDefeaterCtx { mode := .advisory } rules r = true
      · simp [hSD]
      · simp [hSD]
  · have hActFalse : isRuleActiveInCtx { mode := .advisory } r = false :=
      Bool.eq_false_iff.mpr hAct
    have hSt : triggerStatus r = .inactive := by
      simp [triggerStatus, triggerStatusIn, triggerStatusCtx, hActFalse]
    refine ⟨?_, ?_⟩
    · simp [hSt]
    · unfold evalRuleOutcome evalRuleOutcomeIn evalRuleOutcomeCtx
      change triggerStatus r = .inactive at hSt
      unfold triggerStatus triggerStatusIn at hSt
      rw [hSt]
      simp

-- Universal Meta-Theorem 7: Strictly defeating / deactivating all obligations clears strict deadlock
theorem all_obligations_strictly_defeated_clears_deadlock
    (rules : List NormRule) (act : Nat)
    (h : ∀ r ∈ rules, r.targetAction = act → r.modality = .obligated →
      evalRuleOutcome rules r = .defeated ∨ evalRuleOutcome rules r = .notTriggered) :
    (evalDeonticAction rules act).strictObligated = false ∧
    (evalDeonticAction rules act).normativeDeadlockStrict = false := by
  have hStrictFalse : (evalDeonticAction rules act).strictObligated = false := by
    unfold evalDeonticAction evalDeonticActionIn evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_false]
    intro p hp
    rw [List.mem_map] at hp
    rcases hp with ⟨r, hr, rfl⟩
    simp only [Bool.and_eq_true, beq_iff_eq]
    rintro ⟨⟨hAct, hMod⟩, hOut⟩
    rcases h r hr hAct hMod with hDef | hNotTrig
    · unfold evalRuleOutcome evalRuleOutcomeIn at hDef
      rw [hDef] at hOut; contradiction
    · unfold evalRuleOutcome evalRuleOutcomeIn at hNotTrig
      rw [hNotTrig] at hOut; contradiction
  refine ⟨hStrictFalse, ?_⟩
  unfold evalDeonticAction evalDeonticActionIn evalDeonticActionCtx evalDeonticActionFromOutcomes at hStrictFalse ⊢
  dsimp at hStrictFalse ⊢
  rw [hStrictFalse]
  simp

-- Universal Meta-Theorem 8: NonLiquetZPO burden-of-proof soundness
theorem zpo_burden_of_proof_soundness
    (rules : List NormRule) (r : NormRule) (fid : Nat) (b : BurdenBearer)
    (hPrem : r.premise = .missingFact fid b)
    (hBen : r.beneficiary = b) :
    triggerStatusIn .nonLiquetZPO r = .inactive ∧
    evalRuleOutcomeIn .nonLiquetZPO rules r = .notTriggered := by
  have hSt : triggerStatusIn .nonLiquetZPO r = .inactive := by
    unfold triggerStatusIn triggerStatusCtx
    by_cases hAct : isRuleActiveInCtx { mode := .nonLiquetZPO } r = true
    · simp [hAct, hPrem, hBen]
    · simp [hAct]
  refine ⟨hSt, ?_⟩
  unfold evalRuleOutcomeIn evalRuleOutcomeCtx
  change triggerStatusIn .nonLiquetZPO r = .inactive at hSt
  unfold triggerStatusIn at hSt
  rw [hSt]
  simp

-- Universal Meta-Theorem 9: Unproven burden-bearing exceptions fail non liquet and leave strict claim undefeated
theorem zpo_unproven_exception_preserves_claim
    (rules : List NormRule) (r1 : NormRule)
    (hStrict : triggerStatusIn .nonLiquetZPO r1 = .strict)
    (hUnproven : ∀ r2 ∈ rules, defeatsRule r2 r1 = true →
      triggerStatusIn .nonLiquetZPO r2 = .inactive) :
    evalRuleOutcomeIn .nonLiquetZPO rules r1 = .undefeated := by
  unfold evalRuleOutcomeIn evalRuleOutcomeCtx
  unfold triggerStatusIn at hStrict
  rw [hStrict]
  have hNotInact : (TriggerStatus.strict == TriggerStatus.inactive) = false := by decide
  have hNotCont : (TriggerStatus.strict == TriggerStatus.contested) = false := by decide
  have hNoStrict : hasStrictDefeaterCtx { mode := .nonLiquetZPO } rules r1 = false := by
    unfold hasStrictDefeaterCtx
    rw [List.any_eq_false]
    intro r2 hr2
    simp only [Bool.and_eq_true, beq_iff_eq]
    rintro ⟨hSt2, hDef⟩
    have hInact := hUnproven r2 hr2 hDef
    unfold triggerStatusIn at hInact
    rw [hInact] at hSt2
    contradiction
  have hNoCont : hasContestedDefeaterCtx { mode := .nonLiquetZPO } rules r1 = false := by
    unfold hasContestedDefeaterCtx
    rw [List.any_eq_false]
    intro r2 hr2
    simp only [Bool.and_eq_true, beq_iff_eq]
    rintro ⟨hSt2, hDef⟩
    have hInact := hUnproven r2 hr2 hDef
    unfold triggerStatusIn at hInact
    rw [hInact] at hSt2
    contradiction
  simp [hNotInact, hNotCont, hNoStrict, hNoCont]

-- Universal Meta-Theorem 10: Bitemporal out-of-window rule is inactive and notTriggered
theorem bitemporal_out_of_window_inactive
    (ctx : EvalContext) (rules : List NormRule) (r : NormRule)
    (h : ctx.asOfYmd < r.validFromYmd ∨ ctx.asOfYmd > r.validToYmd) :
    triggerStatusCtx ctx r = .inactive ∧
    evalRuleOutcomeCtx ctx rules r = .notTriggered := by
  have hActFalse : isRuleActiveInCtx ctx r = false := by
    unfold isRuleActiveInCtx
    rcases h with hLt | hGt
    · have hNotGe : decide (ctx.asOfYmd ≥ r.validFromYmd) = false :=
        decide_eq_false (Nat.not_le_of_gt hLt)
      simp [hNotGe]
    · have hNotLe : decide (ctx.asOfYmd ≤ r.validToYmd) = false :=
        decide_eq_false (Nat.not_le_of_gt hGt)
      simp [hNotLe]
  have hSt : triggerStatusCtx ctx r = .inactive := by
    simp [triggerStatusCtx, hActFalse]
  refine ⟨hSt, ?_⟩
  unfold evalRuleOutcomeCtx
  rw [hSt]
  simp

-- Universal Meta-Theorem 11: Layer-A isolation disables Layer-B and Layer-C rules
theorem layer_a_isolation_disables_layer_b_and_c
    (ctx : EvalContext) (rules : List NormRule) (r : NormRule)
    (h : (ctx.enableLayerB = false ∧ r.ruleLayer = .layerBRichterrecht) ∨
         (ctx.enableLayerC = false ∧ r.ruleLayer = .layerCContract)) :
    triggerStatusCtx ctx r = .inactive ∧
    evalRuleOutcomeCtx ctx rules r = .notTriggered := by
  have hActFalse : isRuleActiveInCtx ctx r = false := by
    unfold isRuleActiveInCtx
    rcases h with ⟨hB, hL⟩ | ⟨hC, hL⟩
    · simp [hB, hL]
    · simp [hC, hL]
  have hSt : triggerStatusCtx ctx r = .inactive := by
    simp [triggerStatusCtx, hActFalse]
  refine ⟨hSt, ?_⟩
  unfold evalRuleOutcomeCtx
  rw [hSt]
  simp

-- Universal Meta-Theorem 12: Strict mandatory rule opposing and outranking a clause blocks undefeated outcome
theorem mandatory_statute_defeats_contract_clause
    (ctx : EvalContext) (rules : List NormRule) (rStat rCtr : NormRule)
    (hMem : rStat ∈ rules)
    (hStrict : triggerStatusCtx ctx rStat = .strict)
    (hNe : rStat.ruleId ≠ rCtr.ruleId)
    (hAct : rStat.targetAction = rCtr.targetAction)
    (hOpp : opposes rStat.modality rCtr.modality = true)
    (hRank : rStat.priorityRank > rCtr.priorityRank) :
    evalRuleOutcomeCtx ctx rules rCtr ≠ .undefeated := by
  have hDef : defeatsRule rStat rCtr = true := by
    unfold defeatsRule
    simp [hNe, hAct, hOpp, hRank]
  have hHasStrict : hasStrictDefeaterCtx ctx rules rCtr = true := by
    unfold hasStrictDefeaterCtx
    rw [List.any_eq_true]
    exact ⟨rStat, hMem, by simp [hStrict, hDef]⟩
  unfold evalRuleOutcomeCtx
  by_cases hInact : triggerStatusCtx ctx rCtr == .inactive
  · simp [hInact]
  · simp [hInact, hHasStrict]

/-- Three-valued Kleene deontic statutory verdict preventing scope laundering between silence and negation. -/
inductive StatutoryVerdict where
  | silent
  | holds
  | negated
  deriving DecidableEq, Repr, Inhabited

def StatutoryVerdict.toInt : StatutoryVerdict → Int
  | .silent => 0
  | .holds => 1
  | .negated => -1

def kleeneNot : StatutoryVerdict → StatutoryVerdict
  | .silent => .silent
  | .holds => .negated
  | .negated => .holds

def kleeneAnd (a b : StatutoryVerdict) : StatutoryVerdict :=
  match a, b with
  | .negated, _ => .negated
  | _, .negated => .negated
  | .holds, .holds => .holds
  | _, _ => .silent

def kleeneOr (a b : StatutoryVerdict) : StatutoryVerdict :=
  match a, b with
  | .holds, _ => .holds
  | _, .holds => .holds
  | .negated, .negated => .negated
  | _, _ => .silent

def evalActionVerdict (st : DeonticActionStatus) : StatutoryVerdict :=
  if st.strictForbidden || st.strictLiability then .negated
  else if st.strictPermitted || st.strictObligated then .holds
  else .silent

theorem kleeneNot_involutive (v : StatutoryVerdict) :
    kleeneNot (kleeneNot v) = v := by
  cases v <;> rfl

theorem kleeneAnd_comm (a b : StatutoryVerdict) :
    kleeneAnd a b = kleeneAnd b a := by
  cases a <;> cases b <;> rfl

theorem kleeneAnd_negated_absorbs (v : StatutoryVerdict) :
    kleeneAnd .negated v = .negated := by
  cases v <;> rfl

theorem evalActionVerdict_silent_when_no_strict_rule
    (st : DeonticActionStatus)
    (hNoF : st.strictForbidden = false)
    (hNoL : st.strictLiability = false)
    (hNoP : st.strictPermitted = false)
    (hNoO : st.strictObligated = false) :
    evalActionVerdict st = .silent := by
  simp [evalActionVerdict, hNoF, hNoL, hNoP, hNoO]

end NormVM.DeonticCore

