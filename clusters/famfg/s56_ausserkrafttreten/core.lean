import NormVM.DeonticCore

-- FamFG § 56 Abs. 2 Satz 1 (Außerkrafttreten einer einstweiligen Anordnung in Verfahren,
-- die nur auf Antrag eingeleitet werden): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS56

open NormVM.DeonticCore

/-- Conditions of FamFG § 56 Abs. 2 Satz 1 as Boolean facts about one interim order. -/
structure Section56Facts where
  /-- Trigger: das Verfahren wird nur auf Antrag eingeleitet. -/
  applicationBasedProceedings : Bool
  /-- Nr. 1: der Antrag in der Hauptsache wird zurückgenommen. -/
  applicationWithdrawn : Bool
  /-- Nr. 2: der Antrag in der Hauptsache ist rechtskräftig abgewiesen. -/
  applicationFinalDismissal : Bool
  /-- Nr. 3: die Hauptsache wird übereinstimmend für erledigt erklärt. -/
  mainMatterJointlySettled : Bool
  /-- Nr. 4: die Erledigung der Hauptsache ist anderweitig eingetreten. -/
  mainMatterSettledOtherwise : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the proceedings are not initiated only upon application;
    Holds when at least one of the alternatives Nr. 1 to Nr. 4 holds;
    otherwise Negated. -/
def section56Verdict (f : Section56Facts) : StatutoryVerdict :=
  if f.applicationBasedProceedings then
    (if f.applicationWithdrawn || f.applicationFinalDismissal || f.mainMatterJointlySettled
        || f.mainMatterSettledOtherwise
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Proceedings not initiated only upon application: § 56 Abs. 2 is not engaged. -/
def factsSilent : Section56Facts :=
  { applicationBasedProceedings := false, applicationWithdrawn := false,
    applicationFinalDismissal := false, mainMatterJointlySettled := false,
    mainMatterSettledOtherwise := false }

/-- Application-based proceedings, none of the alternatives Nr. 1 to Nr. 4 present. -/
def factsNoAlternative : Section56Facts :=
  { applicationBasedProceedings := true, applicationWithdrawn := false,
    applicationFinalDismissal := false, mainMatterJointlySettled := false,
    mainMatterSettledOtherwise := false }

/-- Same as factsNoAlternative, but the application is withdrawn (Nr. 1). -/
def factsWithdrawn : Section56Facts :=
  { applicationBasedProceedings := true, applicationWithdrawn := true,
    applicationFinalDismissal := false, mainMatterJointlySettled := false,
    mainMatterSettledOtherwise := false }

/-- Application-based proceedings with all four alternatives present. -/
def factsAllAlternatives : Section56Facts :=
  { applicationBasedProceedings := true, applicationWithdrawn := true,
    applicationFinalDismissal := true, mainMatterJointlySettled := true,
    mainMatterSettledOtherwise := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section56Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section56Verdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section56Verdict factsWithdrawn = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 (application withdrawn) from absent to present
    turns Negated into Holds. -/
theorem boundary_witness :
    section56Verdict factsNoAlternative = StatutoryVerdict.negated ∧
    section56Verdict factsWithdrawn = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and at least one of the alternatives Nr. 1 to Nr. 4. -/
theorem holds_requires_trigger_and_alternative (f : Section56Facts)
    (h : section56Verdict f = StatutoryVerdict.holds) :
    f.applicationBasedProceedings = true ∧
    (f.applicationWithdrawn || f.applicationFinalDismissal || f.mainMatterJointlySettled
      || f.mainMatterSettledOtherwise) = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the proceedings are not initiated only upon application. -/
theorem silent_requires_no_application (f : Section56Facts)
    (h : section56Verdict f = StatutoryVerdict.silent) :
    f.applicationBasedProceedings = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.FamfgS56
