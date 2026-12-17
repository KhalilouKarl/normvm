import NormVM.DeonticCore

-- BBesG § 12 Abs. 1 (Nichterstattung von Unterschiedsbeträgen bei rückwirkender Schlechterstellung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BbesgS12

open NormVM.DeonticCore

/-- The four elements of BBesG § 12 Abs. 1 as Boolean facts about one case. -/
structure Section12Facts where
  /-- E1: Beamter, Richter oder Soldat. -/
  personalStatus : Bool
  /-- E2: gesetzliche Änderung der Bezüge einschließlich Einreihung des Amtes (trigger). -/
  statutoryPayChange : Bool
  /-- E3: rückwirkend. -/
  retroactive : Bool
  /-- E4: schlechter gestellt. -/
  worseOff : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 12 Abs. 1 verdict. Silent when no statutory pay change is present;
    Holds only when all four elements hold; otherwise Negated. -/
def section12Verdict (f : Section12Facts) : StatutoryVerdict :=
  if f.statutoryPayChange then
    (if f.personalStatus && f.retroactive && f.worseOff
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No statutory pay change: Abs. 1 is not engaged. -/
def factsSilent : Section12Facts :=
  { personalStatus := false, statutoryPayChange := false, retroactive := false, worseOff := false }

/-- Retroactive worsening of a civil servant by statute (all four elements). -/
def factsAll : Section12Facts :=
  { personalStatus := true, statutoryPayChange := true, retroactive := true, worseOff := true }

/-- Same as factsAll but without a worse position (E4 flipped). -/
def factsNoWorse : Section12Facts :=
  { personalStatus := true, statutoryPayChange := true, retroactive := true, worseOff := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section12Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: retroactive change without worse position. -/
theorem negated_witness : section12Verdict factsNoWorse = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements. -/
theorem holds_witness : section12Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in E4 (worseOff), and the verdict flips
    from Holds to Negated. -/
theorem boundary_witness :
    factsAll.worseOff = true ∧ factsNoWorse.worseOff = false ∧
    factsAll.personalStatus = factsNoWorse.personalStatus ∧
    factsAll.statutoryPayChange = factsNoWorse.statutoryPayChange ∧
    factsAll.retroactive = factsNoWorse.retroactive ∧
    section12Verdict factsAll = StatutoryVerdict.holds ∧
    section12Verdict factsNoWorse = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 12 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section12Facts)
    (h : section12Verdict f = StatutoryVerdict.holds) :
    f.personalStatus = true ∧ f.statutoryPayChange = true ∧
    f.retroactive = true ∧ f.worseOff = true := by
  cases f with
  | mk p s r w =>
    cases p <;> cases s <;> cases r <;> cases w <;> revert h <;> decide

/-- Silent is reached only when no statutory pay change is present. -/
theorem silent_requires_no_pay_change (f : Section12Facts)
    (h : section12Verdict f = StatutoryVerdict.silent) :
    f.statutoryPayChange = false := by
  cases f with
  | mk p s r w =>
    cases p <;> cases s <;> cases r <;> cases w <;> revert h <;> decide

end NormVM.Clusters.BbesgS12
