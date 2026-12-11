import NormVM.DeonticCore

-- ZVG § 50 Abs. 2 (Gleichstellung weiterer Fälle bei berücksichtigten Rechten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZvgS50

open NormVM.DeonticCore

/-- Conditions of ZVG § 50 Abs. 2 as Boolean facts about one berücksichtigtes Recht. -/
structure Section50Facts where
  /-- Trigger: Hypothek, Grundschuld oder Rentenschuld bei der Feststellung des geringsten Gebots berücksichtigt. -/
  consideredInMinimumBid : Bool
  /-- Abs. 2 Nr. 1: Recht bedingt, aufschiebende Bedingung fällt aus oder auflösende Bedingung tritt ein. -/
  conditionalRightConditionFails : Bool
  /-- Abs. 2 Nr. 2: Recht besteht an anderem Grundstück und erlischt am versteigerten Grundstück (Gesamthypothek). -/
  gesamthypothekExtinction : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the right was not considered in the geringstes Gebot;
    Holds when the right was considered and at least one numbered case of Abs. 2 applies;
    otherwise Negated. -/
def section50Verdict (f : Section50Facts) : StatutoryVerdict :=
  if f.consideredInMinimumBid then
    (if f.conditionalRightConditionFails || f.gesamthypothekExtinction
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No berücksichtigtes Recht: Abs. 2 is not engaged. -/
def factsSilent : Section50Facts :=
  { consideredInMinimumBid := false, conditionalRightConditionFails := false,
    gesamthypothekExtinction := false }

/-- Berücksichtigtes Recht, Abs. 2 Nr. 1 applies, Nr. 2 does not. -/
def factsHolds : Section50Facts :=
  { consideredInMinimumBid := true, conditionalRightConditionFails := true,
    gesamthypothekExtinction := false }

/-- Berücksichtigtes Recht, neither numbered case applies. -/
def factsNegated : Section50Facts :=
  { consideredInMinimumBid := true, conditionalRightConditionFails := false,
    gesamthypothekExtinction := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section50Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section50Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section50Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Abs. 2 Nr. 1 from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section50Verdict factsHolds = StatutoryVerdict.holds ∧
    section50Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one numbered case of Abs. 2. -/
theorem holds_requires_all_elements (f : Section50Facts)
    (h : section50Verdict f = StatutoryVerdict.holds) :
    f.consideredInMinimumBid = true ∧
    (f.conditionalRightConditionFails = true ∨ f.gesamthypothekExtinction = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the right was not considered in the geringstes Gebot. -/
theorem silent_requires_no_considered (f : Section50Facts)
    (h : section50Verdict f = StatutoryVerdict.silent) :
    f.consideredInMinimumBid = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZvgS50
