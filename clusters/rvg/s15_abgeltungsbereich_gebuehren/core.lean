import NormVM.DeonticCore

-- RVG § 15 Abs. 4 (Gebühren bei vorzeitiger Erledigung): formal condition model.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.RvgS15

open NormVM.DeonticCore

/-- The three conditions of RVG § 15 Abs. 4 as Boolean facts. -/
structure Section15Facts where
  /-- E1: bereits entstandene Gebühren (trigger). -/
  feesAlreadyArisen : Bool
  /-- E2: Angelegenheit vorzeitig erledigt oder Auftrag endigt, bevor sie erledigt ist. -/
  earlyEndOrMandateEnd : Bool
  /-- E3: soweit dieses Gesetz nichts anderes bestimmt (no contrary provision). -/
  noContraryProvision : Bool
  deriving DecidableEq, Repr

/-- Number of the three conditions that hold (0 to 3). -/
def Section15Facts.satisfiedCount (f : Section15Facts) : Nat :=
  cond f.feesAlreadyArisen 1 0 + cond f.earlyEndOrMandateEnd 1 0
    + cond f.noContraryProvision 1 0

/-- Three-valued verdict. Silent when no fees have arisen yet;
    Holds only when all three conditions hold; otherwise Negated. -/
def section15Verdict (f : Section15Facts) : StatutoryVerdict :=
  if f.feesAlreadyArisen then
    (if f.earlyEndOrMandateEnd && f.noContraryProvision
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Fees have not arisen: § 15 Abs. 4 is not engaged. -/
def factsSilent : Section15Facts :=
  { feesAlreadyArisen := false, earlyEndOrMandateEnd := false, noContraryProvision := false }

/-- Fees have arisen, but the matter was concluded normally (no early end). -/
def factsNormalEnd : Section15Facts :=
  { feesAlreadyArisen := true, earlyEndOrMandateEnd := false, noContraryProvision := true }

/-- Fees have arisen, the matter ended early, and no contrary provision applies. -/
def factsEarlyEnd : Section15Facts :=
  { feesAlreadyArisen := true, earlyEndOrMandateEnd := true, noContraryProvision := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section15Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: fees arisen, but the matter ended normally. -/
theorem negated_witness : section15Verdict factsNormalEnd = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: fees arisen, early end, no contrary provision. -/
theorem holds_witness : section15Verdict factsEarlyEnd = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the single element E2 flips the verdict from Negated to Holds. -/
theorem boundary_witness :
    factsNormalEnd.satisfiedCount = 2 ∧ factsEarlyEnd.satisfiedCount = 3 ∧
    section15Verdict factsNormalEnd = StatutoryVerdict.negated ∧
    section15Verdict factsEarlyEnd = StatutoryVerdict.holds ∧
    factsEarlyEnd.satisfiedCount = factsNormalEnd.satisfiedCount + 1 := by
  decide

/-- Holds forces every condition of § 15 Abs. 4. -/
theorem holds_requires_all_elements (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.holds) :
    f.feesAlreadyArisen = true ∧ f.earlyEndOrMandateEnd = true ∧
    f.noContraryProvision = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no fees have arisen. -/
theorem silent_requires_no_fees (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.silent) :
    f.feesAlreadyArisen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.RvgS15
