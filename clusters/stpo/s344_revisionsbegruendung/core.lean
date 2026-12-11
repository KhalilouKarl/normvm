import NormVM.DeonticCore

-- StPO § 344 Abs. 1 (Revisionsbegründung): declaration of the extent of the challenge and reasoning of the motions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS344

open NormVM.DeonticCore

/-- The four modelled conditions of StPO § 344 Abs. 1 as Boolean facts about one appeal. -/
structure Section344Facts where
  /-- Trigger: das Urteil wird angefochten. -/
  judgmentContested : Bool
  /-- Erklärung, inwieweit das Urteil angefochten wird. -/
  extentDeclared : Bool
  /-- Aufhebung des Urteils wird beantragt (Revisionsantrag). -/
  annulmentRequested : Bool
  /-- Die Anträge sind begründet. -/
  motionsReasoned : Bool
  deriving DecidableEq, Repr

/-- Number of the four modelled conditions that hold (0 to 4). -/
def Section344Facts.satisfiedCount (f : Section344Facts) : Nat :=
  cond f.judgmentContested 1 0 + cond f.extentDeclared 1 0
    + cond f.annulmentRequested 1 0 + cond f.motionsReasoned 1 0

/-- Three-valued verdict. Silent when the judgment is not contested;
    Holds only when all four conditions hold; otherwise Negated. -/
def section344Verdict (f : Section344Facts) : StatutoryVerdict :=
  if f.judgmentContested then
    (if f.extentDeclared && f.annulmentRequested && f.motionsReasoned
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No contested judgment: § 344 Abs. 1 is not engaged. -/
def factsSilent : Section344Facts :=
  { judgmentContested := false, extentDeclared := false, annulmentRequested := false,
    motionsReasoned := false }

/-- Contested judgment, but the motions are not reasoned (3 of 4). -/
def factsUnreasoned : Section344Facts :=
  { judgmentContested := true, extentDeclared := true, annulmentRequested := true,
    motionsReasoned := false }

/-- Contested judgment with declaration, annulment request and reasoning (4 of 4). -/
def factsComplete : Section344Facts :=
  { judgmentContested := true, extentDeclared := true, annulmentRequested := true,
    motionsReasoned := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section344Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: unreasoned motions. -/
theorem negated_witness : section344Verdict factsUnreasoned = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section344Verdict factsComplete = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions:
    reasoning the motions flips Negated to Holds. -/
theorem boundary_witness :
    factsUnreasoned.satisfiedCount = 3 ∧ factsComplete.satisfiedCount = 4 ∧
    section344Verdict factsUnreasoned = StatutoryVerdict.negated ∧
    section344Verdict factsComplete = StatutoryVerdict.holds ∧
    factsComplete.satisfiedCount = factsUnreasoned.satisfiedCount + 1 := by
  decide

/-- Holds forces every modelled condition, including the trigger. -/
theorem holds_requires_all_elements (f : Section344Facts)
    (h : section344Verdict f = StatutoryVerdict.holds) :
    f.judgmentContested = true ∧ f.extentDeclared = true ∧
    f.annulmentRequested = true ∧ f.motionsReasoned = true := by
  cases f with
  | mk j e a m =>
    cases j <;> cases e <;> cases a <;> cases m <;> revert h <;> decide

/-- Silent is reached only when the judgment is not contested. -/
theorem silent_requires_not_contested (f : Section344Facts)
    (h : section344Verdict f = StatutoryVerdict.silent) :
    f.judgmentContested = false := by
  cases f with
  | mk j e a m =>
    cases j <;> cases e <;> cases a <;> cases m <;> revert h <;> decide

end NormVM.Clusters.StpoS344
