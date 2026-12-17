import NormVM.DeonticCore

-- JVEG § 4 Abs. 3 (Beschwerde gegen den Beschluss nach Absatz 1).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JvegS4

open NormVM.DeonticCore

/-- The four conditions of JVEG § 4 Abs. 3 as facts about one decision and one complaint. -/
structure Section4Facts where
  /-- Trigger: Beschluss nach Absatz 1 liegt vor. -/
  beschlussNachAbs1 : Bool
  /-- Beschwerdeführer ist der Berechtige oder die Staatskasse. -/
  beschwerdeberechtigt : Bool
  /-- Wert des Beschwerdegegenstands in EUR cents. -/
  wertBeschwerdegegenstand : Int
  /-- Das Gericht hat die Beschwerde im Beschluss wegen grundsätzlicher Bedeutung zugelassen. -/
  grundsatzZugelassen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Beschluss nach Absatz 1 exists; Holds when the
    complainant is entitled and either the value exceeds 300 Euro (30000 cents) or the
    complaint is admitted; otherwise Negated. -/
def beschwerdeVerdict (f : Section4Facts) : StatutoryVerdict :=
  if f.beschlussNachAbs1 then
    (if f.beschwerdeberechtigt && (decide (f.wertBeschwerdegegenstand > 30000) || f.grundsatzZugelassen)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Holds witness: value 300.01 Euro, no admission, complainant entitled. -/
def factsHolds : Section4Facts :=
  { beschlussNachAbs1 := true, beschwerdeberechtigt := true,
    wertBeschwerdegegenstand := 30001, grundsatzZugelassen := false }

/-- Negated witness: value exactly 300 Euro, no admission. -/
def factsAtThreshold : Section4Facts :=
  { beschlussNachAbs1 := true, beschwerdeberechtigt := true,
    wertBeschwerdegegenstand := 30000, grundsatzZugelassen := false }

/-- Silent witness: no Beschluss nach Absatz 1. -/
def factsSilent : Section4Facts :=
  { beschlussNachAbs1 := false, beschwerdeberechtigt := false,
    wertBeschwerdegegenstand := 0, grundsatzZugelassen := false }

theorem holds_witness : beschwerdeVerdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : beschwerdeVerdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

theorem silent_witness : beschwerdeVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary at the integer threshold: 30000 versus 30001 EUR cents, all else equal,
    flips Negated to Holds. -/
theorem boundary_witness :
    beschwerdeVerdict factsAtThreshold = StatutoryVerdict.negated ∧
    beschwerdeVerdict factsHolds = StatutoryVerdict.holds ∧
    factsAtThreshold.wertBeschwerdegegenstand + 1 = factsHolds.wertBeschwerdegegenstand := by
  decide

/-- Holds forces the Beschluss nach Absatz 1 trigger. -/
theorem holds_requires_beschluss (f : Section4Facts)
    (h : beschwerdeVerdict f = StatutoryVerdict.holds) :
    f.beschlussNachAbs1 = true := by
  cases f with
  | mk b c w z =>
    cases b
    · have h2 : StatutoryVerdict.silent = StatutoryVerdict.holds := h
      exact absurd h2 (by decide)
    · rfl

/-- Holds forces the complainant condition (Berechtigter or Staatskasse). -/
theorem holds_requires_beschwerdeberechtigt (f : Section4Facts)
    (h : beschwerdeVerdict f = StatutoryVerdict.holds) :
    f.beschwerdeberechtigt = true := by
  cases f with
  | mk b c w z =>
    cases b
    · have h2 : StatutoryVerdict.silent = StatutoryVerdict.holds := h
      exact absurd h2 (by decide)
    · cases c
      · have h2 : StatutoryVerdict.negated = StatutoryVerdict.holds := h
        exact absurd h2 (by decide)
      · rfl

end NormVM.Clusters.JvegS4
