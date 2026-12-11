import NormVM.DeonticCore

-- VwVfG § 37 Abs. 3 (form of a written or electronic administrative act: authority and signature).
-- Research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS37

open NormVM.DeonticCore

/-- The three elements of VwVfG § 37 Abs. 3 as Boolean facts about one administrative act. -/
structure Section37Facts where
  /-- E1: schriftlicher oder elektronischer Verwaltungsakt (trigger). -/
  writtenOrElectronic : Bool
  /-- E2: die erlassende Behörde erkennen lassen. -/
  authorityIdentified : Bool
  /-- E3: Unterschrift oder Namenswiedergabe des Behördenleiters, seines Vertreters oder seines Beauftragten. -/
  signedOrNameReproduced : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 37 Abs. 3 elements that hold (0 to 3). -/
def Section37Facts.satisfiedCount (f : Section37Facts) : Nat :=
  cond f.writtenOrElectronic 1 0 + cond f.authorityIdentified 1 0
    + cond f.signedOrNameReproduced 1 0

/-- Three-valued verdict. Silent when the act is not written or electronic;
    Holds only when both form elements hold; otherwise Negated. -/
def section37Verdict (f : Section37Facts) : StatutoryVerdict :=
  if f.writtenOrElectronic then
    (if f.authorityIdentified && f.signedOrNameReproduced
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a written or electronic act: § 37 Abs. 3 is not engaged. -/
def factsSilent : Section37Facts :=
  { writtenOrElectronic := false, authorityIdentified := false, signedOrNameReproduced := false }

/-- Written act whose issuing authority is not recognisable (2 of 3). -/
def factsNoAuthority : Section37Facts :=
  { writtenOrElectronic := true, authorityIdentified := false, signedOrNameReproduced := true }

/-- Written act with authority recognisable and signed or name reproduced (3 of 3). -/
def factsComplete : Section37Facts :=
  { writtenOrElectronic := true, authorityIdentified := true, signedOrNameReproduced := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section37Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a written act without a recognisable authority. -/
theorem negated_witness : section37Verdict factsNoAuthority = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a complete written act. -/
theorem holds_witness : section37Verdict factsComplete = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied elements:
    restoring the recognisable authority flips Negated to Holds. -/
theorem boundary_witness :
    factsNoAuthority.satisfiedCount = 2 ∧ factsComplete.satisfiedCount = 3 ∧
    section37Verdict factsNoAuthority = StatutoryVerdict.negated ∧
    section37Verdict factsComplete = StatutoryVerdict.holds ∧
    factsComplete.satisfiedCount = factsNoAuthority.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 37 Abs. 3 element. -/
theorem holds_requires_all_elements (f : Section37Facts)
    (h : section37Verdict f = StatutoryVerdict.holds) :
    f.writtenOrElectronic = true ∧ f.authorityIdentified = true ∧
    f.signedOrNameReproduced = true := by
  cases f with
  | mk w a s =>
    cases w <;> cases a <;> cases s <;> revert h <;> decide

/-- Silent is reached only when the act is not written or electronic. -/
theorem silent_requires_no_written_act (f : Section37Facts)
    (h : section37Verdict f = StatutoryVerdict.silent) :
    f.writtenOrElectronic = false := by
  cases f with
  | mk w a s =>
    cases w <;> cases a <;> cases s <;> revert h <;> decide

end NormVM.Clusters.VwvfgS37
