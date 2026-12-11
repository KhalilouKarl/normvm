import NormVM.DeonticCore

-- BetrAVG § 1 Abs. 1 (Zusage des Arbeitgebers auf betriebliche Altersversorgung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetravgS1

open NormVM.DeonticCore

/-- The four elements of BetrAVG § 1 Abs. 1 as Boolean facts about one commitment. -/
structure Section1Facts where
  /-- E1: Leistungen der Alters-, Invaliditäts- oder Hinterbliebenenversorgung. -/
  benefitTypeOldAgeDisabilitySurvivor : Bool
  /-- E2: aus Anlass seines Arbeitsverhältnisses. -/
  employmentRelated : Bool
  /-- E3: einem Arbeitnehmer. -/
  recipientIsEmployee : Bool
  /-- E4: vom Arbeitgeber zugesagt. -/
  promisedByEmployer : Bool
  deriving DecidableEq, Repr

/-- Number of the four § 1 Abs. 1 elements that hold (0 to 4). -/
def Section1Facts.satisfiedCount (f : Section1Facts) : Nat :=
  cond f.benefitTypeOldAgeDisabilitySurvivor 1 0 + cond f.employmentRelated 1 0
    + cond f.recipientIsEmployee 1 0 + cond f.promisedByEmployer 1 0

/-- Three-valued § 1 Abs. 1 verdict. Silent when no employer promise is present;
    Holds only when all four elements hold; otherwise Negated. -/
def section1Verdict (f : Section1Facts) : StatutoryVerdict :=
  if f.promisedByEmployer then
    (if f.benefitTypeOldAgeDisabilitySurvivor && f.employmentRelated && f.recipientIsEmployee
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No employer promise at all: § 1 Abs. 1 is not engaged. -/
def factsSilent : Section1Facts :=
  { benefitTypeOldAgeDisabilitySurvivor := false, employmentRelated := false,
    recipientIsEmployee := false, promisedByEmployer := false }

/-- Promise by the employer for a benefit that is not linked to the employment relationship (3 of 4). -/
def factsNotEmploymentRelated : Section1Facts :=
  { benefitTypeOldAgeDisabilitySurvivor := true, employmentRelated := false,
    recipientIsEmployee := true, promisedByEmployer := true }

/-- Employer promise of an old-age, disability or survivor benefit to an employee (4 of 4). -/
def factsCommitment : Section1Facts :=
  { benefitTypeOldAgeDisabilitySurvivor := true, employmentRelated := true,
    recipientIsEmployee := true, promisedByEmployer := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section1Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a promise that is not made because of the employment relationship. -/
theorem negated_witness : section1Verdict factsNotEmploymentRelated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an employer promise of a benefit to an employee in connection with employment. -/
theorem holds_witness : section1Verdict factsCommitment = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 3 versus 4 satisfied elements:
    adding the employment connection flips Negated to Holds. -/
theorem boundary_witness :
    factsNotEmploymentRelated.satisfiedCount = 3 ∧ factsCommitment.satisfiedCount = 4 ∧
    section1Verdict factsNotEmploymentRelated = StatutoryVerdict.negated ∧
    section1Verdict factsCommitment = StatutoryVerdict.holds ∧
    factsCommitment.satisfiedCount = factsNotEmploymentRelated.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 1 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section1Facts)
    (h : section1Verdict f = StatutoryVerdict.holds) :
    f.benefitTypeOldAgeDisabilitySurvivor = true ∧ f.employmentRelated = true ∧
    f.recipientIsEmployee = true ∧ f.promisedByEmployer = true := by
  cases f with
  | mk b e r p =>
    cases b <;> cases e <;> cases r <;> cases p <;> revert h <;> decide

/-- Silent is reached only when no employer promise is present. -/
theorem silent_requires_no_promise (f : Section1Facts)
    (h : section1Verdict f = StatutoryVerdict.silent) :
    f.promisedByEmployer = false := by
  cases f with
  | mk b e r p =>
    cases b <;> cases e <;> cases r <;> cases p <;> revert h <;> decide

end NormVM.Clusters.BetravgS1
