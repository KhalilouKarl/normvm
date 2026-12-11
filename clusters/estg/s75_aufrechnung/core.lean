import NormVM.DeonticCore

-- EStG § 75 Abs. 1 (Aufrechnung von Kindergeld-Erstattungsansprüchen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS75

open NormVM.DeonticCore

/-- Conditions of EStG § 75 Abs. 1 as Boolean facts about one offset. -/
structure Section75Facts where
  /-- Trigger: Anspruch auf Erstattung von Kindergeld. -/
  refundClaimKindergeld : Bool
  /-- Gegenforderung: Anspruch auf Kindergeld, gegen den aufgerechnet wird. -/
  offsetTargetKindergeldClaim : Bool
  /-- Nachweis: der Leistungsberechtigte weist nach, dass er durch die Aufrechnung hilfebedürftig wird. -/
  beneficiaryProvesHardship : Bool
  deriving DecidableEq, Repr

/-- Silent when no refund claim for Kindergeld is present; Holds only when the offset target
    exists and the beneficiary does not prove hardship; otherwise Negated. -/
def section75Verdict (f : Section75Facts) : StatutoryVerdict :=
  if f.refundClaimKindergeld then
    (if f.offsetTargetKindergeldClaim && !f.beneficiaryProvesHardship
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No refund claim: § 75 Abs. 1 is not engaged. -/
def factsSilent : Section75Facts :=
  { refundClaimKindergeld := false, offsetTargetKindergeldClaim := false,
    beneficiaryProvesHardship := false }

/-- Refund claim and offset target present, no proof of hardship (all conditions met). -/
def factsHolds : Section75Facts :=
  { refundClaimKindergeld := true, offsetTargetKindergeldClaim := true,
    beneficiaryProvesHardship := false }

/-- Same as factsHolds, but the beneficiary proves that the offset would make him or her needy. -/
def factsHardshipProven : Section75Facts :=
  { refundClaimKindergeld := true, offsetTargetKindergeldClaim := true,
    beneficiaryProvesHardship := true }

/-- Refund claim present, no offset target, hardship proven (two conditions failing). -/
def factsMultiFail : Section75Facts :=
  { refundClaimKindergeld := true, offsetTargetKindergeldClaim := false,
    beneficiaryProvesHardship := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section75Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section75Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section75Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the hardship proof from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section75Verdict factsHolds = StatutoryVerdict.holds ∧
    section75Verdict factsHardshipProven = StatutoryVerdict.negated := by
  decide

/-- Holds forces the refund claim, the offset target and the absence of the hardship proof. -/
theorem holds_requires_all_elements (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.holds) :
    f.refundClaimKindergeld = true ∧ f.offsetTargetKindergeldClaim = true ∧
    f.beneficiaryProvesHardship = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no refund claim for Kindergeld is present. -/
theorem silent_requires_no_refund_claim (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.silent) :
    f.refundClaimKindergeld = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS75
