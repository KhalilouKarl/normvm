import NormVM.DeonticCore

-- VwVfG § 58 Abs. 2 (Vertrag anstelle eines Verwaltungsaktes, Mitwirkung einer anderen Behörde):
-- formal conditions only.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS58

open NormVM.DeonticCore

/-- Conditions of VwVfG § 58 Abs. 2 as Boolean facts about one contract. -/
structure Section58Facts where
  /-- Trigger: anstatt eines Verwaltungsaktes wird ein Vertrag geschlossen. -/
  contractInsteadOfAct : Bool
  /-- Für den Erlass des Verwaltungsaktes ist nach einer Rechtsvorschrift die Genehmigung,
      die Zustimmung oder das Einvernehmen einer anderen Behörde erforderlich. -/
  approvalRequired : Bool
  /-- Die andere Behörde hat in der vorgeschriebenen Form mitgewirkt. -/
  authorityParticipated : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no contract replaces an administrative act;
    Holds only when the approval requirement holds and the other authority has
    participated in the prescribed form; otherwise Negated. -/
def section58Verdict (f : Section58Facts) : StatutoryVerdict :=
  if f.contractInsteadOfAct then
    (if f.approvalRequired && f.authorityParticipated
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No contract instead of an administrative act: § 58 Abs. 2 is not engaged. -/
def factsSilent : Section58Facts :=
  { contractInsteadOfAct := false, approvalRequired := false, authorityParticipated := false }

/-- Contract instead of an act, approval required, other authority participated. -/
def factsHolds : Section58Facts :=
  { contractInsteadOfAct := true, approvalRequired := true, authorityParticipated := true }

/-- Contract instead of an act, approval required, but the other authority did not participate. -/
def factsNotParticipated : Section58Facts :=
  { contractInsteadOfAct := true, approvalRequired := true, authorityParticipated := false }

/-- Contract instead of an act, no approval requirement, no participation. -/
def factsNoApproval : Section58Facts :=
  { contractInsteadOfAct := true, approvalRequired := false, authorityParticipated := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section58Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section58Verdict factsNoApproval = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section58Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the participation of the other authority from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section58Verdict factsHolds = StatutoryVerdict.holds ∧
    section58Verdict factsNotParticipated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the approval requirement and the participation of the other authority. -/
theorem holds_requires_all_elements (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.holds) :
    f.contractInsteadOfAct = true ∧ f.approvalRequired = true ∧
    f.authorityParticipated = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no contract replaces an administrative act. -/
theorem silent_requires_no_contract (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.silent) :
    f.contractInsteadOfAct = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS58
