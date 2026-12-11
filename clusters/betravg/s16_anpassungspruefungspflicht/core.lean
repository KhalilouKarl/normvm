import NormVM.DeonticCore

-- BetrAVG § 16 Abs. 1 Satz 1: duty to review occupational pension benefits every three years.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetravgS16

open NormVM.DeonticCore

/-- The three § 16 Abs. 1 elements as Boolean facts about one pension arrangement. -/
structure Section16Facts where
  /-- E1: laufende Leistungen der betrieblichen Altersversorgung bestehen. -/
  ongoingPensionBenefits : Bool
  /-- E2: der Arbeitgeber ist der Verpflichtete. -/
  employerIsObligor : Bool
  /-- E3: der Dreijahreszeitraum (alle drei Jahre) ist erreicht. -/
  threeYearIntervalReached : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 16 Abs. 1 elements that hold (0 to 3). -/
def Section16Facts.satisfiedCount (f : Section16Facts) : Nat :=
  cond f.ongoingPensionBenefits 1 0 + cond f.employerIsObligor 1 0
    + cond f.threeYearIntervalReached 1 0

/-- Three-valued § 16 Abs. 1 verdict. Silent when no ongoing benefits exist;
    Holds only when all three elements hold; otherwise Negated. -/
def section16Verdict (f : Section16Facts) : StatutoryVerdict :=
  if f.ongoingPensionBenefits then
    (if f.employerIsObligor && f.threeYearIntervalReached
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No ongoing benefits: § 16 Abs. 1 is not engaged. -/
def factsSilent : Section16Facts :=
  { ongoingPensionBenefits := false, employerIsObligor := false,
    threeYearIntervalReached := false }

/-- Engaged, but the three-year interval has not been reached (2 of 3). -/
def factsNotDue : Section16Facts :=
  { ongoingPensionBenefits := true, employerIsObligor := true,
    threeYearIntervalReached := false }

/-- Engaged, all three elements hold (3 of 3). -/
def factsDue : Section16Facts :=
  { ongoingPensionBenefits := true, employerIsObligor := true,
    threeYearIntervalReached := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section16Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the interval is not yet reached. -/
theorem negated_witness : section16Verdict factsNotDue = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements hold. -/
theorem holds_witness : section16Verdict factsDue = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: adding the reached three-year interval flips Negated to Holds. -/
theorem boundary_witness :
    factsNotDue.satisfiedCount = 2 ∧ factsDue.satisfiedCount = 3 ∧
    section16Verdict factsNotDue = StatutoryVerdict.negated ∧
    section16Verdict factsDue = StatutoryVerdict.holds ∧
    factsDue.satisfiedCount = factsNotDue.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 16 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section16Facts)
    (h : section16Verdict f = StatutoryVerdict.holds) :
    f.ongoingPensionBenefits = true ∧ f.employerIsObligor = true ∧
    f.threeYearIntervalReached = true := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

/-- Silent is reached only when no ongoing benefits exist. -/
theorem silent_requires_no_benefits (f : Section16Facts)
    (h : section16Verdict f = StatutoryVerdict.silent) :
    f.ongoingPensionBenefits = false := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

end NormVM.Clusters.BetravgS16
