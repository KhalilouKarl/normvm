import NormVM.DeonticCore

-- StBerG § 7 Abs. 3 (Befugnis zu unentgeltlicher geschäftsmäßiger Hilfe an Angehörige): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS7

open NormVM.DeonticCore

/-- Conditions of StBerG § 7 Abs. 3 Satz 1 as Boolean facts about one help relationship. -/
structure Section7Abs3Facts where
  /-- Trigger: Hilfe in Steuersachen wird geschäftsmäßig geleistet. -/
  geschaeftsmaessig : Bool
  /-- Die Hilfe wird unentgeltlich geleistet. -/
  unentgeltlich : Bool
  /-- Die Hilfe wird an Angehörige im Sinne des § 15 AO geleistet. -/
  angehoerige : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no commercial help in tax matters is provided;
    Holds only when the help is free of charge and provided to relatives;
    otherwise Negated. -/
def section7Abs3Verdict (f : Section7Abs3Facts) : StatutoryVerdict :=
  if f.geschaeftsmaessig then
    (if f.unentgeltlich && f.angehoerige then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No commercial help in tax matters: Abs. 3 is not engaged. -/
def factsSilent : Section7Abs3Facts :=
  { geschaeftsmaessig := false, unentgeltlich := false, angehoerige := false }

/-- Free-of-charge commercial help to relatives (all conditions met). -/
def factsHolds : Section7Abs3Facts :=
  { geschaeftsmaessig := true, unentgeltlich := true, angehoerige := true }

/-- Same help to relatives, but charged for. -/
def factsPaid : Section7Abs3Facts :=
  { geschaeftsmaessig := true, unentgeltlich := false, angehoerige := true }

/-- Free-of-charge commercial help, but not to relatives, and charged for. -/
def factsMultiFail : Section7Abs3Facts :=
  { geschaeftsmaessig := true, unentgeltlich := false, angehoerige := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section7Abs3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section7Abs3Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section7Abs3Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the unentgeltlich condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section7Abs3Verdict factsHolds = StatutoryVerdict.holds ∧
    section7Abs3Verdict factsPaid = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 3 Satz 1. -/
theorem holds_requires_all_elements (f : Section7Abs3Facts)
    (h : section7Abs3Verdict f = StatutoryVerdict.holds) :
    f.geschaeftsmaessig = true ∧ f.unentgeltlich = true ∧ f.angehoerige = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no commercial help in tax matters is provided. -/
theorem silent_requires_trigger (f : Section7Abs3Facts)
    (h : section7Abs3Verdict f = StatutoryVerdict.silent) :
    f.geschaeftsmaessig = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS7
