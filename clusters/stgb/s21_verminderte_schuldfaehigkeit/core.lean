import NormVM.DeonticCore

-- StGB § 21 (Verminderte Schuldfähigkeit): formal Tatbestand of the operative sentence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS21

open NormVM.DeonticCore

/-- The four conditions of StGB § 21 as Boolean facts about one offence. -/
structure Section21Facts where
  /-- E1: Fähigkeit, das Unrecht einzusehen oder nach dieser Einsicht zu handeln, ist vermindert. -/
  capacityReduced : Bool
  /-- E2: aus einem der in § 20 bezeichneten Gründe. -/
  causeInS20Ground : Bool
  /-- E3: bei Begehung der Tat. -/
  atTimeOfAct : Bool
  /-- E4: die Verminderung ist erheblich. -/
  reductionConsiderable : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 21 verdict. Silent when the capacity is not reduced;
    Holds only when all four elements hold; otherwise Negated. -/
def section21Verdict (f : Section21Facts) : StatutoryVerdict :=
  if f.capacityReduced then
    (if f.causeInS20Ground && f.atTimeOfAct && f.reductionConsiderable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No reduced capacity at all: § 21 is not engaged. -/
def factsSilent : Section21Facts :=
  { capacityReduced := false, causeInS20Ground := false, atTimeOfAct := false,
    reductionConsiderable := false }

/-- Reduced capacity, but the reduction is not considerable (3 of 4 elements). -/
def factsNotConsiderable : Section21Facts :=
  { capacityReduced := true, causeInS20Ground := true, atTimeOfAct := true,
    reductionConsiderable := false }

/-- Reduced capacity from a § 20 ground, at the time of the act, and considerable (4 of 4). -/
def factsHolds : Section21Facts :=
  { capacityReduced := true, causeInS20Ground := true, atTimeOfAct := true,
    reductionConsiderable := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section21Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a reduction that is not considerable. -/
theorem negated_witness : section21Verdict factsNotConsiderable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section21Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in `reductionConsiderable`,
    and that single flip moves the verdict from Negated to Holds. -/
theorem boundary_witness :
    section21Verdict factsNotConsiderable = StatutoryVerdict.negated ∧
    section21Verdict factsHolds = StatutoryVerdict.holds ∧
    factsNotConsiderable.reductionConsiderable = false ∧
    factsHolds.reductionConsiderable = true ∧
    factsNotConsiderable.capacityReduced = factsHolds.capacityReduced := by
  decide

/-- Holds forces every § 21 element, including the considerable reduction. -/
theorem holds_requires_all_elements (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.holds) :
    f.capacityReduced = true ∧ f.causeInS20Ground = true ∧
    f.atTimeOfAct = true ∧ f.reductionConsiderable = true := by
  cases f with
  | mk c s a r =>
    cases c <;> cases s <;> cases a <;> cases r <;> revert h <;> decide

/-- Silent is reached only when the capacity is not reduced. -/
theorem silent_requires_no_reduction (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.silent) :
    f.capacityReduced = false := by
  cases f with
  | mk c s a r =>
    cases c <;> cases s <;> cases a <;> cases r <;> revert h <;> decide

end NormVM.Clusters.StgbS21
