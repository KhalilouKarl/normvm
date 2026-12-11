import NormVM.DeonticCore

-- IfSG § 50 (Veränderungsanzeige): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS50

open NormVM.DeonticCore

/-- Conditions of IfSG § 50 as Boolean facts about one person and one activity. -/
structure Section50Facts where
  /-- Trigger: die Person übt eine in § 44 genannte Tätigkeit aus. -/
  activityS44 : Bool
  /-- Anzeigepflichtiges Ereignis: wesentliche Veränderung, Beendigung oder Wiederaufnahme. -/
  reportableEvent : Bool
  /-- Ausnahme: die Person ist auf der Grundlage des § 46 tätig. -/
  actingUnderS46 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no activity under § 44 is performed;
    Holds only when a reportable event occurs and the § 46 exception is absent;
    otherwise Negated. -/
def section50Verdict (f : Section50Facts) : StatutoryVerdict :=
  if f.activityS44 then
    (if f.reportableEvent && !f.actingUnderS46
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No activity under § 44: § 50 is not engaged. -/
def factsSilent : Section50Facts :=
  { activityS44 := false, reportableEvent := false, actingUnderS46 := false }

/-- Activity under § 44 with a reportable event and no § 46 exception (all conditions met). -/
def factsHolds : Section50Facts :=
  { activityS44 := true, reportableEvent := true, actingUnderS46 := false }

/-- Same as factsHolds, but the person acts on the basis of § 46. -/
def factsExempt : Section50Facts :=
  { activityS44 := true, reportableEvent := true, actingUnderS46 := true }

/-- Activity under § 44 without a reportable event, and with the § 46 exception present. -/
def factsMultiFail : Section50Facts :=
  { activityS44 := true, reportableEvent := false, actingUnderS46 := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section50Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section50Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section50Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the § 46 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section50Verdict factsHolds = StatutoryVerdict.holds ∧
    section50Verdict factsExempt = StatutoryVerdict.negated := by
  decide

/-- Holds forces the activity under § 44, a reportable event, and the absence of the § 46 exception. -/
theorem holds_requires_all_elements (f : Section50Facts)
    (h : section50Verdict f = StatutoryVerdict.holds) :
    f.activityS44 = true ∧ f.reportableEvent = true ∧ f.actingUnderS46 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no activity under § 44 is performed. -/
theorem silent_requires_no_activity (f : Section50Facts)
    (h : section50Verdict f = StatutoryVerdict.silent) :
    f.activityS44 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS50
