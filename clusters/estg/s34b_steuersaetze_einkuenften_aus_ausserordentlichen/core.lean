import NormVM.DeonticCore

-- EStG § 34b Abs. 4 (Einkünfte aus außerordentlichen Holznutzungen nur anzuerkennen, wenn ...).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS34b

open NormVM.DeonticCore

/-- Conditions of EStG § 34b Abs. 4 as Boolean facts about one income claim. -/
structure Section34bFacts where
  /-- Trigger: Einkünfte aus außerordentlichen Holznutzungen liegen vor. -/
  extraordinaryIncomeClaimed : Bool
  /-- Nr. 1: mengenmäßig getrennter Nachweis nach ordentlichen und außerordentlichen Holznutzungen. -/
  quantityProvenSeparately : Bool
  /-- Abs. 1 Nr. 2: Schäden infolge höherer Gewalt (ohne regelmäßige Forstschäden). -/
  calamityDamagePresent : Bool
  /-- Nr. 2: unverzügliche Mitteilung und mengenmäßiger Nachweis der Kalamitätsschäden. -/
  calamityDamageReportedAndQuantified : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no extraordinary felling income is claimed;
    Holds when the quantity proof is present and, if calamity damage is present,
    it was reported and quantified; otherwise Negated. -/
def section34bVerdict (f : Section34bFacts) : StatutoryVerdict :=
  if f.extraordinaryIncomeClaimed then
    (if f.quantityProvenSeparately && (!f.calamityDamagePresent || f.calamityDamageReportedAndQuantified)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No extraordinary felling income claimed: § 34b Abs. 4 is not engaged. -/
def factsSilent : Section34bFacts :=
  { extraordinaryIncomeClaimed := false, quantityProvenSeparately := false,
    calamityDamagePresent := false, calamityDamageReportedAndQuantified := false }

/-- Extraordinary income, quantity proven, no calamity damage (all conditions met). -/
def factsHolds : Section34bFacts :=
  { extraordinaryIncomeClaimed := true, quantityProvenSeparately := true,
    calamityDamagePresent := false, calamityDamageReportedAndQuantified := false }

/-- Extraordinary income from calamity damage, quantity proven and damage reported and quantified. -/
def factsCalamityReported : Section34bFacts :=
  { extraordinaryIncomeClaimed := true, quantityProvenSeparately := true,
    calamityDamagePresent := true, calamityDamageReportedAndQuantified := true }

/-- Same as factsHolds, but the quantity proof is missing. -/
def factsQuantityMissing : Section34bFacts :=
  { extraordinaryIncomeClaimed := true, quantityProvenSeparately := false,
    calamityDamagePresent := false, calamityDamageReportedAndQuantified := false }

/-- Calamity damage present but not reported and quantified. -/
def factsCalamityUnreported : Section34bFacts :=
  { extraordinaryIncomeClaimed := true, quantityProvenSeparately := true,
    calamityDamagePresent := true, calamityDamageReportedAndQuantified := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section34bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section34bVerdict factsCalamityUnreported = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section34bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the quantity proof from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section34bVerdict factsHolds = StatutoryVerdict.holds ∧
    section34bVerdict factsQuantityMissing = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the quantity proof, and either no calamity damage or its reporting and quantification. -/
theorem holds_requires_all_elements (f : Section34bFacts)
    (h : section34bVerdict f = StatutoryVerdict.holds) :
    f.extraordinaryIncomeClaimed = true ∧ f.quantityProvenSeparately = true ∧
    (f.calamityDamagePresent = false ∨ f.calamityDamageReportedAndQuantified = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no extraordinary felling income is claimed. -/
theorem silent_requires_no_claim (f : Section34bFacts)
    (h : section34bVerdict f = StatutoryVerdict.silent) :
    f.extraordinaryIncomeClaimed = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS34b
