import NormVM.DeonticCore

-- RVG § 33 Abs. 1 (Wertfestsetzung für die Rechtsanwaltsgebühren): formal elements and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.RvgS33

open NormVM.DeonticCore

/-- The three elements of RVG § 33 Abs. 1 as Boolean facts about one proceeding. -/
structure RvgS33Facts where
  /-- In einem gerichtlichen Verfahren. -/
  inCourtProceeding : Bool
  /-- Gebühren nicht nach dem für die Gerichtsgebühren maßgebenden Wert, oder solcher Wert fehlt. -/
  feesNotCourtValueBasedOrMissing : Bool
  /-- Auf Antrag. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 33 Abs. 1 verdict. Silent when the fee-value condition is absent;
    Holds only when all three elements hold; otherwise Negated. -/
def rvgS33Verdict (f : RvgS33Facts) : StatutoryVerdict :=
  if f.feesNotCourtValueBasedOrMissing then
    (if f.inCourtProceeding && f.onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No fee-value condition at all: § 33 Abs. 1 is not engaged. -/
def factsSilent : RvgS33Facts :=
  { inCourtProceeding := false, feesNotCourtValueBasedOrMissing := false, onApplication := false }

/-- Fee-value condition present, but no court proceeding and no application. -/
def factsNegated : RvgS33Facts :=
  { inCourtProceeding := false, feesNotCourtValueBasedOrMissing := true, onApplication := true }

/-- All three elements present. -/
def factsHolds : RvgS33Facts :=
  { inCourtProceeding := true, feesNotCourtValueBasedOrMissing := true, onApplication := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : rvgS33Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : rvgS33Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : rvgS33Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: withdrawing the application alone flips Holds to Negated. -/
theorem boundary_witness :
    rvgS33Verdict factsHolds = StatutoryVerdict.holds ∧
    rvgS33Verdict { factsHolds with onApplication := false } = StatutoryVerdict.negated ∧
    ({ factsHolds with onApplication := false } : RvgS33Facts).inCourtProceeding
      = factsHolds.inCourtProceeding ∧
    ({ factsHolds with onApplication := false } : RvgS33Facts).feesNotCourtValueBasedOrMissing
      = factsHolds.feesNotCourtValueBasedOrMissing := by
  decide

/-- Holds forces every § 33 Abs. 1 element. -/
theorem holds_requires_all_elements (f : RvgS33Facts)
    (h : rvgS33Verdict f = StatutoryVerdict.holds) :
    f.inCourtProceeding = true ∧ f.feesNotCourtValueBasedOrMissing = true ∧
    f.onApplication = true := by
  cases f with
  | mk c v a =>
    cases c <;> cases v <;> cases a <;> revert h <;> decide

/-- Silent is reached only when the fee-value condition is absent. -/
theorem silent_requires_no_fee_condition (f : RvgS33Facts)
    (h : rvgS33Verdict f = StatutoryVerdict.silent) :
    f.feesNotCourtValueBasedOrMissing = false := by
  cases f with
  | mk c v a =>
    cases c <;> cases v <;> cases a <;> revert h <;> decide

end NormVM.Clusters.RvgS33
