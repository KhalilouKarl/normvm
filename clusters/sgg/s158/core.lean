import NormVM.DeonticCore

-- SGG § 158 Satz 1 (Verwerfung der unzulässigen Berufung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS158

open NormVM.DeonticCore

/-- The four elements of SGG § 158 Satz 1 as Boolean facts about one appeal. -/
structure Sgg158Facts where
  /-- Trigger: die Berufung ist eingelegt. -/
  berufungEingelegt : Bool
  /-- Die Berufung ist statthaft. -/
  berufungStatthaft : Bool
  /-- Die Berufung ist in der gesetzlichen Frist eingelegt. -/
  inGesetzlicherFrist : Bool
  /-- Die Berufung ist schriftlich, in elektronischer Form oder zu Protokoll des Urkundsbeamten
      der Geschäftsstelle eingelegt. -/
  formZulaessig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the appeal is not lodged; Holds when at least one of the
    three conditions fails (the dismissal applies); otherwise Negated. -/
def sgg158Verdict (f : Sgg158Facts) : StatutoryVerdict :=
  if f.berufungEingelegt then
    (if !(f.berufungStatthaft && f.inGesetzlicherFrist && f.formZulaessig)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal lodged: the rule is not engaged. -/
def factsSilent : Sgg158Facts :=
  { berufungEingelegt := false, berufungStatthaft := false,
    inGesetzlicherFrist := false, formZulaessig := false }

/-- Appeal lodged, but not statthaft: dismissal applies. -/
def factsHolds : Sgg158Facts :=
  { berufungEingelegt := true, berufungStatthaft := false,
    inGesetzlicherFrist := true, formZulaessig := true }

/-- Appeal lodged, statthaft, in time and in permitted form: no dismissal. -/
def factsNegated : Sgg158Facts :=
  { berufungEingelegt := true, berufungStatthaft := true,
    inGesetzlicherFrist := true, formZulaessig := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg158Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: all three conditions met. -/
theorem negated_witness : sgg158Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: appeal not statthaft. -/
theorem holds_witness : sgg158Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only `berufungStatthaft` from false to true flips Holds to Negated. -/
theorem boundary_witness :
    sgg158Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg158Verdict { factsHolds with berufungStatthaft := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the appeal to be lodged and at least one of the three conditions to fail. -/
theorem holds_requires_defect (f : Sgg158Facts)
    (h : sgg158Verdict f = StatutoryVerdict.holds) :
    f.berufungEingelegt = true ∧
    (f.berufungStatthaft = false ∨ f.inGesetzlicherFrist = false ∨ f.formZulaessig = false) := by
  cases f with
  | mk e s r p =>
    cases e <;> cases s <;> cases r <;> cases p <;> revert h <;> decide

end NormVM.Clusters.SggS158
