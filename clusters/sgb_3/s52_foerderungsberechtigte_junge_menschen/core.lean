import NormVM.DeonticCore

-- SGB III § 52 Abs. 1 (Förderungsberechtigte junge Menschen): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb3S52

open NormVM.DeonticCore

/-- The three condition elements of SGB III § 52 Abs. 1 as Boolean facts about one case. -/
structure Sgb52Facts where
  /-- Trigger: die berufsvorbereitende Bildungsmaßnahme ist zur Vorbereitung auf eine Berufsausbildung
      oder zur beruflichen Eingliederung erforderlich. -/
  berufsvorbereitungErforderlich : Bool
  /-- Die Vollzeitschulpflicht nach den Gesetzen der Länder ist erfüllt. -/
  vollzeitschulpflichtErfuellt : Bool
  /-- Die Fähigkeiten lassen erwarten, dass das Ziel der Maßnahme erreicht wird. -/
  zielerreichungErwartet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def sgb52Verdict (f : Sgb52Facts) : StatutoryVerdict :=
  if f.berufsvorbereitungErforderlich then
    (if f.vollzeitschulpflichtErfuellt && f.zielerreichungErwartet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No measure required: the rule is not engaged. -/
def factsSilent : Sgb52Facts :=
  { berufsvorbereitungErforderlich := false, vollzeitschulpflichtErfuellt := false,
    zielerreichungErwartet := false }

/-- Measure required, but the full-time schooling obligation is not fulfilled. -/
def factsNoSchooling : Sgb52Facts :=
  { berufsvorbereitungErforderlich := true, vollzeitschulpflichtErfuellt := false,
    zielerreichungErwartet := true }

/-- Measure required, schooling obligation fulfilled, goal attainment expected: all conditions met. -/
def factsHolds : Sgb52Facts :=
  { berufsvorbereitungErforderlich := true, vollzeitschulpflichtErfuellt := true,
    zielerreichungErwartet := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb52Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: schooling obligation not fulfilled. -/
theorem negated_witness : sgb52Verdict factsNoSchooling = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgb52Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the schooling element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgb52Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb52Verdict { factsHolds with vollzeitschulpflichtErfuellt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Sgb52Facts)
    (h : sgb52Verdict f = StatutoryVerdict.holds) :
    f.berufsvorbereitungErforderlich = true ∧ f.vollzeitschulpflichtErfuellt = true ∧
    f.zielerreichungErwartet = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.Sgb3S52
