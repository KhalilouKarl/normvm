import NormVM.DeonticCore

-- AktG § 21 Abs. 1 (with the Abs. 5 exception): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS21

open NormVM.DeonticCore

/-- Conditions of AktG § 21 Abs. 1 and the Abs. 5 exception as Boolean facts about one holding. -/
structure Section21Facts where
  /-- Trigger: der Gesellschaft gehört mehr als der vierte Teil der Anteile. -/
  shareOverQuarter : Bool
  /-- Abs. 1 Satz 1: eine andere Kapitalgesellschaft mit Sitz im Inland. -/
  targetDomesticKapitalgesellschaft : Bool
  /-- Abs. 5: Aktien eines Emittenten im Sinne des § 33 Abs. 4 WpHG. -/
  excludedWphg334Issuer : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the shareholding does not exceed the quarter;
    Holds only when the target is a domestic Kapitalgesellschaft and the Abs. 5 exception is absent;
    otherwise Negated. -/
def section21Verdict (f : Section21Facts) : StatutoryVerdict :=
  if f.shareOverQuarter then
    (if f.targetDomesticKapitalgesellschaft && !f.excludedWphg334Issuer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No shareholding above the quarter: § 21 is not engaged. -/
def factsSilent : Section21Facts :=
  { shareOverQuarter := false, targetDomesticKapitalgesellschaft := false,
    excludedWphg334Issuer := false }

/-- More than a quarter held in a domestic Kapitalgesellschaft, no Abs. 5 exception. -/
def factsHolds : Section21Facts :=
  { shareOverQuarter := true, targetDomesticKapitalgesellschaft := true,
    excludedWphg334Issuer := false }

/-- Same as factsHolds, but the Abs. 5 exception applies. -/
def factsExcluded : Section21Facts :=
  { shareOverQuarter := true, targetDomesticKapitalgesellschaft := true,
    excludedWphg334Issuer := true }

/-- More than a quarter held, but the target is not a domestic Kapitalgesellschaft,
    and the Abs. 5 exception applies. -/
def factsMultiFail : Section21Facts :=
  { shareOverQuarter := true, targetDomesticKapitalgesellschaft := false,
    excludedWphg334Issuer := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section21Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section21Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section21Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 5 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section21Verdict factsHolds = StatutoryVerdict.holds ∧
    section21Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the domestic Kapitalgesellschaft condition and the absence of the exception. -/
theorem holds_requires_all_elements (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.holds) :
    f.shareOverQuarter = true ∧ f.targetDomesticKapitalgesellschaft = true ∧
    f.excludedWphg334Issuer = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the shareholding does not exceed the quarter. -/
theorem silent_requires_no_trigger (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.silent) :
    f.shareOverQuarter = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS21
