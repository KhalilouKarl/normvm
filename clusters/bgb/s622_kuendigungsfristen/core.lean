import NormVM.DeonticCore

-- BGB § 622 Abs. 1 (Kündigungsfrist von vier Wochen zum Fünfzehnten oder zum Monatsende).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS622Kuendigungsfristen

open NormVM.DeonticCore

/-- Inputs for one termination notice under the § 622 Abs. 1 rule. -/
structure Section622Facts where
  /-- Scope gate: Arbeitsverhältnis eines Arbeiters oder Angestellten (Arbeitnehmers). -/
  employmentRelationship : Bool
  /-- Kündigungsfrist in Kalendertagen (vier Wochen entsprechen 28 Tagen). -/
  noticeDays : Int
  /-- Kündigung zum Fünfzehnten oder zum Ende eines Kalendermonats. -/
  endsOn15thOrMonthEnd : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 622 Abs. 1 verdict. Silent when the employment-relationship
    scope gate fails; Holds when the four-week period (28 days) and the
    15th-or-month-end date both hold; otherwise Negated. -/
def kuendigungsfristVerdict (f : Section622Facts) : StatutoryVerdict :=
  if f.employmentRelationship then
    (if 28 ≤ f.noticeDays ∧ f.endsOn15thOrMonthEnd = true
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Scope gate fails (a commercial contract, not an employment relationship). -/
def factsSilent : Section622Facts :=
  { employmentRelationship := false, noticeDays := 14, endsOn15thOrMonthEnd := false }

/-- Employment relationship, two-week notice to the 15th: the four-week period is not met. -/
def factsTwoWeeks : Section622Facts :=
  { employmentRelationship := true, noticeDays := 14, endsOn15thOrMonthEnd := true }

/-- Employment relationship, four-week notice (28 days) to the end of a calendar month. -/
def factsFourWeeks : Section622Facts :=
  { employmentRelationship := true, noticeDays := 28, endsOn15thOrMonthEnd := true }

/-- Employment relationship, 27 days' notice to the end of a calendar month: one day short. -/
def factsOneDayShort : Section622Facts :=
  { employmentRelationship := true, noticeDays := 27, endsOn15thOrMonthEnd := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : kuendigungsfristVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a two-week notice is not the four-week period. -/
theorem negated_witness : kuendigungsfristVerdict factsTwoWeeks = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: four weeks to the 15th or the end of a calendar month. -/
theorem holds_witness : kuendigungsfristVerdict factsFourWeeks = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 27 versus 28 days: one more day of notice flips Negated to Holds. -/
theorem boundary_witness :
    factsOneDayShort.noticeDays + 1 = factsFourWeeks.noticeDays ∧
    kuendigungsfristVerdict factsOneDayShort = StatutoryVerdict.negated ∧
    kuendigungsfristVerdict factsFourWeeks = StatutoryVerdict.holds := by
  decide

/-- A notice period longer than four weeks (35 days) to a month end still holds. -/
theorem longer_notice_holds :
    kuendigungsfristVerdict { employmentRelationship := true, noticeDays := 35, endsOn15thOrMonthEnd := true }
      = StatutoryVerdict.holds := by
  decide

end NormVM.Clusters.BgbS622Kuendigungsfristen
