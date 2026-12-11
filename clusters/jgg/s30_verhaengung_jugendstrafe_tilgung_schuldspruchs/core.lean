import NormVM.DeonticCore

-- JGG § 30 Abs. 1 Satz 1 (Verhängung der Jugendstrafe): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS30

open NormVM.DeonticCore

/-- The three elements of JGG § 30 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Jgg30Facts where
  /-- Trigger: Stellt sich vor allem durch schlechte Führung des Jugendlichen während der Bewährungszeit heraus. -/
  fuehrungHerausgestellt : Bool
  /-- Die in dem Schuldspruch mißbilligte Tat ist auf schädliche Neigungen zurückzuführen. -/
  neigungenZurueckzufuehren : Bool
  /-- Die schädlichen Neigungen sind von einem Umfang, daß eine Jugendstrafe erforderlich ist. -/
  umfangErforderlich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when both conditions hold;
    otherwise Negated. -/
def jgg30Verdict (f : Jgg30Facts) : StatutoryVerdict :=
  if f.fuehrungHerausgestellt then
    (if f.neigungenZurueckzufuehren && f.umfangErforderlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No probation misconduct established: the rule is not engaged. -/
def factsSilent : Jgg30Facts :=
  { fuehrungHerausgestellt := false, neigungenZurueckzufuehren := false,
    umfangErforderlich := false }

/-- Probation misconduct established, but the offence is not attributable to harmful inclinations. -/
def factsNoNeigungen : Jgg30Facts :=
  { fuehrungHerausgestellt := true, neigungenZurueckzufuehren := false,
    umfangErforderlich := true }

/-- Probation misconduct established, harmful inclinations present, youth sentence required: all elements met. -/
def factsHolds : Jgg30Facts :=
  { fuehrungHerausgestellt := true, neigungenZurueckzufuehren := true,
    umfangErforderlich := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg30Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: harmful inclinations not established. -/
theorem negated_witness : jgg30Verdict factsNoNeigungen = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements met. -/
theorem holds_witness : jgg30Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the attribution element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    jgg30Verdict factsHolds = StatutoryVerdict.holds ∧
    jgg30Verdict { factsHolds with neigungenZurueckzufuehren := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the extent element. -/
theorem holds_requires_all_elements (f : Jgg30Facts)
    (h : jgg30Verdict f = StatutoryVerdict.holds) :
    f.fuehrungHerausgestellt = true ∧ f.neigungenZurueckzufuehren = true ∧
    f.umfangErforderlich = true := by
  cases f with
  | mk t n u =>
    cases t <;> cases n <;> cases u <;> revert h <;> decide

end NormVM.Clusters.JggS30
