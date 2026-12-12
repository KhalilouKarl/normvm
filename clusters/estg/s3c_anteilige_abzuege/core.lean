import NormVM.DeonticCore

-- EStG § 3c Abs. 4 Satz 1 und 2 (Nichtabzug bei steuerfreiem Sanierungsertrag): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS3c

open NormVM.DeonticCore

/-- Conditions of EStG § 3c Abs. 4 Satz 1 and Satz 2 as Boolean facts. -/
structure Section3cFacts where
  /-- Trigger: ein steuerfreier Sanierungsertrag im Sinne des § 3a liegt vor. -/
  taxFreeRestructuringGain : Bool
  /-- Satz 1: die Betriebsvermögensminderungen oder Betriebsausgaben stehen in unmittelbarem wirtschaftlichem Zusammenhang mit diesem Sanierungsertrag. -/
  directEconomicLink : Bool
  /-- Satz 2 (Ausnahme): die Aufwendungen haben zur Erhöhung von Verlustvorträgen geführt, die nach § 3a Abs. 3 entfallen. -/
  lapsingLossCarryforwardIncrease : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no tax-free Sanierungsertrag exists;
    Holds only when the direct link holds and the Satz 2 exception is absent;
    otherwise Negated. -/
def section3cVerdict (f : Section3cFacts) : StatutoryVerdict :=
  if f.taxFreeRestructuringGain then
    (if f.directEconomicLink && !f.lapsingLossCarryforwardIncrease
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No tax-free Sanierungsertrag: § 3c Abs. 4 is not engaged. -/
def factsSilent : Section3cFacts :=
  { taxFreeRestructuringGain := false, directEconomicLink := false,
    lapsingLossCarryforwardIncrease := false }

/-- Tax-free Sanierungsertrag, direct link, no lapsing loss carryforward increase. -/
def factsHolds : Section3cFacts :=
  { taxFreeRestructuringGain := true, directEconomicLink := true,
    lapsingLossCarryforwardIncrease := false }

/-- Same as factsHolds, but the Satz 2 exception applies. -/
def factsExcluded : Section3cFacts :=
  { taxFreeRestructuringGain := true, directEconomicLink := true,
    lapsingLossCarryforwardIncrease := true }

/-- Tax-free Sanierungsertrag without a direct link (and with the exception also present). -/
def factsMultiFail : Section3cFacts :=
  { taxFreeRestructuringGain := true, directEconomicLink := false,
    lapsingLossCarryforwardIncrease := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section3cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section3cVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section3cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section3cVerdict factsHolds = StatutoryVerdict.holds ∧
    section3cVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the direct link and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section3cFacts)
    (h : section3cVerdict f = StatutoryVerdict.holds) :
    f.taxFreeRestructuringGain = true ∧ f.directEconomicLink = true ∧
    f.lapsingLossCarryforwardIncrease = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no tax-free Sanierungsertrag exists. -/
theorem silent_requires_no_gain (f : Section3cFacts)
    (h : section3cVerdict f = StatutoryVerdict.silent) :
    f.taxFreeRestructuringGain = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS3c
