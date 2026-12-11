import NormVM.DeonticCore

-- AktG § 122 Abs. 1 Satz 1 and Satz 3 (Einberufung auf Verlangen einer Minderheit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS122

open NormVM.DeonticCore

/-- Conditions of AktG § 122 Abs. 1 Satz 1 and Satz 3 as facts about one demand. -/
structure Section122Facts where
  /-- Trigger: Aktionäre verlangen die Einberufung der Hauptversammlung. -/
  convocationDemanded : Bool
  /-- Satz 1: Anteile erreichen zusammen den zwanzigsten Teil des Grundkapitals. -/
  shareholdingReachesTwentieth : Bool
  /-- Satz 1: schriftlich unter Angabe des Zwecks und der Gründe. -/
  demandWrittenWithPurposeReasons : Bool
  /-- Satz 1: das Verlangen ist an den Vorstand zu richten. -/
  demandAddressedToBoard : Bool
  /-- Satz 3: Tage seit mindestens 90 Tagen vor dem Tag des Zugangs Inhaber der Aktien. -/
  holdingPeriodDays : Int
  /-- Satz 3: die Aktien bis zur Entscheidung des Vorstands halten. -/
  heldUntilBoardDecision : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no demand is made; Holds only when every condition holds;
    otherwise Negated. -/
def section122Verdict (f : Section122Facts) : StatutoryVerdict :=
  if f.convocationDemanded = true then
    (if f.shareholdingReachesTwentieth = true ∧ f.demandWrittenWithPurposeReasons = true
        ∧ f.demandAddressedToBoard = true ∧ 90 ≤ f.holdingPeriodDays
        ∧ f.heldUntilBoardDecision = true
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No demand by shareholders: § 122 Abs. 1 is not engaged. -/
def factsSilent : Section122Facts :=
  { convocationDemanded := false, shareholdingReachesTwentieth := false,
    demandWrittenWithPurposeReasons := false, demandAddressedToBoard := false,
    holdingPeriodDays := 0, heldUntilBoardDecision := false }

/-- Demand with all conditions met, holding period exactly 90 days. -/
def factsHolds : Section122Facts :=
  { convocationDemanded := true, shareholdingReachesTwentieth := true,
    demandWrittenWithPurposeReasons := true, demandAddressedToBoard := true,
    holdingPeriodDays := 90, heldUntilBoardDecision := true }

/-- Same as factsHolds, but the holding period is 89 days (one day short). -/
def factsEarly : Section122Facts :=
  { convocationDemanded := true, shareholdingReachesTwentieth := true,
    demandWrittenWithPurposeReasons := true, demandAddressedToBoard := true,
    holdingPeriodDays := 89, heldUntilBoardDecision := true }

/-- Demand with several conditions failing. -/
def factsMultiFail : Section122Facts :=
  { convocationDemanded := true, shareholdingReachesTwentieth := false,
    demandWrittenWithPurposeReasons := false, demandAddressedToBoard := false,
    holdingPeriodDays := 10, heldUntilBoardDecision := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section122Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section122Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section122Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the holding period of 90 days gives Holds, 89 days gives Negated;
    no other element differs. -/
theorem boundary_witness :
    section122Verdict factsHolds = StatutoryVerdict.holds ∧
    section122Verdict factsEarly = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and Satz 3, including the 90-day holding period. -/
theorem holds_requires_all_elements (f : Section122Facts)
    (h : section122Verdict f = StatutoryVerdict.holds) :
    f.convocationDemanded = true ∧ f.shareholdingReachesTwentieth = true ∧
    f.demandWrittenWithPurposeReasons = true ∧ f.demandAddressedToBoard = true ∧
    90 ≤ f.holdingPeriodDays ∧ f.heldUntilBoardDecision = true := by
  unfold section122Verdict at h
  by_cases hA : f.convocationDemanded = true
  · rw [if_pos hA] at h
    by_cases hB : f.shareholdingReachesTwentieth = true ∧ f.demandWrittenWithPurposeReasons = true
        ∧ f.demandAddressedToBoard = true ∧ 90 ≤ f.holdingPeriodDays
        ∧ f.heldUntilBoardDecision = true
    · exact ⟨hA, hB.1, hB.2.1, hB.2.2.1, hB.2.2.2.1, hB.2.2.2.2⟩
    · rw [if_neg hB] at h
      cases h
  · rw [if_neg hA] at h
    cases h

/-- Silent is reached only when no demand is made by shareholders. -/
theorem silent_requires_no_demand (f : Section122Facts)
    (h : section122Verdict f = StatutoryVerdict.silent) :
    f.convocationDemanded ≠ true := by
  unfold section122Verdict at h
  by_cases hA : f.convocationDemanded = true
  · rw [if_pos hA] at h
    by_cases hB : f.shareholdingReachesTwentieth = true ∧ f.demandWrittenWithPurposeReasons = true
        ∧ f.demandAddressedToBoard = true ∧ 90 ≤ f.holdingPeriodDays
        ∧ f.heldUntilBoardDecision = true
    · rw [if_pos hB] at h
      cases h
    · rw [if_neg hB] at h
      cases h
  · exact hA

end NormVM.Clusters.AktgS122
