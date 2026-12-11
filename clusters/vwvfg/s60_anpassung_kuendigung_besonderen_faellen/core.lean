import NormVM.DeonticCore

-- VwVfG § 60 Abs. 1 Satz 1 (Kündigungsalternative): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS60

open NormVM.DeonticCore

/-- Conditions of VwVfG § 60 Abs. 1 Satz 1 (termination alternative) as Boolean facts about one contract. -/
structure Section60Facts where
  /-- Trigger: die maßgebenden Verhältnisse haben sich seit Abschluss so wesentlich geändert. -/
  circumstancesChangedMaterially : Bool
  /-- Einer Vertragspartei ist das Festhalten nicht zuzumuten. -/
  holdingUnreasonable : Bool
  /-- Eine Anpassung ist nicht möglich oder einer Vertragspartei nicht zuzumuten. -/
  adjustmentImpossibleOrUnreasonable : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the circumstances did not change materially;
    Holds only when the unreasonableness and the adjustment condition both hold;
    otherwise Negated. -/
def section60Verdict (f : Section60Facts) : StatutoryVerdict :=
  if f.circumstancesChangedMaterially then
    (if f.holdingUnreasonable && f.adjustmentImpossibleOrUnreasonable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No material change of circumstances: § 60 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section60Facts :=
  { circumstancesChangedMaterially := false, holdingUnreasonable := false,
    adjustmentImpossibleOrUnreasonable := false }

/-- Material change, Festhalten unzumutbar, and Anpassung nicht möglich (all conditions met). -/
def factsHolds : Section60Facts :=
  { circumstancesChangedMaterially := true, holdingUnreasonable := true,
    adjustmentImpossibleOrUnreasonable := true }

/-- Same as factsHolds, but Festhalten is not unzumutbar for a contracting party. -/
def factsHoldingReasonable : Section60Facts :=
  { circumstancesChangedMaterially := true, holdingUnreasonable := false,
    adjustmentImpossibleOrUnreasonable := true }

/-- Material change, but neither condition of the termination alternative holds. -/
def factsMultiFail : Section60Facts :=
  { circumstancesChangedMaterially := true, holdingUnreasonable := false,
    adjustmentImpossibleOrUnreasonable := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section60Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section60Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section60Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the unreasonableness element from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section60Verdict factsHolds = StatutoryVerdict.holds ∧
    section60Verdict factsHoldingReasonable = StatutoryVerdict.negated := by
  decide

/-- Holds forces the change of circumstances, the unreasonableness and the adjustment condition. -/
theorem holds_requires_all_elements (f : Section60Facts)
    (h : section60Verdict f = StatutoryVerdict.holds) :
    f.circumstancesChangedMaterially = true ∧ f.holdingUnreasonable = true ∧
    f.adjustmentImpossibleOrUnreasonable = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the circumstances did not change materially. -/
theorem silent_requires_no_change (f : Section60Facts)
    (h : section60Verdict f = StatutoryVerdict.silent) :
    f.circumstancesChangedMaterially = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS60
