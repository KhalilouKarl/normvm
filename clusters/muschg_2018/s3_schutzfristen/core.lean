import NormVM.DeonticCore

-- MuSchG § 3 Abs. 1 (Schutzfrist vor der Entbindung): formal definition and day-count boundary.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.MuschgS3Schutzfristen

open NormVM.DeonticCore

/-- Inputs for one employment situation under § 3 Abs. 1 Satz 1. -/
structure SchutzfristFacts where
  /-- Scope: the employee is a pregnant woman employed by the employer. -/
  pregnantEmployee : Bool
  /-- Calendar days until the expected day of birth, as certified: 0 is the expected day,
      positive values are days before it, negative values are days after it. -/
  daysUntilExpectedBirth : Int
  /-- The employee has expressly declared willingness to work (ausdrückliche Bereitschaftserklärung). -/
  consentToWork : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the employee is not a pregnant woman in scope;
    Holds when she is within the last 42 days (six weeks) before the expected birth,
    counting the expected day itself, and has not expressly consented to work;
    otherwise Negated. -/
def schutzfristVerdict (f : SchutzfristFacts) : StatutoryVerdict :=
  if f.pregnantEmployee then
    (if decide (0 ≤ f.daysUntilExpectedBirth) && decide (f.daysUntilExpectedBirth ≤ 42) && !f.consentToWork
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Out of scope: not a pregnant employee. -/
def factsSilent : SchutzfristFacts :=
  { pregnantEmployee := false, daysUntilExpectedBirth := 21, consentToWork := false }

/-- Pregnant employee within the six-week period, but she has expressly declared willingness to work. -/
def factsNegated : SchutzfristFacts :=
  { pregnantEmployee := true, daysUntilExpectedBirth := 21, consentToWork := true }

/-- Pregnant employee, 21 days (three weeks) before the expected birth, no consent. -/
def factsHolds : SchutzfristFacts :=
  { pregnantEmployee := true, daysUntilExpectedBirth := 21, consentToWork := false }

/-- Boundary: exactly 42 days (six weeks) before the expected birth, no consent. -/
def factsAtLimit : SchutzfristFacts :=
  { pregnantEmployee := true, daysUntilExpectedBirth := 42, consentToWork := false }

/-- Boundary: 43 days before the expected birth, one day outside the six-week period, no consent. -/
def factsOneDayAbove : SchutzfristFacts :=
  { pregnantEmployee := true, daysUntilExpectedBirth := 43, consentToWork := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : schutzfristVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: express consent to work removes the prohibition. -/
theorem negated_witness : schutzfristVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: 21 days before the expected birth without consent. -/
theorem holds_witness : schutzfristVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the six-week limit: 42 days before birth (Holds) versus 43 days (Negated). -/
theorem boundary_witness :
    factsOneDayAbove.daysUntilExpectedBirth = factsAtLimit.daysUntilExpectedBirth + 1 ∧
    schutzfristVerdict factsAtLimit = StatutoryVerdict.holds ∧
    schutzfristVerdict factsOneDayAbove = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.MuschgS3Schutzfristen
