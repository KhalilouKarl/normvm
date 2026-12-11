import NormVM.DeonticCore

-- IfSG § 4 Abs. 3 Satz 4 (Verarbeitung personenbezogener Daten durch das Robert Koch-Institut
-- im Rahmen der Zusammenarbeit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS4

open NormVM.DeonticCore

/-- Conditions of IfSG § 4 Abs. 3 Satz 4 as Boolean facts about one processing operation. -/
structure Section4Facts where
  /-- Trigger: die Verarbeitung dient einem der in Satz 4 genannten Zwecke. -/
  processingForListedPurpose : Bool
  /-- Satz 4: die Verarbeitung ist zu diesem Zweck erforderlich. -/
  necessaryForPurpose : Bool
  /-- Satz 4: die Verarbeitung erfolgt im Rahmen der Aufgaben nach den Sätzen 1 bis 3. -/
  withinTasksOfSentences1To3 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no listed purpose is served;
    Holds only when the processing is necessary and within the tasks of Sätze 1 bis 3;
    otherwise Negated. -/
def section4Verdict (f : Section4Facts) : StatutoryVerdict :=
  if f.processingForListedPurpose then
    (if f.necessaryForPurpose && f.withinTasksOfSentences1To3
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No listed purpose: Satz 4 is not engaged. -/
def factsSilent : Section4Facts :=
  { processingForListedPurpose := false, necessaryForPurpose := false,
    withinTasksOfSentences1To3 := false }

/-- Listed purpose, necessary, and within the tasks of Sätze 1 bis 3 (all conditions met). -/
def factsHolds : Section4Facts :=
  { processingForListedPurpose := true, necessaryForPurpose := true,
    withinTasksOfSentences1To3 := true }

/-- Same as factsHolds, but the processing is not necessary for the purpose. -/
def factsNotNecessary : Section4Facts :=
  { processingForListedPurpose := true, necessaryForPurpose := false,
    withinTasksOfSentences1To3 := true }

/-- Listed purpose and necessary, but outside the tasks of Sätze 1 bis 3. -/
def factsOutsideTasks : Section4Facts :=
  { processingForListedPurpose := true, necessaryForPurpose := true,
    withinTasksOfSentences1To3 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4Verdict factsOutsideTasks = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the necessity element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section4Verdict factsHolds = StatutoryVerdict.holds ∧
    section4Verdict factsNotNecessary = StatutoryVerdict.negated := by
  decide

/-- Holds forces the listed purpose, the necessity, and the scope of Sätze 1 bis 3. -/
theorem holds_requires_all_elements (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.holds) :
    f.processingForListedPurpose = true ∧ f.necessaryForPurpose = true ∧
    f.withinTasksOfSentences1To3 = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no listed purpose is served. -/
theorem silent_requires_no_purpose (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.silent) :
    f.processingForListedPurpose = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS4
