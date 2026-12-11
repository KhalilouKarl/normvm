import NormVM.DeonticCore

-- FamFG § 22 Abs. 1 (Antragsrücknahme bis zur Rechtskraft; Zustimmung nach Erlass der Endentscheidung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS22

open NormVM.DeonticCore

/-- Conditions of FamFG § 22 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one withdrawal. -/
structure Section22Facts where
  /-- Trigger: ein Antrag wird zurückgenommen. -/
  applicationWithdrawn : Bool
  /-- Satz 1: die Rücknahme erfolgt bis zur Rechtskraft der Endentscheidung. -/
  withdrawnBeforeRechtskraft : Bool
  /-- Satz 2: nach Erlass der Endentscheidung. -/
  decisionIssued : Bool
  /-- Satz 2: die übrigen Beteiligten stimmen der Rücknahme zu. -/
  otherPartiesConsented : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application is withdrawn; Holds when the withdrawal
    occurs before Rechtskraft and, if a decision has already been issued, the other parties
    consent; otherwise Negated. -/
def section22Verdict (f : Section22Facts) : StatutoryVerdict :=
  if f.applicationWithdrawn then
    (if f.withdrawnBeforeRechtskraft && (!f.decisionIssued || f.otherPartiesConsented)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No withdrawal: § 22 Abs. 1 is not engaged. -/
def factsSilent : Section22Facts :=
  { applicationWithdrawn := false, withdrawnBeforeRechtskraft := false,
    decisionIssued := false, otherPartiesConsented := false }

/-- Withdrawal before Rechtskraft, decision already issued, other parties consent (all conditions met). -/
def factsHolds : Section22Facts :=
  { applicationWithdrawn := true, withdrawnBeforeRechtskraft := true,
    decisionIssued := true, otherPartiesConsented := true }

/-- Same as factsHolds, but the other parties have not consented after the decision was issued. -/
def factsNoConsent : Section22Facts :=
  { applicationWithdrawn := true, withdrawnBeforeRechtskraft := true,
    decisionIssued := true, otherPartiesConsented := false }

/-- Withdrawal, not before Rechtskraft, no decision issued, no consent needed for Satz 2 (several failures). -/
def factsMultiFail : Section22Facts :=
  { applicationWithdrawn := true, withdrawnBeforeRechtskraft := false,
    decisionIssued := true, otherPartiesConsented := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section22Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section22Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section22Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the consent from present to absent (after Erlass) turns Holds into Negated. -/
theorem boundary_witness :
    section22Verdict factsHolds = StatutoryVerdict.holds ∧
    section22Verdict factsNoConsent = StatutoryVerdict.negated := by
  decide

/-- Holds forces the withdrawal, its timing before Rechtskraft, and, if a decision was issued, the consent. -/
theorem holds_requires_all_elements (f : Section22Facts)
    (h : section22Verdict f = StatutoryVerdict.holds) :
    f.applicationWithdrawn = true ∧ f.withdrawnBeforeRechtskraft = true ∧
    (f.decisionIssued = false ∨ f.otherPartiesConsented = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no application is withdrawn. -/
theorem silent_requires_no_withdrawal (f : Section22Facts)
    (h : section22Verdict f = StatutoryVerdict.silent) :
    f.applicationWithdrawn = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS22
