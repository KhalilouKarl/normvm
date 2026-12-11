import NormVM.DeonticCore

-- ArbGG § 69 Abs. 2 (second half): omission of the Entscheidungsgründe by the appellate court.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS69

open NormVM.DeonticCore

/-- The three elements of ArbGG § 69 Abs. 2 (second half) as Boolean facts about one judgment. -/
structure Section69Facts where
  /-- E1: Urteil des Berufungsgerichts (trigger). -/
  appellateCourtJudgment : Bool
  /-- E2: das Berufungsgericht folgt den Gründen der angefochtenen Entscheidung. -/
  followsAppealedReasons : Bool
  /-- E3: dies wird in seinem Urteil festgestellt. -/
  statedInJudgment : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the judgment is not an appellate judgment (norm not engaged);
    Holds only when all three elements hold; otherwise Negated. -/
def section69Verdict (f : Section69Facts) : StatutoryVerdict :=
  if f.appellateCourtJudgment then
    (if f.followsAppealedReasons && f.statedInJudgment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an appellate judgment: § 69 Abs. 2 is not engaged. -/
def factsSilent : Section69Facts :=
  { appellateCourtJudgment := false, followsAppealedReasons := false, statedInJudgment := false }

/-- Appellate judgment that does not follow the appealed reasons (E2 fails). -/
def factsNotFollowed : Section69Facts :=
  { appellateCourtJudgment := true, followsAppealedReasons := false, statedInJudgment := false }

/-- Appellate judgment that follows the appealed reasons but does not state this (E3 fails). -/
def factsUnstated : Section69Facts :=
  { appellateCourtJudgment := true, followsAppealedReasons := true, statedInJudgment := false }

/-- Appellate judgment with all three elements (Entscheidungsgründe may be omitted). -/
def factsHolds : Section69Facts :=
  { appellateCourtJudgment := true, followsAppealedReasons := true, statedInJudgment := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section69Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the reasons are not stated in the judgment. -/
theorem negated_witness : section69Verdict factsUnstated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: appellate judgment, reasons followed and stated. -/
theorem holds_witness : section69Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the statement element (E3) moves the verdict from Negated to Holds. -/
theorem boundary_witness :
    factsUnstated.statedInJudgment = false ∧ factsHolds.statedInJudgment = true ∧
    factsUnstated.appellateCourtJudgment = factsHolds.appellateCourtJudgment ∧
    factsUnstated.followsAppealedReasons = factsHolds.followsAppealedReasons ∧
    section69Verdict factsUnstated = StatutoryVerdict.negated ∧
    section69Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces every element, including the statement in the judgment. -/
theorem holds_requires_all_elements (f : Section69Facts)
    (h : section69Verdict f = StatutoryVerdict.holds) :
    f.appellateCourtJudgment = true ∧ f.followsAppealedReasons = true ∧
    f.statedInJudgment = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the judgment is not an appellate judgment. -/
theorem silent_requires_not_appellate (f : Section69Facts)
    (h : section69Verdict f = StatutoryVerdict.silent) :
    f.appellateCourtJudgment = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ArbggS69
