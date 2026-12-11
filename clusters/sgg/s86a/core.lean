import NormVM.DeonticCore

-- SGG § 86a Abs. 2 Nr. 5 (Entfall der aufschiebenden Wirkung bei sofortiger Vollziehung):
-- formal condition test. Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS86a

open NormVM.DeonticCore

/-- The three condition elements of SGG § 86a Abs. 2 Nr. 5 as Boolean facts about one case. -/
structure Sgg86aFacts where
  /-- Trigger: die sofortige Vollziehung ist im öffentlichen Interesse oder im überwiegenden
      Interesse eines Beteiligten. -/
  sofortvollzugInteresse : Bool
  /-- Die Stelle, die den Verwaltungsakt erlassen oder über den Widerspruch zu entscheiden hat,
      ordnet die sofortige Vollziehung an. -/
  anordnungZustaendigeStelle : Bool
  /-- Die Anordnung erfolgt mit schriftlicher Begründung des besonderen Interesses. -/
  schriftlicheBegruendung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def sgg86aVerdict (f : Sgg86aFacts) : StatutoryVerdict :=
  if f.sofortvollzugInteresse then
    (if f.anordnungZustaendigeStelle && f.schriftlicheBegruendung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No case identified: the immediate-enforcement case is not engaged. -/
def factsSilent : Sgg86aFacts :=
  { sofortvollzugInteresse := false, anordnungZustaendigeStelle := false,
    schriftlicheBegruendung := false }

/-- Interest present, but no order by the competent body. -/
def factsNoOrder : Sgg86aFacts :=
  { sofortvollzugInteresse := true, anordnungZustaendigeStelle := false,
    schriftlicheBegruendung := false }

/-- Interest present, order by the competent body, written statement given: all conditions met. -/
def factsHolds : Sgg86aFacts :=
  { sofortvollzugInteresse := true, anordnungZustaendigeStelle := true,
    schriftlicheBegruendung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg86aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no order by the competent body. -/
theorem negated_witness : sgg86aVerdict factsNoOrder = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgg86aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the written-statement element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg86aVerdict factsHolds = StatutoryVerdict.holds ∧
    sgg86aVerdict { factsHolds with schriftlicheBegruendung := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Sgg86aFacts)
    (h : sgg86aVerdict f = StatutoryVerdict.holds) :
    f.sofortvollzugInteresse = true ∧ f.anordnungZustaendigeStelle = true ∧
    f.schriftlicheBegruendung = true := by
  cases f with
  | mk s a b =>
    cases s <;> cases a <;> cases b <;> revert h <;> decide

end NormVM.Clusters.SggS86a
