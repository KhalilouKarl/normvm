import NormVM.DeonticCore

-- ZPO § 321 Abs. 2 (Antrag auf nachträgliche Entscheidung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS321

open NormVM.DeonticCore

/-- Conditions of ZPO § 321 Abs. 2 as Boolean facts about one application. -/
structure Section321Facts where
  /-- Trigger: ein Antrag auf nachträgliche Entscheidung wird gestellt. -/
  applicationFiled : Bool
  /-- Abs. 2: binnen der zweiwöchigen Frist, die mit der Zustellung des Urteils beginnt. -/
  withinTwoWeekDeadline : Bool
  /-- Abs. 2: durch Einreichung eines Schriftsatzes. -/
  filedByWrittenPleading : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application is filed; Holds only when the
    application meets both the deadline and the written-pleading requirement; otherwise Negated. -/
def section321Verdict (f : Section321Facts) : StatutoryVerdict :=
  if f.applicationFiled then
    (if f.withinTwoWeekDeadline && f.filedByWrittenPleading
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application filed: § 321 Abs. 2 is not engaged. -/
def factsSilent : Section321Facts :=
  { applicationFiled := false, withinTwoWeekDeadline := false, filedByWrittenPleading := false }

/-- Application filed within the two-week period by written pleading (all conditions met). -/
def factsHolds : Section321Facts :=
  { applicationFiled := true, withinTwoWeekDeadline := true, filedByWrittenPleading := true }

/-- Same as factsHolds, but the application is filed after the two-week period. -/
def factsLate : Section321Facts :=
  { applicationFiled := true, withinTwoWeekDeadline := false, filedByWrittenPleading := true }

/-- Application filed late and not by written pleading. -/
def factsMultiFail : Section321Facts :=
  { applicationFiled := true, withinTwoWeekDeadline := false, filedByWrittenPleading := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section321Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section321Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section321Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the two-week deadline element from met to not met
    turns Holds into Negated. -/
theorem boundary_witness :
    section321Verdict factsHolds = StatutoryVerdict.holds ∧
    section321Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 and the trigger. -/
theorem holds_requires_all_elements (f : Section321Facts)
    (h : section321Verdict f = StatutoryVerdict.holds) :
    f.applicationFiled = true ∧ f.withinTwoWeekDeadline = true ∧
    f.filedByWrittenPleading = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no application is filed. -/
theorem silent_requires_no_application (f : Section321Facts)
    (h : section321Verdict f = StatutoryVerdict.silent) :
    f.applicationFiled = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS321
