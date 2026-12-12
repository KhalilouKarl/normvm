import NormVM.DeonticCore

-- ZPO § 94 (Kosten bei übergegangenem Anspruch): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS94

open NormVM.DeonticCore

/-- Conditions of ZPO § 94 Satz 1 as Boolean facts about one claim. -/
structure Section94Facts where
  /-- Trigger: der Kläger macht einen auf ihn übergangenen Anspruch geltend. -/
  claimAssertedTransferred : Bool
  /-- Ohne dass der Kläger vor Klageerhebung den Übergang mitgeteilt und auf Verlangen nachgewiesen hat. -/
  noticeOrProofOmitted : Bool
  /-- Der Beklagte ist durch die Unterlassung veranlasst worden, den Anspruch zu bestreiten. -/
  defendantInducedToContest : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the plaintiff does not assert a transferred claim;
    Holds only when the omission and the causal link to the contest both hold;
    otherwise Negated. -/
def section94Verdict (f : Section94Facts) : StatutoryVerdict :=
  if f.claimAssertedTransferred then
    (if f.noticeOrProofOmitted && f.defendantInducedToContest
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No transferred claim is asserted: § 94 is not engaged. -/
def factsSilent : Section94Facts :=
  { claimAssertedTransferred := false, noticeOrProofOmitted := false,
    defendantInducedToContest := false }

/-- Transferred claim asserted, omission present and causal link present (all conditions met). -/
def factsHolds : Section94Facts :=
  { claimAssertedTransferred := true, noticeOrProofOmitted := true,
    defendantInducedToContest := true }

/-- Same as factsHolds, but the notice and proof were given before filing. -/
def factsNoticeGiven : Section94Facts :=
  { claimAssertedTransferred := true, noticeOrProofOmitted := false,
    defendantInducedToContest := true }

/-- Transferred claim asserted, omission present, but the defendant was not induced to contest. -/
def factsNoCausation : Section94Facts :=
  { claimAssertedTransferred := true, noticeOrProofOmitted := true,
    defendantInducedToContest := false }

/-- Transferred claim asserted with several conditions failing. -/
def factsMultiFail : Section94Facts :=
  { claimAssertedTransferred := true, noticeOrProofOmitted := false,
    defendantInducedToContest := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section94Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section94Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section94Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the notice-or-proof element from omitted to given turns
    Holds into Negated. -/
theorem boundary_witness :
    section94Verdict factsHolds = StatutoryVerdict.holds ∧
    section94Verdict factsNoticeGiven = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 94 Satz 1. -/
theorem holds_requires_all_elements (f : Section94Facts)
    (h : section94Verdict f = StatutoryVerdict.holds) :
    f.claimAssertedTransferred = true ∧ f.noticeOrProofOmitted = true ∧
    f.defendantInducedToContest = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no transferred claim is asserted. -/
theorem silent_requires_no_claim (f : Section94Facts)
    (h : section94Verdict f = StatutoryVerdict.silent) :
    f.claimAssertedTransferred = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS94
