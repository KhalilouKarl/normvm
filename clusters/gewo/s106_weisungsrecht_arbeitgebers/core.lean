import NormVM.DeonticCore

-- GewO § 106 Satz 1 (Weisungsrecht des Arbeitgebers): formal test of its four conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GewoS106

open NormVM.DeonticCore

/-- The four conditions of GewO § 106 Satz 1 as Boolean facts about one determination. -/
structure Section106Facts where
  /-- The employer determines content, place or time of the work. -/
  determinesContentPlaceTime : Bool
  /-- The condition is not fixed by the employment contract. -/
  notInContract : Bool
  /-- The condition is not fixed by a works agreement, collective agreement or statute. -/
  notInCollectiveOrLaw : Bool
  /-- The determination is made at reasonable discretion (billiges Ermessen). -/
  reasonableDiscretion : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no determination of content, place or time is made;
    Holds only when all four conditions hold; otherwise Negated. -/
def section106Verdict (f : Section106Facts) : StatutoryVerdict :=
  if f.determinesContentPlaceTime then
    (if f.notInContract && f.notInCollectiveOrLaw && f.reasonableDiscretion
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No determination of content, place or time: the norm is not engaged. -/
def factsSilent : Section106Facts :=
  { determinesContentPlaceTime := false, notInContract := false,
    notInCollectiveOrLaw := false, reasonableDiscretion := false }

/-- The contract already fixes the working condition, so the instruction is not covered. -/
def factsNegated : Section106Facts :=
  { determinesContentPlaceTime := true, notInContract := false,
    notInCollectiveOrLaw := true, reasonableDiscretion := true }

/-- All four conditions hold. -/
def factsHolds : Section106Facts :=
  { determinesContentPlaceTime := true, notInContract := true,
    notInCollectiveOrLaw := true, reasonableDiscretion := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section106Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section106Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section106Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in the contract condition, and the verdict flips
    from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.notInContract = true ∧ factsNegated.notInContract = false ∧
    factsHolds.notInCollectiveOrLaw = factsNegated.notInCollectiveOrLaw ∧
    factsHolds.reasonableDiscretion = factsNegated.reasonableDiscretion ∧
    section106Verdict factsHolds = StatutoryVerdict.holds ∧
    section106Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 106 Satz 1. -/
theorem holds_requires_all_elements (f : Section106Facts)
    (h : section106Verdict f = StatutoryVerdict.holds) :
    f.determinesContentPlaceTime = true ∧ f.notInContract = true ∧
    f.notInCollectiveOrLaw = true ∧ f.reasonableDiscretion = true := by
  cases f with
  | mk d c k e =>
    cases d <;> cases c <;> cases k <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no determination of content, place or time is made. -/
theorem silent_requires_no_determination (f : Section106Facts)
    (h : section106Verdict f = StatutoryVerdict.silent) :
    f.determinesContentPlaceTime = false := by
  cases f with
  | mk d c k e =>
    cases d <;> cases c <;> cases k <;> cases e <;> revert h <;> decide

end NormVM.Clusters.GewoS106
