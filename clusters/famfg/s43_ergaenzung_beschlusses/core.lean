import NormVM.DeonticCore

-- FamFG § 43 Abs. 1 (Ergänzung des Beschlusses): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS43

open NormVM.DeonticCore

/-- Conditions of FamFG § 43 Abs. 1 Satz 1 as Boolean facts about one court file. -/
structure Section43Facts where
  /-- Trigger: nach den Verfahrensakten ist ein Antrag von einem Beteiligten gestellt. -/
  partyApplicationInFile : Bool
  /-- Der Antrag ist ganz oder teilweise übergangen, oder die Kostenentscheidung ist unterblieben. -/
  omissionInDecision : Bool
  /-- Die Ergänzung wird auf Antrag begehrt. -/
  supplementRequested : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no party application is on the file;
    Holds only when an omission is present and the supplementation is requested;
    otherwise Negated. -/
def section43Verdict (f : Section43Facts) : StatutoryVerdict :=
  if f.partyApplicationInFile then
    (if f.omissionInDecision && f.supplementRequested
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No party application on the file: § 43 Abs. 1 is not engaged. -/
def factsSilent : Section43Facts :=
  { partyApplicationInFile := false, omissionInDecision := false, supplementRequested := false }

/-- Party application on the file, omission present, supplementation requested. -/
def factsHolds : Section43Facts :=
  { partyApplicationInFile := true, omissionInDecision := true, supplementRequested := true }

/-- Same as factsHolds, but no omission: the application was decided and costs were decided. -/
def factsNoOmission : Section43Facts :=
  { partyApplicationInFile := true, omissionInDecision := false, supplementRequested := true }

/-- Party application on the file and omission present, but no request for supplementation. -/
def factsNoRequest : Section43Facts :=
  { partyApplicationInFile := true, omissionInDecision := true, supplementRequested := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section43Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section43Verdict factsNoOmission = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section43Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the omission element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section43Verdict factsHolds = StatutoryVerdict.holds ∧
    section43Verdict factsNoOmission = StatutoryVerdict.negated := by
  decide

/-- Holds forces the party application, the omission and the request. -/
theorem holds_requires_all_elements (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.holds) :
    f.partyApplicationInFile = true ∧ f.omissionInDecision = true ∧
    f.supplementRequested = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no party application is on the file. -/
theorem silent_requires_no_application (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.silent) :
    f.partyApplicationInFile = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS43
