import NormVM.DeonticCore

-- StVG § 24a Abs. 1a (THC-Grenzwert im Blutserum): formal condition model.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StvgS24a

open NormVM.DeonticCore

/-- The three modelled conditions of StVG § 24a Abs. 1a as Boolean facts about one case. -/
structure Section24aFacts where
  /-- E1: im Straßenverkehr ein Kraftfahrzeug führt. -/
  drivesMotorVehicleInRoadTraffic : Bool
  /-- E2: vorsätzlich oder fahrlässig. -/
  intentionallyOrNegligently : Bool
  /-- E3: 3,5 ng/ml oder mehr Tetrahydrocannabinol im Blutserum. -/
  thcAtLeastThreshold : Bool
  deriving DecidableEq, Repr

/-- Number of the three modelled conditions that hold (0 to 3). -/
def Section24aFacts.satisfiedCount (f : Section24aFacts) : Nat :=
  cond f.drivesMotorVehicleInRoadTraffic 1 0 + cond f.intentionallyOrNegligently 1 0
    + cond f.thcAtLeastThreshold 1 0

/-- Three-valued verdict. Silent when no motor vehicle is driven in road traffic;
    Holds only when all three conditions hold; otherwise Negated. -/
def section24aVerdict (f : Section24aFacts) : StatutoryVerdict :=
  if f.drivesMotorVehicleInRoadTraffic then
    (if f.intentionallyOrNegligently && f.thcAtLeastThreshold
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No driving of a motor vehicle in road traffic: the norm is not engaged. -/
def factsSilent : Section24aFacts :=
  { drivesMotorVehicleInRoadTraffic := false, intentionallyOrNegligently := false,
    thcAtLeastThreshold := false }

/-- Driving with the threshold reached, but without intent or negligence (2 of 3). -/
def factsNoFault : Section24aFacts :=
  { drivesMotorVehicleInRoadTraffic := true, intentionallyOrNegligently := false,
    thcAtLeastThreshold := true }

/-- Driving with intent or negligence, but below the threshold (2 of 3). -/
def factsBelowThreshold : Section24aFacts :=
  { drivesMotorVehicleInRoadTraffic := true, intentionallyOrNegligently := true,
    thcAtLeastThreshold := false }

/-- Driving, with intent or negligence, at or above the threshold (3 of 3). -/
def factsAbove : Section24aFacts :=
  { drivesMotorVehicleInRoadTraffic := true, intentionallyOrNegligently := true,
    thcAtLeastThreshold := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section24aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: driving below the threshold. -/
theorem negated_witness : section24aVerdict factsBelowThreshold = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: driving with fault at or above the threshold. -/
theorem holds_witness : section24aVerdict factsAbove = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the threshold condition turns Negated into Holds. -/
theorem boundary_witness :
    factsBelowThreshold.satisfiedCount = 2 ∧ factsAbove.satisfiedCount = 3 ∧
    section24aVerdict factsBelowThreshold = StatutoryVerdict.negated ∧
    section24aVerdict factsAbove = StatutoryVerdict.holds ∧
    factsAbove.satisfiedCount = factsBelowThreshold.satisfiedCount + 1 := by
  decide

/-- Holds forces every modelled condition. -/
theorem holds_requires_all_elements (f : Section24aFacts)
    (h : section24aVerdict f = StatutoryVerdict.holds) :
    f.drivesMotorVehicleInRoadTraffic = true ∧ f.intentionallyOrNegligently = true ∧
    f.thcAtLeastThreshold = true := by
  cases f with
  | mk d i t =>
    cases d <;> cases i <;> cases t <;> revert h <;> decide

/-- Silent is reached only when no motor vehicle is driven in road traffic. -/
theorem silent_requires_no_driving (f : Section24aFacts)
    (h : section24aVerdict f = StatutoryVerdict.silent) :
    f.drivesMotorVehicleInRoadTraffic = false := by
  cases f with
  | mk d i t =>
    cases d <;> cases i <;> cases t <;> revert h <;> decide

end NormVM.Clusters.StvgS24a
