import NormVM.DeonticCore

-- FamFG § 17 Abs. 1 (Wiedereinsetzung in den vorigen Stand): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS17

open NormVM.DeonticCore

/-- Conditions of FamFG § 17 Abs. 1 as Boolean facts about one missed statutory deadline. -/
structure Famfg17Facts where
  /-- Trigger: jemand war verhindert, eine gesetzliche Frist einzuhalten. -/
  fristVerhindert : Bool
  /-- Die Verhinderung erfolgte ohne Verschulden. -/
  ohneVerschulden : Bool
  /-- Wiedereinsetzung wird auf Antrag begehrt. -/
  aufAntrag : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no person was prevented from observing a statutory deadline;
    Holds only when the impediment occurred without fault and an application was made;
    otherwise Negated. -/
def famfg17Verdict (f : Famfg17Facts) : StatutoryVerdict :=
  if f.fristVerhindert then
    (if f.ohneVerschulden && f.aufAntrag then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No prevention from observing a deadline: § 17 Abs. 1 is not engaged. -/
def factsSilent : Famfg17Facts :=
  { fristVerhindert := false, ohneVerschulden := false, aufAntrag := false }

/-- Prevention without fault and application made (all conditions met). -/
def factsHolds : Famfg17Facts :=
  { fristVerhindert := true, ohneVerschulden := true, aufAntrag := true }

/-- Same as factsHolds, but the impediment is attributable to the person's own fault. -/
def factsFault : Famfg17Facts :=
  { fristVerhindert := true, ohneVerschulden := false, aufAntrag := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : famfg17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : famfg17Verdict factsFault = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : famfg17Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the ohne-Verschulden element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    famfg17Verdict factsHolds = StatutoryVerdict.holds ∧
    famfg17Verdict factsFault = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Famfg17Facts)
    (h : famfg17Verdict f = StatutoryVerdict.holds) :
    f.fristVerhindert = true ∧ f.ohneVerschulden = true ∧ f.aufAntrag = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no prevention from observing a deadline is present. -/
theorem silent_requires_no_prevention (f : Famfg17Facts)
    (h : famfg17Verdict f = StatutoryVerdict.silent) :
    f.fristVerhindert = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS17
