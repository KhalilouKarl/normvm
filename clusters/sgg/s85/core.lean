import NormVM.DeonticCore

-- SGG § 85 Abs. 4 Satz 1 (ruhend gestellte Widersprüche): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS85

open NormVM.DeonticCore

/-- The four elements of SGG § 85 Abs. 4 Satz 1 as Boolean facts about one case. -/
structure Sgg85Facts where
  /-- Trigger: der Widerspruch ist ruhend gestellt. -/
  widerspruchRuhend : Bool
  /-- Die zugrunde liegende Gesetzeslage wurde durch eine Entscheidung des BVerfG bestätigt. -/
  bverfgBestaetigt : Bool
  /-- Widerspruchsbescheide müssen gegenüber einer Vielzahl von Widerspruchsführern zur gleichen Zeit ergehen. -/
  vielzahlGleichzeitig : Bool
  /-- Die Rechtsstellung der Betroffenen wird ausschließlich nach einem für alle identischen Maßstab verändert. -/
  ausschliesslichIdentischerMassstab : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all conditions hold;
    otherwise Negated. -/
def sgg85Verdict (f : Sgg85Facts) : StatutoryVerdict :=
  if f.widerspruchRuhend then
    (if f.bverfgBestaetigt && f.vielzahlGleichzeitig && f.ausschliesslichIdentischerMassstab
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No objection on hold: the rule is not engaged. -/
def factsSilent : Sgg85Facts :=
  { widerspruchRuhend := false, bverfgBestaetigt := false,
    vielzahlGleichzeitig := false, ausschliesslichIdentischerMassstab := false }

/-- Objection on hold, but no Federal Constitutional Court confirmation. -/
def factsNoBverfg : Sgg85Facts :=
  { widerspruchRuhend := true, bverfgBestaetigt := false,
    vielzahlGleichzeitig := true, ausschliesslichIdentischerMassstab := true }

/-- Objection on hold and all conditions met. -/
def factsHolds : Sgg85Facts :=
  { widerspruchRuhend := true, bverfgBestaetigt := true,
    vielzahlGleichzeitig := true, ausschliesslichIdentischerMassstab := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg85Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no Federal Constitutional Court confirmation. -/
theorem negated_witness : sgg85Verdict factsNoBverfg = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : sgg85Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the identical-measure element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg85Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg85Verdict { factsHolds with ausschliesslichIdentischerMassstab := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the trigger and all three conditions. -/
theorem holds_requires_all_elements (f : Sgg85Facts)
    (h : sgg85Verdict f = StatutoryVerdict.holds) :
    f.widerspruchRuhend = true ∧ f.bverfgBestaetigt = true ∧
    f.vielzahlGleichzeitig = true ∧ f.ausschliesslichIdentischerMassstab = true := by
  cases f with
  | mk r b v a =>
    cases r <;> cases b <;> cases v <;> cases a <;> revert h <;> decide

end NormVM.Clusters.SggS85
