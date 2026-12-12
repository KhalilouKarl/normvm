import NormVM.DeonticCore

-- FamFG § 48 Abs. 1 (Aufhebung oder Abänderung einer Endentscheidung mit Dauerwirkung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS48

open NormVM.DeonticCore

/-- Conditions of FamFG § 48 Abs. 1 as Boolean facts about one decision. -/
structure Section48Facts where
  /-- Trigger: Gegenstand ist eine rechtskräftige Endentscheidung mit Dauerwirkung. -/
  finalPermanentDecision : Bool
  /-- Satz 1: sich die Sach- oder Rechtslage nachträglich wesentlich geändert hat. -/
  substantialChange : Bool
  /-- Satz 2: nicht nur auf Antrag eingeleitetes Verfahren, oder ein Antrag liegt vor. -/
  applicationRequirementMet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no final decision with lasting effect is at issue;
    Holds only when the change condition and the application requirement both hold;
    otherwise Negated. -/
def section48Verdict (f : Section48Facts) : StatutoryVerdict :=
  if f.finalPermanentDecision then
    (if f.substantialChange && f.applicationRequirementMet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No final decision with lasting effect: § 48 Abs. 1 is not engaged. -/
def factsSilent : Section48Facts :=
  { finalPermanentDecision := false, substantialChange := false,
    applicationRequirementMet := false }

/-- Final decision with lasting effect, material change, and the application requirement met. -/
def factsHolds : Section48Facts :=
  { finalPermanentDecision := true, substantialChange := true,
    applicationRequirementMet := true }

/-- Same as factsHolds, but no material change. -/
def factsNoChange : Section48Facts :=
  { finalPermanentDecision := true, substantialChange := false,
    applicationRequirementMet := true }

/-- Several conditions failing: no material change and no application requirement. -/
def factsMultiFail : Section48Facts :=
  { finalPermanentDecision := true, substantialChange := false,
    applicationRequirementMet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section48Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section48Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section48Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the material-change condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section48Verdict factsHolds = StatutoryVerdict.holds ∧
    section48Verdict factsNoChange = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the material change and the application requirement. -/
theorem holds_requires_all_elements (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.holds) :
    f.finalPermanentDecision = true ∧ f.substantialChange = true ∧
    f.applicationRequirementMet = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no final decision with lasting effect is at issue. -/
theorem silent_requires_trigger_absent (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.silent) :
    f.finalPermanentDecision = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS48
