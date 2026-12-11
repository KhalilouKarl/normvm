import NormVM.DeonticCore

-- StVG § 7 Abs. 1 (Halterhaftung): strict liability of the Halter for harm from a motor vehicle.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StvgS7Halterhaftung

open NormVM.DeonticCore

/-- Boolean facts about one case under StVG § 7 Abs. 1. -/
structure StvgS7Facts where
  /-- E1: bei dem Betrieb eines Kraftfahrzeugs (scope gate). -/
  vehicleOperation : Bool
  /-- E2: a person is killed, bodily injured or health impaired, or a thing is damaged. -/
  protectedHarm : Bool
  /-- E3: the obligor is the Halter. -/
  isHalter : Bool
  deriving DecidableEq, Repr

/-- Number of the three elements E1 to E3 that hold (0 to 3). -/
def StvgS7Facts.elementCount (f : StvgS7Facts) : Nat :=
  cond f.vehicleOperation 1 0 + cond f.protectedHarm 1 0 + cond f.isHalter 1 0

/-- Three-valued verdict. Silent without a vehicle operation; Holds when the harm and the
    Halter element also hold; otherwise Negated. -/
def stvgS7Verdict (f : StvgS7Facts) : StatutoryVerdict :=
  if f.vehicleOperation then
    (if f.protectedHarm && f.isHalter then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No operation of a motor vehicle: § 7 Abs. 1 is not engaged. -/
def factsNoOperation : StvgS7Facts :=
  { vehicleOperation := false, protectedHarm := true, isHalter := true }

/-- Operation and harm, but the person concerned is not the Halter (2 of 3). -/
def factsNotHalter : StvgS7Facts :=
  { vehicleOperation := true, protectedHarm := true, isHalter := false }

/-- Operation, harm and Halter status all present (3 of 3). -/
def factsHalter : StvgS7Facts :=
  { vehicleOperation := true, protectedHarm := true, isHalter := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : stvgS7Verdict factsNoOperation = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: not the Halter. -/
theorem negated_witness : stvgS7Verdict factsNotHalter = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: operation, harm and Halter. -/
theorem holds_witness : stvgS7Verdict factsHalter = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied elements: being the Halter flips Negated to Holds. -/
theorem boundary_witness :
    factsNotHalter.elementCount = 2 ∧ factsHalter.elementCount = 3 ∧
    stvgS7Verdict factsNotHalter = StatutoryVerdict.negated ∧
    stvgS7Verdict factsHalter = StatutoryVerdict.holds ∧
    factsHalter.elementCount = factsNotHalter.elementCount + 1 := by
  decide

/-- Silent is reached only when no vehicle operation is present. -/
theorem silent_requires_no_operation (f : StvgS7Facts)
    (h : stvgS7Verdict f = StatutoryVerdict.silent) :
    f.vehicleOperation = false := by
  cases f with
  | mk v p hh =>
    cases v <;> cases p <;> cases hh <;> revert h <;> decide

end NormVM.Clusters.StvgS7Halterhaftung
