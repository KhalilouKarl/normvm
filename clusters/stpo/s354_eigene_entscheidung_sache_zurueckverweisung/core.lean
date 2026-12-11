import NormVM.DeonticCore

-- StPO § 354 Abs. 1 (Entscheidung in der Sache durch das Revisionsgericht).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS354

open NormVM.DeonticCore

/-- The four Boolean facts of StPO § 354 Abs. 1 about one revision judgment. -/
structure Section354Facts where
  /-- Trigger: Aufhebung nur wegen Gesetzesverletzung bei Anwendung des Gesetzes auf die Feststellungen. -/
  quashedForLawViolationOnly : Bool
  /-- Ohne weitere tatsächliche Erörterungen zu erkennen. -/
  noFurtherFactualDiscussion : Bool
  /-- Freisprechung, Einstellung oder absolut bestimmte Strafe. -/
  outcomeAcquittalDiscontinuanceOrFixedPenalty : Bool
  /-- Antrag der Staatsanwaltschaft; niedrigste gesetzliche Strafe oder Absehen von Strafe angemessen. -/
  prosecutionMotionLowestOrNoPenalty : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 354 Abs. 1 verdict. Silent when the trigger is absent;
    Holds when the trigger holds and either (no further findings and a fixed outcome)
    or the prosecution-motion route holds; otherwise Negated. -/
def section354Verdict (f : Section354Facts) : StatutoryVerdict :=
  if f.quashedForLawViolationOnly then
    (if (f.noFurtherFactualDiscussion && f.outcomeAcquittalDiscontinuanceOrFixedPenalty)
        || f.prosecutionMotionLowestOrNoPenalty
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 354 Abs. 1 is not engaged. -/
def factsSilent : Section354Facts :=
  { quashedForLawViolationOnly := false, noFurtherFactualDiscussion := true,
    outcomeAcquittalDiscontinuanceOrFixedPenalty := true,
    prosecutionMotionLowestOrNoPenalty := false }

/-- Acquittal or fixed penalty without further findings (Holds, first route). -/
def factsHoldsFixed : Section354Facts :=
  { quashedForLawViolationOnly := true, noFurtherFactualDiscussion := true,
    outcomeAcquittalDiscontinuanceOrFixedPenalty := true,
    prosecutionMotionLowestOrNoPenalty := false }

/-- Prosecution-motion route without the fixed-outcome route (Holds, second route). -/
def factsHoldsMotion : Section354Facts :=
  { quashedForLawViolationOnly := true, noFurtherFactualDiscussion := false,
    outcomeAcquittalDiscontinuanceOrFixedPenalty := false,
    prosecutionMotionLowestOrNoPenalty := true }

/-- Trigger holds, further factual discussion needed, no motion route (Negated). -/
def factsNegated : Section354Facts :=
  { quashedForLawViolationOnly := true, noFurtherFactualDiscussion := false,
    outcomeAcquittalDiscontinuanceOrFixedPenalty := true,
    prosecutionMotionLowestOrNoPenalty := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section354Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: further factual discussion is required and no other route applies. -/
theorem negated_witness : section354Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness (first route). -/
theorem holds_witness : section354Verdict factsHoldsFixed = StatutoryVerdict.holds := by
  decide

/-- Second Holds witness (prosecution-motion route). -/
theorem holds_motion_witness : section354Verdict factsHoldsMotion = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing only the no-further-discussion element from the first-route Holds vector
    turns Holds into Negated (no other route applies). -/
theorem boundary_witness :
    section354Verdict factsHoldsFixed = StatutoryVerdict.holds ∧
    section354Verdict
      { factsHoldsFixed with noFurtherFactualDiscussion := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger. -/
theorem holds_requires_trigger (f : Section354Facts)
    (h : section354Verdict f = StatutoryVerdict.holds) :
    f.quashedForLawViolationOnly = true := by
  cases f with
  | mk q n o p =>
    cases q <;> cases n <;> cases o <;> cases p <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section354Facts)
    (h : section354Verdict f = StatutoryVerdict.silent) :
    f.quashedForLawViolationOnly = false := by
  cases f with
  | mk q n o p =>
    cases q <;> cases n <;> cases o <;> cases p <;> revert h <;> decide

end NormVM.Clusters.StpoS354
