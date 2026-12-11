import NormVM.DeonticCore

-- FamFG § 115 Satz 1 (Zurückweisung verspäteter Angriffs- und Verteidigungsmittel): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS115

open NormVM.DeonticCore

/-- Conditions of FamFG § 115 Satz 1 as Boolean facts about one attack or defence means. -/
structure Section115Facts where
  /-- Trigger: das Angriffs- oder Verteidigungsmittel wurde nicht rechtzeitig vorgebracht. -/
  lateSubmission : Bool
  /-- Die Zulassung würde nach der freien Überzeugung des Gerichts die Erledigung des Verfahrens verzögern. -/
  delaysProceedings : Bool
  /-- Die Verspätung beruht auf grober Nachlässigkeit. -/
  grossNegligence : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the means were submitted in time;
    Holds only when both further conditions of Satz 1 hold; otherwise Negated. -/
def section115Verdict (f : Section115Facts) : StatutoryVerdict :=
  if f.lateSubmission then
    (if f.delaysProceedings && f.grossNegligence
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Means submitted in time: § 115 Satz 1 is not engaged. -/
def factsSilent : Section115Facts :=
  { lateSubmission := false, delaysProceedings := false, grossNegligence := false }

/-- Late means, admission would delay the proceedings, and the lateness is grossly negligent. -/
def factsHolds : Section115Facts :=
  { lateSubmission := true, delaysProceedings := true, grossNegligence := true }

/-- Late means, admission would delay the proceedings, but the lateness is not grossly negligent. -/
def factsNoNegligence : Section115Facts :=
  { lateSubmission := true, delaysProceedings := true, grossNegligence := false }

/-- Late means with several conditions failing. -/
def factsMultiFail : Section115Facts :=
  { lateSubmission := true, delaysProceedings := false, grossNegligence := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section115Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section115Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section115Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the gross-negligence condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section115Verdict factsHolds = StatutoryVerdict.holds ∧
    section115Verdict factsNoNegligence = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and the trigger. -/
theorem holds_requires_all_elements (f : Section115Facts)
    (h : section115Verdict f = StatutoryVerdict.holds) :
    f.lateSubmission = true ∧ f.delaysProceedings = true ∧ f.grossNegligence = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the means were not submitted late. -/
theorem silent_requires_not_late (f : Section115Facts)
    (h : section115Verdict f = StatutoryVerdict.silent) :
    f.lateSubmission = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS115
