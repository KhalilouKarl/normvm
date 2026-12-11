import NormVM.DeonticCore

-- AGG § 3 Abs. 1 (unmittelbare Benachteiligung): formal elements and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AggS3

open NormVM.DeonticCore

/-- The three elements of AGG § 3 Abs. 1 as Boolean facts about one treatment. -/
structure Section3Facts where
  /-- E1: Behandlung wegen eines in § 1 genannten Grundes. -/
  protectedGround : Bool
  /-- E2: eine weniger günstige Behandlung. -/
  lessFavourableTreatment : Bool
  /-- E3: Vergleich mit einer anderen Person in einer vergleichbaren Situation. -/
  comparablePerson : Bool
  deriving DecidableEq, Repr

/-- Number of the three elements that hold (0 to 3). -/
def Section3Facts.satisfiedCount (f : Section3Facts) : Nat :=
  cond f.protectedGround 1 0 + cond f.lessFavourableTreatment 1 0 + cond f.comparablePerson 1 0

/-- Three-valued verdict. Silent when E1 fails (norm not engaged);
    Holds only when all three elements hold; otherwise Negated. -/
def section3Verdict (f : Section3Facts) : StatutoryVerdict :=
  if f.protectedGround then
    (if f.lessFavourableTreatment && f.comparablePerson
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No protected ground: § 3 Abs. 1 is not engaged. -/
def factsSilent : Section3Facts :=
  { protectedGround := false, lessFavourableTreatment := true, comparablePerson := true }

/-- Ground present, no less favourable treatment (2 of 3). -/
def factsNoDisadvantage : Section3Facts :=
  { protectedGround := true, lessFavourableTreatment := false, comparablePerson := true }

/-- Ground present, all three elements (3 of 3). -/
def factsDirect : Section3Facts :=
  { protectedGround := true, lessFavourableTreatment := true, comparablePerson := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a ground is present but no less favourable treatment. -/
theorem negated_witness : section3Verdict factsNoDisadvantage = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements hold. -/
theorem holds_witness : section3Verdict factsDirect = StatutoryVerdict.holds := by
  decide

/-- Boundary at the single element E2: flipping less favourable treatment
    from true to false changes Holds to Negated, and the count drops by exactly one. -/
theorem boundary_witness :
    factsDirect.satisfiedCount = 3 ∧ factsNoDisadvantage.satisfiedCount = 2 ∧
    section3Verdict factsDirect = StatutoryVerdict.holds ∧
    section3Verdict factsNoDisadvantage = StatutoryVerdict.negated ∧
    factsDirect.satisfiedCount = factsNoDisadvantage.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 3 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section3Facts)
    (h : section3Verdict f = StatutoryVerdict.holds) :
    f.protectedGround = true ∧ f.lessFavourableTreatment = true ∧
    f.comparablePerson = true := by
  cases f with
  | mk p l c =>
    cases p <;> cases l <;> cases c <;> revert h <;> decide

/-- Silent is reached only when E1 fails. -/
theorem silent_requires_no_ground (f : Section3Facts)
    (h : section3Verdict f = StatutoryVerdict.silent) :
    f.protectedGround = false := by
  cases f with
  | mk p l c =>
    cases p <;> cases l <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AggS3
