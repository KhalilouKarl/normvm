import NormVM.DeonticCore

-- PStG § 13 Abs. 3 (Eheschließung ohne abschließende Prüfung wegen lebensgefährlicher Erkrankung):
-- formal condition test for the rule in paragraph 3.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PstgS13

open NormVM.DeonticCore

/-- The three elements of PStG § 13 Abs. 3 as Boolean facts about one case. -/
structure PstgS13Facts where
  /-- Trigger: die Ehe soll wegen lebensgefährlicher Erkrankung eines Eheschließenden ohne abschließende
      Prüfung nach Absatz 1 geschlossen werden. -/
  lebensgefaehrlicheErkrankungOhnePruefung : Bool
  /-- Durch ärztliches Zeugnis oder auf andere Weise nachgewiesen, dass die Eheschließung nicht
      aufgeschoben werden kann. -/
  aufschubNichtMoeglichNachgewiesen : Bool
  /-- Glaubhaft gemacht, dass kein Ehehindernis besteht. -/
  keinEhehindernisGlaubhaftGemacht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when both proof requirements
    are met; otherwise Negated. -/
def pstgS13Verdict (f : PstgS13Facts) : StatutoryVerdict :=
  if f.lebensgefaehrlicheErkrankungOhnePruefung then
    (if f.aufschubNichtMoeglichNachgewiesen && f.keinEhehindernisGlaubhaftGemacht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: the rule is not engaged. -/
def factsSilent : PstgS13Facts :=
  { lebensgefaehrlicheErkrankungOhnePruefung := false,
    aufschubNichtMoeglichNachgewiesen := false,
    keinEhehindernisGlaubhaftGemacht := false }

/-- Trigger present, but the non-postponability has not been shown. -/
def factsNegated : PstgS13Facts :=
  { lebensgefaehrlicheErkrankungOhnePruefung := true,
    aufschubNichtMoeglichNachgewiesen := false,
    keinEhehindernisGlaubhaftGemacht := true }

/-- Trigger present, both proof requirements met. -/
def factsHolds : PstgS13Facts :=
  { lebensgefaehrlicheErkrankungOhnePruefung := true,
    aufschubNichtMoeglichNachgewiesen := true,
    keinEhehindernisGlaubhaftGemacht := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : pstgS13Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: non-postponability not shown. -/
theorem negated_witness : pstgS13Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: trigger and both proof requirements. -/
theorem holds_witness : pstgS13Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the postponability proof from true to false flips Holds to Negated. -/
theorem boundary_witness :
    pstgS13Verdict factsHolds = StatutoryVerdict.holds ∧
    pstgS13Verdict { factsHolds with aufschubNichtMoeglichNachgewiesen := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including both proof requirements. -/
theorem holds_requires_all_elements (f : PstgS13Facts)
    (h : pstgS13Verdict f = StatutoryVerdict.holds) :
    f.lebensgefaehrlicheErkrankungOhnePruefung = true ∧
    f.aufschubNichtMoeglichNachgewiesen = true ∧
    f.keinEhehindernisGlaubhaftGemacht = true := by
  cases f with
  | mk t a b =>
    cases t <;> cases a <;> cases b <;> revert h <;> decide

end NormVM.Clusters.PstgS13
