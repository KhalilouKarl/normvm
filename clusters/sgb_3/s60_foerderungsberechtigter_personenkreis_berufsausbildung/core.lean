import NormVM.DeonticCore

-- SGB 3 § 60 Abs. 1 (Förderungsberechtigter Personenkreis bei Berufsausbildung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb3S60

open NormVM.DeonticCore

/-- The three elements of SGB 3 § 60 Abs. 1 as Boolean facts about one case. -/
structure Sgb3S60Facts where
  /-- Trigger: Die oder der Auszubildende ist bei einer Berufsausbildung. -/
  inBerufsausbildung : Bool
  /-- Nr. 1: wohnt außerhalb des Haushalts der Eltern oder eines Elternteils. -/
  ausserhalbElternhaushalt : Bool
  /-- Nr. 2: kann die Ausbildungsstätte von der Wohnung der Eltern oder eines Elternteils aus
      nicht in angemessener Zeit erreichen. -/
  ausbildungsstaetteNichtErreichbar : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three elements hold;
    otherwise Negated. -/
def sgb3s60Verdict (f : Sgb3S60Facts) : StatutoryVerdict :=
  if f.inBerufsausbildung then
    (if f.ausserhalbElternhaushalt && f.ausbildungsstaetteNichtErreichbar
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Berufsausbildung: the rule is not engaged. -/
def factsSilent : Sgb3S60Facts :=
  { inBerufsausbildung := false, ausserhalbElternhaushalt := false,
    ausbildungsstaetteNichtErreichbar := false }

/-- Berufsausbildung, but the trainee lives in the parental household. -/
def factsNoAuswaertigesWohnen : Sgb3S60Facts :=
  { inBerufsausbildung := true, ausserhalbElternhaushalt := false,
    ausbildungsstaetteNichtErreichbar := true }

/-- Berufsausbildung, living outside the parental household, training establishment not reachable in reasonable time. -/
def factsHolds : Sgb3S60Facts :=
  { inBerufsausbildung := true, ausserhalbElternhaushalt := true,
    ausbildungsstaetteNichtErreichbar := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb3s60Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: living outside the parental household is missing. -/
theorem negated_witness : sgb3s60Verdict factsNoAuswaertigesWohnen = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements hold. -/
theorem holds_witness : sgb3s60Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the Nr. 1 element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgb3s60Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb3s60Verdict { factsHolds with ausserhalbElternhaushalt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the trigger and the Nr. 2 element. -/
theorem holds_requires_all_elements (f : Sgb3S60Facts)
    (h : sgb3s60Verdict f = StatutoryVerdict.holds) :
    f.inBerufsausbildung = true ∧ f.ausserhalbElternhaushalt = true ∧
    f.ausbildungsstaetteNichtErreichbar = true := by
  cases f with
  | mk t a n =>
    cases t <;> cases a <;> cases n <;> revert h <;> decide

end NormVM.Clusters.Sgb3S60
