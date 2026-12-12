import NormVM.DeonticCore

-- SGG § 67 Abs. 1 (Wiedereinsetzung in den vorigen Stand): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS67

open NormVM.DeonticCore

/-- The three elements of SGG § 67 Abs. 1 as Boolean facts about one case. -/
structure Sgg67Facts where
  /-- Trigger: jemand war verhindert, eine gesetzliche Verfahrensfrist einzuhalten. -/
  fristVerhinderung : Bool
  /-- Die Verhinderung erfolgte ohne Verschulden. -/
  ohneVerschulden : Bool
  /-- Die Wiedereinsetzung wird auf Antrag begehrt. -/
  aufAntrag : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three elements hold;
    otherwise Negated. -/
def sgg67Verdict (f : Sgg67Facts) : StatutoryVerdict :=
  if f.fristVerhinderung then
    (if f.ohneVerschulden && f.aufAntrag
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No prevention identified: the rule is not engaged. -/
def factsSilent : Sgg67Facts :=
  { fristVerhinderung := false, ohneVerschulden := false, aufAntrag := false }

/-- Prevention identified, but without the fault qualifier and without an application. -/
def factsNegated : Sgg67Facts :=
  { fristVerhinderung := true, ohneVerschulden := false, aufAntrag := false }

/-- Prevention identified, without fault, on application: all elements met. -/
def factsHolds : Sgg67Facts :=
  { fristVerhinderung := true, ohneVerschulden := true, aufAntrag := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg67Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : sgg67Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements met. -/
theorem holds_witness : sgg67Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the fault element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg67Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg67Verdict { factsHolds with ohneVerschulden := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the application element. -/
theorem holds_requires_all_elements (f : Sgg67Facts)
    (h : sgg67Verdict f = StatutoryVerdict.holds) :
    f.fristVerhinderung = true ∧ f.ohneVerschulden = true ∧ f.aufAntrag = true := by
  cases f with
  | mk v o a =>
    cases v <;> cases o <;> cases a <;> revert h <;> decide

end NormVM.Clusters.SggS67
