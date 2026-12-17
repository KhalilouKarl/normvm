import NormVM.DeonticCore

-- TierSchG § 11a Abs. 3 Satz 1 (Kennzeichnung von Hunden, Katzen und Primaten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS11a

open NormVM.DeonticCore

/-- Conditions of TierSchG § 11a Abs. 3 Satz 1 as Boolean facts about one breeding situation. -/
structure Section11aFacts where
  /-- Trigger: Wer Hunde, Katzen oder Primaten züchtet. -/
  breedsDogsCatsPrimates : Bool
  /-- Satz 1 Nr. 1: zur Verwendung in Tierversuchen bestimmt, oder Gewebe bzw. Organe zu wissenschaftlichen Zwecken bestimmt. -/
  intendedResearchPurpose : Bool
  /-- Satz 1 Nr. 2: zu einem der in § 6 Abs. 1 Satz 2 Nr. 4 genannten Zwecke bestimmt. -/
  intended6124Purpose : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no dogs, cats or primates are bred (trigger absent);
    Holds when breeding is present and at least one listed purpose (Nr. 1 or Nr. 2) applies;
    otherwise Negated. -/
def section11aVerdict (f : Section11aFacts) : StatutoryVerdict :=
  if f.breedsDogsCatsPrimates then
    (if f.intendedResearchPurpose || f.intended6124Purpose
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No breeding of dogs, cats or primates: § 11a Abs. 3 is not engaged. -/
def factsSilent : Section11aFacts :=
  { breedsDogsCatsPrimates := false, intendedResearchPurpose := false,
    intended6124Purpose := false }

/-- Breeding with a Nr. 1 purpose (animal experiments), no Nr. 2 purpose. -/
def factsHolds : Section11aFacts :=
  { breedsDogsCatsPrimates := true, intendedResearchPurpose := true,
    intended6124Purpose := false }

/-- Breeding with no listed purpose: the Nr. 1 alternative is removed from factsHolds. -/
def factsNegated : Section11aFacts :=
  { breedsDogsCatsPrimates := true, intendedResearchPurpose := false,
    intended6124Purpose := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section11aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section11aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section11aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 purpose from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section11aVerdict factsHolds = StatutoryVerdict.holds ∧
    section11aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one listed purpose (Nr. 1 or Nr. 2). -/
theorem holds_requires_all_elements (f : Section11aFacts)
    (h : section11aVerdict f = StatutoryVerdict.holds) :
    f.breedsDogsCatsPrimates = true ∧
    (f.intendedResearchPurpose = true ∨ f.intended6124Purpose = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no dogs, cats or primates are bred. -/
theorem silent_requires_no_breeding (f : Section11aFacts)
    (h : section11aVerdict f = StatutoryVerdict.silent) :
    f.breedsDogsCatsPrimates = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TierschgS11a
