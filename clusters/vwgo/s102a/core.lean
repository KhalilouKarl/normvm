import NormVM.DeonticCore

-- VwGO § 102a Abs. 2 Satz 1 (Teilnahme per Bild- und Tonübertragung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS102a

open NormVM.DeonticCore

/-- Conditions of VwGO § 102a Abs. 2 Satz 1 (with Abs. 1 Satz 1) as Boolean facts. -/
structure Section102aFacts where
  /-- Trigger: die Teilnahme per Bild- und Tonübertragung steht zur Entscheidung. -/
  videoParticipationConsidered : Bool
  /-- Abs. 1 Satz 1: in geeigneten Fällen. -/
  suitableCase : Bool
  /-- Abs. 1 Satz 1: soweit ausreichende Kapazitäten zur Verfügung stehen. -/
  capacityAvailable : Bool
  /-- Abs. 2 Satz 1: auf Antrag eines Verfahrensbeteiligten oder von Amts wegen. -/
  initiatedByApplicationOrExOfficio : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the participation is not under decision;
    Holds only when every condition holds; otherwise Negated. -/
def section102aVerdict (f : Section102aFacts) : StatutoryVerdict :=
  if f.videoParticipationConsidered then
    (if f.suitableCase && f.capacityAvailable && f.initiatedByApplicationOrExOfficio
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No participation by picture and sound transmission under decision: Abs. 2 is not engaged. -/
def factsSilent : Section102aFacts :=
  { videoParticipationConsidered := false, suitableCase := false, capacityAvailable := false,
    initiatedByApplicationOrExOfficio := false }

/-- All conditions met. -/
def factsHolds : Section102aFacts :=
  { videoParticipationConsidered := true, suitableCase := true, capacityAvailable := true,
    initiatedByApplicationOrExOfficio := true }

/-- Same as factsHolds, but the capacity condition is absent. -/
def factsNoCapacity : Section102aFacts :=
  { videoParticipationConsidered := true, suitableCase := true, capacityAvailable := false,
    initiatedByApplicationOrExOfficio := true }

/-- Several conditions failing. -/
def factsMultiFail : Section102aFacts :=
  { videoParticipationConsidered := true, suitableCase := false, capacityAvailable := false,
    initiatedByApplicationOrExOfficio := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section102aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section102aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section102aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the capacity condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section102aVerdict factsHolds = StatutoryVerdict.holds ∧
    section102aVerdict factsNoCapacity = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1 (with Abs. 1 Satz 1). -/
theorem holds_requires_all_elements (f : Section102aFacts)
    (h : section102aVerdict f = StatutoryVerdict.holds) :
    f.videoParticipationConsidered = true ∧ f.suitableCase = true ∧
    f.capacityAvailable = true ∧ f.initiatedByApplicationOrExOfficio = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the participation is not under decision. -/
theorem silent_requires_no_consideration (f : Section102aFacts)
    (h : section102aVerdict f = StatutoryVerdict.silent) :
    f.videoParticipationConsidered = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS102a
