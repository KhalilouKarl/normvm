import NormVM.DeonticCore

-- MuSchG § 3 Abs. 1 (Schutzfrist vor der Entbindung): formal definition and week-count boundary.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.MuschgS3Schutzfristen

open NormVM.DeonticCore

/-- Inputs for one employment situation under § 3 Abs. 1 Satz 1. -/
structure SchutzfristFacts where
  /-- Scope: the employee is a pregnant woman employed by the employer. -/
  pregnantEmployee : Bool
  /-- Whole weeks remaining until the expected day of birth, as certified (negative after birth). -/
  weeksUntilExpectedBirth : Int
  /-- The employee has expressly declared willingness to work (ausdrückliche Bereitschaftserklärung). -/
  consentToWork : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the employee is not a pregnant woman in scope;
    Holds when she is within the last six weeks before the expected birth and has not
    expressly consented to work; otherwise Negated. -/
def schutzfristVerdict (f : SchutzfristFacts) : StatutoryVerdict :=
  if f.pregnantEmployee then
    (if decide (0 ≤ f.weeksUntilExpectedBirth) && decide (f.weeksUntilExpectedBirth ≤ 6) && !f.consentToWork
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Out of scope: not a pregnant employee. -/
def factsSilent : SchutzfristFacts :=
  { pregnantEmployee := false, weeksUntilExpectedBirth := 3, consentToWork := false }

/-- Pregnant employee, six weeks before birth, but she has expressly declared willingness to work. -/
def factsNegated : SchutzfristFacts :=
  { pregnantEmployee := true, weeksUntilExpectedBirth := 3, consentToWork := true }

/-- Pregnant employee, three weeks before the expected birth, no consent. -/
def factsHolds : SchutzfristFacts :=
  { pregnantEmployee := true, weeksUntilExpectedBirth := 3, consentToWork := false }

/-- Boundary: exactly six weeks before the expected birth, no consent. -/
def factsAtLimit : SchutzfristFacts :=
  { pregnantEmployee := true, weeksUntilExpectedBirth := 6, consentToWork := false }

/-- Boundary: seven weeks before the expected birth, outside the six-week period. -/
def factsOneWeekAbove : SchutzfristFacts :=
  { pregnantEmployee := true, weeksUntilExpectedBirth := 7, consentToWork := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : schutzfristVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: express consent to work removes the prohibition. -/
theorem negated_witness : schutzfristVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: three weeks before the expected birth without consent. -/
theorem holds_witness : schutzfristVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the six-week limit: six weeks before birth (Holds) versus seven weeks (Negated). -/
theorem boundary_witness :
    factsOneWeekAbove.weeksUntilExpectedBirth = factsAtLimit.weeksUntilExpectedBirth + 1 ∧
    schutzfristVerdict factsAtLimit = StatutoryVerdict.holds ∧
    schutzfristVerdict factsOneWeekAbove = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.MuschgS3Schutzfristen
