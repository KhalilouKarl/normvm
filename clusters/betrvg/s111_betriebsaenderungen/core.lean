import NormVM.DeonticCore

-- BetrVG § 111 Satz 1 (Unterrichtungs- und Beratungspflicht bei Betriebsänderungen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS111

open NormVM.DeonticCore

/-- Facts for BetrVG § 111 Satz 1: trigger, significant disadvantage, headcount. -/
structure Section111Facts where
  /-- Geplante Betriebsänderung nach dem Katalog Nr. 1 bis 5. -/
  geplanteBetriebsaenderung : Bool
  /-- Wesentliche Nachteile für die Belegschaft oder erhebliche Teile der Belegschaft möglich. -/
  nachteileMoeglich : Bool
  /-- Anzahl der in der Regel wahlberechtigten Arbeitnehmer. -/
  wahlberechtigteArbeitnehmer : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no planned Betriebsänderung is present;
    Holds when the headcount exceeds 20 and a significant disadvantage is possible;
    otherwise Negated. -/
def verdict111 (f : Section111Facts) : StatutoryVerdict :=
  if f.geplanteBetriebsaenderung then
    (if f.nachteileMoeglich && decide (20 < f.wahlberechtigteArbeitnehmer)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No planned Betriebsänderung: § 111 is not engaged. -/
def factsSilent : Section111Facts :=
  { geplanteBetriebsaenderung := false, nachteileMoeglich := false,
    wahlberechtigteArbeitnehmer := 0 }

/-- Planned change, possible disadvantage, but only 20 eligible employees. -/
def factsAtThreshold : Section111Facts :=
  { geplanteBetriebsaenderung := true, nachteileMoeglich := true,
    wahlberechtigteArbeitnehmer := 20 }

/-- Planned change, possible disadvantage, 21 eligible employees. -/
def factsAbove : Section111Facts :=
  { geplanteBetriebsaenderung := true, nachteileMoeglich := true,
    wahlberechtigteArbeitnehmer := 21 }

/-- Non-empty Silent witness. -/
theorem silent_witness : verdict111 factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: exactly 20 eligible employees is not more than twenty. -/
theorem negated_witness : verdict111 factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: more than twenty eligible employees. -/
theorem holds_witness : verdict111 factsAbove = StatutoryVerdict.holds := by
  decide

/-- Boundary at the integer threshold: 20 versus 21 eligible employees,
    all other facts fixed, flips Negated to Holds. -/
theorem boundary_witness :
    factsAtThreshold.wahlberechtigteArbeitnehmer = 20 ∧
    factsAbove.wahlberechtigteArbeitnehmer = 21 ∧
    verdict111 factsAtThreshold = StatutoryVerdict.negated ∧
    verdict111 factsAbove = StatutoryVerdict.holds := by
  decide

/-- Holds requires the trigger: a planned Betriebsänderung. -/
theorem holds_requires_trigger (f : Section111Facts)
    (h : verdict111 f = StatutoryVerdict.holds) :
    f.geplanteBetriebsaenderung = true := by
  unfold verdict111 at h
  split at h
  · assumption
  · cases h

/-- Holds requires a possible significant disadvantage. -/
theorem holds_requires_nachteil (f : Section111Facts)
    (h : verdict111 f = StatutoryVerdict.holds) :
    f.nachteileMoeglich = true := by
  unfold verdict111 at h
  split at h
  · split at h
    · exact ((Bool.and_eq_true _ _).mp ‹_›).1
    · cases h
  · cases h

end NormVM.Clusters.BetrvgS111
