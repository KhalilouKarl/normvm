import NormVM.DeonticCore

-- RVG § 14 Abs. 1 Satz 4 und 5: non-binding determination of a framework fee.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.RvgS14

open NormVM.DeonticCore

/-- The three elements of RVG § 14 Abs. 1 Satz 4-5 as Boolean facts about one fee determination. -/
structure Section14Facts where
  /-- Ist die Gebühr von einem Dritten zu ersetzen (Satz 4). -/
  thirdPartyReimbursable : Bool
  /-- Bei Rahmengebühren (Satz 1). -/
  frameworkFee : Bool
  /-- Die Bestimmung ist unbillig (Satz 5). -/
  determinationUnreasonable : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 14 elements that hold (0 to 3). -/
def Section14Facts.satisfiedCount (f : Section14Facts) : Nat :=
  cond f.thirdPartyReimbursable 1 0 + cond f.frameworkFee 1 0
    + cond f.determinationUnreasonable 1 0

/-- Three-valued verdict. Silent when the fee is not reimbursed by a third party;
    Holds only when all three elements hold; otherwise Negated. -/
def section14Verdict (f : Section14Facts) : StatutoryVerdict :=
  if f.thirdPartyReimbursable then
    (if f.frameworkFee && f.determinationUnreasonable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No third-party reimbursement: § 14 Abs. 1 Satz 4-5 is not engaged. -/
def factsSilent : Section14Facts :=
  { thirdPartyReimbursable := false, frameworkFee := true, determinationUnreasonable := true }

/-- Reimbursable framework fee, but the determination is not unreasonable. -/
def factsReasonable : Section14Facts :=
  { thirdPartyReimbursable := true, frameworkFee := true, determinationUnreasonable := false }

/-- Reimbursable framework fee with an unreasonable determination (3 of 3). -/
def factsNonBinding : Section14Facts :=
  { thirdPartyReimbursable := true, frameworkFee := true, determinationUnreasonable := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section14Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a reasonable determination remains binding. -/
theorem negated_witness : section14Verdict factsReasonable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an unreasonable determination of a reimbursable framework fee. -/
theorem holds_witness : section14Verdict factsNonBinding = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied elements:
    the unreasonableness of the determination flips Negated to Holds. -/
theorem boundary_witness :
    factsReasonable.satisfiedCount = 2 ∧ factsNonBinding.satisfiedCount = 3 ∧
    section14Verdict factsReasonable = StatutoryVerdict.negated ∧
    section14Verdict factsNonBinding = StatutoryVerdict.holds ∧
    factsNonBinding.satisfiedCount = factsReasonable.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 14 element. -/
theorem holds_requires_all_elements (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.holds) :
    f.thirdPartyReimbursable = true ∧ f.frameworkFee = true ∧
    f.determinationUnreasonable = true := by
  cases f with
  | mk t r u =>
    cases t <;> cases r <;> cases u <;> revert h <;> decide

/-- Silent is reached only when no third-party reimbursement is present. -/
theorem silent_requires_no_reimbursement (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.silent) :
    f.thirdPartyReimbursable = false := by
  cases f with
  | mk t r u =>
    cases t <;> cases r <;> cases u <;> revert h <;> decide

end NormVM.Clusters.RvgS14
