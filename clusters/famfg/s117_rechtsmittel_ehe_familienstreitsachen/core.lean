import NormVM.DeonticCore

-- FamFG § 117 Abs. 1 (Begründung der Beschwerde in Ehe- und Familienstreitsachen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS117

open NormVM.DeonticCore

/-- Conditions of FamFG § 117 Abs. 1 as Boolean facts about one appeal. -/
structure Section117Facts where
  /-- Trigger: die Beschwerde betrifft eine Ehesache oder eine Familienstreitsache. -/
  eheOrFamilienstreit : Bool
  /-- Die Begründung stellt einen bestimmten Sachantrag. -/
  bestimmterSachantrag : Bool
  /-- Die Begründung ist beim Beschwerdegericht einzureichen (eingereicht). -/
  begruendungBeimBeschwerdegericht : Bool
  /-- Die Begründung ist innerhalb der Frist (zwei Monate ab Bekanntgabe, spätestens fünf Monate nach Erlass). -/
  begruendungInnerhalbFrist : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the appeal is neither a Ehesache nor a Familienstreitsache;
    Holds only when the Sachantrag, the filing place and the period are all satisfied;
    otherwise Negated. -/
def section117Verdict (f : Section117Facts) : StatutoryVerdict :=
  if f.eheOrFamilienstreit then
    (if f.bestimmterSachantrag && f.begruendungBeimBeschwerdegericht && f.begruendungInnerhalbFrist
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Ehesache or Familienstreitsache: § 117 Abs. 1 is not engaged. -/
def factsSilent : Section117Facts :=
  { eheOrFamilienstreit := false, bestimmterSachantrag := false,
    begruendungBeimBeschwerdegericht := false, begruendungInnerhalbFrist := false }

/-- Ehesache or Familienstreitsache with all conditions met. -/
def factsHolds : Section117Facts :=
  { eheOrFamilienstreit := true, bestimmterSachantrag := true,
    begruendungBeimBeschwerdegericht := true, begruendungInnerhalbFrist := true }

/-- Same as factsHolds, but the reasoning is filed outside the period. -/
def factsLate : Section117Facts :=
  { eheOrFamilienstreit := true, bestimmterSachantrag := true,
    begruendungBeimBeschwerdegericht := true, begruendungInnerhalbFrist := false }

/-- Ehesache or Familienstreitsache with several conditions failing. -/
def factsMultiFail : Section117Facts :=
  { eheOrFamilienstreit := true, bestimmterSachantrag := false,
    begruendungBeimBeschwerdegericht := false, begruendungInnerhalbFrist := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section117Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section117Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section117Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the period condition from met to missed turns Holds into Negated. -/
theorem boundary_witness :
    section117Verdict factsHolds = StatutoryVerdict.holds ∧
    section117Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section117Facts)
    (h : section117Verdict f = StatutoryVerdict.holds) :
    f.eheOrFamilienstreit = true ∧ f.bestimmterSachantrag = true ∧
    f.begruendungBeimBeschwerdegericht = true ∧ f.begruendungInnerhalbFrist = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section117Facts)
    (h : section117Verdict f = StatutoryVerdict.silent) :
    f.eheOrFamilienstreit = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS117
