import NormVM.DeonticCore

-- ZPO § 920 Abs. 1 (Arrestgesuch, Mindestinhalt): formal test of three conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS920

open NormVM.DeonticCore

/-- The three Abs. 1 conditions as Boolean facts about one application. -/
structure Section920Facts where
  /-- Ein Gesuch liegt vor (Trigger). -/
  applicationFiled : Bool
  /-- Anspruch unter Angabe des Geldbetrages oder des Geldwertes bezeichnet. -/
  claimStated : Bool
  /-- Arrestgrund bezeichnet. -/
  armGroundStated : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application is filed;
    Holds only when both content conditions hold; otherwise Negated. -/
def section920Verdict (f : Section920Facts) : StatutoryVerdict :=
  if f.applicationFiled then
    (if f.claimStated && f.armGroundStated then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application filed: the norm is not engaged. -/
def factsSilent : Section920Facts :=
  { applicationFiled := false, claimStated := false, armGroundStated := false }

/-- Application filed, claim not designated with an amount or value. -/
def factsIncomplete : Section920Facts :=
  { applicationFiled := true, claimStated := false, armGroundStated := true }

/-- Application filed with both required designations. -/
def factsComplete : Section920Facts :=
  { applicationFiled := true, claimStated := true, armGroundStated := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section920Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a filed application missing one designation. -/
theorem negated_witness : section920Verdict factsIncomplete = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a filed application with both designations. -/
theorem holds_witness : section920Verdict factsComplete = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in the claim designation;
    that single change moves the verdict from Holds to Negated. -/
theorem boundary_witness :
    factsComplete.applicationFiled = factsIncomplete.applicationFiled ∧
    factsComplete.armGroundStated = factsIncomplete.armGroundStated ∧
    factsComplete.claimStated = true ∧ factsIncomplete.claimStated = false ∧
    section920Verdict factsComplete = StatutoryVerdict.holds ∧
    section920Verdict factsIncomplete = StatutoryVerdict.negated := by
  decide

/-- Holds forces every Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section920Facts)
    (h : section920Verdict f = StatutoryVerdict.holds) :
    f.applicationFiled = true ∧ f.claimStated = true ∧ f.armGroundStated = true := by
  cases f with
  | mk a c g =>
    cases a <;> cases c <;> cases g <;> revert h <;> decide

/-- Silent is reached only when no application is filed. -/
theorem silent_requires_no_filing (f : Section920Facts)
    (h : section920Verdict f = StatutoryVerdict.silent) :
    f.applicationFiled = false := by
  cases f with
  | mk a c g =>
    cases a <;> cases c <;> cases g <;> revert h <;> decide

end NormVM.Clusters.ZpoS920
