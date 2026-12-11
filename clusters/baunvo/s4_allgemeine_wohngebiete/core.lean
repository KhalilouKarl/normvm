import NormVM.DeonticCore

-- BauNVO § 4 Abs. 2 Nr. 2 (Allgemeine Wohngebiete): formal conditions for the listed supply uses.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS4

open NormVM.DeonticCore

/-- The three conditions of BauNVO § 4 Abs. 2 Nr. 2 as Boolean facts about one planned use. -/
structure Nr2Facts where
  /-- E1: Nutzung in einem Allgemeinen Wohngebiet (trigger). -/
  inAllgemeinesWohngebiet : Bool
  /-- E2: die der Versorgung des Gebiets dienenden ... -/
  dientVersorgungDesGebiets : Bool
  /-- E3: Läden, Schank- und Speisewirtschaften sowie nicht störende Handwerksbetriebe. -/
  ladenSchankSpeiseOderNichtStoerenderHandwerk : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the norm is not engaged (E1 false);
    Holds only when E1, E2 and E3 all hold; otherwise Negated. -/
def nr2Verdict (f : Nr2Facts) : StatutoryVerdict :=
  if f.inAllgemeinesWohngebiet then
    (if f.dientVersorgungDesGebiets && f.ladenSchankSpeiseOderNichtStoerenderHandwerk
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not engaged: no Allgemeines Wohngebiet. -/
def factsSilent : Nr2Facts :=
  { inAllgemeinesWohngebiet := false, dientVersorgungDesGebiets := false,
    ladenSchankSpeiseOderNichtStoerenderHandwerk := false }

/-- Non-empty Negated witness: a shop-type use that does not serve the area. -/
def factsNotSupply : Nr2Facts :=
  { inAllgemeinesWohngebiet := true, dientVersorgungDesGebiets := false,
    ladenSchankSpeiseOderNichtStoerenderHandwerk := true }

/-- Full Holds witness: a shop-type use that serves the area. -/
def factsAct : Nr2Facts :=
  { inAllgemeinesWohngebiet := true, dientVersorgungDesGebiets := true,
    ladenSchankSpeiseOderNichtStoerenderHandwerk := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : nr2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : nr2Verdict factsNotSupply = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : nr2Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping E2 from true to false (one element) changes Holds to Negated. -/
theorem boundary_witness :
    nr2Verdict factsAct = StatutoryVerdict.holds ∧
    nr2Verdict factsNotSupply = StatutoryVerdict.negated ∧
    factsAct.inAllgemeinesWohngebiet = factsNotSupply.inAllgemeinesWohngebiet ∧
    factsAct.ladenSchankSpeiseOderNichtStoerenderHandwerk =
      factsNotSupply.ladenSchankSpeiseOderNichtStoerenderHandwerk := by
  decide

/-- Holds forces every condition E1 to E3. -/
theorem holds_requires_all_elements (f : Nr2Facts)
    (h : nr2Verdict f = StatutoryVerdict.holds) :
    f.inAllgemeinesWohngebiet = true ∧ f.dientVersorgungDesGebiets = true ∧
    f.ladenSchankSpeiseOderNichtStoerenderHandwerk = true := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

/-- Silent is reached only when the trigger E1 is false. -/
theorem silent_requires_no_trigger (f : Nr2Facts)
    (h : nr2Verdict f = StatutoryVerdict.silent) :
    f.inAllgemeinesWohngebiet = false := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

end NormVM.Clusters.BaunvoS4
