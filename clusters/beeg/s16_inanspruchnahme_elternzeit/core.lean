import NormVM.DeonticCore

-- BEEG § 16 Abs. 1 Satz 1 (Verlangen der Elternzeit vom Arbeitgeber in Textform, vor Beginn der Elternzeit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BeegS16

open NormVM.DeonticCore

/-- Conditions of BEEG § 16 Abs. 1 Satz 1 as Boolean facts about one demand for Elternzeit. -/
structure Section16Facts where
  /-- Trigger: die Elternzeit wird vom Arbeitgeber verlangt. -/
  requestToEmployer : Bool
  /-- Satz 1: das Verlangen erfolgt in Textform. -/
  requestInTextform : Bool
  /-- Satz 1: das Verlangen erfolgt spätestens sieben Wochen (Nr. 1) bzw. 13 Wochen (Nr. 2) vor Beginn der Elternzeit. -/
  requestInTime : Bool
  deriving DecidableEq, Repr

/-- Silent when no demand for Elternzeit is made to the employer; Holds when the demand is in
    text form and in time; otherwise Negated. -/
def section16Verdict (f : Section16Facts) : StatutoryVerdict :=
  if f.requestToEmployer then
    (if f.requestInTextform && f.requestInTime then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No demand to the employer: § 16 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section16Facts :=
  { requestToEmployer := false, requestInTextform := false, requestInTime := false }

/-- Demand to the employer in text form and in time (all conditions met). -/
def factsHolds : Section16Facts :=
  { requestToEmployer := true, requestInTextform := true, requestInTime := true }

/-- Demand to the employer, neither in text form nor in time. -/
def factsMultiFail : Section16Facts :=
  { requestToEmployer := true, requestInTextform := false, requestInTime := false }

/-- Demand to the employer in text form but not in time. -/
def factsLate : Section16Facts :=
  { requestToEmployer := true, requestInTextform := true, requestInTime := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section16Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section16Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section16Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the timeliness condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section16Verdict factsHolds = StatutoryVerdict.holds ∧
    section16Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section16Facts)
    (h : section16Verdict f = StatutoryVerdict.holds) :
    f.requestToEmployer = true ∧ f.requestInTextform = true ∧ f.requestInTime = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no demand is made to the employer. -/
theorem silent_requires_no_demand (f : Section16Facts)
    (h : section16Verdict f = StatutoryVerdict.silent) :
    f.requestToEmployer = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BeegS16
