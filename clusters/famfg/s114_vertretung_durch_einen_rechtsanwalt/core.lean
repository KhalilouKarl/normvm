import NormVM.DeonticCore

-- FamFG § 114 Abs. 1 (Vertretungspflicht durch einen Rechtsanwalt vor dem Familiengericht
-- und dem Oberlandesgericht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS114

open NormVM.DeonticCore

/-- Conditions of FamFG § 114 Abs. 1 as Boolean facts about one proceeding. -/
structure Section114Facts where
  /-- Trigger: das Verfahren findet vor dem Familiengericht oder dem Oberlandesgericht statt. -/
  vorFamiliengerichtOderOlg : Bool
  /-- Ehegatten in Ehesachen oder Folgesachen. -/
  ehesacheOderFolgesache : Bool
  /-- Beteiligte in selbständigen Familienstreitsachen. -/
  selbstaendigeFamilienstreitsache : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the proceeding is not before the Familiengericht or the
    Oberlandesgericht; Holds when a case type of Abs. 1 applies; otherwise Negated. -/
def section114Verdict (f : Section114Facts) : StatutoryVerdict :=
  if f.vorFamiliengerichtOderOlg then
    (if f.ehesacheOderFolgesache || f.selbstaendigeFamilienstreitsache
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not before the Familiengericht or the Oberlandesgericht: Abs. 1 is not engaged. -/
def factsSilent : Section114Facts :=
  { vorFamiliengerichtOderOlg := false, ehesacheOderFolgesache := false,
    selbstaendigeFamilienstreitsache := false }

/-- Ehesache before the Familiengericht: Abs. 1 requires representation. -/
def factsHolds : Section114Facts :=
  { vorFamiliengerichtOderOlg := true, ehesacheOderFolgesache := true,
    selbstaendigeFamilienstreitsache := false }

/-- Same court, no Ehesache or Folgesache, no selbständige Familienstreitsache. -/
def factsNegated : Section114Facts :=
  { vorFamiliengerichtOderOlg := true, ehesacheOderFolgesache := false,
    selbstaendigeFamilienstreitsache := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section114Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section114Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section114Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Ehesache/Folgesache element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section114Verdict factsHolds = StatutoryVerdict.holds ∧
    section114Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one case-type element of Abs. 1. -/
theorem holds_requires_trigger_and_case_type (f : Section114Facts)
    (h : section114Verdict f = StatutoryVerdict.holds) :
    f.vorFamiliengerichtOderOlg = true ∧
    (f.ehesacheOderFolgesache = true ∨ f.selbstaendigeFamilienstreitsache = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the proceeding is not before the Familiengericht or the
    Oberlandesgericht. -/
theorem silent_requires_no_court (f : Section114Facts)
    (h : section114Verdict f = StatutoryVerdict.silent) :
    f.vorFamiliengerichtOderOlg = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS114
