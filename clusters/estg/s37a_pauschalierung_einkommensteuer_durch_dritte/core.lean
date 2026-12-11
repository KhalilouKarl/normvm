import NormVM.DeonticCore

-- EStG § 37a Abs. 1 Satz 1 (pauschale Einkommensteuer auf Sachprämien): condition level only.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS37a

open NormVM.DeonticCore

/-- Conditions of EStG § 37a Abs. 1 Satz 1 as Boolean facts about one request. -/
structure Section37aFacts where
  /-- Trigger: das Unternehmen gewährt Sachprämien. -/
  sachpraemienGewaehrt : Bool
  /-- Die Zulassung wird auf Antrag beantragt. -/
  aufAntrag : Bool
  /-- Ein Teil der Prämien ist nicht steuerfrei. -/
  teilNichtSteuerfrei : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the company grants no Sachprämien;
    Holds only when an application is filed and a non-tax-exempt part of the premiums exists;
    otherwise Negated. -/
def section37aVerdict (f : Section37aFacts) : StatutoryVerdict :=
  if f.sachpraemienGewaehrt then
    (if f.aufAntrag && f.teilNichtSteuerfrei
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Sachprämien granted: § 37a Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section37aFacts :=
  { sachpraemienGewaehrt := false, aufAntrag := false, teilNichtSteuerfrei := false }

/-- Sachprämien granted, application filed, non-tax-exempt part present (all conditions met). -/
def factsHolds : Section37aFacts :=
  { sachpraemienGewaehrt := true, aufAntrag := true, teilNichtSteuerfrei := true }

/-- Same as factsHolds, but no application has been filed. -/
def factsNoApplication : Section37aFacts :=
  { sachpraemienGewaehrt := true, aufAntrag := false, teilNichtSteuerfrei := true }

/-- Sachprämien granted, but no application and no non-tax-exempt part. -/
def factsMultiFail : Section37aFacts :=
  { sachpraemienGewaehrt := true, aufAntrag := false, teilNichtSteuerfrei := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section37aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section37aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section37aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application element from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section37aVerdict factsHolds = StatutoryVerdict.holds ∧
    section37aVerdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section37aFacts)
    (h : section37aVerdict f = StatutoryVerdict.holds) :
    f.sachpraemienGewaehrt = true ∧ f.aufAntrag = true ∧ f.teilNichtSteuerfrei = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the company grants no Sachprämien. -/
theorem silent_requires_no_trigger (f : Section37aFacts)
    (h : section37aVerdict f = StatutoryVerdict.silent) :
    f.sachpraemienGewaehrt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS37a
