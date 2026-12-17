import NormVM.DeonticCore

-- AAÜG § 6 Abs. 2 Satz 1: formal test for Zeiten der Zugehörigkeit zu einem Versorgungssystem.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AaGS6

open NormVM.DeonticCore

/-- The four conditions of AAÜG § 6 Abs. 2 Satz 1 as Boolean facts about one period. -/
structure Section6Facts where
  /-- E1: Zugehörigkeit zu einem Versorgungssystem nach Anlage 1 oder Anlage 2 Nr. 1 bis 3. -/
  membership : Bool
  /-- E2: Zeitraum bis zum 17. März 1990. -/
  beforeCutoff : Bool
  /-- E3: Beschäftigung oder Tätigkeit wurde ausgeübt. -/
  activity : Bool
  /-- E4: ausgeübt als eine der in Nr. 1 bis 9 genannten Funktionen. -/
  listedFunction : Bool
  deriving DecidableEq, Repr

/-- Number of the four conditions that hold (0 to 4). -/
def Section6Facts.satisfiedCount (f : Section6Facts) : Nat :=
  cond f.membership 1 0 + cond f.beforeCutoff 1 0 + cond f.activity 1 0 + cond f.listedFunction 1 0

/-- Three-valued verdict. Silent when no membership is present (trigger);
    Holds only when all four conditions hold; otherwise Negated. -/
def section6Verdict (f : Section6Facts) : StatutoryVerdict :=
  if f.membership then
    (if f.beforeCutoff && f.activity && f.listedFunction
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No membership in the named pension systems: Abs. 2 is not engaged. -/
def factsSilent : Section6Facts :=
  { membership := false, beforeCutoff := false, activity := false, listedFunction := false }

/-- Membership present, but the period lies after 17 March 1990 (3 of 4). -/
def factsLate : Section6Facts :=
  { membership := true, beforeCutoff := false, activity := true, listedFunction := true }

/-- All four conditions present (4 of 4). -/
def factsAll : Section6Facts :=
  { membership := true, beforeCutoff := true, activity := true, listedFunction := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: membership without the period condition. -/
theorem negated_witness : section6Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions present. -/
theorem holds_witness : section6Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions: the period
    condition alone flips Negated to Holds. -/
theorem boundary_witness :
    factsLate.satisfiedCount = 3 ∧ factsAll.satisfiedCount = 4 ∧
    section6Verdict factsLate = StatutoryVerdict.negated ∧
    section6Verdict factsAll = StatutoryVerdict.holds ∧
    factsAll.satisfiedCount = factsLate.satisfiedCount + 1 := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.holds) :
    f.membership = true ∧ f.beforeCutoff = true ∧
    f.activity = true ∧ f.listedFunction = true := by
  cases f with
  | mk m b a l =>
    cases m <;> cases b <;> cases a <;> cases l <;> revert h <;> decide

/-- Silent is reached only when the membership condition (trigger) is absent. -/
theorem silent_requires_no_membership (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.silent) :
    f.membership = false := by
  cases f with
  | mk m b a l =>
    cases m <;> cases b <;> cases a <;> cases l <;> revert h <;> decide

end NormVM.Clusters.AaGS6
