import NormVM.DeonticCore

-- SGG § 102 Abs. 2 Satz 1 (fiktive Klagerücknahme): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS102

open NormVM.DeonticCore

/-- The three condition elements of SGG § 102 Abs. 2 Satz 1 as Boolean facts about one case. -/
structure Sgg102Facts where
  /-- Trigger: der Kläger betreibt das Verfahren nicht. -/
  verfahrenNichtBetrieben : Bool
  /-- Trotz Aufforderung des Gerichts. -/
  trotzAufforderung : Bool
  /-- Länger als drei Monate seit der Aufforderung des Gerichts nicht betrieben. -/
  laengerAlsDreiMonate : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def sgg102Verdict (f : Sgg102Facts) : StatutoryVerdict :=
  if f.verfahrenNichtBetrieben then
    (if f.trotzAufforderung && f.laengerAlsDreiMonate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- The Kläger pursues the proceedings: the rule is not engaged. -/
def factsSilent : Sgg102Facts :=
  { verfahrenNichtBetrieben := false, trotzAufforderung := false, laengerAlsDreiMonate := false }

/-- Not pursued for more than three months, but without a request from the court. -/
def factsNoAufforderung : Sgg102Facts :=
  { verfahrenNichtBetrieben := true, trotzAufforderung := false, laengerAlsDreiMonate := true }

/-- Not pursued despite a request from the court, for longer than three months: all conditions met. -/
def factsHolds : Sgg102Facts :=
  { verfahrenNichtBetrieben := true, trotzAufforderung := true, laengerAlsDreiMonate := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg102Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no request from the court. -/
theorem negated_witness : sgg102Verdict factsNoAufforderung = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgg102Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the duration element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg102Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg102Verdict { factsHolds with laengerAlsDreiMonate := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the duration condition. -/
theorem holds_requires_all_elements (f : Sgg102Facts)
    (h : sgg102Verdict f = StatutoryVerdict.holds) :
    f.verfahrenNichtBetrieben = true ∧ f.trotzAufforderung = true ∧
    f.laengerAlsDreiMonate = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.SggS102
