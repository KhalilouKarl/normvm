import NormVM.DeonticCore

-- EStG § 62 Abs. 1a Satz 1 und 2 (Kindergeldanspruch nach Begründung eines Wohnsitzes
-- oder gewöhnlichen Aufenthalts durch Staatsangehörige anderer EU- / EWR-Staaten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS62

open NormVM.DeonticCore

/-- Conditions of EStG § 62 Abs. 1a Satz 1 and Satz 2 as Boolean facts about one person. -/
structure Section62Facts where
  /-- Trigger: ein Staatsangehöriger eines anderen EU- oder EWR-Staates begründet im Inland
      einen Wohnsitz oder gewöhnlichen Aufenthalt. -/
  euEftaNationalEstablishesResidence : Bool
  /-- Satz 1: der Zeitraum sind die ersten drei Monate ab Begründung. -/
  withinFirstThreeMonths : Bool
  /-- Satz 2: die Person weist inländische Einkünfte im Sinne des § 2 Abs. 1 Satz 1 Nr. 1 bis 4
      (ohne § 19 Abs. 1 Satz 1 Nr. 2) nach. -/
  provesDomesticIncome : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no such residence is established;
    Holds (no entitlement applies) only when the period applies and the proof is absent;
    otherwise Negated. -/
def section62Verdict (f : Section62Facts) : StatutoryVerdict :=
  if f.euEftaNationalEstablishesResidence then
    (if f.withinFirstThreeMonths && !f.provesDomesticIncome
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No residence established by an EU / EEA national: § 62 Abs. 1a is not engaged. -/
def factsSilent : Section62Facts :=
  { euEftaNationalEstablishesResidence := false, withinFirstThreeMonths := false,
    provesDomesticIncome := false }

/-- Residence established, within the first three months, no proof of domestic income. -/
def factsHolds : Section62Facts :=
  { euEftaNationalEstablishesResidence := true, withinFirstThreeMonths := true,
    provesDomesticIncome := false }

/-- Same as factsHolds, but the domestic income proof is given (Satz 2). -/
def factsProven : Section62Facts :=
  { euEftaNationalEstablishesResidence := true, withinFirstThreeMonths := true,
    provesDomesticIncome := true }

/-- Residence established, but the period of three months has passed. -/
def factsAfterPeriod : Section62Facts :=
  { euEftaNationalEstablishesResidence := true, withinFirstThreeMonths := false,
    provesDomesticIncome := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section62Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section62Verdict factsAfterPeriod = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section62Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the proof of domestic income from absent to present turns
    Holds into Negated. -/
theorem boundary_witness :
    section62Verdict factsHolds = StatutoryVerdict.holds ∧
    section62Verdict factsProven = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and the absence of the Satz 2 proof. -/
theorem holds_requires_all_elements (f : Section62Facts)
    (h : section62Verdict f = StatutoryVerdict.holds) :
    f.euEftaNationalEstablishesResidence = true ∧ f.withinFirstThreeMonths = true ∧
    f.provesDomesticIncome = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no EU / EEA national establishes a residence. -/
theorem silent_requires_no_trigger (f : Section62Facts)
    (h : section62Verdict f = StatutoryVerdict.silent) :
    f.euEftaNationalEstablishesResidence = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS62
