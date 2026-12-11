import NormVM.DeonticCore

-- ArbZG § 3 (werktägliche Arbeitszeit): formal ceiling test with averaging extension.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbzgS3Arbeitszeit

open NormVM.DeonticCore

/-- Inputs for one employee on one working day. Durations are whole hours (Int). -/
structure ArbzgS3Facts where
  /-- Scope gate: the employee performs work on a working day (werktags). -/
  isEmployeeWorkday : Bool
  /-- Actual working time on that day, in whole hours. -/
  dailyHours : Int
  /-- Averaging: within 6 calendar months or 24 weeks the average of 8 hours per working day is not exceeded. -/
  averagingCompliant : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 3 verdict. Silent when no working day is in scope;
    Holds when the 8-hour ceiling is kept, or the 10-hour extension applies with averaging;
    otherwise Negated. -/
def arbzgS3Verdict (f : ArbzgS3Facts) : StatutoryVerdict :=
  if f.isEmployeeWorkday then
    (if f.dailyHours ≤ 8 then StatutoryVerdict.holds
     else if (f.dailyHours ≤ 10) && f.averagingCompliant then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No working day in scope: § 3 is not engaged. -/
def factsSilent : ArbzgS3Facts :=
  { isEmployeeWorkday := false, dailyHours := 0, averagingCompliant := false }

/-- Eight hours on a working day: the ceiling is kept. -/
def factsCeiling : ArbzgS3Facts :=
  { isEmployeeWorkday := true, dailyHours := 8, averagingCompliant := false }

/-- Nine hours on a working day without averaging: the ceiling is exceeded. -/
def factsOverNoAveraging : ArbzgS3Facts :=
  { isEmployeeWorkday := true, dailyHours := 9, averagingCompliant := false }

/-- Ten hours on a working day with averaging compliance: the extension applies. -/
def factsExtended : ArbzgS3Facts :=
  { isEmployeeWorkday := true, dailyHours := 10, averagingCompliant := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : arbzgS3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: nine hours without averaging exceeds the ceiling. -/
theorem negated_witness : arbzgS3Verdict factsOverNoAveraging = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: eight hours keeps the ceiling. -/
theorem holds_witness : arbzgS3Verdict factsCeiling = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 8 versus 9 hours (no averaging): one further hour flips Holds to Negated. -/
theorem boundary_witness :
    factsCeiling.dailyHours = 8 ∧ factsOverNoAveraging.dailyHours = 9 ∧
    arbzgS3Verdict factsCeiling = StatutoryVerdict.holds ∧
    arbzgS3Verdict factsOverNoAveraging = StatutoryVerdict.negated ∧
    factsOverNoAveraging.dailyHours = factsCeiling.dailyHours + 1 := by
  decide

/-- Extension witness: ten hours is Holds only when averaging is compliant. -/
theorem extension_witness :
    arbzgS3Verdict factsExtended = StatutoryVerdict.holds ∧
    arbzgS3Verdict { factsExtended with averagingCompliant := false } = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.ArbzgS3Arbeitszeit
