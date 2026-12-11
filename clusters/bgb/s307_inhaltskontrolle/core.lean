import NormVM.DeonticCore

-- BGB § 307 Abs. 1 (Inhaltskontrolle): formal test for standard-terms provisions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS307

open NormVM.DeonticCore

/-- Elements of BGB § 307 Abs. 1 as Boolean facts about one provision. -/
structure Section307Facts where
  /-- E1: Bestimmung in Allgemeinen Geschäftsbedingungen. -/
  agbClause : Bool
  /-- E2: entgegen den Geboten von Treu und Glauben unangemessen benachteiligt (Satz 1). -/
  unangemessen : Bool
  /-- E3: nicht klar und verständlich (Satz 2). -/
  unklar : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 307 Abs. 1 verdict. Silent when the provision is not a standard-terms
    provision; Holds when E1 holds and E2 or E3 holds; otherwise Negated. -/
def section307Verdict (f : Section307Facts) : StatutoryVerdict :=
  if f.agbClause then
    (if f.unangemessen || f.unklar then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a standard-terms provision: § 307 Abs. 1 is not engaged. -/
def factsSilent : Section307Facts :=
  { agbClause := false, unangemessen := false, unklar := false }

/-- Standard-terms provision that is fair and clear: no disadvantage. -/
def factsNegated : Section307Facts :=
  { agbClause := true, unangemessen := false, unklar := false }

/-- Standard-terms provision with an unreasonable disadvantage (Satz 1). -/
def factsHolds : Section307Facts :=
  { agbClause := true, unangemessen := true, unklar := false }

/-- Standard-terms provision that is not clear and comprehensible (Satz 2). -/
def factsHoldsUnklar : Section307Facts :=
  { agbClause := true, unangemessen := false, unklar := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section307Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section307Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section307Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E3 (clarity). Setting E3 flips
    Negated to Holds. -/
theorem boundary_witness :
    section307Verdict factsNegated = StatutoryVerdict.negated ∧
    section307Verdict factsHoldsUnklar = StatutoryVerdict.holds ∧
    factsNegated.unklar = false ∧ factsHoldsUnklar.unklar = true := by
  decide

/-- Holds forces E1 and at least one of E2, E3. -/
theorem holds_requires_clause_and_disadvantage (f : Section307Facts)
    (h : section307Verdict f = StatutoryVerdict.holds) :
    f.agbClause = true ∧ (f.unangemessen || f.unklar) = true := by
  cases f with
  | mk a u k =>
    cases a <;> cases u <;> cases k <;> revert h <;> decide

/-- Silent is reached only when E1 is absent. -/
theorem silent_requires_no_clause (f : Section307Facts)
    (h : section307Verdict f = StatutoryVerdict.silent) :
    f.agbClause = false := by
  cases f with
  | mk a u k =>
    cases a <;> cases u <;> cases k <;> revert h <;> decide

end NormVM.Clusters.BgbS307
