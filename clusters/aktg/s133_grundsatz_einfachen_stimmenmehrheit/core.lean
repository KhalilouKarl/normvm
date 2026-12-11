import NormVM.DeonticCore

-- AktG § 133 Abs. 1 (einfache Stimmenmehrheit der Hauptversammlung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS133

open NormVM.DeonticCore

/-- Conditions of AktG § 133 Abs. 1 as Boolean facts about one resolution. -/
structure Section133Facts where
  /-- Trigger: ein Beschluss der Hauptversammlung ist zu fassen. -/
  hvResolution : Bool
  /-- Satz 1: der Beschluss erhält die Mehrheit der abgegebenen Stimmen. -/
  majorityOfVotesCast : Bool
  /-- Satz 1, Ausnahme: Gesetz oder Satzung bestimmen eine größere Mehrheit oder weitere Erfordernisse. -/
  higherRequirementSet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no resolution is to be passed; Holds only when the
    majority of votes cast is obtained and no higher requirement applies; otherwise Negated. -/
def section133Verdict (f : Section133Facts) : StatutoryVerdict :=
  if f.hvResolution then
    (if f.majorityOfVotesCast && !f.higherRequirementSet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No resolution to be passed: § 133 Abs. 1 is not engaged. -/
def factsSilent : Section133Facts :=
  { hvResolution := false, majorityOfVotesCast := false, higherRequirementSet := false }

/-- Resolution to be passed, majority of votes cast obtained, no higher requirement. -/
def factsHolds : Section133Facts :=
  { hvResolution := true, majorityOfVotesCast := true, higherRequirementSet := false }

/-- Same as factsHolds, but the majority of votes cast is not obtained. -/
def factsNoMajority : Section133Facts :=
  { hvResolution := true, majorityOfVotesCast := false, higherRequirementSet := false }

/-- Resolution to be passed, majority obtained, but a higher requirement is set (exception applies). -/
def factsHigherRequirement : Section133Facts :=
  { hvResolution := true, majorityOfVotesCast := true, higherRequirementSet := true }

/-- Resolution to be passed, no majority obtained and a higher requirement set. -/
def factsMultiFail : Section133Facts :=
  { hvResolution := true, majorityOfVotesCast := false, higherRequirementSet := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section133Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section133Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section133Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the majority of votes cast from obtained to not obtained turns
    Holds into Negated. -/
theorem boundary_witness :
    section133Verdict factsHolds = StatutoryVerdict.holds ∧
    section133Verdict factsNoMajority = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the majority of votes cast and the absence of a higher requirement. -/
theorem holds_requires_all_elements (f : Section133Facts)
    (h : section133Verdict f = StatutoryVerdict.holds) :
    f.hvResolution = true ∧ f.majorityOfVotesCast = true ∧
    f.higherRequirementSet = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no resolution is to be passed. -/
theorem silent_requires_no_resolution (f : Section133Facts)
    (h : section133Verdict f = StatutoryVerdict.silent) :
    f.hvResolution = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS133
