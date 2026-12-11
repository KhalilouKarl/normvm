import NormVM.DeonticCore

-- EStG § 95 (Sonderfälle der Rückzahlung): formal conditions of Satz 1 and Satz 2.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS95

open NormVM.DeonticCore

/-- Conditions of EStG § 95 as Boolean facts about one Zulageberechtigter. -/
structure Section95Facts where
  /-- Trigger (Satz 1): Wohnsitz oder gewöhnlicher Aufenthalt ab Beginn der Auszahlungsphase
      außerhalb der EU/EWR-Staaten, oder Ansässigkeit außerhalb nach einem Doppelbesteuerungsabkommen. -/
  residenceOutsideEuEwr : Bool
  /-- Satz 2: Wohnsitz oder gewöhnlicher Aufenthalt seit dem 22. Juni 2016 ununterbrochen im
      Vereinigten Königreich. -/
  ukResidenceSince20160622 : Bool
  /-- Satz 2: Vertrag vor dem 23. Juni 2016 abgeschlossen. -/
  contractBefore20160623 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Negated when the trigger holds and
    the Satz 2 exception applies (both UK conditions hold); otherwise Holds. -/
def section95Verdict (f : Section95Facts) : StatutoryVerdict :=
  if f.residenceOutsideEuEwr then
    (if f.ukResidenceSince20160622 && f.contractBefore20160623
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- Trigger absent: § 95 is not engaged. -/
def factsSilent : Section95Facts :=
  { residenceOutsideEuEwr := false, ukResidenceSince20160622 := false,
    contractBefore20160623 := false }

/-- Trigger present, no exception. -/
def factsHolds : Section95Facts :=
  { residenceOutsideEuEwr := true, ukResidenceSince20160622 := false,
    contractBefore20160623 := false }

/-- Trigger present and both Satz 2 conditions present (exception applies). -/
def factsExcluded : Section95Facts :=
  { residenceOutsideEuEwr := true, ukResidenceSince20160622 := true,
    contractBefore20160623 := true }

/-- Trigger present, UK residence since 22 June 2016, but contract not concluded before
    23 June 2016: the exception does not apply. -/
def factsUkOnly : Section95Facts :=
  { residenceOutsideEuEwr := true, ukResidenceSince20160622 := true,
    contractBefore20160623 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section95Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section95Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section95Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the contract condition from present to absent turns
    Negated into Holds. -/
theorem boundary_witness :
    section95Verdict factsExcluded = StatutoryVerdict.negated ∧
    section95Verdict factsUkOnly = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and the absence of the Satz 2 exception. -/
theorem holds_requires_trigger_and_no_exception (f : Section95Facts)
    (h : section95Verdict f = StatutoryVerdict.holds) :
    f.residenceOutsideEuEwr = true ∧
    (f.ukResidenceSince20160622 = false ∨ f.contractBefore20160623 = false) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section95Facts)
    (h : section95Verdict f = StatutoryVerdict.silent) :
    f.residenceOutsideEuEwr = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS95
