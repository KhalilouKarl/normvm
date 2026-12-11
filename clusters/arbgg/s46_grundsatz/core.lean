import NormVM.DeonticCore

-- ArbGG § 46 Abs. 2 Satz 1 (Urteilsverfahren des ersten Rechtszugs).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS46

open NormVM.DeonticCore

/-- The three conditions of ArbGG § 46 Abs. 2 Satz 1 as Boolean facts about one proceeding. -/
structure Section46Facts where
  /-- E1 (trigger): das Verfahren ist ein Urteilsverfahren. -/
  urteilsverfahren : Bool
  /-- E2: das Urteilsverfahren betrifft den ersten Rechtszug. -/
  ersterRechtszug : Bool
  /-- E3: soweit dieses Gesetz nichts anderes bestimmt. -/
  keinAbweichendesArbgg : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Urteilsverfahren is present;
    Holds only when all three conditions hold; otherwise Negated. -/
def arbgg46Verdict (f : Section46Facts) : StatutoryVerdict :=
  if f.urteilsverfahren then
    (if f.ersterRechtszug && f.keinAbweichendesArbgg
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Base Holds vector: first-instance Urteilsverfahren without a different rule in the Act. -/
def factsHolds : Section46Facts :=
  { urteilsverfahren := true, ersterRechtszug := true, keinAbweichendesArbgg := true }

/-- Negated vector: the same proceeding, but not of the first instance. -/
def factsNegated : Section46Facts :=
  { urteilsverfahren := true, ersterRechtszug := false, keinAbweichendesArbgg := true }

/-- Silent vector: no Urteilsverfahren, so § 46 Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section46Facts :=
  { urteilsverfahren := false, ersterRechtszug := true, keinAbweichendesArbgg := true }

/-- Non-empty Holds witness. -/
theorem holds_witness : arbgg46Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : arbgg46Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness. -/
theorem silent_witness : arbgg46Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary: the two vectors differ in exactly one element (erster Rechtszug),
    and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.urteilsverfahren = factsNegated.urteilsverfahren ∧
    factsHolds.keinAbweichendesArbgg = factsNegated.keinAbweichendesArbgg ∧
    factsHolds.ersterRechtszug = true ∧ factsNegated.ersterRechtszug = false ∧
    arbgg46Verdict factsHolds = StatutoryVerdict.holds ∧
    arbgg46Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 46 Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Section46Facts)
    (h : arbgg46Verdict f = StatutoryVerdict.holds) :
    f.urteilsverfahren = true ∧ f.ersterRechtszug = true ∧
    f.keinAbweichendesArbgg = true := by
  cases f with
  | mk u e k =>
    cases u <;> cases e <;> cases k <;> revert h <;> decide

end NormVM.Clusters.ArbggS46
