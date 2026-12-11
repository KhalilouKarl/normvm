import NormVM.DeonticCore

-- BetrAVG § 1b Abs. 1 Satz 1 (unverfallbare Anwartschaft): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetravgS1b

open NormVM.DeonticCore

/-- Conditions of BetrAVG § 1b Abs. 1 Satz 1 as Boolean facts about one employment relationship. -/
structure Section1bFacts where
  /-- Trigger: das Arbeitsverhältnis vor Eintritt des Versorgungsfalls endet. -/
  employmentEndsBeforeBenefitEvent : Bool
  /-- Nach Vollendung des 21. Lebensjahres. -/
  afterCompleting21Years : Bool
  /-- Die Versorgungszusage hat zu diesem Zeitpunkt mindestens drei Jahre bestanden. -/
  commitmentHeldThreeYears : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the employment does not end before the benefit event;
    Holds only when the age and the three-year conditions both hold as well;
    otherwise Negated. -/
def section1bVerdict (f : Section1bFacts) : StatutoryVerdict :=
  if f.employmentEndsBeforeBenefitEvent then
    (if f.afterCompleting21Years && f.commitmentHeldThreeYears
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No employment end before the benefit event: Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section1bFacts :=
  { employmentEndsBeforeBenefitEvent := false, afterCompleting21Years := false,
    commitmentHeldThreeYears := false }

/-- Employment ends before the benefit event, after 21 years, commitment held for three years. -/
def factsHolds : Section1bFacts :=
  { employmentEndsBeforeBenefitEvent := true, afterCompleting21Years := true,
    commitmentHeldThreeYears := true }

/-- Same as factsHolds, but the employment ends before the 21st year is completed
    and the commitment has not yet lasted three years. -/
def factsMultiFail : Section1bFacts :=
  { employmentEndsBeforeBenefitEvent := true, afterCompleting21Years := false,
    commitmentHeldThreeYears := false }

/-- Same as factsHolds, but the employment ends before the 21st year is completed. -/
def factsBeforeAge21 : Section1bFacts :=
  { employmentEndsBeforeBenefitEvent := true, afterCompleting21Years := false,
    commitmentHeldThreeYears := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section1bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section1bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section1bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the age condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section1bVerdict factsHolds = StatutoryVerdict.holds ∧
    section1bVerdict factsBeforeAge21 = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section1bFacts)
    (h : section1bVerdict f = StatutoryVerdict.holds) :
    f.employmentEndsBeforeBenefitEvent = true ∧ f.afterCompleting21Years = true ∧
    f.commitmentHeldThreeYears = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the employment does not end before the benefit event. -/
theorem silent_requires_no_employment_end (f : Section1bFacts)
    (h : section1bVerdict f = StatutoryVerdict.silent) :
    f.employmentEndsBeforeBenefitEvent = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BetravgS1b
