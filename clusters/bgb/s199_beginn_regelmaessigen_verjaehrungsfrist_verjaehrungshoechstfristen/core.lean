import NormVM.DeonticCore

-- BGB § 199 Abs. 1 (Beginn der regelmäßigen Verjährungsfrist).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS199

open NormVM.DeonticCore

/-- The three § 199 Abs. 1 conditions as Boolean facts about one claim. -/
structure Section199Facts where
  /-- Nr. 1: der Anspruch ist entstanden. -/
  claimArisen : Bool
  /-- Nr. 2: der Gläubiger erlangt Kenntnis oder müsste ohne grobe Fahrlässigkeit erlangen. -/
  creditorKnowledge : Bool
  /-- Vorbehalt: soweit nicht ein anderer Verjährungsbeginn bestimmt ist. -/
  otherStartDetermined : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 199 Abs. 1 verdict. Silent when the claim has not arisen;
    Holds when Nr. 1 and Nr. 2 hold and no other start is determined; otherwise Negated. -/
def section199Verdict (f : Section199Facts) : StatutoryVerdict :=
  if f.claimArisen then
    (if f.creditorKnowledge && !f.otherStartDetermined
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No claim has arisen: § 199 Abs. 1 is not engaged. -/
def factsSilent : Section199Facts :=
  { claimArisen := false, creditorKnowledge := false, otherStartDetermined := false }

/-- Claim arisen, but the creditor has neither knowledge nor a culpable-unawareness basis (Negated). -/
def factsNegated : Section199Facts :=
  { claimArisen := true, creditorKnowledge := false, otherStartDetermined := false }

/-- Claim arisen, creditor knowledge present, no other start determined (Holds). -/
def factsHolds : Section199Facts :=
  { claimArisen := true, creditorKnowledge := true, otherStartDetermined := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section199Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section199Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section199Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the creditor-knowledge element from false to true
    moves the verdict from Negated to Holds, with the other two elements unchanged. -/
theorem boundary_witness :
    section199Verdict factsNegated = StatutoryVerdict.negated ∧
    section199Verdict factsHolds = StatutoryVerdict.holds ∧
    factsNegated.claimArisen = factsHolds.claimArisen ∧
    factsNegated.otherStartDetermined = factsHolds.otherStartDetermined ∧
    factsNegated.creditorKnowledge = false ∧ factsHolds.creditorKnowledge = true := by
  decide

/-- Holds forces every § 199 Abs. 1 condition: Nr. 1, Nr. 2 and the absence of another start. -/
theorem holds_requires_all_elements (f : Section199Facts)
    (h : section199Verdict f = StatutoryVerdict.holds) :
    f.claimArisen = true ∧ f.creditorKnowledge = true ∧ f.otherStartDetermined = false := by
  cases f with
  | mk c k o =>
    cases c <;> cases k <;> cases o <;> revert h <;> decide

/-- Silent is reached only when the claim has not arisen. -/
theorem silent_requires_no_claim (f : Section199Facts)
    (h : section199Verdict f = StatutoryVerdict.silent) :
    f.claimArisen = false := by
  cases f with
  | mk c k o =>
    cases c <;> cases k <;> cases o <;> revert h <;> decide

end NormVM.Clusters.BgbS199
