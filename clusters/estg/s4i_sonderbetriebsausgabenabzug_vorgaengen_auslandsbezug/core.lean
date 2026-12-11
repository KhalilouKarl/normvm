import NormVM.DeonticCore

-- EStG § 4i (Sonderbetriebsausgabenabzug bei Vorgängen mit Auslandsbezug): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS4i

open NormVM.DeonticCore

/-- Conditions of EStG § 4i Satz 1 and Satz 2 as Boolean facts about one set of expenses. -/
structure Section4iFacts where
  /-- Trigger, Satz 1: die Aufwendungen mindern auch die Steuerbemessungsgrundlage in einem anderen Staat. -/
  reducesForeignTaxBase : Bool
  /-- Satz 2: die Aufwendungen mindern Erträge desselben Steuerpflichtigen. -/
  reducesSameTaxpayerIncome : Bool
  /-- Satz 2: diese Erträge unterliegen der inländischen Besteuerung und sind nachweislich
      in dem anderen Staat tatsächlich besteuert. -/
  incomeTaxedInBothStates : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the expenses do not reduce a tax base in another state;
    Holds when the trigger holds and the Satz 2 exception does not apply;
    otherwise Negated (trigger holds and the Satz 2 exception applies). -/
def section4iVerdict (f : Section4iFacts) : StatutoryVerdict :=
  if f.reducesForeignTaxBase then
    (if f.reducesSameTaxpayerIncome && f.incomeTaxedInBothStates
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- Trigger absent: § 4i is not engaged. -/
def factsSilent : Section4iFacts :=
  { reducesForeignTaxBase := false, reducesSameTaxpayerIncome := false,
    incomeTaxedInBothStates := false }

/-- Trigger present, no Satz 2 exception: Abzugsverbot applies. -/
def factsHolds : Section4iFacts :=
  { reducesForeignTaxBase := true, reducesSameTaxpayerIncome := false,
    incomeTaxedInBothStates := false }

/-- Trigger present, same taxpayer's income reduced, but the income is taxed only domestically
    and not proven taxed abroad: exception not complete, Holds. -/
def factsHoldsDomesticOnly : Section4iFacts :=
  { reducesForeignTaxBase := true, reducesSameTaxpayerIncome := true,
    incomeTaxedInBothStates := false }

/-- Trigger present, both Satz 2 conditions met: exception applies. -/
def factsExcluded : Section4iFacts :=
  { reducesForeignTaxBase := true, reducesSameTaxpayerIncome := true,
    incomeTaxedInBothStates := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4iVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4iVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4iVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only `incomeTaxedInBothStates` from absent to present turns
    Holds into Negated. -/
theorem boundary_witness :
    section4iVerdict factsHoldsDomesticOnly = StatutoryVerdict.holds ∧
    section4iVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of the Satz 2 exception. -/
theorem holds_requires_trigger (f : Section4iFacts)
    (h : section4iVerdict f = StatutoryVerdict.holds) :
    f.reducesForeignTaxBase = true ∧
    (f.reducesSameTaxpayerIncome && f.incomeTaxedInBothStates) = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section4iFacts)
    (h : section4iVerdict f = StatutoryVerdict.silent) :
    f.reducesForeignTaxBase = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS4i
