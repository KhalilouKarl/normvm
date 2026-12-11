import NormVM.DeonticCore

-- StVG § 25 Abs. 1 Satz 1 (Fahrverbot): formal conditions of the driving-ban rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StvgS25

open NormVM.DeonticCore

/-- The three conditions of StVG § 25 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Section25Facts where
  /-- E1: gegen die betroffene Person wird eine Geldbuße festgesetzt. -/
  fineImposed : Bool
  /-- E2: die Ordnungswidrigkeit ist nach § 24 Absatz 1. -/
  owUnderS24Abs1 : Bool
  /-- E3: begangen unter grober oder beharrlicher Verletzung der Pflichten eines Kraftfahrzeugführers. -/
  grossOrPersistentViolation : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no fine is imposed (norm not engaged);
    Holds when all three conditions hold; otherwise Negated. -/
def section25Verdict (f : Section25Facts) : StatutoryVerdict :=
  if f.fineImposed then
    (if f.owUnderS24Abs1 && f.grossOrPersistentViolation
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No fine imposed: § 25 Abs. 1 is not engaged. -/
def factsSilent : Section25Facts :=
  { fineImposed := false, owUnderS24Abs1 := false, grossOrPersistentViolation := false }

/-- Fine imposed, but the offence is not qualified by gross or persistent violation. -/
def factsNoQualification : Section25Facts :=
  { fineImposed := true, owUnderS24Abs1 := true, grossOrPersistentViolation := false }

/-- All three conditions hold. -/
def factsAll : Section25Facts :=
  { fineImposed := true, owUnderS24Abs1 := true, grossOrPersistentViolation := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section25Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section25Verdict factsNoQualification = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section25Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the qualification element (E3) turns Holds into Negated. -/
theorem boundary_witness :
    section25Verdict factsAll = StatutoryVerdict.holds ∧
    section25Verdict factsNoQualification = StatutoryVerdict.negated ∧
    factsAll.owUnderS24Abs1 = factsNoQualification.owUnderS24Abs1 ∧
    factsAll.fineImposed = factsNoQualification.fineImposed := by
  decide

/-- Holds forces every condition of § 25 Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section25Facts)
    (h : section25Verdict f = StatutoryVerdict.holds) :
    f.fineImposed = true ∧ f.owUnderS24Abs1 = true ∧
    f.grossOrPersistentViolation = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no fine is imposed. -/
theorem silent_requires_no_fine (f : Section25Facts)
    (h : section25Verdict f = StatutoryVerdict.silent) :
    f.fineImposed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StvgS25
