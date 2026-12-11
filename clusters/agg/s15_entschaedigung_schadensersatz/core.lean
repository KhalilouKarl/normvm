import NormVM.DeonticCore

-- AGG § 15 Abs. 1 (Schadensersatz bei Verstoß gegen das Benachteiligungsverbot).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AggS15

open NormVM.DeonticCore

/-- The three conditions of AGG § 15 Abs. 1 as Boolean facts about one case. -/
structure Section15Facts where
  /-- E1 (Auslöser): Verstoß gegen das Benachteiligungsverbot. -/
  violation : Bool
  /-- E2: hierdurch entstandener Schaden. -/
  damage : Bool
  /-- E3 (Ausnahme): Arbeitgeber hat die Pflichtverletzung nicht zu vertreten. -/
  notResponsible : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 15 Abs. 1 verdict. Silent when no violation is present;
    Holds when violation and damage are present and the exception does not apply;
    otherwise Negated. -/
def section15Verdict (f : Section15Facts) : StatutoryVerdict :=
  if f.violation then
    (if f.damage && !f.notResponsible then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No violation at all: § 15 Abs. 1 is not engaged. -/
def factsSilent : Section15Facts :=
  { violation := false, damage := true, notResponsible := false }

/-- Violation with damage, employer responsible (Holds). -/
def factsHolds : Section15Facts :=
  { violation := true, damage := true, notResponsible := false }

/-- Violation without damage (Negated). -/
def factsNoDamage : Section15Facts :=
  { violation := true, damage := false, notResponsible := false }

/-- Violation with damage, but the employer is not responsible (Negated). -/
def factsNotResponsible : Section15Facts :=
  { violation := true, damage := true, notResponsible := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section15Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: damage is missing. -/
theorem negated_witness : section15Verdict factsNoDamage = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: violation and damage, employer responsible. -/
theorem holds_witness : section15Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the exception flag from false to true
    turns Holds into Negated, and the result differs in exactly that element. -/
theorem boundary_witness :
    section15Verdict factsHolds = StatutoryVerdict.holds ∧
    section15Verdict factsNotResponsible = StatutoryVerdict.negated ∧
    factsHolds.damage = factsNotResponsible.damage ∧
    factsHolds.violation = factsNotResponsible.violation ∧
    factsHolds.notResponsible = false ∧ factsNotResponsible.notResponsible = true := by
  decide

/-- Holds forces the violation, the damage, and the absence of the exception. -/
theorem holds_requires_elements (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.holds) :
    f.violation = true ∧ f.damage = true ∧ f.notResponsible = false := by
  cases f with
  | mk v d n =>
    cases v <;> cases d <;> cases n <;> revert h <;> decide

/-- Silent is reached only when no violation is present. -/
theorem silent_requires_no_violation (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.silent) :
    f.violation = false := by
  cases f with
  | mk v d n =>
    cases v <;> cases d <;> cases n <;> revert h <;> decide

end NormVM.Clusters.AggS15
