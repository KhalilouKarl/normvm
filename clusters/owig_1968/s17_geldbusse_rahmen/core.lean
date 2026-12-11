import NormVM.DeonticCore

-- OWiG § 17 Abs. 1 (Geldbußenrahmen): minimum fine and default ceiling of one thousand euros.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.OwigS17Geldbusse

open NormVM.DeonticCore

/-- Facts about one administrative fine under OWiG § 17 Abs. 1. Money is in EUR cents. -/
structure OwigS17Facts where
  /-- E1: eine Geldbuße wird festgesetzt (scope gate). -/
  fineImposed : Bool
  /-- The special law sets another maximum (wenn das Gesetz nichts anderes bestimmt). -/
  specialLawSetsMaximum : Bool
  /-- The fine amount in EUR cents. -/
  amountCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no fine is imposed; Holds when the amount is at least
    500 cents and, unless a special law sets its own maximum, at most 100000 cents;
    otherwise Negated. -/
def owigS17Verdict (f : OwigS17Facts) : StatutoryVerdict :=
  if f.fineImposed then
    (if decide (500 ≤ f.amountCents) &&
        (f.specialLawSetsMaximum || decide (f.amountCents ≤ 100000))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No fine imposed: § 17 Abs. 1 is not engaged. -/
def factsSilent : OwigS17Facts :=
  { fineImposed := false, specialLawSetsMaximum := false, amountCents := 0 }

/-- Fine of 1000.01 euros with no special maximum: one cent above the default ceiling. -/
def factsAboveCeiling : OwigS17Facts :=
  { fineImposed := true, specialLawSetsMaximum := false, amountCents := 100001 }

/-- Fine of 500 euros with no special maximum: at the minimum and well under the ceiling. -/
def factsInRange : OwigS17Facts :=
  { fineImposed := true, specialLawSetsMaximum := false, amountCents := 50000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : owigS17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: amount above the default ceiling. -/
theorem negated_witness : owigS17Verdict factsAboveCeiling = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: amount within the statutory range. -/
theorem holds_witness : owigS17Verdict factsInRange = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the default ceiling: 100000 cents is Holds, 100001 cents is Negated. -/
theorem boundary_witness :
    owigS17Verdict { fineImposed := true, specialLawSetsMaximum := false, amountCents := 100000 }
      = StatutoryVerdict.holds ∧
    owigS17Verdict { fineImposed := true, specialLawSetsMaximum := false, amountCents := 100001 }
      = StatutoryVerdict.negated := by
  decide

/-- Silent is reached only when no fine is imposed. -/
theorem silent_requires_no_fine (f : OwigS17Facts)
    (h : owigS17Verdict f = StatutoryVerdict.silent) :
    f.fineImposed = false := by
  cases f with
  | mk fi sp amt =>
    cases fi with
    | false => rfl
    | true =>
      revert h
      show (if decide (500 ≤ amt) && (sp || decide (amt ≤ 100000))
            then StatutoryVerdict.holds else StatutoryVerdict.negated)
            = StatutoryVerdict.silent → true = false
      split <;> intro h <;> cases h

end NormVM.Clusters.OwigS17Geldbusse
