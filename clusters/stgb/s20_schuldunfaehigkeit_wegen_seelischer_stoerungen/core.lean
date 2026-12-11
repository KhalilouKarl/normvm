import NormVM.DeonticCore

-- StGB § 20 (Schuldunfähigkeit wegen seelischer Störungen): formal conditions of the rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS20

open NormVM.DeonticCore

/-- The four § 20 elements as Boolean facts about one act and its actor. -/
structure Section20Facts where
  /-- E1: Zustand bei Begehung der Tat. -/
  beiTatbegehung : Bool
  /-- E2: Eingangsmerkmal (krankhafte seelische Störung, tiefgreifende Bewußtseinsstörung,
      Intelligenzminderung oder schwere andere seelische Störung). -/
  eingangsmerkmal : Bool
  /-- E3: Unfähigkeit beruht wegen dieses Zustands. -/
  wegenEingangsmerkmal : Bool
  /-- E4: unfähig, das Unrecht der Tat einzusehen oder nach dieser Einsicht zu handeln. -/
  einsichtOderSteuerungUnfaehig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Eingangsmerkmal is present (trigger);
    Holds when all four elements hold; otherwise Negated. -/
def stgbS20Verdict (f : Section20Facts) : StatutoryVerdict :=
  if f.eingangsmerkmal then
    (if f.beiTatbegehung && f.eingangsmerkmal && f.wegenEingangsmerkmal
        && f.einsichtOderSteuerungUnfaehig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Full case: every element holds. -/
def factsAll : Section20Facts :=
  { beiTatbegehung := true, eingangsmerkmal := true, wegenEingangsmerkmal := true,
    einsichtOderSteuerungUnfaehig := true }

/-- Same act, but the incapacity is not caused by the disorder (E3 fails). -/
def factsNoCausation : Section20Facts :=
  { beiTatbegehung := true, eingangsmerkmal := true, wegenEingangsmerkmal := false,
    einsichtOderSteuerungUnfaehig := true }

/-- No Eingangsmerkmal at all: the norm is not engaged. -/
def factsNoDisorder : Section20Facts :=
  { beiTatbegehung := true, eingangsmerkmal := false, wegenEingangsmerkmal := true,
    einsichtOderSteuerungUnfaehig := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : stgbS20Verdict factsNoDisorder = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a disorder without the causal link to incapacity. -/
theorem negated_witness : stgbS20Verdict factsNoCausation = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements present. -/
theorem holds_witness : stgbS20Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only E3 (causal link) moves the verdict from Holds to Negated. -/
theorem boundary_witness :
    stgbS20Verdict factsAll = StatutoryVerdict.holds ∧
    stgbS20Verdict factsNoCausation = StatutoryVerdict.negated ∧
    factsAll.wegenEingangsmerkmal = true ∧
    factsNoCausation.wegenEingangsmerkmal = false := by
  decide

/-- Holds forces every § 20 element. -/
theorem holds_requires_all_elements (f : Section20Facts)
    (h : stgbS20Verdict f = StatutoryVerdict.holds) :
    f.beiTatbegehung = true ∧ f.eingangsmerkmal = true ∧
    f.wegenEingangsmerkmal = true ∧ f.einsichtOderSteuerungUnfaehig = true := by
  cases f with
  | mk b e w u =>
    cases b <;> cases e <;> cases w <;> cases u <;> revert h <;> decide

/-- Silent is reached only when no Eingangsmerkmal is present. -/
theorem silent_requires_no_disorder (f : Section20Facts)
    (h : stgbS20Verdict f = StatutoryVerdict.silent) :
    f.eingangsmerkmal = false := by
  cases f with
  | mk b e w u =>
    cases b <;> cases e <;> cases w <;> cases u <;> revert h <;> decide

end NormVM.Clusters.StgbS20
