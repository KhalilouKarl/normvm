import NormVM.DeonticCore

-- AktG § 117 Abs. 1 (Schadenersatzpflicht bei Beeinflussung von Organmitgliedern): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS117

open NormVM.DeonticCore

/-- Conditions of AktG § 117 Abs. 1 as Boolean facts about one act of influence. -/
structure Section117Facts where
  /-- Trigger: der Handelnde nutzt seinen Einfluss auf die Gesellschaft. -/
  influenceUsed : Bool
  /-- Vorsätzlich dazu bestimmt, zum Schaden der Gesellschaft oder ihrer Aktionäre zu handeln. -/
  intentionalDetermination : Bool
  /-- Die bestimmte Person ist ein Mitglied des Vorstands oder des Aufsichtsrats,
      ein Prokurist oder ein Handlungsbevollmächtigter. -/
  targetIsOrganOrAgent : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the influence is not used; Holds only when the
    determination is intentional and the determined person is in one of the listed roles;
    otherwise Negated. -/
def section117Verdict (f : Section117Facts) : StatutoryVerdict :=
  if f.influenceUsed then
    (if f.intentionalDetermination && f.targetIsOrganOrAgent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No use of influence on the company: § 117 Abs. 1 is not engaged. -/
def factsSilent : Section117Facts :=
  { influenceUsed := false, intentionalDetermination := false, targetIsOrganOrAgent := false }

/-- Influence used, intentional determination of a board member to act to the detriment
    of the company (all conditions met). -/
def factsHolds : Section117Facts :=
  { influenceUsed := true, intentionalDetermination := true, targetIsOrganOrAgent := true }

/-- Same as factsHolds, but the determined person is outside the listed roles. -/
def factsOutsideRole : Section117Facts :=
  { influenceUsed := true, intentionalDetermination := true, targetIsOrganOrAgent := false }

/-- Influence used, but no intentional determination and the person is outside the roles. -/
def factsMultiFail : Section117Facts :=
  { influenceUsed := true, intentionalDetermination := false, targetIsOrganOrAgent := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section117Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section117Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section117Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the role element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section117Verdict factsHolds = StatutoryVerdict.holds ∧
    section117Verdict factsOutsideRole = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section117Facts)
    (h : section117Verdict f = StatutoryVerdict.holds) :
    f.influenceUsed = true ∧ f.intentionalDetermination = true ∧
    f.targetIsOrganOrAgent = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the influence is not used. -/
theorem silent_requires_no_influence (f : Section117Facts)
    (h : section117Verdict f = StatutoryVerdict.silent) :
    f.influenceUsed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS117
