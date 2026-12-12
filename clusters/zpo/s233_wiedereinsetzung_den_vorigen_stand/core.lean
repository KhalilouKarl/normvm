import NormVM.DeonticCore

-- ZPO § 233 Satz 1 (Wiedereinsetzung in den vorigen Stand): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS233

open NormVM.DeonticCore

/-- Conditions of ZPO § 233 Satz 1 as Boolean facts about one missed deadline. -/
structure Section233Facts where
  /-- Trigger: die versäumte Handlung betrifft eine Notfrist oder eine der in Satz 1 genannten Fristen. -/
  deadlineListed : Bool
  /-- Die Partei war ohne ihr Verschulden verhindert, die Frist einzuhalten. -/
  preventedWithoutFault : Bool
  /-- Wiedereinsetzung wird auf Antrag begehrt. -/
  applicationFiled : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the missed deadline is not one of the listed kinds;
    Holds only when the party was prevented without fault and the application is filed;
    otherwise Negated. -/
def section233Verdict (f : Section233Facts) : StatutoryVerdict :=
  if f.deadlineListed then
    (if f.preventedWithoutFault && f.applicationFiled
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- A deadline not among the listed kinds: § 233 Satz 1 is not engaged. -/
def factsSilent : Section233Facts :=
  { deadlineListed := false, preventedWithoutFault := false, applicationFiled := false }

/-- Listed deadline, prevention without fault, application filed (all conditions met). -/
def factsHolds : Section233Facts :=
  { deadlineListed := true, preventedWithoutFault := true, applicationFiled := true }

/-- Same as factsHolds, but the party's own fault is present (no prevention without fault). -/
def factsAtFault : Section233Facts :=
  { deadlineListed := true, preventedWithoutFault := false, applicationFiled := true }

/-- Listed deadline, prevention without fault, but no application filed. -/
def factsNoApplication : Section233Facts :=
  { deadlineListed := true, preventedWithoutFault := true, applicationFiled := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section233Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section233Verdict factsAtFault = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section233Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only preventedWithoutFault from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section233Verdict factsHolds = StatutoryVerdict.holds ∧
    section233Verdict factsAtFault = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section233Facts)
    (h : section233Verdict f = StatutoryVerdict.holds) :
    f.deadlineListed = true ∧ f.preventedWithoutFault = true ∧
    f.applicationFiled = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the missed deadline is not among the listed kinds. -/
theorem silent_requires_unlisted_deadline (f : Section233Facts)
    (h : section233Verdict f = StatutoryVerdict.silent) :
    f.deadlineListed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS233
