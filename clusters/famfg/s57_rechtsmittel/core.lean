import NormVM.DeonticCore

-- FamFG § 57 (Rechtsmittel gegen Entscheidungen der einstweiligen Anordnung in Familiensachen):
-- formal conditions of Abs. 1. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.FamfgS57

open NormVM.DeonticCore

/-- Conditions of FamFG § 57 Abs. 1 as Boolean facts about one decision. -/
structure Section57Facts where
  /-- Trigger: die Entscheidung ergeht in Verfahren der einstweiligen Anordnung in Familiensachen. -/
  eaFamilyDecision : Bool
  /-- Ausnahme Satz 2: das Verfahren ist ein Verfahren nach § 151 Nummer 6 und 7. -/
  verfahren151Nr67 : Bool
  /-- Ausnahme Satz 2: das Gericht des ersten Rechtszugs hat auf Grund mündlicher Erörterung
      über einen der Gegenstände Nummer 1 bis 5 entschieden. -/
  muendlicheErorterungEntscheidung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the decision is not made in an interim-order family
    proceeding; Holds only when neither exception applies; otherwise Negated. -/
def section57Verdict (f : Section57Facts) : StatutoryVerdict :=
  if f.eaFamilyDecision then
    (if !f.verfahren151Nr67 && !f.muendlicheErorterungEntscheidung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an interim-order family decision: § 57 Abs. 1 is not engaged. -/
def factsSilent : Section57Facts :=
  { eaFamilyDecision := false, verfahren151Nr67 := false,
    muendlicheErorterungEntscheidung := false }

/-- Interim-order family decision, no exception applies. -/
def factsHolds : Section57Facts :=
  { eaFamilyDecision := true, verfahren151Nr67 := false,
    muendlicheErorterungEntscheidung := false }

/-- Same as factsHolds, but the oral-discussion exception applies. -/
def factsExcluded : Section57Facts :=
  { eaFamilyDecision := true, verfahren151Nr67 := false,
    muendlicheErorterungEntscheidung := true }

/-- Interim-order family decision in § 151 Nummer 6 and 7 proceedings, both exceptions. -/
def factsMultiFail : Section57Facts :=
  { eaFamilyDecision := true, verfahren151Nr67 := true,
    muendlicheErorterungEntscheidung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section57Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section57Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section57Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the oral-discussion exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section57Verdict factsHolds = StatutoryVerdict.holds ∧
    section57Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of both exceptions. -/
theorem holds_requires_all_elements (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.holds) :
    f.eaFamilyDecision = true ∧ f.verfahren151Nr67 = false ∧
    f.muendlicheErorterungEntscheidung = false := by
  cases f with
  | mk a b c => cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.silent) :
    f.eaFamilyDecision = false := by
  cases f with
  | mk a b c => cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS57
