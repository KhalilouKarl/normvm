import NormVM.DeonticCore

-- BetrVG § 113 Abs. 2 (Nachteilsausgleich): formal condition test for economic disadvantages.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS113

open NormVM.DeonticCore

/-- The three conditions of § 113 Abs. 2 as Boolean facts about one case. -/
structure Section113Facts where
  /-- E1: Abweichung nach Absatz 1 (ohne zwingenden Grund von einem Interessenausgleich). -/
  deviation : Bool
  /-- E2: Arbeitnehmer erleiden infolge der Abweichung andere wirtschaftliche Nachteile. -/
  economicDisadvantage : Bool
  /-- E3: die Nachteile liegen in einem Zeitraum von bis zu zwölf Monaten. -/
  withinTwelveMonths : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 113 Abs. 2 verdict. Silent when no deviation is present;
    Holds only when all three conditions hold; otherwise Negated. -/
def section113Verdict (f : Section113Facts) : StatutoryVerdict :=
  if f.deviation then
    (if f.economicDisadvantage && f.withinTwelveMonths
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No deviation at all: Abs. 2 is not engaged. -/
def factsSilent : Section113Facts :=
  { deviation := false, economicDisadvantage := false, withinTwelveMonths := false }

/-- Deviation without any economic disadvantage. -/
def factsNoDisadvantage : Section113Facts :=
  { deviation := true, economicDisadvantage := false, withinTwelveMonths := true }

/-- Deviation with disadvantages inside the twelve-month period (all conditions). -/
def factsHolds : Section113Facts :=
  { deviation := true, economicDisadvantage := true, withinTwelveMonths := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section113Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: deviation without economic disadvantage. -/
theorem negated_witness : section113Verdict factsNoDisadvantage = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: deviation with disadvantages within twelve months. -/
theorem holds_witness : section113Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the economic-disadvantage condition
    turns Holds into Negated. -/
theorem boundary_witness :
    section113Verdict factsHolds = StatutoryVerdict.holds ∧
    section113Verdict factsNoDisadvantage = StatutoryVerdict.negated ∧
    factsHolds.deviation = factsNoDisadvantage.deviation ∧
    factsHolds.withinTwelveMonths = factsNoDisadvantage.withinTwelveMonths ∧
    factsHolds.economicDisadvantage = true ∧
    factsNoDisadvantage.economicDisadvantage = false := by
  decide

/-- Holds forces every § 113 Abs. 2 condition. -/
theorem holds_requires_all_elements (f : Section113Facts)
    (h : section113Verdict f = StatutoryVerdict.holds) :
    f.deviation = true ∧ f.economicDisadvantage = true ∧ f.withinTwelveMonths = true := by
  cases f with
  | mk d e w =>
    cases d <;> cases e <;> cases w <;> revert h <;> decide

/-- Silent is reached only when no deviation is present. -/
theorem silent_requires_no_deviation (f : Section113Facts)
    (h : section113Verdict f = StatutoryVerdict.silent) :
    f.deviation = false := by
  cases f with
  | mk d e w =>
    cases d <;> cases e <;> cases w <;> revert h <;> decide

end NormVM.Clusters.BetrvgS113
