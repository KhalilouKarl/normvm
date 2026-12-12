import NormVM.DeonticCore

-- ZPO § 694 Abs. 1 (Widerspruch gegen den Mahnbescheid): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS694

open NormVM.DeonticCore

/-- Conditions of ZPO § 694 Abs. 1 Satz 1 as Boolean facts about one objection. -/
structure Section694Facts where
  /-- Trigger: der Antragsgegner erhebt einen Widerspruch gegen den Anspruch oder einen Teil des Anspruchs. -/
  widerspruchSubmitted : Bool
  /-- Satz 1: schriftlich. -/
  inWriting : Bool
  /-- Satz 1: bei dem Gericht, das den Mahnbescheid erlassen hat. -/
  filedWithIssuingCourt : Bool
  /-- Satz 1: solange der Vollstreckungsbescheid nicht verfügt ist. -/
  beforeVollstreckungsbescheid : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no objection is filed; Holds only when every
    condition of Abs. 1 Satz 1 holds; otherwise Negated. -/
def section694Verdict (f : Section694Facts) : StatutoryVerdict :=
  if f.widerspruchSubmitted then
    (if f.inWriting && f.filedWithIssuingCourt && f.beforeVollstreckungsbescheid
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No objection filed: § 694 Abs. 1 is not engaged. -/
def factsSilent : Section694Facts :=
  { widerspruchSubmitted := false, inWriting := false, filedWithIssuingCourt := false,
    beforeVollstreckungsbescheid := false }

/-- Objection filed in writing, at the issuing court, before the Vollstreckungsbescheid
    (all conditions met). -/
def factsHolds : Section694Facts :=
  { widerspruchSubmitted := true, inWriting := true, filedWithIssuingCourt := true,
    beforeVollstreckungsbescheid := true }

/-- Same as factsHolds, but the objection is not raised in writing. -/
def factsNotWritten : Section694Facts :=
  { widerspruchSubmitted := true, inWriting := false, filedWithIssuingCourt := true,
    beforeVollstreckungsbescheid := true }

/-- Objection filed with several conditions failing (not in writing, wrong court). -/
def factsMultiFail : Section694Facts :=
  { widerspruchSubmitted := true, inWriting := false, filedWithIssuingCourt := false,
    beforeVollstreckungsbescheid := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section694Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section694Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section694Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the written form from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section694Verdict factsHolds = StatutoryVerdict.holds ∧
    section694Verdict factsNotWritten = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section694Facts)
    (h : section694Verdict f = StatutoryVerdict.holds) :
    f.widerspruchSubmitted = true ∧ f.inWriting = true ∧
    f.filedWithIssuingCourt = true ∧ f.beforeVollstreckungsbescheid = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no objection is filed. -/
theorem silent_requires_no_objection (f : Section694Facts)
    (h : section694Verdict f = StatutoryVerdict.silent) :
    f.widerspruchSubmitted = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS694
