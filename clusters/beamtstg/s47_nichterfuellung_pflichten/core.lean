import NormVM.DeonticCore

-- BeamtStG § 47 Abs. 1 (Dienstvergehen): formal test of the four conditions of Satz 1 and 2.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BeamtstgS47

open NormVM.DeonticCore

/-- The four conditions of BeamtStG § 47 Abs. 1 as Boolean facts about one conduct. -/
structure Section47Facts where
  /-- E1: Beamtinnen und Beamte (trigger). -/
  isCivilServant : Bool
  /-- E2: die ihnen obliegenden Pflichten verletzen. -/
  dutyViolated : Bool
  /-- E3: schuldhaft. -/
  culpable : Bool
  /-- E4: Verhalten im Dienst, oder außerhalb des Dienstes und in besonderem Maße
      geeignet, das Vertrauen in einer für das Amt bedeutsamen Weise zu beeinträchtigen. -/
  inServiceOrQualified : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is not a civil servant;
    Holds only when all four conditions hold; otherwise Negated. -/
def section47Verdict (f : Section47Facts) : StatutoryVerdict :=
  if f.isCivilServant then
    (if f.dutyViolated && f.culpable && f.inServiceOrQualified
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Non-civil-servant: § 47 Abs. 1 is not engaged. -/
def factsSilent : Section47Facts :=
  { isCivilServant := false, dutyViolated := true, culpable := true, inServiceOrQualified := true }

/-- Off-duty conduct that is not particularly suited to impair trust (E4 fails). -/
def factsNegated : Section47Facts :=
  { isCivilServant := true, dutyViolated := true, culpable := true, inServiceOrQualified := false }

/-- Civil servant, duty violated culpably, in service (all four conditions). -/
def factsHolds : Section47Facts :=
  { isCivilServant := true, dutyViolated := true, culpable := true, inServiceOrQualified := true }

/-- Same as factsHolds except that the violation is not culpable. -/
def factsNotCulpable : Section47Facts :=
  { isCivilServant := true, dutyViolated := true, culpable := false, inServiceOrQualified := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section47Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section47Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section47Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition on one element: culpability flips Holds to Negated. -/
theorem boundary_witness :
    section47Verdict factsHolds = StatutoryVerdict.holds ∧
    section47Verdict factsNotCulpable = StatutoryVerdict.negated ∧
    factsHolds.culpable = true ∧ factsNotCulpable.culpable = false := by
  decide

/-- Holds forces every § 47 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.holds) :
    f.isCivilServant = true ∧ f.dutyViolated = true ∧
    f.culpable = true ∧ f.inServiceOrQualified = true := by
  cases f with
  | mk c d u q => cases c <;> cases d <;> cases u <;> cases q <;> revert h <;> decide

/-- Silent is reached only when the person is not a civil servant. -/
theorem silent_requires_no_civil_servant (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.silent) :
    f.isCivilServant = false := by
  cases f with
  | mk c d u q => cases c <;> cases d <;> cases u <;> cases q <;> revert h <;> decide

end NormVM.Clusters.BeamtstgS47
