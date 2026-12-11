import NormVM.DeonticCore

-- AktG § 10 Abs. 1 Satz 2 (Aktien auf den Inhaber, Nr. 1 bis 3): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS10

open NormVM.DeonticCore

/-- Conditions of AktG § 10 Abs. 1 Satz 2 as Boolean facts about one share issue. -/
structure Section10Facts where
  /-- Trigger: die Aktien sollen auf den Inhaber lauten. -/
  bearerFormChosen : Bool
  /-- Satz 2 Nr. 1: die Gesellschaft ist börsennotiert. -/
  listedCompany : Bool
  /-- Satz 2 Nr. 2: der Anspruch auf Einzelverbriefung ist ausgeschlossen. -/
  certificateClaimExcluded : Bool
  /-- Satz 2 Nr. 2: die Sammelurkunde ist bei einer Stelle nach Buchst. a bis c hinterlegt. -/
  collectiveCertificateDeposited : Bool
  /-- Satz 2 Nr. 3: die Verbriefung ist ausgeschlossen. -/
  securitisationExcluded : Bool
  /-- Satz 2 Nr. 3: die Aktie wird in einem zentralen Wertpapierregister eingetragen. -/
  registeredInCentralRegister : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the bearer form is not chosen;
    Holds when one of the three alternatives of Satz 2 is met;
    otherwise Negated. -/
def section10Verdict (f : Section10Facts) : StatutoryVerdict :=
  if f.bearerFormChosen then
    (if f.listedCompany || (f.certificateClaimExcluded && f.collectiveCertificateDeposited)
        || (f.securitisationExcluded && f.registeredInCentralRegister)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Bearer form not chosen: § 10 Abs. 1 Satz 2 is not engaged. -/
def factsSilent : Section10Facts :=
  { bearerFormChosen := false, listedCompany := false, certificateClaimExcluded := false,
    collectiveCertificateDeposited := false, securitisationExcluded := false,
    registeredInCentralRegister := false }

/-- Bearer form chosen and the company is listed (Nr. 1 alone). -/
def factsHoldsListed : Section10Facts :=
  { bearerFormChosen := true, listedCompany := true, certificateClaimExcluded := false,
    collectiveCertificateDeposited := false, securitisationExcluded := false,
    registeredInCentralRegister := false }

/-- Bearer form chosen, not listed, individual certificates excluded and the global
    certificate deposited (Nr. 2 alone). -/
def factsHoldsDeposit : Section10Facts :=
  { bearerFormChosen := true, listedCompany := false, certificateClaimExcluded := true,
    collectiveCertificateDeposited := true, securitisationExcluded := false,
    registeredInCentralRegister := false }

/-- Bearer form chosen, not listed, securitisation excluded and registration in the
    central register (Nr. 3 alone). -/
def factsHoldsRegister : Section10Facts :=
  { bearerFormChosen := true, listedCompany := false, certificateClaimExcluded := false,
    collectiveCertificateDeposited := false, securitisationExcluded := true,
    registeredInCentralRegister := true }

/-- Same as factsHoldsDeposit, but the global certificate is not deposited. -/
def factsDepositMissing : Section10Facts :=
  { bearerFormChosen := true, listedCompany := false, certificateClaimExcluded := true,
    collectiveCertificateDeposited := false, securitisationExcluded := false,
    registeredInCentralRegister := false }

/-- Bearer form chosen with several alternatives partly met and partly failing. -/
def factsMultiFail : Section10Facts :=
  { bearerFormChosen := true, listedCompany := false, certificateClaimExcluded := true,
    collectiveCertificateDeposited := false, securitisationExcluded := true,
    registeredInCentralRegister := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section10Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section10Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section10Verdict factsHoldsListed = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing only the deposit of the global certificate turns Holds into Negated. -/
theorem boundary_witness :
    section10Verdict factsHoldsDeposit = StatutoryVerdict.holds ∧
    section10Verdict factsDepositMissing = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one complete alternative of Satz 2. -/
theorem holds_requires_alternative (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.holds) :
    f.bearerFormChosen = true ∧
    (f.listedCompany = true ∨
      (f.certificateClaimExcluded = true ∧ f.collectiveCertificateDeposited = true) ∨
      (f.securitisationExcluded = true ∧ f.registeredInCentralRegister = true)) := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the bearer form is not chosen. -/
theorem silent_requires_no_trigger (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.silent) :
    f.bearerFormChosen = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.AktgS10
