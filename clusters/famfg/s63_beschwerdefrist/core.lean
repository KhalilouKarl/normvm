import NormVM.DeonticCore

-- FamFG § 63 Abs. 1 (Beschwerdefrist: einem Monat): formal model of the one-month filing deadline.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.
-- Day numbers are days since 1970-01-01 (Int), computed outside this file by the CLI calendar.

namespace NormVM.Clusters.FamfgS63Beschwerdefrist

open NormVM.DeonticCore

/-- Facts for one Beschwerde. Dates are Int day numbers; money is in EUR cents. -/
structure Section63Facts where
  /-- Context (§ 113 FamFG): family dispute under the ZPO regime. -/
  isFamilyDispute113 : Bool
  /-- Context (§ 61 FamFG): pecuniary matter. -/
  isPecuniaryMatter61 : Bool
  /-- Context (§ 61 FamFG): grievance in EUR cents. -/
  grievanceCents : Int
  /-- Context (§ 61 Abs. 2 FamFG): leave granted. -/
  leaveGranted612 : Bool
  /-- Scope gate (§ 63 Abs. 2 FamFG, outside this slice): another period is set by law. -/
  isExpedited2w : Bool
  /-- Context (§ 17 Abs. 2 FamFG): valid instruction on the remedy. -/
  remedyInstructionValid172 : Bool
  /-- Day number of the notice (Bekanntgabe). Context for the period end. -/
  noticeDay : Int
  /-- Day number of the last day of the one-month period, computed by the CLI calendar. -/
  periodEndDay : Int
  /-- Day number of the filing. -/
  filingDay : Int
  /-- Context: calendar mask for holiday shifts. -/
  holidayMask : Int
  /-- Context: precedent-query mask (pro). -/
  hortyProMask : Int
  /-- Context: precedent-query mask (con). -/
  hortyConMask : Int
  deriving DecidableEq, Repr

/-- Three-valued § 63 Abs. 1 verdict. Silent when another period is set by law
    (the one-month rule is not engaged); Holds when the filing day is on or before
    the last day of the period; otherwise Negated. -/
def famfgS63Verdict (f : Section63Facts) : StatutoryVerdict :=
  if f.isExpedited2w then
    StatutoryVerdict.silent
  else if f.filingDay ≤ f.periodEndDay then
    StatutoryVerdict.holds
  else
    StatutoryVerdict.negated

/-- Context values shared by the witnesses below. -/
def contextBase : Section63Facts :=
  { isFamilyDispute113 := false, isPecuniaryMatter61 := false, grievanceCents := 0,
    leaveGranted612 := false, isExpedited2w := false, remedyInstructionValid172 := true,
    noticeDay := 20458, periodEndDay := 20489, filingDay := 20489,
    holidayMask := 0, hortyProMask := 0, hortyConMask := 0 }

/-- Another period is set by law: § 63 Abs. 1 is not engaged. -/
def factsSilent : Section63Facts :=
  { contextBase with isExpedited2w := true, filingDay := 20472 }

/-- Filing one day after the last day of the period. -/
def factsLate : Section63Facts :=
  { contextBase with filingDay := 20490 }

/-- Filing on the last day of the period. -/
def factsLastDay : Section63Facts :=
  { contextBase with filingDay := 20489 }

/-- Non-empty Silent witness. -/
theorem silent_witness : famfgS63Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: filing after the last day of the period. -/
theorem negated_witness : famfgS63Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: filing on the last day of the period. -/
theorem holds_witness : famfgS63Verdict factsLastDay = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the last day of the period: day x is timely, day x + 1 is late. -/
theorem boundary_witness :
    factsLastDay.filingDay = factsLastDay.periodEndDay ∧
    factsLate.filingDay = factsLastDay.periodEndDay + 1 ∧
    famfgS63Verdict factsLastDay = StatutoryVerdict.holds ∧
    famfgS63Verdict factsLate = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.FamfgS63Beschwerdefrist
