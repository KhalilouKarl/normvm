import NormVM.DeonticCore

-- FGO § 151 Abs. 2 (Vollstreckungstitel): which titles enforcement may be carried out from.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS151

open NormVM.DeonticCore

/-- The four elements of FGO § 151 Abs. 2 as Boolean facts about one enforcement. -/
structure Section151Facts where
  /-- E0: Vollstreckt wird (enforcement is carried out). -/
  enforcementProceeds : Bool
  /-- E1: aus rechtskräftigen und aus vorläufig vollstreckbaren gerichtlichen Entscheidungen. -/
  titleCourtDecision : Bool
  /-- E2: aus einstweiligen Anordnungen. -/
  titleInterimOrder : Bool
  /-- E3: aus Kostenfestsetzungsbeschlüssen. -/
  titleCostAssessment : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no enforcement is carried out;
    Holds when enforcement proceeds from at least one listed title;
    otherwise Negated. -/
def section151Verdict (f : Section151Facts) : StatutoryVerdict :=
  if f.enforcementProceeds then
    (if f.titleCourtDecision || f.titleInterimOrder || f.titleCostAssessment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Enforcement from a court decision only (E1). -/
def factsCourtTitle : Section151Facts :=
  { enforcementProceeds := true, titleCourtDecision := true,
    titleInterimOrder := false, titleCostAssessment := false }

/-- Enforcement from an interim order only (E2). -/
def factsInterimTitle : Section151Facts :=
  { enforcementProceeds := true, titleCourtDecision := false,
    titleInterimOrder := true, titleCostAssessment := false }

/-- Enforcement carried out with no listed title. -/
def factsNoTitle : Section151Facts :=
  { enforcementProceeds := true, titleCourtDecision := false,
    titleInterimOrder := false, titleCostAssessment := false }

/-- No enforcement at all. -/
def factsSilent : Section151Facts :=
  { enforcementProceeds := false, titleCourtDecision := false,
    titleInterimOrder := false, titleCostAssessment := false }

/-- Non-empty Silent witness: no enforcement is carried out. -/
theorem silent_witness : section151Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: enforcement without any listed title. -/
theorem negated_witness : section151Verdict factsNoTitle = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: enforcement from a court decision. -/
theorem holds_witness : section151Verdict factsCourtTitle = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing the only listed title (E1) flips Holds to Negated,
    and removing enforcement (E0) flips Holds to Silent. -/
theorem boundary_witness :
    section151Verdict factsCourtTitle = StatutoryVerdict.holds ∧
    section151Verdict factsNoTitle = StatutoryVerdict.negated ∧
    section151Verdict { factsCourtTitle with enforcementProceeds := false } = StatutoryVerdict.silent := by
  decide

/-- Holds forces enforcement to proceed and at least one listed title. -/
theorem holds_requires_enforcement_and_title (f : Section151Facts)
    (h : section151Verdict f = StatutoryVerdict.holds) :
    f.enforcementProceeds = true ∧
    (f.titleCourtDecision || f.titleInterimOrder || f.titleCostAssessment) = true := by
  cases f with
  | mk e a b c =>
    cases e <;> cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no enforcement is carried out. -/
theorem silent_requires_no_enforcement (f : Section151Facts)
    (h : section151Verdict f = StatutoryVerdict.silent) :
    f.enforcementProceeds = false := by
  cases f with
  | mk e a b c =>
    cases e <;> cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FgoS151
