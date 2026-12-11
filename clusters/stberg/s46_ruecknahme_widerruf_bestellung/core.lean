import NormVM.DeonticCore

-- StBerG § 46 Abs. 1 (Rücknahme der Bestellung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS46

open NormVM.DeonticCore

/-- Conditions of StBerG § 46 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one appointment. -/
structure Section46Facts where
  /-- Trigger: Tatsachen werden nachträglich bekannt. -/
  laterKnownFacts : Bool
  /-- Bei Kenntnis dieser Tatsachen hätte die Bestellung versagt werden müssen. -/
  wouldHaveBarredAppointment : Bool
  /-- Satz 2: die Gründe, aus denen die Bestellung hätte versagt werden müssen, bestehen nicht mehr. -/
  barringGroundsNoLongerExist : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no facts become known afterwards;
    Holds when the facts became known, they would have barred the appointment,
    and the barring grounds still exist; otherwise Negated. -/
def section46Verdict (f : Section46Facts) : StatutoryVerdict :=
  if f.laterKnownFacts then
    (if f.wouldHaveBarredAppointment && !f.barringGroundsNoLongerExist
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No facts become known afterwards: § 46 Abs. 1 is not engaged. -/
def factsSilent : Section46Facts :=
  { laterKnownFacts := false, wouldHaveBarredAppointment := false, barringGroundsNoLongerExist := false }

/-- Later-known facts that would have barred the appointment, and the grounds still exist. -/
def factsHolds : Section46Facts :=
  { laterKnownFacts := true, wouldHaveBarredAppointment := true, barringGroundsNoLongerExist := false }

/-- Same as factsHolds, but the grounds no longer exist. -/
def factsGroundsGone : Section46Facts :=
  { laterKnownFacts := true, wouldHaveBarredAppointment := true, barringGroundsNoLongerExist := true }

/-- Later-known facts, but they would not have barred the appointment; grounds do not exist. -/
def factsMultiFail : Section46Facts :=
  { laterKnownFacts := true, wouldHaveBarredAppointment := false, barringGroundsNoLongerExist := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section46Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section46Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section46Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only barringGroundsNoLongerExist from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section46Verdict factsHolds = StatutoryVerdict.holds ∧
    section46Verdict factsGroundsGone = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition: later-known facts, the barring counterfactual,
    and the absence of the no-longer-existing grounds. -/
theorem holds_requires_all_elements (f : Section46Facts)
    (h : section46Verdict f = StatutoryVerdict.holds) :
    f.laterKnownFacts = true ∧ f.wouldHaveBarredAppointment = true ∧
    f.barringGroundsNoLongerExist = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no facts become known afterwards. -/
theorem silent_requires_no_later_facts (f : Section46Facts)
    (h : section46Verdict f = StatutoryVerdict.silent) :
    f.laterKnownFacts = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS46
