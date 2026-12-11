import NormVM.DeonticCore

-- StBerG § 9a Abs. 2 Satz 1 (Erfolgshonorar: Einzelfall und Abhaltung von der Rechtsverfolgung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS9a

open NormVM.DeonticCore

/-- Conditions of StBerG § 9a Abs. 2 Satz 1 as Boolean facts about one fee agreement. -/
structure Section9aFacts where
  /-- Trigger: die Vereinbarung macht die Vergütung vom Ausgang oder Erfolg abhängig (Abs. 1). -/
  successFeeAgreement : Bool
  /-- Abs. 2 Satz 1: nur für den Einzelfall. -/
  singleCaseOnly : Bool
  /-- Abs. 2 Satz 1: der Auftraggeber würde ohne das Erfolgshonorar von der Rechtsverfolgung abgehalten. -/
  clientDeterredWithoutFee : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no success-fee agreement is concluded;
    Holds only when the agreement is limited to the individual case and the client
    would otherwise be deterred from pursuing the claim; otherwise Negated. -/
def section9aVerdict (f : Section9aFacts) : StatutoryVerdict :=
  if f.successFeeAgreement then
    (if f.singleCaseOnly && f.clientDeterredWithoutFee
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No success-fee agreement: Abs. 2 is not engaged. -/
def factsSilent : Section9aFacts :=
  { successFeeAgreement := false, singleCaseOnly := false, clientDeterredWithoutFee := false }

/-- Success-fee agreement for the individual case, client otherwise deterred. -/
def factsHolds : Section9aFacts :=
  { successFeeAgreement := true, singleCaseOnly := true, clientDeterredWithoutFee := true }

/-- Same as factsHolds, but the agreement is not limited to the individual case. -/
def factsNotSingle : Section9aFacts :=
  { successFeeAgreement := true, singleCaseOnly := false, clientDeterredWithoutFee := true }

/-- Success-fee agreement where both conditions of Satz 1 fail. -/
def factsMultiFail : Section9aFacts :=
  { successFeeAgreement := true, singleCaseOnly := false, clientDeterredWithoutFee := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section9aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section9aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section9aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only "nur für den Einzelfall" from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section9aVerdict factsHolds = StatutoryVerdict.holds ∧
    section9aVerdict factsNotSingle = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1 and the trigger. -/
theorem holds_requires_all_elements (f : Section9aFacts)
    (h : section9aVerdict f = StatutoryVerdict.holds) :
    f.successFeeAgreement = true ∧ f.singleCaseOnly = true ∧
    f.clientDeterredWithoutFee = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no success-fee agreement is concluded. -/
theorem silent_requires_no_agreement (f : Section9aFacts)
    (h : section9aVerdict f = StatutoryVerdict.silent) :
    f.successFeeAgreement = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS9a
