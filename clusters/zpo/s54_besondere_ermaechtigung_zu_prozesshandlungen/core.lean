import NormVM.DeonticCore

-- ZPO § 54 (Besondere Ermächtigung zu Prozesshandlungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS54

open NormVM.DeonticCore

/-- Conditions of ZPO § 54 as Boolean facts about one individual procedural act. -/
structure Section54Facts where
  /-- Trigger: die Prozesshandlung erfordert nach bürgerlichem Recht eine besondere Ermächtigung. -/
  specialAuthorizationRequired : Bool
  /-- Alternative 1: die Ermächtigung zur Prozessführung im Allgemeinen ist erteilt. -/
  generalAuthorizationGranted : Bool
  /-- Alternative 2: die Prozessführung ist auch ohne eine solche Ermächtigung im Allgemeinen statthaft. -/
  generallyPermittedWithoutAuthorization : Bool
  deriving DecidableEq, Repr

/-- Silent when no special authorization is required; Holds when one of the two
    alternatives of the norm is present; otherwise Negated. -/
def section54Verdict (f : Section54Facts) : StatutoryVerdict :=
  if f.specialAuthorizationRequired then
    (if f.generalAuthorizationGranted || f.generallyPermittedWithoutAuthorization
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No special authorization required: § 54 is not engaged. -/
def factsSilent : Section54Facts :=
  { specialAuthorizationRequired := false, generalAuthorizationGranted := false,
    generallyPermittedWithoutAuthorization := false }

/-- Special authorization required and granted in general. -/
def factsHolds : Section54Facts :=
  { specialAuthorizationRequired := true, generalAuthorizationGranted := true,
    generallyPermittedWithoutAuthorization := false }

/-- Special authorization required, no general grant, but general permission without it. -/
def factsHoldsPermitted : Section54Facts :=
  { specialAuthorizationRequired := true, generalAuthorizationGranted := false,
    generallyPermittedWithoutAuthorization := true }

/-- Special authorization required and neither alternative present. -/
def factsNegated : Section54Facts :=
  { specialAuthorizationRequired := true, generalAuthorizationGranted := false,
    generallyPermittedWithoutAuthorization := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section54Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section54Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section54Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the general authorization from granted to not granted turns
    Holds into Negated (the permission alternative is absent in both vectors). -/
theorem boundary_witness :
    section54Verdict factsHolds = StatutoryVerdict.holds ∧
    section54Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Section54Facts)
    (h : section54Verdict f = StatutoryVerdict.holds) :
    f.specialAuthorizationRequired = true ∧
    (f.generalAuthorizationGranted = true ∨ f.generallyPermittedWithoutAuthorization = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no special authorization is required. -/
theorem silent_requires_no_trigger (f : Section54Facts)
    (h : section54Verdict f = StatutoryVerdict.silent) :
    f.specialAuthorizationRequired = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS54
