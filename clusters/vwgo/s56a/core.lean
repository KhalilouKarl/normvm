import NormVM.DeonticCore

-- VwGO § 56a Abs. 1 Satz 1 (öffentliche Bekanntmachung bei gleichen Bekanntgaben an mehr als fünfzig Personen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS56a

open NormVM.DeonticCore

/-- Conditions of VwGO § 56a Abs. 1 Satz 1 as facts about one proceeding. -/
structure Section56aFacts where
  /-- Trigger: gleiche Bekanntgaben sind erforderlich. -/
  sameNoticesRequired : Bool
  /-- Anzahl der Personen, an die gleiche Bekanntgaben erforderlich sind. -/
  recipientCount : Int
  deriving DecidableEq, Repr

/-- Silent when identical notices are not required; Holds when more than fifty
    persons must receive them (50 < count); otherwise Negated. -/
def section56aVerdict (f : Section56aFacts) : StatutoryVerdict :=
  if f.sameNoticesRequired then
    (if 50 < f.recipientCount then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No identical notices required: § 56a Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section56aFacts :=
  { sameNoticesRequired := false, recipientCount := 0 }

/-- Identical notices to 51 persons, the first count above fifty. -/
def factsHolds : Section56aFacts :=
  { sameNoticesRequired := true, recipientCount := 51 }

/-- Identical notices to exactly fifty persons: not more than fifty. -/
def factsAtFifty : Section56aFacts :=
  { sameNoticesRequired := true, recipientCount := 50 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section56aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section56aVerdict factsAtFifty = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section56aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the count moves from 51 to 50 (threshold "mehr als fünfzig"), Holds becomes Negated. -/
theorem boundary_witness :
    section56aVerdict factsHolds = StatutoryVerdict.holds ∧
    section56aVerdict factsAtFifty = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and a count above fifty. -/
theorem holds_requires_all_elements (f : Section56aFacts)
    (h : section56aVerdict f = StatutoryVerdict.holds) :
    f.sameNoticesRequired = true ∧ 50 < f.recipientCount := by
  unfold section56aVerdict at h
  split at h
  · rename_i ha
    split at h
    · rename_i hn
      exact ⟨ha, hn⟩
    · cases h
  · cases h

end NormVM.Clusters.VwgoS56a
