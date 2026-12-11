import NormVM.DeonticCore

-- AktG § 70 Satz 1 (Gleichstellung eines Anspruchs auf Übereignung mit dem Eigentum an der Aktie): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS70

open NormVM.DeonticCore

/-- Conditions of AktG § 70 Satz 1 as Boolean facts about one shareholder position. -/
structure Section70Facts where
  /-- Trigger: die Ausübung von Rechten aus der Aktie ist davon abhängig, dass der Aktionär
      während eines bestimmten Zeitraums Inhaber der Aktie gewesen ist. -/
  holdingPeriodRequired : Bool
  /-- Ein Anspruch auf Übereignung ist vorhanden. -/
  transferClaimHeld : Bool
  /-- Der Anspruch besteht gegen ein Kreditinstitut, Finanzdienstleistungsinstitut,
      Wertpapierinstitut oder ein nach § 53 KWG tätiges Unternehmen. -/
  obligorListedInstitution : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the holding period is not required;
    Holds only when the transfer claim is held against a listed institution;
    otherwise Negated. -/
def section70Verdict (f : Section70Facts) : StatutoryVerdict :=
  if f.holdingPeriodRequired then
    (if f.transferClaimHeld && f.obligorListedInstitution
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No holding-period dependency: § 70 Satz 1 is not engaged. -/
def factsSilent : Section70Facts :=
  { holdingPeriodRequired := false, transferClaimHeld := false, obligorListedInstitution := false }

/-- Holding-period dependency, transfer claim held against a listed institution. -/
def factsHolds : Section70Facts :=
  { holdingPeriodRequired := true, transferClaimHeld := true, obligorListedInstitution := true }

/-- Same as factsHolds, but the claim lies against an obligor that is not a listed institution. -/
def factsNoListedObligor : Section70Facts :=
  { holdingPeriodRequired := true, transferClaimHeld := true, obligorListedInstitution := false }

/-- Holding-period dependency, but no transfer claim and no listed obligor. -/
def factsMultiFail : Section70Facts :=
  { holdingPeriodRequired := true, transferClaimHeld := false, obligorListedInstitution := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section70Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section70Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section70Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the obligor element from listed to not listed turns Holds into Negated. -/
theorem boundary_witness :
    section70Verdict factsHolds = StatutoryVerdict.holds ∧
    section70Verdict factsNoListedObligor = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element of Satz 1. -/
theorem holds_requires_all_elements (f : Section70Facts)
    (h : section70Verdict f = StatutoryVerdict.holds) :
    f.holdingPeriodRequired = true ∧ f.transferClaimHeld = true ∧
    f.obligorListedInstitution = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the holding-period dependency is absent. -/
theorem silent_requires_no_trigger (f : Section70Facts)
    (h : section70Verdict f = StatutoryVerdict.silent) :
    f.holdingPeriodRequired = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS70
