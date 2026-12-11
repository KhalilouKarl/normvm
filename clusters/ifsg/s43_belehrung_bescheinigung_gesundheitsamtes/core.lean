import NormVM.DeonticCore

-- IfSG § 43 Abs. 1 Satz 1 (Bescheinigung und Belehrung vor erstmaliger Tätigkeit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS43

open NormVM.DeonticCore

/-- Conditions of IfSG § 43 Abs. 1 Satz 1 as Boolean facts about one person. -/
structure Section43Facts where
  /-- Trigger: erstmalige gewerbsmäßige Ausübung oder Beschäftigung nach § 42 Abs. 1. -/
  firstEngagement : Bool
  /-- Eine nicht mehr als drei Monate alte Bescheinigung liegt vor. -/
  certificateCurrent : Bool
  /-- Nr. 1: über die Tätigkeitsverbote nach § 42 Abs. 1 belehrt. -/
  instructed : Bool
  /-- Nr. 2: nach der Belehrung in Textform erklärt, dass keine Tatsachen bekannt sind. -/
  textformDeclaration : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when there is no first engagement; Holds only when every
    condition holds; otherwise Negated. -/
def section43Verdict (f : Section43Facts) : StatutoryVerdict :=
  if f.firstEngagement then
    (if f.certificateCurrent && f.instructed && f.textformDeclaration
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No first engagement: § 43 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section43Facts :=
  { firstEngagement := false, certificateCurrent := false, instructed := false,
    textformDeclaration := false }

/-- First engagement with a current certificate, instruction and text-form declaration. -/
def factsHolds : Section43Facts :=
  { firstEngagement := true, certificateCurrent := true, instructed := true,
    textformDeclaration := true }

/-- Same as factsHolds, but the text-form declaration is absent. -/
def factsNoDeclaration : Section43Facts :=
  { firstEngagement := true, certificateCurrent := true, instructed := true,
    textformDeclaration := false }

/-- First engagement with several conditions failing. -/
def factsMultiFail : Section43Facts :=
  { firstEngagement := true, certificateCurrent := false, instructed := false,
    textformDeclaration := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section43Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section43Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section43Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the text-form declaration from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section43Verdict factsHolds = StatutoryVerdict.holds ∧
    section43Verdict factsNoDeclaration = StatutoryVerdict.negated := by
  decide

/-- Holds forces the first engagement and every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.holds) :
    f.firstEngagement = true ∧ f.certificateCurrent = true ∧
    f.instructed = true ∧ f.textformDeclaration = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when there is no first engagement. -/
theorem silent_requires_no_engagement (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.silent) :
    f.firstEngagement = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.IfsgS43
