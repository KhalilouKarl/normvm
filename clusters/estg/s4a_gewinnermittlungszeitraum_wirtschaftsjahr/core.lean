import NormVM.DeonticCore

-- EStG § 4a Abs. 1 Satz 2 Nr. 2 zweiter Satz (Umstellung des Wirtschaftsjahres).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS4a

open NormVM.DeonticCore

/-- Conditions of EStG § 4a Abs. 1 Satz 2 Nr. 2 (second sentence) as Boolean facts. -/
structure Section4aFacts where
  /-- Trigger: das Wirtschaftsjahr wird auf einen vom Kalenderjahr abweichenden Zeitraum umgestellt. -/
  umstellungWirtschaftsjahr : Bool
  /-- Scope of Nr. 2: die Firma des Gewerbetreibenden ist im Handelsregister eingetragen. -/
  firmaImHandelsregister : Bool
  /-- Condition: die Umstellung wird im Einvernehmen mit dem Finanzamt vorgenommen. -/
  einvernehmenFinanzamt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no change of the Wirtschaftsjahr occurs;
    Holds only when the change is made with the registered Firma and in agreement with the Finanzamt;
    otherwise Negated. -/
def section4aVerdict (f : Section4aFacts) : StatutoryVerdict :=
  if f.umstellungWirtschaftsjahr then
    (if f.firmaImHandelsregister && f.einvernehmenFinanzamt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No change of the Wirtschaftsjahr: the second sentence is not engaged. -/
def factsSilent : Section4aFacts :=
  { umstellungWirtschaftsjahr := false, firmaImHandelsregister := false,
    einvernehmenFinanzamt := false }

/-- Change of the Wirtschaftsjahr by a registered Firma, in agreement with the Finanzamt. -/
def factsHolds : Section4aFacts :=
  { umstellungWirtschaftsjahr := true, firmaImHandelsregister := true,
    einvernehmenFinanzamt := true }

/-- Same as factsHolds, but no agreement with the Finanzamt. -/
def factsNoEinvernehmen : Section4aFacts :=
  { umstellungWirtschaftsjahr := true, firmaImHandelsregister := true,
    einvernehmenFinanzamt := false }

/-- Change of the Wirtschaftsjahr with several conditions failing. -/
def factsMultiFail : Section4aFacts :=
  { umstellungWirtschaftsjahr := true, firmaImHandelsregister := false,
    einvernehmenFinanzamt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Einvernehmen from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section4aVerdict factsHolds = StatutoryVerdict.holds ∧
    section4aVerdict factsNoEinvernehmen = StatutoryVerdict.negated := by
  decide

/-- Holds forces the change, the registered Firma and the Einvernehmen. -/
theorem holds_requires_all_elements (f : Section4aFacts)
    (h : section4aVerdict f = StatutoryVerdict.holds) :
    f.umstellungWirtschaftsjahr = true ∧ f.firmaImHandelsregister = true ∧
    f.einvernehmenFinanzamt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no change of the Wirtschaftsjahr occurs. -/
theorem silent_requires_no_change (f : Section4aFacts)
    (h : section4aVerdict f = StatutoryVerdict.silent) :
    f.umstellungWirtschaftsjahr = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS4a
