import NormVM.DeonticCore

-- ZPO § 710 (Ausnahmen von der Sicherheitsleistung des Gläubigers): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS710

open NormVM.DeonticCore

/-- Conditions of ZPO § 710 as Boolean facts about one judgment. -/
structure Section710Facts where
  /-- Trigger: der Gläubiger kann die Sicherheit nach § 709 nicht oder nur unter erheblichen
      Schwierigkeiten leisten. -/
  creditorCannotFurnishSecurity : Bool
  /-- Die Aussetzung der Vollstreckung würde dem Gläubiger einen schwer zu ersetzenden oder
      schwer abzusehenden Nachteil bringen oder wäre aus einem sonstigen Grund unbillig. -/
  suspensionHarmOrUnfair : Bool
  /-- Die Entscheidung erfolgt auf Antrag. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds only when every condition holds;
    otherwise Negated. -/
def section710Verdict (f : Section710Facts) : StatutoryVerdict :=
  if f.creditorCannotFurnishSecurity then
    (if f.suspensionHarmOrUnfair && f.onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 710 is not engaged. -/
def factsSilent : Section710Facts :=
  { creditorCannotFurnishSecurity := false, suspensionHarmOrUnfair := false,
    onApplication := false }

/-- All conditions met. -/
def factsHolds : Section710Facts :=
  { creditorCannotFurnishSecurity := true, suspensionHarmOrUnfair := true,
    onApplication := true }

/-- Trigger present, but neither the harm-or-unfairness condition nor the application holds. -/
def factsMultiFail : Section710Facts :=
  { creditorCannotFurnishSecurity := true, suspensionHarmOrUnfair := false,
    onApplication := false }

/-- Same as factsHolds, but no application was made. -/
def factsNoApplication : Section710Facts :=
  { creditorCannotFurnishSecurity := true, suspensionHarmOrUnfair := true,
    onApplication := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section710Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section710Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section710Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application condition from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section710Verdict factsHolds = StatutoryVerdict.holds ∧
    section710Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 710. -/
theorem holds_requires_all_elements (f : Section710Facts)
    (h : section710Verdict f = StatutoryVerdict.holds) :
    f.creditorCannotFurnishSecurity = true ∧ f.suspensionHarmOrUnfair = true ∧
    f.onApplication = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger_absent (f : Section710Facts)
    (h : section710Verdict f = StatutoryVerdict.silent) :
    f.creditorCannotFurnishSecurity = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS710
