import NormVM.DeonticCore

-- ZPO § 110 Abs. 1 and Abs. 2 (Sicherheitsleistung der Kläger wegen Prozesskosten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS110

open NormVM.DeonticCore

/-- Conditions of ZPO § 110 Abs. 1 and the exemption test of Abs. 2 as Boolean facts. -/
structure Section110Facts where
  /-- Trigger: der Beklagte verlangt wegen der Prozesskosten Sicherheit. -/
  demandByDefendant : Bool
  /-- Abs. 1: gewöhnlicher Aufenthalt des Klägers nicht in einem EU- oder EWR-Staat. -/
  residenceOutsideEuEwr : Bool
  /-- Abs. 2: einer der Ausnahmetatbestände Nr. 1 bis 5 liegt vor. -/
  exemptionAbs2Applies : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no security is demanded by the defendant;
    Holds only when the plaintiff's residence is outside the EU/EWR and no Abs. 2 exemption applies;
    otherwise Negated. -/
def section110Verdict (f : Section110Facts) : StatutoryVerdict :=
  if f.demandByDefendant then
    (if f.residenceOutsideEuEwr && !f.exemptionAbs2Applies
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No demand by the defendant: § 110 is not engaged. -/
def factsSilent : Section110Facts :=
  { demandByDefendant := false, residenceOutsideEuEwr := false, exemptionAbs2Applies := false }

/-- Demand, residence outside EU/EWR, no exemption (all conditions met). -/
def factsHolds : Section110Facts :=
  { demandByDefendant := true, residenceOutsideEuEwr := true, exemptionAbs2Applies := false }

/-- Same as factsHolds, but an Abs. 2 exemption applies. -/
def factsExcluded : Section110Facts :=
  { demandByDefendant := true, residenceOutsideEuEwr := true, exemptionAbs2Applies := true }

/-- Demand, but residence inside the EU/EWR and an exemption applies. -/
def factsMultiFail : Section110Facts :=
  { demandByDefendant := true, residenceOutsideEuEwr := false, exemptionAbs2Applies := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section110Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section110Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section110Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 2 exemption from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section110Verdict factsHolds = StatutoryVerdict.holds ∧
    section110Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the demand, the residence outside EU/EWR, and the absence of any Abs. 2 exemption. -/
theorem holds_requires_all_elements (f : Section110Facts)
    (h : section110Verdict f = StatutoryVerdict.holds) :
    f.demandByDefendant = true ∧ f.residenceOutsideEuEwr = true ∧
    f.exemptionAbs2Applies = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the defendant does not demand security. -/
theorem silent_requires_no_demand (f : Section110Facts)
    (h : section110Verdict f = StatutoryVerdict.silent) :
    f.demandByDefendant = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS110
