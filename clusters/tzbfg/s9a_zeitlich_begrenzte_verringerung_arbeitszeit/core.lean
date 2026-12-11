import NormVM.DeonticCore

-- TzBfG § 9a Abs. 1 Satz 1 bis 3 (zeitlich begrenzte Verringerung der Arbeitszeit): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS9a

open NormVM.DeonticCore

/-- The four elements of TzBfG § 9a Abs. 1 as facts about one case. -/
structure Tzbfg9aFacts where
  /-- Trigger: Der Arbeitnehmer verlangt die Verringerung seiner vertraglich vereinbarten Arbeitszeit. -/
  verlangenGestellt : Bool
  /-- Das Arbeitsverhältnis hat länger als sechs Monate bestanden. -/
  arbeitsverhaeltnisLaengerSechsMonate : Bool
  /-- Der begehrte Zeitraum beträgt mindestens ein Jahr und höchstens fünf Jahre. -/
  zeitraumEinBisFuenfJahre : Bool
  /-- Anzahl der Arbeitnehmer, die der Arbeitgeber in der Regel beschäftigt. -/
  arbeitnehmerzahl : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when every condition holds
    (including more than 45 employees); otherwise Negated. -/
def tzbfg9aVerdict (f : Tzbfg9aFacts) : StatutoryVerdict :=
  if f.verlangenGestellt then
    (if f.arbeitsverhaeltnisLaengerSechsMonate && f.zeitraumEinBisFuenfJahre && decide (f.arbeitnehmerzahl > 45)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No request made: the rule is not engaged. -/
def factsSilent : Tzbfg9aFacts :=
  { verlangenGestellt := false, arbeitsverhaeltnisLaengerSechsMonate := false,
    zeitraumEinBisFuenfJahre := false, arbeitnehmerzahl := 0 }

/-- Request made, but the employment relationship is not longer than six months. -/
def factsShortEmployment : Tzbfg9aFacts :=
  { verlangenGestellt := true, arbeitsverhaeltnisLaengerSechsMonate := false,
    zeitraumEinBisFuenfJahre := true, arbeitnehmerzahl := 100 }

/-- Request made, all conditions met, employer with 100 employees. -/
def factsHolds : Tzbfg9aFacts :=
  { verlangenGestellt := true, arbeitsverhaeltnisLaengerSechsMonate := true,
    zeitraumEinBisFuenfJahre := true, arbeitnehmerzahl := 100 }

/-- Non-empty Silent witness. -/
theorem silent_witness : tzbfg9aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: employment relationship too short. -/
theorem negated_witness : tzbfg9aVerdict factsShortEmployment = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : tzbfg9aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Integer threshold boundary: with the employee count at 45 the verdict is Negated, at 46 it is Holds.
    All other elements are held fixed. -/
theorem boundary_witness :
    tzbfg9aVerdict { factsHolds with arbeitnehmerzahl := 45 } = StatutoryVerdict.negated ∧
    tzbfg9aVerdict { factsHolds with arbeitnehmerzahl := 46 } = StatutoryVerdict.holds := by
  decide

/-- Holds forces every condition element, including the more-than-45 employee threshold. -/
theorem holds_requires_all_elements (f : Tzbfg9aFacts)
    (h : tzbfg9aVerdict f = StatutoryVerdict.holds) :
    f.verlangenGestellt = true ∧ f.arbeitsverhaeltnisLaengerSechsMonate = true ∧
    f.zeitraumEinBisFuenfJahre = true ∧ f.arbeitnehmerzahl > 45 := by
  unfold tzbfg9aVerdict at h
  split at h
  · rename_i hv
    split at h
    · rename_i hc
      refine ⟨hv, ?_, ?_, ?_⟩
      · cases ha : f.arbeitsverhaeltnisLaengerSechsMonate
        · rw [ha, Bool.false_and, Bool.false_and] at hc
          exact absurd hc (by decide)
        · rfl
      · cases hz : f.zeitraumEinBisFuenfJahre
        · rw [hz, Bool.and_false, Bool.false_and] at hc
          exact absurd hc (by decide)
        · rfl
      · cases hn : decide (f.arbeitnehmerzahl > 45)
        · rw [hn, Bool.and_false] at hc
          exact absurd hc (by decide)
        · exact of_decide_eq_true hn
    · exact absurd h (by decide)
  · exact absurd h (by decide)

end NormVM.Clusters.TzbfgS9a
