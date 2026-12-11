import NormVM.DeonticCore

-- BVerfGG § 93d Abs. 3 Satz 2 (Annahme durch den Senat bei mindestens drei zustimmenden Richtern).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BverfggS93d

open NormVM.DeonticCore

/-- Elements of BVerfGG § 93d Abs. 3 Satz 2 as facts about one acceptance decision. -/
structure Section93dFacts where
  /-- Trigger: die Annahme der Verfassungsbeschwerde ist Gegenstand einer Entscheidung des Senats. -/
  senateAcceptance : Bool
  /-- Anzahl der Richter, die der Annahme zustimmen. -/
  consentingJudges : Int
  deriving DecidableEq, Repr

/-- Three-valued § 93d Abs. 3 Satz 2 verdict.
    Silent when no senate acceptance decision is at issue;
    Holds when at least three judges consent; otherwise Negated. -/
def section93dVerdict (f : Section93dFacts) : StatutoryVerdict :=
  if f.senateAcceptance then
    (if 3 ≤ f.consentingJudges then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Holds vector: senate acceptance at issue, exactly three consenting judges (threshold). -/
def factsHoldsAtThreshold : Section93dFacts :=
  { senateAcceptance := true, consentingJudges := 3 }

/-- Holds vector with more than the minimum number of consenting judges. -/
def factsHoldsAbove : Section93dFacts :=
  { senateAcceptance := true, consentingJudges := 5 }

/-- Negated vector: two consenting judges, one below the threshold. -/
def factsNegated : Section93dFacts :=
  { senateAcceptance := true, consentingJudges := 2 }

/-- Silent vector: no senate acceptance decision at issue. -/
def factsSilent : Section93dFacts :=
  { senateAcceptance := false, consentingJudges := 3 }

/-- Non-empty Holds witness. -/
theorem holds_witness : section93dVerdict factsHoldsAtThreshold = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness: two consenting judges are below the threshold of three. -/
theorem negated_witness : section93dVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness: no senate acceptance decision at issue. -/
theorem silent_witness : section93dVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary transition at the threshold: two versus three consenting judges
    flips Negated to Holds, with the count rising by exactly one. -/
theorem boundary_witness :
    factsNegated.consentingJudges = 2 ∧ factsHoldsAtThreshold.consentingJudges = 3 ∧
    section93dVerdict factsNegated = StatutoryVerdict.negated ∧
    section93dVerdict factsHoldsAtThreshold = StatutoryVerdict.holds ∧
    factsHoldsAtThreshold.consentingJudges = factsNegated.consentingJudges + 1 := by
  decide

/-- Holds forces the trigger and at least three consenting judges. -/
theorem holds_requires_each (f : Section93dFacts)
    (h : section93dVerdict f = StatutoryVerdict.holds) :
    f.senateAcceptance = true ∧ 3 ≤ f.consentingJudges := by
  unfold section93dVerdict at h
  split at h
  · rename_i hs
    split at h
    · rename_i hj
      exact ⟨hs, hj⟩
    · exact absurd h (by decide)
  · exact absurd h (by decide)

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section93dFacts)
    (h : section93dVerdict f = StatutoryVerdict.silent) :
    f.senateAcceptance = false := by
  unfold section93dVerdict at h
  split at h
  · split at h <;> exact absurd h (by decide)
  · rename_i hs
    cases hb : f.senateAcceptance
    · rfl
    · exact absurd hb hs

end NormVM.Clusters.BverfggS93d
