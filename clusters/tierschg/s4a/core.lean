import NormVM.DeonticCore

-- TierSchG § 4a Abs. 2 (Ausnahmen vom Betäubungsgebot): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS4a

open NormVM.DeonticCore

/-- Conditions of TierSchG § 4a Abs. 2 as Boolean facts about one slaughter. -/
structure Section4aFacts where
  /-- Trigger: Schlachtung ohne vorherige Betäubung, abweichend von Abs. 1. -/
  slaughterWithoutStunning : Bool
  /-- Nr. 1: Notschlachtung, Betäubung nach den gegebenen Umständen nicht möglich. -/
  emergencyStunningImpossible : Bool
  /-- Nr. 2: zuständige Behörde hat eine Ausnahmegenehmigung erteilt. -/
  authorityPermitGranted : Bool
  /-- Nr. 3: Ausnahme durch Rechtsverordnung nach § 4b Nr. 3 bestimmt. -/
  regulationException : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no slaughter without stunning is at issue;
    Holds when the trigger holds and at least one of Nr. 1 to 3 holds;
    otherwise Negated. -/
def section4aVerdict (f : Section4aFacts) : StatutoryVerdict :=
  if f.slaughterWithoutStunning then
    (if f.emergencyStunningImpossible || f.authorityPermitGranted || f.regulationException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No slaughter without stunning: Abs. 2 is not engaged. -/
def factsSilent : Section4aFacts :=
  { slaughterWithoutStunning := false, emergencyStunningImpossible := false,
    authorityPermitGranted := false, regulationException := false }

/-- Slaughter without stunning in an emergency where stunning is not possible (Nr. 1 only). -/
def factsHolds : Section4aFacts :=
  { slaughterWithoutStunning := true, emergencyStunningImpossible := true,
    authorityPermitGranted := false, regulationException := false }

/-- Same as factsHolds with Nr. 1 absent: no alternative holds. -/
def factsNoAlternative : Section4aFacts :=
  { slaughterWithoutStunning := true, emergencyStunningImpossible := false,
    authorityPermitGranted := false, regulationException := false }

/-- Slaughter without stunning with a permit granted under Nr. 2 (alternative only). -/
def factsPermit : Section4aFacts :=
  { slaughterWithoutStunning := true, emergencyStunningImpossible := false,
    authorityPermitGranted := true, regulationException := false }

/-- Trigger absent, but all alternatives present. -/
def factsTriggerAbsent : Section4aFacts :=
  { slaughterWithoutStunning := false, emergencyStunningImpossible := true,
    authorityPermitGranted := true, regulationException := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4aVerdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section4aVerdict factsHolds = StatutoryVerdict.holds ∧
    section4aVerdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of Nr. 1 to 3. -/
theorem holds_requires_trigger_and_alternative (f : Section4aFacts)
    (h : section4aVerdict f = StatutoryVerdict.holds) :
    f.slaughterWithoutStunning = true ∧
    (f.emergencyStunningImpossible || f.authorityPermitGranted || f.regulationException) = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no slaughter without stunning is at issue. -/
theorem silent_requires_no_trigger (f : Section4aFacts)
    (h : section4aVerdict f = StatutoryVerdict.silent) :
    f.slaughterWithoutStunning = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.TierschgS4a
