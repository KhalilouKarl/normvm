import NormVM.DeonticCore

-- BGB § 826 (sittenwidrige vorsätzliche Schädigung): formal conditions and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS826

open NormVM.DeonticCore

/-- The three conditions of BGB § 826 as Boolean facts about one case. -/
structure Section826Facts where
  /-- E1: Verhalten in einer gegen die guten Sitten verstoßenden Weise. -/
  contraryGoodMorals : Bool
  /-- E2: vorsätzlich. -/
  intentional : Bool
  /-- E3: einem anderen Schaden zufügt. -/
  damageToOther : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 826 verdict. Silent when no damage is inflicted on another;
    Holds only when all three conditions hold; otherwise Negated. -/
def section826Verdict (f : Section826Facts) : StatutoryVerdict :=
  if f.damageToOther then
    (if f.contraryGoodMorals && f.intentional
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No damage inflicted on another: § 826 is not engaged. -/
def factsSilent : Section826Facts :=
  { contraryGoodMorals := false, intentional := false, damageToOther := false }

/-- Damage inflicted, but the intent condition is absent. -/
def factsNoIntent : Section826Facts :=
  { contraryGoodMorals := true, intentional := false, damageToOther := true }

/-- Damage inflicted intentionally in a manner contrary to good morals. -/
def factsAll : Section826Facts :=
  { contraryGoodMorals := true, intentional := true, damageToOther := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section826Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: damage without the intent condition. -/
theorem negated_witness : section826Verdict factsNoIntent = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions present. -/
theorem holds_witness : section826Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two cases differ only in the intent condition,
    and that single change flips Negated to Holds. -/
theorem boundary_witness :
    section826Verdict factsNoIntent = StatutoryVerdict.negated ∧
    section826Verdict factsAll = StatutoryVerdict.holds ∧
    factsNoIntent.contraryGoodMorals = factsAll.contraryGoodMorals ∧
    factsNoIntent.damageToOther = factsAll.damageToOther ∧
    factsNoIntent.intentional = false ∧ factsAll.intentional = true := by
  decide

/-- Holds forces every § 826 condition. -/
theorem holds_requires_all_elements (f : Section826Facts)
    (h : section826Verdict f = StatutoryVerdict.holds) :
    f.contraryGoodMorals = true ∧ f.intentional = true ∧ f.damageToOther = true := by
  cases f with
  | mk c i d =>
    cases c <;> cases i <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no damage is inflicted on another. -/
theorem silent_requires_no_damage (f : Section826Facts)
    (h : section826Verdict f = StatutoryVerdict.silent) :
    f.damageToOther = false := by
  cases f with
  | mk c i d =>
    cases c <;> cases i <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BgbS826
