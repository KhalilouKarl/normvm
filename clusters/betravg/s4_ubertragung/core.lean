import NormVM.DeonticCore

-- BetrAVG § 4 Abs. 3 Satz 1 (Übertragung auf Verlangen des Arbeitnehmers): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetravgS4

open NormVM.DeonticCore

/-- Conditions of BetrAVG § 4 Abs. 3 Satz 1 as Boolean facts about one transfer demand. -/
structure Section4Facts where
  /-- Trigger: der Arbeitnehmer verlangt vom ehemaligen Arbeitgeber die Übertragung. -/
  employeeDemandsTransfer : Bool
  /-- Satz 1: das Verlangen erfolgt innerhalb eines Jahres nach Beendigung des Arbeitsverhältnisses. -/
  demandWithinOneYear : Bool
  /-- Satz 1 Nr. 1: Durchführung über Pensionsfonds, Pensionskasse oder Direktversicherung. -/
  implementedViaFund : Bool
  /-- Satz 1 Nr. 2: der Übertragungswert übersteigt die Beitragsbemessungsgrenze nicht. -/
  valueWithinBbg : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no demand is made; Holds only when every condition holds;
    otherwise Negated. -/
def section4Verdict (f : Section4Facts) : StatutoryVerdict :=
  if f.employeeDemandsTransfer then
    (if f.demandWithinOneYear && f.implementedViaFund && f.valueWithinBbg
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No demand by the employee: Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Section4Facts :=
  { employeeDemandsTransfer := false, demandWithinOneYear := false, implementedViaFund := false,
    valueWithinBbg := false }

/-- Demand within one year, implementation via a fund, value within the ceiling (all conditions met). -/
def factsHolds : Section4Facts :=
  { employeeDemandsTransfer := true, demandWithinOneYear := true, implementedViaFund := true,
    valueWithinBbg := true }

/-- Same as factsHolds, but the implementation condition of Nr. 1 is absent. -/
def factsNoFund : Section4Facts :=
  { employeeDemandsTransfer := true, demandWithinOneYear := true, implementedViaFund := false,
    valueWithinBbg := true }

/-- Demand made, with the year limit and Nr. 1 failing, Nr. 2 met. -/
def factsMultiFail : Section4Facts :=
  { employeeDemandsTransfer := true, demandWithinOneYear := false, implementedViaFund := false,
    valueWithinBbg := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 1 implementation condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section4Verdict factsHolds = StatutoryVerdict.holds ∧
    section4Verdict factsNoFund = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 3 Satz 1. -/
theorem holds_requires_all_elements (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.holds) :
    f.employeeDemandsTransfer = true ∧ f.demandWithinOneYear = true ∧
    f.implementedViaFund = true ∧ f.valueWithinBbg = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no demand by the employee is made. -/
theorem silent_requires_demand (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.silent) :
    f.employeeDemandsTransfer = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BetravgS4
