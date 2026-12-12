import NormVM.DeonticCore

-- FamFG § 64 Abs. 2 (form of the Beschwerde): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS64

open NormVM.DeonticCore

/-- Conditions of FamFG § 64 Abs. 2 Satz 1 and Satz 3 as Boolean facts about one appeal. -/
structure Section64Facts where
  /-- Trigger: die Beschwerde wird durch Einreichung einer Beschwerdeschrift eingelegt. -/
  writtenPleadingFiled : Bool
  /-- Satz 1: die Beschwerdeschrift ist vom Beschwerdeführer oder seinem Bevollmächtigten unterzeichnet. -/
  signedByAppellantOrAgent : Bool
  /-- Satz 3: Bezeichnung des angefochtenen Beschlusses und Erklärung der Beschwerde. -/
  designationAndDeclarationPresent : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the appeal is not filed by a written pleading;
    Holds only when the pleading is signed and states the decision and the declaration;
    otherwise Negated. -/
def section64Verdict (f : Section64Facts) : StatutoryVerdict :=
  if f.writtenPleadingFiled then
    (if f.signedByAppellantOrAgent && f.designationAndDeclarationPresent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Appeal filed zur Niederschrift, no written pleading: § 64 Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section64Facts :=
  { writtenPleadingFiled := false, signedByAppellantOrAgent := false,
    designationAndDeclarationPresent := false }

/-- Written pleading, signed, with designation and declaration (all conditions met). -/
def factsHolds : Section64Facts :=
  { writtenPleadingFiled := true, signedByAppellantOrAgent := true,
    designationAndDeclarationPresent := true }

/-- Same as factsHolds, but the pleading is not signed. -/
def factsUnsigned : Section64Facts :=
  { writtenPleadingFiled := true, signedByAppellantOrAgent := false,
    designationAndDeclarationPresent := true }

/-- Written pleading with several conditions failing. -/
def factsMultiFail : Section64Facts :=
  { writtenPleadingFiled := true, signedByAppellantOrAgent := false,
    designationAndDeclarationPresent := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section64Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section64Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section64Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the signature from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section64Verdict factsHolds = StatutoryVerdict.holds ∧
    section64Verdict factsUnsigned = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1 and Satz 3 together with the written filing. -/
theorem holds_requires_all_elements (f : Section64Facts)
    (h : section64Verdict f = StatutoryVerdict.holds) :
    f.writtenPleadingFiled = true ∧ f.signedByAppellantOrAgent = true ∧
    f.designationAndDeclarationPresent = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the appeal is not filed by a written pleading. -/
theorem silent_requires_no_written_pleading (f : Section64Facts)
    (h : section64Verdict f = StatutoryVerdict.silent) :
    f.writtenPleadingFiled = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS64
