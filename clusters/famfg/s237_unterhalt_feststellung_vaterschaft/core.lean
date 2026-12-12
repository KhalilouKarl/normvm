import NormVM.DeonticCore

-- FamFG § 237 Abs. 1 Satz 1 (Zulässigkeit eines Unterhaltsantrags gegen einen Mann bei
-- nicht bestehender Vaterschaft): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS237

open NormVM.DeonticCore

/-- Conditions of FamFG § 237 Abs. 1 Satz 1 as Boolean facts about one application. -/
structure Section237Facts where
  /-- Trigger: die Vaterschaft des Mannes besteht nicht nach § 1592 Nr. 1, Nr. 2 oder § 1593 BGB. -/
  paternityNotEstablished : Bool
  /-- Das Kind ist minderjährig. -/
  childMinor : Bool
  /-- Ein Verfahren auf Feststellung der Vaterschaft nach § 1600d BGB ist anhängig. -/
  paternityProceedingPending : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when paternity exists under the cited provisions (Abs. 1 not
    engaged); Holds when the child is a minor and a paternity proceeding is pending; otherwise
    Negated. -/
def section237Verdict (f : Section237Facts) : StatutoryVerdict :=
  if f.paternityNotEstablished then
    (if f.childMinor && f.paternityProceedingPending
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Paternity exists: § 237 Abs. 1 is not engaged. -/
def factsSilent : Section237Facts :=
  { paternityNotEstablished := false, childMinor := false, paternityProceedingPending := false }

/-- Paternity does not exist, the child is a minor and a paternity proceeding is pending. -/
def factsHolds : Section237Facts :=
  { paternityNotEstablished := true, childMinor := true, paternityProceedingPending := true }

/-- Paternity does not exist, the child is not a minor and no paternity proceeding is pending. -/
def factsMultiFail : Section237Facts :=
  { paternityNotEstablished := true, childMinor := false, paternityProceedingPending := false }

/-- Same as factsHolds, but the child is not a minor. -/
def factsNotMinor : Section237Facts :=
  { paternityNotEstablished := true, childMinor := false, paternityProceedingPending := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section237Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section237Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section237Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the minority of the child from minor to not minor turns Holds into
    Negated. -/
theorem boundary_witness :
    section237Verdict factsHolds = StatutoryVerdict.holds ∧
    section237Verdict factsNotMinor = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section237Facts)
    (h : section237Verdict f = StatutoryVerdict.holds) :
    f.paternityNotEstablished = true ∧ f.childMinor = true ∧
    f.paternityProceedingPending = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when paternity exists under the cited provisions. -/
theorem silent_requires_no_paternity_gap (f : Section237Facts)
    (h : section237Verdict f = StatutoryVerdict.silent) :
    f.paternityNotEstablished = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS237
