import NormVM.DeonticCore

-- VwVfG § 75a Abs. 1 (Außerkrafttreten des Plans): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS75a

open NormVM.DeonticCore

/-- Conditions of VwVfG § 75a Abs. 1 as Boolean facts about one plan. -/
structure Section75aFacts where
  /-- Trigger: der Plan ist unanfechtbar geworden (Beginn der Zehnjahresfrist). -/
  planUnappealable : Bool
  /-- Satz 1: mit der Durchführung des Plans ist innerhalb von zehn Jahren nicht begonnen worden. -/
  implementationNotBegunWithinTenYears : Bool
  /-- Satz 2: Ausnahme, der Plan ist zuvor auf Antrag des Trägers des Vorhabens um insgesamt höchstens fünf Jahre verlängert worden. -/
  extendedOnApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the plan is not yet unappealable;
    Holds only when the ten-year period has run without start and the extension exception is absent;
    otherwise Negated. -/
def section75aVerdict (f : Section75aFacts) : StatutoryVerdict :=
  if f.planUnappealable then
    (if f.implementationNotBegunWithinTenYears && !f.extendedOnApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Plan not yet unappealable: § 75a Abs. 1 is not engaged. -/
def factsSilent : Section75aFacts :=
  { planUnappealable := false, implementationNotBegunWithinTenYears := false,
    extendedOnApplication := false }

/-- Plan unappealable, no implementation within ten years, no extension (all conditions met). -/
def factsHolds : Section75aFacts :=
  { planUnappealable := true, implementationNotBegunWithinTenYears := true,
    extendedOnApplication := false }

/-- Same as factsHolds, but the extension on application applies. -/
def factsExtended : Section75aFacts :=
  { planUnappealable := true, implementationNotBegunWithinTenYears := true,
    extendedOnApplication := true }

/-- Plan unappealable, implementation has begun within ten years, and an extension applies. -/
def factsMultiFail : Section75aFacts :=
  { planUnappealable := true, implementationNotBegunWithinTenYears := false,
    extendedOnApplication := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section75aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section75aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section75aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the extension exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section75aVerdict factsHolds = StatutoryVerdict.holds ∧
    section75aVerdict factsExtended = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the absence of the extension exception. -/
theorem holds_requires_all_elements (f : Section75aFacts)
    (h : section75aVerdict f = StatutoryVerdict.holds) :
    f.planUnappealable = true ∧ f.implementationNotBegunWithinTenYears = true ∧
    f.extendedOnApplication = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the plan is not yet unappealable. -/
theorem silent_requires_unappealable (f : Section75aFacts)
    (h : section75aVerdict f = StatutoryVerdict.silent) :
    f.planUnappealable = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS75a
