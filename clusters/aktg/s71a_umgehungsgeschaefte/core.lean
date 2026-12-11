import NormVM.DeonticCore

-- AktG § 71a Abs. 1 (Rechtsgeschäfte über Darlehen oder Sicherheit zum Erwerb eigener Aktien): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS71a

open NormVM.DeonticCore

/-- Conditions of AktG § 71a Abs. 1 Satz 1 to Satz 3 as Boolean facts about one transaction. -/
structure Section71aFacts where
  /-- Trigger: das Rechtsgeschäft hat die Gewährung eines Vorschusses, Darlehens oder einer Sicherheit durch die Gesellschaft an einen anderen zum Gegenstand. -/
  loanOrSecurityByCompany : Bool
  /-- Satz 1: die Leistung erfolgt zum Zweck des Erwerbs von Aktien dieser Gesellschaft. -/
  purposeAcquireCompanyShares : Bool
  /-- Satz 3: Bestehen eines Beherrschungs- oder Gewinnabführungsvertrags (§ 291). -/
  controlOrProfitTransferAgreement : Bool
  /-- Satz 2: laufende Geschäfte von Kreditinstituten, Finanzdienstleistungsinstituten oder Wertpapierinstituten, oder Erwerb durch Arbeitnehmer der Gesellschaft oder eines verbundenen Unternehmens. -/
  exceptionPrivilegedBusinessOrEmployee : Bool
  /-- Satz 2 Halbsatz 2: Rücklage in Höhe der Aufwendungen nicht bildbar ohne Minderung des Grundkapitals oder einer nicht ausschüttbaren Rücklage. -/
  reserveNotFormableWithoutCapitalReduction : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no loan, advance or security is granted for share acquisition;
    Holds when the purpose is present, no control or profit transfer agreement exists, and either the
    Satz 2 exception is absent or the reserve condition of Satz 2 Halbsatz 2 holds; otherwise Negated. -/
def section71aVerdict (f : Section71aFacts) : StatutoryVerdict :=
  if f.loanOrSecurityByCompany then
    (if f.purposeAcquireCompanyShares && !f.controlOrProfitTransferAgreement
        && (!f.exceptionPrivilegedBusinessOrEmployee || f.reserveNotFormableWithoutCapitalReduction)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No loan, advance or security granted for share acquisition: § 71a Abs. 1 is not engaged. -/
def factsSilent : Section71aFacts :=
  { loanOrSecurityByCompany := false, purposeAcquireCompanyShares := false,
    controlOrProfitTransferAgreement := false, exceptionPrivilegedBusinessOrEmployee := false,
    reserveNotFormableWithoutCapitalReduction := false }

/-- Loan for share acquisition, no control agreement, no Satz 2 exception. -/
def factsHolds : Section71aFacts :=
  { loanOrSecurityByCompany := true, purposeAcquireCompanyShares := true,
    controlOrProfitTransferAgreement := false, exceptionPrivilegedBusinessOrEmployee := false,
    reserveNotFormableWithoutCapitalReduction := false }

/-- Satz 2 exception applies, but the reserve condition of Halbsatz 2 holds: still Holds. -/
def factsHoldsExceptionReserve : Section71aFacts :=
  { loanOrSecurityByCompany := true, purposeAcquireCompanyShares := true,
    controlOrProfitTransferAgreement := false, exceptionPrivilegedBusinessOrEmployee := true,
    reserveNotFormableWithoutCapitalReduction := true }

/-- Same as factsHoldsExceptionReserve, but the reserve condition does not hold. -/
def factsExceptionNoReserve : Section71aFacts :=
  { loanOrSecurityByCompany := true, purposeAcquireCompanyShares := true,
    controlOrProfitTransferAgreement := false, exceptionPrivilegedBusinessOrEmployee := true,
    reserveNotFormableWithoutCapitalReduction := false }

/-- Several conditions failing: no purpose, a control agreement, reserve test met. -/
def factsMultiFail : Section71aFacts :=
  { loanOrSecurityByCompany := true, purposeAcquireCompanyShares := false,
    controlOrProfitTransferAgreement := true, exceptionPrivilegedBusinessOrEmployee := true,
    reserveNotFormableWithoutCapitalReduction := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section71aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section71aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section71aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 Halbsatz 2 reserve condition from present to absent,
    with the Satz 2 exception present, turns Holds into Negated. -/
theorem boundary_witness :
    section71aVerdict factsHoldsExceptionReserve = StatutoryVerdict.holds ∧
    section71aVerdict factsExceptionNoReserve = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the purpose, the absence of a control or profit transfer agreement,
    and either the absence of the Satz 2 exception or the reserve condition. -/
theorem holds_requires_all_elements (f : Section71aFacts)
    (h : section71aVerdict f = StatutoryVerdict.holds) :
    f.loanOrSecurityByCompany = true ∧ f.purposeAcquireCompanyShares = true ∧
    f.controlOrProfitTransferAgreement = false ∧
    (f.exceptionPrivilegedBusinessOrEmployee = false ∨
      f.reserveNotFormableWithoutCapitalReduction = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no loan, advance or security is granted for share acquisition. -/
theorem silent_requires_no_loan (f : Section71aFacts)
    (h : section71aVerdict f = StatutoryVerdict.silent) :
    f.loanOrSecurityByCompany = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.AktgS71a
