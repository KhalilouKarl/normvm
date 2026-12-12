import NormVM.DeonticCore

-- FamFG § 185 Abs. 1 (Wiederaufnahme wegen eines neuen Abstammungsgutachtens): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS185

open NormVM.DeonticCore

/-- Conditions of FamFG § 185 Abs. 1 Satz 1 as Boolean facts about one restitution application. -/
structure Section185Facts where
  /-- Trigger: ein Beteiligter legt ein neues Gutachten über die Abstammung vor. -/
  newPaternityOpinion : Bool
  /-- Gegenstand: rechtskräftiger Beschluss, in dem über die Abstammung entschieden ist. -/
  finalPaternityDecision : Bool
  /-- Wirkung: das Gutachten allein oder in Verbindung mit den früheren Beweisen hätte
      eine andere Entscheidung herbeigeführt. -/
  differentOutcome : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no new paternity opinion is submitted;
    Holds only when every condition holds; otherwise Negated. -/
def section185Verdict (f : Section185Facts) : StatutoryVerdict :=
  if f.newPaternityOpinion then
    (if f.finalPaternityDecision && f.differentOutcome
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No new paternity opinion: § 185 Abs. 1 is not engaged. -/
def factsSilent : Section185Facts :=
  { newPaternityOpinion := false, finalPaternityDecision := false, differentOutcome := false }

/-- New opinion against a final paternity decision that it would have changed. -/
def factsHolds : Section185Facts :=
  { newPaternityOpinion := true, finalPaternityDecision := true, differentOutcome := true }

/-- Same as factsHolds, but the opinion would not have led to a different decision. -/
def factsNoDifference : Section185Facts :=
  { newPaternityOpinion := true, finalPaternityDecision := true, differentOutcome := false }

/-- New opinion, but the decision is not a final paternity decision and nothing would change. -/
def factsMultiFail : Section185Facts :=
  { newPaternityOpinion := true, finalPaternityDecision := false, differentOutcome := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section185Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section185Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section185Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the different-outcome condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section185Verdict factsHolds = StatutoryVerdict.holds ∧
    section185Verdict factsNoDifference = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section185Facts)
    (h : section185Verdict f = StatutoryVerdict.holds) :
    f.newPaternityOpinion = true ∧ f.finalPaternityDecision = true ∧
    f.differentOutcome = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no new paternity opinion is submitted. -/
theorem silent_requires_no_opinion (f : Section185Facts)
    (h : section185Verdict f = StatutoryVerdict.silent) :
    f.newPaternityOpinion = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS185
