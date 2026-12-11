import NormVM.DeonticCore

-- EStG § 11 Abs. 2 Satz 3 and Satz 4 (im Voraus geleistete Ausgaben für eine Nutzungsüberlassung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS11

open NormVM.DeonticCore

/-- Conditions of EStG § 11 Abs. 2 Satz 3 and the Satz 4 exception as Boolean facts about one expense. -/
structure Section11Facts where
  /-- Trigger: Ausgaben für eine Nutzungsüberlassung werden im Voraus geleistet. -/
  prepaidRentalExpense : Bool
  /-- Satz 3: die Nutzungsüberlassung erstreckt sich über mehr als fünf Jahre. -/
  prepaymentExceedsFiveYears : Bool
  /-- Satz 4: Ausnahme, die Ausgabe ist ein marktübliches Damnum oder Disagio. -/
  excludedDamnumDisagioMarktueblich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no expense is prepaid for a rental of use;
    Holds only when the prepayment exceeds five years and the Satz 4 exception is absent;
    otherwise Negated. -/
def section11Verdict (f : Section11Facts) : StatutoryVerdict :=
  if f.prepaidRentalExpense then
    (if f.prepaymentExceedsFiveYears && !f.excludedDamnumDisagioMarktueblich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No prepaid rental expense: Abs. 2 Satz 3 is not engaged. -/
def factsSilent : Section11Facts :=
  { prepaidRentalExpense := false, prepaymentExceedsFiveYears := false,
    excludedDamnumDisagioMarktueblich := false }

/-- Prepaid rental expense over more than five years, no Satz 4 exception (all conditions met). -/
def factsHolds : Section11Facts :=
  { prepaidRentalExpense := true, prepaymentExceedsFiveYears := true,
    excludedDamnumDisagioMarktueblich := false }

/-- Same as factsHolds, but the Satz 4 exception (marktübliches Damnum or Disagio) applies. -/
def factsExcluded : Section11Facts :=
  { prepaidRentalExpense := true, prepaymentExceedsFiveYears := true,
    excludedDamnumDisagioMarktueblich := true }

/-- Prepaid rental expense, but the rental of use does not exceed five years. -/
def factsShortPeriod : Section11Facts :=
  { prepaidRentalExpense := true, prepaymentExceedsFiveYears := false,
    excludedDamnumDisagioMarktueblich := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section11Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section11Verdict factsShortPeriod = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section11Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the five-year condition from present to absent turns Holds into
    Negated; flipping only the Satz 4 exception from absent to present does the same. -/
theorem boundary_witness :
    section11Verdict factsHolds = StatutoryVerdict.holds ∧
    section11Verdict factsShortPeriod = StatutoryVerdict.negated ∧
    section11Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the five-year condition and the absence of the Satz 4 exception. -/
theorem holds_requires_all_elements (f : Section11Facts)
    (h : section11Verdict f = StatutoryVerdict.holds) :
    f.prepaidRentalExpense = true ∧ f.prepaymentExceedsFiveYears = true ∧
    f.excludedDamnumDisagioMarktueblich = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no prepaid rental expense is present. -/
theorem silent_requires_no_trigger (f : Section11Facts)
    (h : section11Verdict f = StatutoryVerdict.silent) :
    f.prepaidRentalExpense = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS11
