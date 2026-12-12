import NormVM.DeonticCore

-- FamFG § 145 Abs. 1 Satz 1 (Befristung der Rechtsmittelerweiterung und des Anschlussrechtsmittels): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS145

open NormVM.DeonticCore

/-- Conditions of FamFG § 145 Abs. 1 Satz 1 as Boolean facts about one decision under § 142. -/
structure Section145Facts where
  /-- Trigger: die einheitlich ergangene Entscheidung ist teilweise angefochten worden. -/
  partiallyAppealed : Bool
  /-- Die Teile der Entscheidung betreffen eine andere Familiensache. -/
  otherFamilyMatter : Bool
  /-- Die Erweiterung oder Anschließung erfolgt nach Ablauf eines Monats nach Bekanntgabe der Rechtsmittelbegründung. -/
  afterOneMonthDeadline : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no partial appeal exists; Holds when the time limit
    of Satz 1 applies (other family matter and extension after the one-month period);
    otherwise Negated. -/
def section145Verdict (f : Section145Facts) : StatutoryVerdict :=
  if f.partiallyAppealed then
    (if f.otherFamilyMatter && f.afterOneMonthDeadline
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No partial appeal: § 145 Abs. 1 is not engaged. -/
def factsSilent : Section145Facts :=
  { partiallyAppealed := false, otherFamilyMatter := false, afterOneMonthDeadline := false }

/-- Partial appeal, other family matter, extension after the one-month period: the time limit applies. -/
def factsHolds : Section145Facts :=
  { partiallyAppealed := true, otherFamilyMatter := true, afterOneMonthDeadline := true }

/-- Same as factsHolds, but the extension took place within the one-month period. -/
def factsWithinMonth : Section145Facts :=
  { partiallyAppealed := true, otherFamilyMatter := true, afterOneMonthDeadline := false }

/-- Partial appeal, but the challenged parts concern the same family matter. -/
def factsSameFamily : Section145Facts :=
  { partiallyAppealed := true, otherFamilyMatter := false, afterOneMonthDeadline := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section145Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section145Verdict factsSameFamily = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section145Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the timing element from after the one-month period to within it
    turns Holds into Negated. -/
theorem boundary_witness :
    section145Verdict factsHolds = StatutoryVerdict.holds ∧
    section145Verdict factsWithinMonth = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 (the trigger, the other family matter and the late timing). -/
theorem holds_requires_all_elements (f : Section145Facts)
    (h : section145Verdict f = StatutoryVerdict.holds) :
    f.partiallyAppealed = true ∧ f.otherFamilyMatter = true ∧
    f.afterOneMonthDeadline = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no partial appeal exists. -/
theorem silent_requires_no_appeal (f : Section145Facts)
    (h : section145Verdict f = StatutoryVerdict.silent) :
    f.partiallyAppealed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS145
