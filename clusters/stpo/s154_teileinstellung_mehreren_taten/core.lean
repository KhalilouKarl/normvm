import NormVM.DeonticCore

-- StPO § 154 Abs. 1 (Teileinstellung bei mehreren Taten): formal test of the discretionary
-- Absehen from prosecution of one act where another act carries a sanction.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS154

open NormVM.DeonticCore

/-- The four elements of § 154 Abs. 1 as Boolean facts about one prosecution. -/
structure Paragraph154Facts where
  /-- Strafe oder Maßregel wegen einer anderen Tat rechtskräftig verhängt oder zu erwarten. -/
  otherActSanction : Bool
  /-- Nr. 1: die Strafe für diese Tat fällt neben der anderen Sanktion nicht beträchtlich ins Gewicht. -/
  notConsiderable : Bool
  /-- Nr. 2: ein Urteil wegen dieser Tat ist in angemessener Frist nicht zu erwarten. -/
  noTimelyJudgment : Bool
  /-- Nr. 2: die Sanktion erscheint zur Einwirkung auf den Täter und zur Verteidigung der Rechtsordnung ausreichend. -/
  sufficientEffect : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 154 Abs. 1 verdict. Silent when no sanction for another act exists;
    Holds when Nr. 1 holds, or Nr. 2 holds (both of its conditions); otherwise Negated. -/
def paragraph154Verdict (f : Paragraph154Facts) : StatutoryVerdict :=
  if f.otherActSanction then
    (if f.notConsiderable || (f.noTimelyJudgment && f.sufficientEffect)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No sanction for another act: § 154 Abs. 1 is not engaged. -/
def factsSilent : Paragraph154Facts :=
  { otherActSanction := false, notConsiderable := false, noTimelyJudgment := false,
    sufficientEffect := false }

/-- Another act is sanctioned, but neither Nr. 1 nor Nr. 2 is met. -/
def factsNegated : Paragraph154Facts :=
  { otherActSanction := true, notConsiderable := false, noTimelyJudgment := false,
    sufficientEffect := false }

/-- Nr. 1 met: the sanction for this act does not weigh considerably beside the other one. -/
def factsHolds : Paragraph154Facts :=
  { otherActSanction := true, notConsiderable := true, noTimelyJudgment := false,
    sufficientEffect := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : paragraph154Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : paragraph154Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness (Nr. 1). -/
theorem holds_witness : paragraph154Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 (notConsiderable) from true to false turns Holds into Negated. -/
theorem boundary_witness :
    paragraph154Verdict factsHolds = StatutoryVerdict.holds ∧
    paragraph154Verdict { factsHolds with notConsiderable := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the sanction for another act (the trigger element). -/
theorem holds_requires_other_act_sanction (f : Paragraph154Facts)
    (h : paragraph154Verdict f = StatutoryVerdict.holds) :
    f.otherActSanction = true := by
  cases f with
  | mk o n t s => cases o <;> cases n <;> cases t <;> cases s <;> revert h <;> decide

/-- Silent is reached only when no sanction for another act exists. -/
theorem silent_requires_no_other_act (f : Paragraph154Facts)
    (h : paragraph154Verdict f = StatutoryVerdict.silent) :
    f.otherActSanction = false := by
  cases f with
  | mk o n t s => cases o <;> cases n <;> cases t <;> cases s <;> revert h <;> decide

end NormVM.Clusters.StpoS154
