import NormVM.DeonticCore

-- BauNVO § 5 Abs. 2 (Dorfgebiet, zulässige Nutzungen): formal permitted-use test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS5

open NormVM.DeonticCore

/-- The five elements as Boolean facts about one planned use. -/
structure DorfgebietFacts where
  /-- Gebietsbezug: die Nutzung liegt in einem Dorfgebiet. -/
  inDorfgebiet : Bool
  /-- Nr. 1, 2, 4: land- und forstwirtschaftliche Betriebe und Kleinsiedlungen, Be- und Verarbeitung. -/
  landforstBetrieb : Bool
  /-- Nr. 3: sonstige Wohngebäude. -/
  wohnenSonstiges : Bool
  /-- Nr. 5, 6, 8, 9: Handel, Gastronomie, Beherbergung, Gewerbe, Gartenbau, Tankstelle. -/
  gewerbeHandel : Bool
  /-- Nr. 7: Anlagen für örtliche Verwaltungen und Gemeinbedarfszwecke. -/
  gemeinbedarfAnlage : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the use is not in a Dorfgebiet;
    Holds when at least one listed category applies; otherwise Negated. -/
def dorfgebietVerdict (f : DorfgebietFacts) : StatutoryVerdict :=
  if f.inDorfgebiet then
    (if f.landforstBetrieb || f.wohnenSonstiges || f.gewerbeHandel || f.gemeinbedarfAnlage
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Outside a Dorfgebiet: § 5 is not engaged. -/
def factsSilent : DorfgebietFacts :=
  { inDorfgebiet := false, landforstBetrieb := false, wohnenSonstiges := false,
    gewerbeHandel := false, gemeinbedarfAnlage := false }

/-- Dorfgebiet, but the use matches no listed category. -/
def factsUnlisted : DorfgebietFacts :=
  { inDorfgebiet := true, landforstBetrieb := false, wohnenSonstiges := false,
    gewerbeHandel := false, gemeinbedarfAnlage := false }

/-- Dorfgebiet, use is a Wirtschaftsstelle of a land- und forstwirtschaftlicher Betrieb. -/
def factsFarm : DorfgebietFacts :=
  { inDorfgebiet := true, landforstBetrieb := true, wohnenSonstiges := false,
    gewerbeHandel := false, gemeinbedarfAnlage := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : dorfgebietVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a Dorfgebiet use outside every listed category. -/
theorem negated_witness : dorfgebietVerdict factsUnlisted = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a farm Wirtschaftsstelle in a Dorfgebiet. -/
theorem holds_witness : dorfgebietVerdict factsFarm = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in the farm element; the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    dorfgebietVerdict factsUnlisted = StatutoryVerdict.negated ∧
    dorfgebietVerdict factsFarm = StatutoryVerdict.holds ∧
    factsFarm.inDorfgebiet = factsUnlisted.inDorfgebiet ∧
    factsFarm.wohnenSonstiges = factsUnlisted.wohnenSonstiges ∧
    factsFarm.gewerbeHandel = factsUnlisted.gewerbeHandel ∧
    factsFarm.gemeinbedarfAnlage = factsUnlisted.gemeinbedarfAnlage := by
  decide

/-- Holds forces the Gebietsbezug and at least one listed category. -/
theorem holds_requires_element (f : DorfgebietFacts)
    (h : dorfgebietVerdict f = StatutoryVerdict.holds) :
    f.inDorfgebiet = true ∧
    (f.landforstBetrieb = true ∨ f.wohnenSonstiges = true ∨
     f.gewerbeHandel = true ∨ f.gemeinbedarfAnlage = true) := by
  cases f with
  | mk i l w g m =>
    cases i <;> cases l <;> cases w <;> cases g <;> cases m <;> revert h <;> decide

/-- Silent is reached only outside a Dorfgebiet. -/
theorem silent_requires_no_area (f : DorfgebietFacts)
    (h : dorfgebietVerdict f = StatutoryVerdict.silent) :
    f.inDorfgebiet = false := by
  cases f with
  | mk i l w g m =>
    cases i <;> cases l <;> cases w <;> cases g <;> cases m <;> revert h <;> decide

end NormVM.Clusters.BaunvoS5
