import NormVM.DeonticCore

-- ZPO § 257 (Klage auf künftige Zahlung oder Räumung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS257

open NormVM.DeonticCore

/-- Conditions of ZPO § 257 as Boolean facts about one assertion of a claim. -/
structure Section257Facts where
  /-- Trigger: die Geltendmachung ist an den Eintritt eines Kalendertages geknüpft. -/
  calendarDayTied : Bool
  /-- Alternative 1: eine nicht von einer Gegenleistung abhängige Geldforderung. -/
  moneyClaimNoCounterPerformance : Bool
  /-- Alternative 2: Räumung eines Grundstücks oder eines Raumes, der anderen als Wohnzwecken dient. -/
  evictionNonResidential : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the assertion is not tied to a calendar day;
    Holds when it is tied and at least one of the two claim kinds applies;
    otherwise Negated. -/
def section257Verdict (f : Section257Facts) : StatutoryVerdict :=
  if f.calendarDayTied then
    (if f.moneyClaimNoCounterPerformance || f.evictionNonResidential
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Calendar-day condition absent: § 257 is not engaged. -/
def factsSilent : Section257Facts :=
  { calendarDayTied := false, moneyClaimNoCounterPerformance := false,
    evictionNonResidential := false }

/-- Calendar-day condition absent, money claim present: § 257 is not engaged (trigger flip of factsHolds). -/
def factsTriggerOff : Section257Facts :=
  { calendarDayTied := false, moneyClaimNoCounterPerformance := true,
    evictionNonResidential := false }

/-- Calendar-day condition present and a money claim not dependent on a counter-performance. -/
def factsHolds : Section257Facts :=
  { calendarDayTied := true, moneyClaimNoCounterPerformance := true,
    evictionNonResidential := false }

/-- Calendar-day condition present and eviction of a non-residential property or room. -/
def factsHoldsEviction : Section257Facts :=
  { calendarDayTied := true, moneyClaimNoCounterPerformance := false,
    evictionNonResidential := true }

/-- Calendar-day condition present and both claim kinds present. -/
def factsHoldsBoth : Section257Facts :=
  { calendarDayTied := true, moneyClaimNoCounterPerformance := true,
    evictionNonResidential := true }

/-- Calendar-day condition present, neither claim kind present (factsHolds with the money claim flipped). -/
def factsNegated : Section257Facts :=
  { calendarDayTied := true, moneyClaimNoCounterPerformance := false,
    evictionNonResidential := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section257Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section257Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section257Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the money-claim condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section257Verdict factsHolds = StatutoryVerdict.holds ∧
    section257Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the calendar-day condition and at least one of the two claim kinds. -/
theorem holds_requires_trigger_and_claim (f : Section257Facts)
    (h : section257Verdict f = StatutoryVerdict.holds) :
    f.calendarDayTied = true ∧
    (f.moneyClaimNoCounterPerformance = true ∨ f.evictionNonResidential = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the calendar-day condition is absent. -/
theorem silent_requires_no_calendar_day (f : Section257Facts)
    (h : section257Verdict f = StatutoryVerdict.silent) :
    f.calendarDayTied = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS257
