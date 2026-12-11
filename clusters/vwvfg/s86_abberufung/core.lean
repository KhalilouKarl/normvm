import NormVM.DeonticCore

-- VwVfG § 86 (Abberufung ehrenamtlich Tätiger): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS86

open NormVM.DeonticCore

/-- Conditions of VwVfG § 86 as Boolean facts about one honorary person. -/
structure Section86Facts where
  /-- Trigger: die Person ist zu ehrenamtlicher Tätigkeit herangezogen worden. -/
  calledToHonoraryRole : Bool
  /-- Satz 2 Nr. 1: die Pflicht gröblich verletzt. -/
  seriousDutyBreach : Bool
  /-- Satz 2 Nr. 1: sich als unwürdig erwiesen. -/
  provedUnworthy : Bool
  /-- Satz 2 Nr. 2: die Tätigkeit nicht mehr ordnungsgemäß ausüben kann. -/
  unableToPerform : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person was not called to honorary work;
    Holds when at least one enumerated ground is present; otherwise Negated. -/
def section86Verdict (f : Section86Facts) : StatutoryVerdict :=
  if f.calledToHonoraryRole then
    (if f.seriousDutyBreach || f.provedUnworthy || f.unableToPerform
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not called to honorary work: § 86 is not engaged. -/
def factsSilent : Section86Facts :=
  { calledToHonoraryRole := false, seriousDutyBreach := false, provedUnworthy := false,
    unableToPerform := false }

/-- Called to honorary work and no enumerated ground present. -/
def factsNoGround : Section86Facts :=
  { calledToHonoraryRole := true, seriousDutyBreach := false, provedUnworthy := false,
    unableToPerform := false }

/-- Called to honorary work and a gross duty breach (Satz 2 Nr. 1, first alternative). -/
def factsDutyBreach : Section86Facts :=
  { calledToHonoraryRole := true, seriousDutyBreach := true, provedUnworthy := false,
    unableToPerform := false }

/-- Called to honorary work and all enumerated grounds present. -/
def factsAllGrounds : Section86Facts :=
  { calledToHonoraryRole := true, seriousDutyBreach := true, provedUnworthy := true,
    unableToPerform := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section86Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section86Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section86Verdict factsDutyBreach = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing the only present ground (serious duty breach) turns Holds into Negated. -/
theorem boundary_witness :
    section86Verdict factsDutyBreach = StatutoryVerdict.holds ∧
    section86Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one enumerated ground. -/
theorem holds_requires_trigger_and_ground (f : Section86Facts)
    (h : section86Verdict f = StatutoryVerdict.holds) :
    f.calledToHonoraryRole = true ∧
    (f.seriousDutyBreach = true ∨ f.provedUnworthy = true ∨ f.unableToPerform = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section86Facts)
    (h : section86Verdict f = StatutoryVerdict.silent) :
    f.calledToHonoraryRole = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS86
