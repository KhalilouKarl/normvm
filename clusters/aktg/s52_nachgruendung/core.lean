import NormVM.DeonticCore

-- AktG § 52 Abs. 1 (Nachgründung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS52

open NormVM.DeonticCore

/-- Conditions of AktG § 52 Abs. 1 Satz 1 (plus the Abs. 9 exception) as Boolean facts about one contract. -/
structure Section52Facts where
  /-- Trigger: Vertrag, nach dem die Gesellschaft Anlagen oder andere Vermögensgegenstände erwerben soll. -/
  acquisitionContract : Bool
  /-- Vertragspartner ist ein Gründer oder ein mit mehr als 10 vom Hundert des Grundkapitals beteiligter Aktionär. -/
  counterpartyFounderOrMajorShareholder : Bool
  /-- Vergütung übersteigt den zehnten Teil des Grundkapitals. -/
  compensationExceedsTenthOfCapital : Bool
  /-- Vertragsschluss in den ersten zwei Jahren seit der Eintragung der Gesellschaft. -/
  concludedWithinFirstTwoYears : Bool
  /-- Abs. 9: Erwerb im Rahmen der laufenden Geschäfte, in der Zwangsvollstreckung oder an der Börse. -/
  excludedAbs9Case : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the contract is not an acquisition contract;
    Holds only when every condition holds and the Abs. 9 exception is absent;
    otherwise Negated. -/
def section52Verdict (f : Section52Facts) : StatutoryVerdict :=
  if f.acquisitionContract then
    (if f.counterpartyFounderOrMajorShareholder && f.compensationExceedsTenthOfCapital
        && f.concludedWithinFirstTwoYears && !f.excludedAbs9Case
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No acquisition contract: AktG § 52 Abs. 1 is not engaged. -/
def factsSilent : Section52Facts :=
  { acquisitionContract := false, counterpartyFounderOrMajorShareholder := false,
    compensationExceedsTenthOfCapital := false, concludedWithinFirstTwoYears := false,
    excludedAbs9Case := false }

/-- Acquisition contract with founder counterparty, compensation above one tenth of the capital,
    concluded in the first two years, no Abs. 9 exception (all conditions met). -/
def factsHolds : Section52Facts :=
  { acquisitionContract := true, counterpartyFounderOrMajorShareholder := true,
    compensationExceedsTenthOfCapital := true, concludedWithinFirstTwoYears := true,
    excludedAbs9Case := false }

/-- Same as factsHolds, but the Abs. 9 exception applies. -/
def factsExcluded : Section52Facts :=
  { acquisitionContract := true, counterpartyFounderOrMajorShareholder := true,
    compensationExceedsTenthOfCapital := true, concludedWithinFirstTwoYears := true,
    excludedAbs9Case := true }

/-- Acquisition contract where several conditions fail (no qualifying counterparty,
    compensation not above one tenth, concluded later). -/
def factsMultiFail : Section52Facts :=
  { acquisitionContract := true, counterpartyFounderOrMajorShareholder := false,
    compensationExceedsTenthOfCapital := false, concludedWithinFirstTwoYears := false,
    excludedAbs9Case := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section52Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section52Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section52Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 9 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section52Verdict factsHolds = StatutoryVerdict.holds ∧
    section52Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1 and the absence of the Abs. 9 exception. -/
theorem holds_requires_all_elements (f : Section52Facts)
    (h : section52Verdict f = StatutoryVerdict.holds) :
    f.acquisitionContract = true ∧ f.counterpartyFounderOrMajorShareholder = true ∧
    f.compensationExceedsTenthOfCapital = true ∧ f.concludedWithinFirstTwoYears = true ∧
    f.excludedAbs9Case = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the contract is not an acquisition contract. -/
theorem silent_requires_no_acquisition (f : Section52Facts)
    (h : section52Verdict f = StatutoryVerdict.silent) :
    f.acquisitionContract = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.AktgS52
