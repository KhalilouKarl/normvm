import NormVM.DeonticCore

-- StGB § 49 Abs. 1 Nr. 3 (erhöhtes Mindestmaß einer Freiheitsstrafe, Ermäßigung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS49

open NormVM.DeonticCore

/-- The three conditions of StGB § 49 Abs. 1 Nr. 3 (first case) as Boolean facts. -/
structure Section49Facts where
  /-- Milderung nach dieser Vorschrift vorgeschrieben oder zugelassen. -/
  milderungEngaged : Bool
  /-- Für die Tat ist ein erhöhtes Mindestmaß einer Freiheitsstrafe angedroht. -/
  erhoehtesMindestmass : Bool
  /-- Das erhöhte Mindestmaß beträgt zehn oder fünf Jahre. -/
  mindestmassZehnOderFuenfJahre : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no mitigation is engaged;
    Holds only when both raised-minimum conditions hold; otherwise Negated. -/
def section49Verdict (f : Section49Facts) : StatutoryVerdict :=
  if f.milderungEngaged then
    (if f.erhoehtesMindestmass && f.mindestmassZehnOderFuenfJahre
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No mitigation engaged: § 49 Abs. 1 is not engaged. -/
def factsSilent : Section49Facts :=
  { milderungEngaged := false, erhoehtesMindestmass := false,
    mindestmassZehnOderFuenfJahre := false }

/-- Raised minimum of ten or five years, mitigation engaged: Holds. -/
def factsHolds : Section49Facts :=
  { milderungEngaged := true, erhoehtesMindestmass := true,
    mindestmassZehnOderFuenfJahre := true }

/-- Same as factsHolds but the raised minimum is not ten or five years. -/
def factsNegated : Section49Facts :=
  { milderungEngaged := true, erhoehtesMindestmass := true,
    mindestmassZehnOderFuenfJahre := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section49Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section49Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section49Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the ten-or-five-years element changes Holds to Negated. -/
theorem boundary_witness :
    section49Verdict factsHolds = StatutoryVerdict.holds ∧
    section49Verdict factsNegated = StatutoryVerdict.negated ∧
    factsHolds.mindestmassZehnOderFuenfJahre = true ∧
    factsNegated.mindestmassZehnOderFuenfJahre = false ∧
    factsHolds.milderungEngaged = factsNegated.milderungEngaged ∧
    factsHolds.erhoehtesMindestmass = factsNegated.erhoehtesMindestmass := by
  decide

/-- Holds forces every condition of the rule. -/
theorem holds_requires_all_elements (f : Section49Facts)
    (h : section49Verdict f = StatutoryVerdict.holds) :
    f.milderungEngaged = true ∧ f.erhoehtesMindestmass = true ∧
    f.mindestmassZehnOderFuenfJahre = true := by
  cases f with
  | mk m e z =>
    cases m <;> cases e <;> cases z <;> revert h <;> decide

/-- Silent is reached only when no mitigation is engaged. -/
theorem silent_requires_no_mitigation (f : Section49Facts)
    (h : section49Verdict f = StatutoryVerdict.silent) :
    f.milderungEngaged = false := by
  cases f with
  | mk m e z =>
    cases m <;> cases e <;> cases z <;> revert h <;> decide

end NormVM.Clusters.StgbS49
