import NormVM.DeonticCore

-- VwGO § 67a Abs. 1 Satz 1 (gemeinsamer Bevollmächtigter bei mehr als zwanzig Beteiligten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS67a

open NormVM.DeonticCore

/-- Conditions of VwGO § 67a Abs. 1 Satz 1 as Boolean facts about one litigation. -/
structure Section67aFacts where
  /-- Trigger: an Rechtsstreit has more than twenty persons with the same interest. -/
  moreThanTwentyInSameInterest : Bool
  /-- Satz 1: the persons are not represented by a Prozessbevollmächtigter. -/
  notRepresentedByCounsel : Bool
  /-- Satz 1: otherwise the proper conduct of the Rechtsstreit would be impaired. -/
  properConductImpaired : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails;
    Holds only when every condition holds; otherwise Negated. -/
def section67aVerdict (f : Section67aFacts) : StatutoryVerdict :=
  if f.moreThanTwentyInSameInterest then
    (if f.notRepresentedByCounsel && f.properConductImpaired
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Twenty or fewer persons with the same interest: § 67a Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section67aFacts :=
  { moreThanTwentyInSameInterest := false, notRepresentedByCounsel := false,
    properConductImpaired := false }

/-- More than twenty persons, not represented by counsel, impairment given (all conditions met). -/
def factsHolds : Section67aFacts :=
  { moreThanTwentyInSameInterest := true, notRepresentedByCounsel := true,
    properConductImpaired := true }

/-- Same as factsHolds, but the impairment of the proper conduct is not given. -/
def factsNotImpaired : Section67aFacts :=
  { moreThanTwentyInSameInterest := true, notRepresentedByCounsel := true,
    properConductImpaired := false }

/-- More than twenty persons, both conditions failing. -/
def factsMultiFail : Section67aFacts :=
  { moreThanTwentyInSameInterest := true, notRepresentedByCounsel := false,
    properConductImpaired := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section67aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section67aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section67aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the impairment condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section67aVerdict factsHolds = StatutoryVerdict.holds ∧
    section67aVerdict factsNotImpaired = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section67aFacts)
    (h : section67aVerdict f = StatutoryVerdict.holds) :
    f.moreThanTwentyInSameInterest = true ∧ f.notRepresentedByCounsel = true ∧
    f.properConductImpaired = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger (f : Section67aFacts)
    (h : section67aVerdict f = StatutoryVerdict.silent) :
    f.moreThanTwentyInSameInterest = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS67a
