import NormVM.DeonticCore

-- EStG § 32a Abs. 6 Satz 1 Nr. 1 (Splitting-Verfahren bei einem verwitweten Steuerpflichtigen): conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS32a

open NormVM.DeonticCore

/-- Conditions of EStG § 32a Abs. 6 Satz 1 Nr. 1 and Satz 2 as Boolean facts about one assessment. -/
structure Section32aFacts where
  /-- Trigger: der Steuerpflichtige ist verwitwet. -/
  widowedTaxpayer : Bool
  /-- Satz 1 Nr. 1: der Steuerpflichtige und sein verstorbener Ehegatte haben im Zeitpunkt
      seines Todes die Voraussetzungen des § 26 Abs. 1 Satz 1 erfüllt. -/
  spousesEligibleAtDeath : Bool
  /-- Satz 2: der Steuerpflichtige wird nicht nach §§ 26, 26a einzeln veranlagt. -/
  notIndividuallyAssessed : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the taxpayer is not widowed;
    Holds only when every condition holds; otherwise Negated. -/
def section32aVerdict (f : Section32aFacts) : StatutoryVerdict :=
  if f.widowedTaxpayer then
    (if f.spousesEligibleAtDeath && f.notIndividuallyAssessed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not widowed: § 32a Abs. 6 Satz 1 Nr. 1 is not engaged. -/
def factsSilent : Section32aFacts :=
  { widowedTaxpayer := false, spousesEligibleAtDeath := false, notIndividuallyAssessed := false }

/-- Widowed, all conditions met. -/
def factsHolds : Section32aFacts :=
  { widowedTaxpayer := true, spousesEligibleAtDeath := true, notIndividuallyAssessed := true }

/-- Same as factsHolds, but the Satz 2 condition fails (individual assessment). -/
def factsIndividual : Section32aFacts :=
  { widowedTaxpayer := true, spousesEligibleAtDeath := true, notIndividuallyAssessed := false }

/-- Widowed, with both the Satz 1 Nr. 1 and the Satz 2 conditions failing. -/
def factsMultiFail : Section32aFacts :=
  { widowedTaxpayer := true, spousesEligibleAtDeath := false, notIndividuallyAssessed := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section32aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section32aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section32aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section32aVerdict factsHolds = StatutoryVerdict.holds ∧
    section32aVerdict factsIndividual = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 6 Satz 1 Nr. 1 and Satz 2. -/
theorem holds_requires_all_elements (f : Section32aFacts)
    (h : section32aVerdict f = StatutoryVerdict.holds) :
    f.widowedTaxpayer = true ∧ f.spousesEligibleAtDeath = true ∧
    f.notIndividuallyAssessed = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the taxpayer is not widowed. -/
theorem silent_requires_not_widowed (f : Section32aFacts)
    (h : section32aVerdict f = StatutoryVerdict.silent) :
    f.widowedTaxpayer = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS32a
