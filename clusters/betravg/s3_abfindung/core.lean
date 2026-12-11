import NormVM.DeonticCore

-- BetrAVG § 3 Abs. 2a Satz 1 (Abfindung einer Anwartschaft mit Zustimmung des Arbeitnehmers): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetravgS3

open NormVM.DeonticCore

/-- Conditions of BetrAVG § 3 Abs. 2a Satz 1 as Boolean facts about one settlement. -/
structure Abs2aFacts where
  /-- Trigger: der Arbeitnehmer stimmt der Abfindung zu. -/
  consentGiven : Bool
  /-- Monatsbetrag der laufenden Leistung würde bei Erreichen der Altersgrenze 2 vom Hundert
      nicht übersteigen (bei Kapitalleistungen 24 Zehntel der monatlichen Bezugsgröße). -/
  monthlyBenefitWithinLimit : Bool
  /-- Der Abfindungsbetrag wird unmittelbar zur Zahlung von Beiträgen zur gesetzlichen
      Rentenversicherung verwendet. -/
  proceedsToContributions : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no consent is given; Holds only when both further
    conditions hold as well; otherwise Negated. -/
def abs2aVerdict (f : Abs2aFacts) : StatutoryVerdict :=
  if f.consentGiven then
    (if f.monthlyBenefitWithinLimit && f.proceedsToContributions
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No consent: Abs. 2a is not engaged. -/
def factsSilent : Abs2aFacts :=
  { consentGiven := false, monthlyBenefitWithinLimit := false, proceedsToContributions := false }

/-- Consent given, and all conditions met. -/
def factsHolds : Abs2aFacts :=
  { consentGiven := true, monthlyBenefitWithinLimit := true, proceedsToContributions := true }

/-- Same as factsHolds, but the monthly-benefit condition is not met. -/
def factsMonthlyExceeded : Abs2aFacts :=
  { consentGiven := true, monthlyBenefitWithinLimit := false, proceedsToContributions := true }

/-- Consent given, with several conditions failing. -/
def factsMultiFail : Abs2aFacts :=
  { consentGiven := true, monthlyBenefitWithinLimit := false, proceedsToContributions := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : abs2aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : abs2aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : abs2aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the monthly-benefit condition from met to not met turns Holds
    into Negated. -/
theorem boundary_witness :
    abs2aVerdict factsHolds = StatutoryVerdict.holds ∧
    abs2aVerdict factsMonthlyExceeded = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2a Satz 1. -/
theorem holds_requires_all_elements (f : Abs2aFacts)
    (h : abs2aVerdict f = StatutoryVerdict.holds) :
    f.consentGiven = true ∧ f.monthlyBenefitWithinLimit = true ∧
    f.proceedsToContributions = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no consent is given. -/
theorem silent_requires_no_consent (f : Abs2aFacts)
    (h : abs2aVerdict f = StatutoryVerdict.silent) :
    f.consentGiven = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BetravgS3
