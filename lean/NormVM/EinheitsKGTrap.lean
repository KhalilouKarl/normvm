-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

namespace NormVM

def costEntkopplungPreventiveCents : Int := 50000
def costNotgf29BGBCents : Int := 250000

structure EinheitsKGState where
  gfCount : Int
  gfCooperative : Bool
  gfExempt181GmbH : Bool
  gmbhExempt181KG : Bool
  kgKommanditistVollmacht : Bool
  notgfActive : Bool
  contractExecuted : Bool
  pendingDealCents : Int
  totalCostCents : Int
  deriving Repr, DecidableEq, BEq

inductive Action where
  | attemptKommanditistOrganicVote
  | attemptPassiveRep35Abs1S2ActiveVote
  | attemptSelfExemption181
  | executeKGGmbHContract
  | dismissHostileGF
  | appointGFViaVollmacht
  | installEntkopplungsklausel
  | petitionNotgeschaeftsfuehrer29BGB
  | resignSoleGF
  deriving Repr, DecidableEq, BEq

def Action.ofNat? : Nat → Option Action
  | 0 => some .attemptKommanditistOrganicVote
  | 1 => some .attemptPassiveRep35Abs1S2ActiveVote
  | 2 => some .attemptSelfExemption181
  | 3 => some .executeKGGmbHContract
  | 4 => some .dismissHostileGF
  | 5 => some .appointGFViaVollmacht
  | 6 => some .installEntkopplungsklausel
  | 7 => some .petitionNotgeschaeftsfuehrer29BGB
  | 8 => some .resignSoleGF
  | _ => none

inductive LegalError where
  | illegal170HGB
  | illegal35Abs1S2PassivOnly
  | illegal181SelfExemption
  | deadlockFuehrungslos
  | deadlockHostileGF
  | blocked181Mehrvertretung
  | noValidVollmacht
  | noUrgencyFor29BGB
  deriving Repr, DecidableEq, BEq

def LegalError.toNat : LegalError → Nat
  | .illegal170HGB => 0
  | .illegal35Abs1S2PassivOnly => 1
  | .illegal181SelfExemption => 2
  | .deadlockFuehrungslos => 3
  | .deadlockHostileGF => 4
  | .blocked181Mehrvertretung => 5
  | .noValidVollmacht => 6
  | .noUrgencyFor29BGB => 7

instance [DecidableEq ε] [DecidableEq α] : DecidableEq (Except ε α)
  | .ok a, .ok b => if h : a = b then isTrue (h ▸ rfl) else isFalse (fun h' => by cases h'; exact h rfl)
  | .error a, .error b => if h : a = b then isTrue (h ▸ rfl) else isFalse (fun h' => by cases h'; exact h rfl)
  | .ok _, .error _ => isFalse (fun h => by cases h)
  | .error _, .ok _ => isFalse (fun h => by cases h)

def step (s : EinheitsKGState) (a : Action) : Except LegalError EinheitsKGState :=
  match a with
  | .attemptKommanditistOrganicVote =>
      .error .illegal170HGB
  | .attemptPassiveRep35Abs1S2ActiveVote =>
      .error .illegal35Abs1S2PassivOnly
  | .attemptSelfExemption181 =>
      if s.gfCount ≤ 0 && !s.notgfActive then
        .error .deadlockFuehrungslos
      else if !s.gfExempt181GmbH then
        .error .illegal181SelfExemption
      else if !s.gfCooperative && !s.notgfActive then
        .error .deadlockHostileGF
      else
        .ok s
  | .executeKGGmbHContract =>
      if s.gfCount ≤ 0 && !s.notgfActive then
        .error .deadlockFuehrungslos
      else if !s.gfCooperative && !s.notgfActive then
        .error .deadlockHostileGF
      else if !(s.gfExempt181GmbH && s.gmbhExempt181KG) then
        .error .blocked181Mehrvertretung
      else
        .ok { s with contractExecuted := true }
  | .dismissHostileGF =>
      if s.kgKommanditistVollmacht || s.notgfActive then
        .ok { s with gfCount := 1, gfCooperative := true, notgfActive := false }
      else if s.gfCount ≤ 0 then
        .error .deadlockFuehrungslos
      else if !s.gfCooperative then
        .error .deadlockHostileGF
      else
        .ok { s with gfCount := 1, gfCooperative := true }
  | .appointGFViaVollmacht =>
      if s.kgKommanditistVollmacht then
        .ok { s with gfCount := s.gfCount + 1, gfCooperative := true }
      else if s.gfCount ≤ 0 && !s.notgfActive then
        .error .deadlockFuehrungslos
      else
        .error .noValidVollmacht
  | .installEntkopplungsklausel =>
      if s.gfCount ≤ 0 && !s.notgfActive then
        .error .deadlockFuehrungslos
      else if !s.gfCooperative && !s.notgfActive then
        .error .deadlockHostileGF
      else
        .ok { s with
          kgKommanditistVollmacht := true
          gfExempt181GmbH := true
          gmbhExempt181KG := true
          totalCostCents := s.totalCostCents + costEntkopplungPreventiveCents }
  | .petitionNotgeschaeftsfuehrer29BGB =>
      if s.gfCount > 0 && s.gfCooperative then
        .error .noUrgencyFor29BGB
      else if s.notgfActive then
        .ok s
      else
        .ok { s with
          notgfActive := true
          totalCostCents := s.totalCostCents + costNotgf29BGBCents }
  | .resignSoleGF =>
      .ok { s with gfCount := 0, gfCooperative := false, notgfActive := false }

def runTrace (s : EinheitsKGState) : List Action → Except LegalError EinheitsKGState
  | [] => .ok s
  | a :: rest =>
      match step s a with
      | .ok s' => runTrace s' rest
      | .error e => .error e

theorem illegal_170_hgb_always_void :
    ∀ s, step s .attemptKommanditistOrganicVote = .error .illegal170HGB := by
  intro s
  rfl

theorem passive_35_never_active :
    ∀ s, step s .attemptPassiveRep35Abs1S2ActiveVote = .error .illegal35Abs1S2PassivOnly := by
  intro s
  rfl

theorem fuehrungslos_cyclic_deadlock_trap :
    ∀ s, s.gfCount ≤ 0 → s.kgKommanditistVollmacht = false → s.notgfActive = false →
      (∃ e, step s .executeKGGmbHContract = .error e) ∧
      (∃ e, step s .dismissHostileGF = .error e) ∧
      (∃ e, step s .appointGFViaVollmacht = .error e) ∧
      (∃ e, step s .installEntkopplungsklausel = .error e) ∧
      (∃ e, step s .attemptSelfExemption181 = .error e) ∧
      (∃ e, step s .attemptKommanditistOrganicVote = .error e) ∧
      (∃ e, step s .attemptPassiveRep35Abs1S2ActiveVote = .error e) := by
  intro s hgf hvoll hnot
  have hle : decide (s.gfCount ≤ 0) = true := decide_eq_true hgf
  refine ⟨⟨.deadlockFuehrungslos, ?_⟩, ⟨.deadlockFuehrungslos, ?_⟩,
    ⟨.deadlockFuehrungslos, ?_⟩, ⟨.deadlockFuehrungslos, ?_⟩,
    ⟨.deadlockFuehrungslos, ?_⟩, ⟨.illegal170HGB, rfl⟩, ⟨.illegal35Abs1S2PassivOnly, rfl⟩⟩
  all_goals simp [step, hgf, hle, hvoll, hnot]

theorem entkopplungsklausel_survives_resignation :
    ∀ s, s.kgKommanditistVollmacht = true → s.gfExempt181GmbH = true → s.gmbhExempt181KG = true →
      runTrace s [.resignSoleGF, .appointGFViaVollmacht, .executeKGGmbHContract] =
        .ok { s with gfCount := 1, gfCooperative := true, notgfActive := false, contractExecuted := true } := by
  intro s hvoll hgmbh hkg
  simp [runTrace, step, hvoll, hgmbh, hkg]

theorem single_level_181_insufficient :
    ∀ s, s.gfExempt181GmbH = true → s.gmbhExempt181KG = false →
      s.gfCount > 0 → s.gfCooperative = true →
      step s .executeKGGmbHContract = .error .blocked181Mehrvertretung := by
  intro s hgmbh hkg hgf hcoop
  have hnotle : decide (s.gfCount ≤ 0) = false := decide_eq_false (by omega)
  simp [step, hgmbh, hkg, hnotle, hcoop]

end NormVM
