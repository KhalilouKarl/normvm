import NormVM.DeonticCore

-- TVG § 5 Abs. 1 Satz 1 (Allgemeinverbindlicherklärung): formal definition of the four conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TvgS5

open NormVM.DeonticCore

/-- The four modelled conditions of TVG § 5 Abs. 1 Satz 1 as Boolean facts about one request. -/
structure Section5Facts where
  /-- E1: auf gemeinsamen Antrag der Tarifvertragsparteien. -/
  jointApplication : Bool
  /-- E2: im Einvernehmen mit dem Tarifausschuss. -/
  committeeAgreement : Bool
  /-- E3: wenn die Allgemeinverbindlicherklärung im öffentlichen Interesse geboten erscheint. -/
  publicInterest : Bool
  /-- E4: der Gegenstand ist ein Tarifvertrag. -/
  collectiveAgreement : Bool
  deriving DecidableEq, Repr

/-- Number of the four modelled conditions that hold (0 to 4). -/
def Section5Facts.satisfiedCount (f : Section5Facts) : Nat :=
  cond f.jointApplication 1 0 + cond f.committeeAgreement 1 0
    + cond f.publicInterest 1 0 + cond f.collectiveAgreement 1 0

/-- Three-valued verdict. Silent when no joint application is made; Holds only when
    all four conditions hold; otherwise Negated. -/
def section5Verdict (f : Section5Facts) : StatutoryVerdict :=
  if f.jointApplication then
    (if f.committeeAgreement && f.publicInterest && f.collectiveAgreement
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No joint application: § 5 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section5Facts :=
  { jointApplication := false, committeeAgreement := true,
    publicInterest := true, collectiveAgreement := true }

/-- Joint application, but the committee has not agreed (3 of 4). -/
def factsNoCommittee : Section5Facts :=
  { jointApplication := true, committeeAgreement := false,
    publicInterest := true, collectiveAgreement := true }

/-- All four conditions hold (4 of 4). -/
def factsAll : Section5Facts :=
  { jointApplication := true, committeeAgreement := true,
    publicInterest := true, collectiveAgreement := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: joint application without committee agreement. -/
theorem negated_witness : section5Verdict factsNoCommittee = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section5Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions:
    adding the committee agreement flips Negated to Holds. -/
theorem boundary_witness :
    factsNoCommittee.satisfiedCount = 3 ∧ factsAll.satisfiedCount = 4 ∧
    section5Verdict factsNoCommittee = StatutoryVerdict.negated ∧
    section5Verdict factsAll = StatutoryVerdict.holds ∧
    factsAll.satisfiedCount = factsNoCommittee.satisfiedCount + 1 := by
  decide

/-- Holds forces every modelled condition. -/
theorem holds_requires_all_elements (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.holds) :
    f.jointApplication = true ∧ f.committeeAgreement = true ∧
    f.publicInterest = true ∧ f.collectiveAgreement = true := by
  cases f with
  | mk j c p a =>
    cases j <;> cases c <;> cases p <;> cases a <;> revert h <;> decide

/-- Silent is reached only when no joint application is made. -/
theorem silent_requires_no_joint_application (f : Section5Facts)
    (h : section5Verdict f = StatutoryVerdict.silent) :
    f.jointApplication = false := by
  cases f with
  | mk j c p a =>
    cases j <;> cases c <;> cases p <;> cases a <;> revert h <;> decide

end NormVM.Clusters.TvgS5
