import NormVM.DeonticCore

-- StVG § 3 Abs. 3 Satz 1 und 2: Schutz laufender Strafverfahren im Entziehungsverfahren.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StvgS3

open NormVM.DeonticCore

/-- The three elements of StVG § 3 Abs. 3 as Boolean facts about one holder. -/
structure Stvg3Facts where
  /-- E1: Gegen den Inhaber ist ein Strafverfahren anhängig. -/
  criminalProceedingPending : Bool
  /-- E2: Im Strafverfahren kommt die Entziehung nach § 69 StGB in Betracht. -/
  s69WithdrawalInConsideration : Bool
  /-- E3: Fahrerlaubnis von Dienststelle der Bundeswehr, Bundespolizei oder Polizei für Dienstfahrzeuge. -/
  serviceLicenceException : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no criminal proceeding is pending;
    Holds when E2 holds and the E3 exception does not apply; otherwise Negated. -/
def stvg3Verdict (f : Stvg3Facts) : StatutoryVerdict :=
  if f.criminalProceedingPending then
    (if f.s69WithdrawalInConsideration && !f.serviceLicenceException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Pending proceeding with § 69 StGB in view and no service-licence exception (Holds). -/
def factsHolds : Stvg3Facts :=
  { criminalProceedingPending := true, s69WithdrawalInConsideration := true,
    serviceLicenceException := false }

/-- Same as factsHolds, but § 69 StGB is not in view (differs in one element). -/
def factsNoS69 : Stvg3Facts :=
  { criminalProceedingPending := true, s69WithdrawalInConsideration := false,
    serviceLicenceException := false }

/-- Service-licence exception applies (Negated). -/
def factsServiceException : Stvg3Facts :=
  { criminalProceedingPending := true, s69WithdrawalInConsideration := true,
    serviceLicenceException := true }

/-- No criminal proceeding pending: the norm is not engaged (Silent). -/
def factsSilent : Stvg3Facts :=
  { criminalProceedingPending := false, s69WithdrawalInConsideration := false,
    serviceLicenceException := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : stvg3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the service-licence exception applies. -/
theorem negated_witness : stvg3Verdict factsServiceException = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : stvg3Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping E2 alone turns Holds into Negated. -/
theorem boundary_witness :
    stvg3Verdict factsHolds = StatutoryVerdict.holds ∧
    stvg3Verdict factsNoS69 = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1 and E2, and the absence of the E3 exception. -/
theorem holds_requires_all_elements (f : Stvg3Facts)
    (h : stvg3Verdict f = StatutoryVerdict.holds) :
    f.criminalProceedingPending = true ∧ f.s69WithdrawalInConsideration = true ∧
    f.serviceLicenceException = false := by
  cases f with
  | mk p s e =>
    cases p <;> cases s <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no criminal proceeding is pending. -/
theorem silent_requires_no_proceeding (f : Stvg3Facts)
    (h : stvg3Verdict f = StatutoryVerdict.silent) :
    f.criminalProceedingPending = false := by
  cases f with
  | mk p s e =>
    cases p <;> cases s <;> cases e <;> revert h <;> decide

end NormVM.Clusters.StvgS3
