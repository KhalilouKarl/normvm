import NormVM.DeonticCore

-- AktG § 41 Abs. 2 Satz 1 (Schuldübernahme einer vor der Eintragung eingegangenen Verpflichtung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS41

open NormVM.DeonticCore

/-- Conditions of AktG § 41 Abs. 2 Satz 1 as Boolean facts about one takeover. -/
structure Abs2Facts where
  /-- Trigger: die Gesellschaft übernimmt die Verpflichtung durch Vertrag mit dem Schuldner. -/
  takeoverByContract : Bool
  /-- Die Schuldübernahme ist binnen drei Monaten nach der Eintragung vereinbart. -/
  agreedWithinThreeMonths : Bool
  /-- Die Schuldübernahme wird dem Gläubiger von der Gesellschaft oder dem Schuldner mitgeteilt. -/
  creditorNotified : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no takeover by contract occurs; Holds only when
    the takeover is agreed in time and notified; otherwise Negated. -/
def abs2Verdict (f : Abs2Facts) : StatutoryVerdict :=
  if f.takeoverByContract then
    (if f.agreedWithinThreeMonths && f.creditorNotified
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No takeover by contract: § 41 Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Abs2Facts :=
  { takeoverByContract := false, agreedWithinThreeMonths := false, creditorNotified := false }

/-- Takeover agreed within three months and notified to the creditor (all conditions met). -/
def factsHolds : Abs2Facts :=
  { takeoverByContract := true, agreedWithinThreeMonths := true, creditorNotified := true }

/-- Same as factsHolds, but the takeover is agreed only after the three-month period. -/
def factsLate : Abs2Facts :=
  { takeoverByContract := true, agreedWithinThreeMonths := false, creditorNotified := true }

/-- Takeover with several conditions failing (late and not notified). -/
def factsMultiFail : Abs2Facts :=
  { takeoverByContract := true, agreedWithinThreeMonths := false, creditorNotified := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : abs2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : abs2Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : abs2Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the three-month condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    abs2Verdict factsHolds = StatutoryVerdict.holds ∧
    abs2Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Abs2Facts)
    (h : abs2Verdict f = StatutoryVerdict.holds) :
    f.takeoverByContract = true ∧ f.agreedWithinThreeMonths = true ∧
    f.creditorNotified = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no takeover by contract occurs. -/
theorem silent_requires_no_trigger (f : Abs2Facts)
    (h : abs2Verdict f = StatutoryVerdict.silent) :
    f.takeoverByContract = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS41
