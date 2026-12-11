import NormVM.DeonticCore

-- EStG § 24b Abs. 1 Satz 1 (Entlastungsbetrag für Alleinerziehende): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS24b

open NormVM.DeonticCore

/-- Conditions of EStG § 24b Abs. 1 Satz 1 as Boolean facts about one taxpayer. -/
structure Section24bFacts where
  /-- Trigger: der Steuerpflichtige ist allein stehend (Abs. 1 Satz 1). -/
  alleinstehend : Bool
  /-- Abs. 1 Satz 1: zu seinem Haushalt gehört mindestens ein Kind. -/
  kindImHaushalt : Bool
  /-- Abs. 1 Satz 1: für dieses Kind steht ihm ein Freibetrag nach § 32 Abs. 6 oder Kindergeld zu. -/
  kindAnspruch : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the taxpayer is not allein stehend;
    Holds only when the household child and the Freibetrag-or-Kindergeld entitlement both hold;
    otherwise Negated. -/
def section24bVerdict (f : Section24bFacts) : StatutoryVerdict :=
  if f.alleinstehend then
    (if f.kindImHaushalt && f.kindAnspruch then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not allein stehend: § 24b Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section24bFacts :=
  { alleinstehend := false, kindImHaushalt := false, kindAnspruch := false }

/-- Allein stehend, child in the household, and Freibetrag or Kindergeld entitlement. -/
def factsHolds : Section24bFacts :=
  { alleinstehend := true, kindImHaushalt := true, kindAnspruch := true }

/-- Same as factsHolds, but the entitlement to Freibetrag or Kindergeld is absent. -/
def factsNoEntitlement : Section24bFacts :=
  { alleinstehend := true, kindImHaushalt := true, kindAnspruch := false }

/-- Allein stehend, but no child belongs to the household and no entitlement exists. -/
def factsMultiFail : Section24bFacts :=
  { alleinstehend := true, kindImHaushalt := false, kindAnspruch := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section24bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section24bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section24bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the entitlement element from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section24bVerdict factsHolds = StatutoryVerdict.holds ∧
    section24bVerdict factsNoEntitlement = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section24bFacts)
    (h : section24bVerdict f = StatutoryVerdict.holds) :
    f.alleinstehend = true ∧ f.kindImHaushalt = true ∧ f.kindAnspruch = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger_absent (f : Section24bFacts)
    (h : section24bVerdict f = StatutoryVerdict.silent) :
    f.alleinstehend = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS24b
