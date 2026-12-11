import NormVM.DeonticCore

-- VwGO § 130a Satz 1 (Entscheidung der Berufung durch Beschluss durch das Oberverwaltungsgericht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS130a

open NormVM.DeonticCore

/-- Conditions of VwGO § 130a Satz 1 as Boolean facts about one appeal. -/
structure Section130aFacts where
  /-- Trigger: über die Berufung ist vor dem Oberverwaltungsgericht zu entscheiden. -/
  appealBeforeOvg : Bool
  /-- Satz 1: das Oberverwaltungsgericht hält die Berufung einstimmig für begründet oder einstimmig für unbegründet. -/
  unanimousMeritsView : Bool
  /-- Satz 1: das Oberverwaltungsgericht hält eine mündliche Verhandlung nicht für erforderlich. -/
  oralHearingNotRequired : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appeal is to be decided by the OVG;
    Holds only when the unanimity condition and the no-oral-hearing condition both hold;
    otherwise Negated. -/
def section130aVerdict (f : Section130aFacts) : StatutoryVerdict :=
  if f.appealBeforeOvg then
    (if f.unanimousMeritsView && f.oralHearingNotRequired
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal before the OVG: § 130a is not engaged. -/
def factsSilent : Section130aFacts :=
  { appealBeforeOvg := false, unanimousMeritsView := false, oralHearingNotRequired := false }

/-- Appeal with a unanimous merits view and no oral hearing required (all conditions met). -/
def factsHolds : Section130aFacts :=
  { appealBeforeOvg := true, unanimousMeritsView := true, oralHearingNotRequired := true }

/-- Same as factsHolds, but an oral hearing is still considered required. -/
def factsHearingRequired : Section130aFacts :=
  { appealBeforeOvg := true, unanimousMeritsView := true, oralHearingNotRequired := false }

/-- Appeal with both conditions failing. -/
def factsBothFail : Section130aFacts :=
  { appealBeforeOvg := true, unanimousMeritsView := false, oralHearingNotRequired := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section130aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section130aVerdict factsBothFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section130aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the no-oral-hearing condition from not required to required
    turns Holds into Negated. -/
theorem boundary_witness :
    section130aVerdict factsHolds = StatutoryVerdict.holds ∧
    section130aVerdict factsHearingRequired = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element of Satz 1. -/
theorem holds_requires_all_elements (f : Section130aFacts)
    (h : section130aVerdict f = StatutoryVerdict.holds) :
    f.appealBeforeOvg = true ∧ f.unanimousMeritsView = true ∧
    f.oralHearingNotRequired = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no appeal is to be decided by the OVG. -/
theorem silent_requires_no_appeal (f : Section130aFacts)
    (h : section130aVerdict f = StatutoryVerdict.silent) :
    f.appealBeforeOvg = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS130a
