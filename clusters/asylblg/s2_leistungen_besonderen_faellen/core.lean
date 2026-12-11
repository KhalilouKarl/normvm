import NormVM.DeonticCore

-- AsylbLG § 2 Absatz 1 (Abweichende Anwendung von SGB XII und SGB IX Teil 2 nach 36 Monaten).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AsylblgS2

open NormVM.DeonticCore

/-- The four Boolean elements of AsylbLG § 2 Absatz 1 as facts about one person. -/
structure AsylblgS2Facts where
  /-- E1: Leistungsberechtigte nach dem AsylbLG (diejenigen Leistungsberechtigten). -/
  leistungsberechtigt : Bool
  /-- E2: seit 36 Monaten im Bundesgebiet aufhalten (Auslöser der Norm). -/
  aufenthalt36Monate : Bool
  /-- E3: ohne wesentliche Unterbrechung im Bundesgebiet aufhalten. -/
  ohneWesentlicheUnterbrechung : Bool
  /-- E4: Dauer des Aufenthalts nicht rechtsmissbräuchlich selbst beeinflusst haben
      (the holds condition requires this flag to be false). -/
  aufenthaltRechtsmissbraeuchlichBeeinflusst : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the 36-month stay (E2) is absent;
    Holds when E1 and E3 hold and E4 does not; otherwise Negated. -/
def asylblgS2Verdict (f : AsylblgS2Facts) : StatutoryVerdict :=
  if f.aufenthalt36Monate then
    (if f.leistungsberechtigt && f.aufenthalt36Monate && f.ohneWesentlicheUnterbrechung
        && !f.aufenthaltRechtsmissbraeuchlichBeeinflusst
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Entitled person, 36 months without interruption, no abusive influence (Holds). -/
def factsHolds : AsylblgS2Facts :=
  { leistungsberechtigt := true, aufenthalt36Monate := true,
    ohneWesentlicheUnterbrechung := true, aufenthaltRechtsmissbraeuchlichBeeinflusst := false }

/-- Same person, but the stay was abusively influenced (flip of E4 only: Negated). -/
def factsAbusive : AsylblgS2Facts :=
  { leistungsberechtigt := true, aufenthalt36Monate := true,
    ohneWesentlicheUnterbrechung := true, aufenthaltRechtsmissbraeuchlichBeeinflusst := true }

/-- No 36-month stay at all (trigger absent: Silent). -/
def factsSilent : AsylblgS2Facts :=
  { leistungsberechtigt := true, aufenthalt36Monate := false,
    ohneWesentlicheUnterbrechung := true, aufenthaltRechtsmissbraeuchlichBeeinflusst := false }

/-- Non-empty Holds witness. -/
theorem holds_witness : asylblgS2Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness: an abusively influenced stay. -/
theorem negated_witness : asylblgS2Verdict factsAbusive = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness: no 36-month stay, so the norm is not engaged. -/
theorem silent_witness : asylblgS2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary transition: the two facts differ in exactly one element (E4),
    and that single flip moves the verdict from Holds to Negated. -/
theorem boundary_witness :
    asylblgS2Verdict factsHolds = StatutoryVerdict.holds ∧
    asylblgS2Verdict factsAbusive = StatutoryVerdict.negated ∧
    factsHolds.aufenthaltRechtsmissbraeuchlichBeeinflusst = false ∧
    factsAbusive.aufenthaltRechtsmissbraeuchlichBeeinflusst = true ∧
    factsHolds.leistungsberechtigt = factsAbusive.leistungsberechtigt ∧
    factsHolds.aufenthalt36Monate = factsAbusive.aufenthalt36Monate ∧
    factsHolds.ohneWesentlicheUnterbrechung = factsAbusive.ohneWesentlicheUnterbrechung := by
  decide

/-- Holds forces E1, E2 and E3, and forces E4 to be absent. -/
theorem holds_requires_all_elements (f : AsylblgS2Facts)
    (h : asylblgS2Verdict f = StatutoryVerdict.holds) :
    f.leistungsberechtigt = true ∧ f.aufenthalt36Monate = true ∧
    f.ohneWesentlicheUnterbrechung = true ∧
    f.aufenthaltRechtsmissbraeuchlichBeeinflusst = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the 36-month stay (E2) is absent. -/
theorem silent_requires_no_stay (f : AsylblgS2Facts)
    (h : asylblgS2Verdict f = StatutoryVerdict.silent) :
    f.aufenthalt36Monate = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.AsylblgS2
