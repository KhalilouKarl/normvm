import NormVM.DeonticCore

-- FamFG § 32 Abs. 3 Satz 1 (Teilnahme per Bild- und Tonübertragung an der Erörterung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS32

open NormVM.DeonticCore

/-- Conditions of FamFG § 32 Abs. 3 Satz 1 as Boolean facts about one Erörterung. -/
structure Section32Facts where
  /-- Trigger: die Teilnahme per Bild- und Tonübertragung wird auf Antrag eines Beteiligten
      oder von Amts wegen in Betracht gezogen. -/
  videoRequestedOrExOfficio : Bool
  /-- Satz 1: in geeigneten Fällen. -/
  suitableCase : Bool
  /-- Satz 1: soweit ausreichende Kapazitäten zur Verfügung stehen. -/
  sufficientCapacity : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the video participation is not considered at all;
    Holds only when the case is suitable and capacities are sufficient; otherwise Negated. -/
def section32Verdict (f : Section32Facts) : StatutoryVerdict :=
  if f.videoRequestedOrExOfficio then
    (if f.suitableCase && f.sufficientCapacity
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No request and no ex officio consideration: § 32 Abs. 3 is not engaged. -/
def factsSilent : Section32Facts :=
  { videoRequestedOrExOfficio := false, suitableCase := false, sufficientCapacity := false }

/-- Video participation considered, suitable case, sufficient capacities (all conditions met). -/
def factsHolds : Section32Facts :=
  { videoRequestedOrExOfficio := true, suitableCase := true, sufficientCapacity := true }

/-- Same as factsHolds, but the case is not suitable. -/
def factsNoSuitable : Section32Facts :=
  { videoRequestedOrExOfficio := true, suitableCase := false, sufficientCapacity := true }

/-- Video participation considered, but neither condition of Satz 1 is met. -/
def factsMultiFail : Section32Facts :=
  { videoRequestedOrExOfficio := true, suitableCase := false, sufficientCapacity := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section32Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section32Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section32Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the suitable-case condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section32Verdict factsHolds = StatutoryVerdict.holds ∧
    section32Verdict factsNoSuitable = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Satz 1. -/
theorem holds_requires_all_elements (f : Section32Facts)
    (h : section32Verdict f = StatutoryVerdict.holds) :
    f.videoRequestedOrExOfficio = true ∧ f.suitableCase = true ∧
    f.sufficientCapacity = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the video participation is not considered. -/
theorem silent_requires_no_trigger (f : Section32Facts)
    (h : section32Verdict f = StatutoryVerdict.silent) :
    f.videoRequestedOrExOfficio = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS32
