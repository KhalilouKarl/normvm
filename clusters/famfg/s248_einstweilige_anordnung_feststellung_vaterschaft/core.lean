import NormVM.DeonticCore

-- FamFG § 248 Abs. 1 (Antrag auf einstweilige Anordnung auf Unterhalt gegen einen Mann):
-- admissibility conditions as Boolean facts.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS248

open NormVM.DeonticCore

/-- Conditions of FamFG § 248 Abs. 1 as Boolean facts about one application. -/
structure Section248Facts where
  /-- Trigger: der Antrag nimmt einen Mann auf Zahlung von Unterhalt in Anspruch. -/
  maintenanceClaimAgainstMan : Bool
  /-- Die Vaterschaft des Mannes besteht nicht nach § 1592 Nr. 1 und 2 oder § 1593 BGB. -/
  paternityNotEstablished : Bool
  /-- Ein Verfahren auf Feststellung der Vaterschaft nach § 1600d BGB ist anhängig. -/
  paternityProceedingPending : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the application does not claim maintenance from a man;
    Holds when paternity is not absent under the cited provisions, or a paternity proceeding
    is pending; otherwise Negated. -/
def section248Verdict (f : Section248Facts) : StatutoryVerdict :=
  if f.maintenanceClaimAgainstMan then
    (if !f.paternityNotEstablished || f.paternityProceedingPending
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No maintenance claim against a man: § 248 Abs. 1 is not engaged. -/
def factsSilent : Section248Facts :=
  { maintenanceClaimAgainstMan := false, paternityNotEstablished := false,
    paternityProceedingPending := false }

/-- Claim against a man, paternity absent, and a paternity proceeding is pending. -/
def factsHolds : Section248Facts :=
  { maintenanceClaimAgainstMan := true, paternityNotEstablished := true,
    paternityProceedingPending := true }

/-- Same claim, paternity absent, but no paternity proceeding pending. -/
def factsNegated : Section248Facts :=
  { maintenanceClaimAgainstMan := true, paternityNotEstablished := true,
    paternityProceedingPending := false }

/-- Claim against a man whose paternity is established: no proceeding needed. -/
def factsPaternityEstablished : Section248Facts :=
  { maintenanceClaimAgainstMan := true, paternityNotEstablished := false,
    paternityProceedingPending := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section248Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section248Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section248Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the pending proceeding from absent to present turns
    Negated into Holds (and, from the same claim, the paternity flag decides the verdict). -/
theorem boundary_witness :
    section248Verdict factsNegated = StatutoryVerdict.negated ∧
    section248Verdict { factsNegated with paternityProceedingPending := true }
      = StatutoryVerdict.holds := by
  decide

/-- Boundary on the paternity flag: with no pending proceeding, establishing paternity
    turns Negated into Holds. -/
theorem paternity_boundary_witness :
    section248Verdict factsNegated = StatutoryVerdict.negated ∧
    section248Verdict factsPaternityEstablished = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and the admissibility alternative: either paternity is not
    absent, or a paternity proceeding is pending. -/
theorem holds_requires_admissibility (f : Section248Facts)
    (h : section248Verdict f = StatutoryVerdict.holds) :
    f.maintenanceClaimAgainstMan = true ∧
    (f.paternityNotEstablished = false ∨ f.paternityProceedingPending = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the application does not claim maintenance from a man. -/
theorem silent_requires_no_claim (f : Section248Facts)
    (h : section248Verdict f = StatutoryVerdict.silent) :
    f.maintenanceClaimAgainstMan = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS248
