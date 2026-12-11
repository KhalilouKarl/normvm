import NormVM.DeonticCore

-- StBerG § 55 Abs. 3 Satz 1 Nr. 2 (Widerruf der Anerkennung wegen Vermögensverfall): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS55

open NormVM.DeonticCore

/-- Conditions of StBerG § 55 Abs. 3 Satz 1 Nr. 2 as Boolean facts about one recognition. -/
structure Section55Facts where
  /-- Trigger: die Anerkennung der Berufsausübungsgesellschaft besteht. -/
  recognitionInForce : Bool
  /-- Satz 1 Nummer 2: die Berufsausübungsgesellschaft ist in Vermögensverfall geraten. -/
  vermoegensverfall : Bool
  /-- Satz 1 Nummer 2, Ausnahme: die Interessen der Hilfesuchenden sind nicht gefährdet. -/
  clientsInterestsNotEndangered : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no recognition is in force;
    Holds only when Vermögensverfall is present and the exception is absent;
    otherwise Negated. -/
def section55Verdict (f : Section55Facts) : StatutoryVerdict :=
  if f.recognitionInForce then
    (if f.vermoegensverfall && !f.clientsInterestsNotEndangered
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No recognition in force: § 55 Abs. 3 Satz 1 Nr. 2 is not engaged. -/
def factsSilent : Section55Facts :=
  { recognitionInForce := false, vermoegensverfall := false, clientsInterestsNotEndangered := false }

/-- Recognition in force, Vermögensverfall present, interests endangered (no exception). -/
def factsHolds : Section55Facts :=
  { recognitionInForce := true, vermoegensverfall := true, clientsInterestsNotEndangered := false }

/-- Same as factsHolds, but the interests are not endangered (exception applies). -/
def factsExcluded : Section55Facts :=
  { recognitionInForce := true, vermoegensverfall := true, clientsInterestsNotEndangered := true }

/-- Recognition in force, no Vermögensverfall, exception present (several conditions failing). -/
def factsMultiFail : Section55Facts :=
  { recognitionInForce := true, vermoegensverfall := false, clientsInterestsNotEndangered := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section55Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section55Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section55Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section55Verdict factsHolds = StatutoryVerdict.holds ∧
    section55Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, Vermögensverfall, and the absence of the exception. -/
theorem holds_requires_all_elements (f : Section55Facts)
    (h : section55Verdict f = StatutoryVerdict.holds) :
    f.recognitionInForce = true ∧ f.vermoegensverfall = true ∧
    f.clientsInterestsNotEndangered = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no recognition is in force. -/
theorem silent_requires_recognition (f : Section55Facts)
    (h : section55Verdict f = StatutoryVerdict.silent) :
    f.recognitionInForce = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS55
