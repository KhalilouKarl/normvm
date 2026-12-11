import NormVM.DeonticCore

-- BetrAVG § 6 Satz 1 (vorzeitige Altersleistung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetravgS6

open NormVM.DeonticCore

/-- Conditions of BetrAVG § 6 Satz 1 as Boolean facts about one employee. -/
structure Section6Facts where
  /-- Trigger: der Arbeitnehmer nimmt die Altersrente als Vollrente in Anspruch. -/
  fullPensionClaimed : Bool
  /-- Satz 1: auf sein Verlangen. -/
  employeeRequests : Bool
  /-- Satz 1: nach Erfüllung der Wartezeit und sonstiger Leistungsvoraussetzungen. -/
  waitingPeriodAndPrerequisitesMet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the old-age pension is not claimed as a full pension;
    Holds only when the request and the prerequisites are also present; otherwise Negated. -/
def section6Verdict (f : Section6Facts) : StatutoryVerdict :=
  if f.fullPensionClaimed then
    (if f.employeeRequests && f.waitingPeriodAndPrerequisitesMet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No full-pension claim: BetrAVG § 6 Satz 1 is not engaged. -/
def factsSilent : Section6Facts :=
  { fullPensionClaimed := false, employeeRequests := false,
    waitingPeriodAndPrerequisitesMet := false }

/-- Full-pension claim with the request and the prerequisites present. -/
def factsHolds : Section6Facts :=
  { fullPensionClaimed := true, employeeRequests := true,
    waitingPeriodAndPrerequisitesMet := true }

/-- Full-pension claim without the request (prerequisites present). -/
def factsNoRequest : Section6Facts :=
  { fullPensionClaimed := true, employeeRequests := false,
    waitingPeriodAndPrerequisitesMet := true }

/-- Full-pension claim with request present but prerequisites missing and no request
    either (several conditions failing). -/
def factsMultiFail : Section6Facts :=
  { fullPensionClaimed := true, employeeRequests := false,
    waitingPeriodAndPrerequisitesMet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section6Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section6Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the request from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section6Verdict factsHolds = StatutoryVerdict.holds ∧
    section6Verdict factsNoRequest = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the request and the prerequisites. -/
theorem holds_requires_all_elements (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.holds) :
    f.fullPensionClaimed = true ∧ f.employeeRequests = true ∧
    f.waitingPeriodAndPrerequisitesMet = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the full-pension claim is absent. -/
theorem silent_requires_no_claim (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.silent) :
    f.fullPensionClaimed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BetravgS6
