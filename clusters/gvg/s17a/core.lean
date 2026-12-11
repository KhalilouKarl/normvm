import NormVM.DeonticCore

-- GVG § 17a Abs. 1 (binding effect of a path-of-law declaration): formal definition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GvgS17a

open NormVM.DeonticCore

/-- The three elements of GVG § 17a Abs. 1 as Boolean facts about one decision. -/
structure GvgS17aFacts where
  /-- E1: Ein Gericht hat den zu ihm beschrittenen Rechtsweg für zulässig erklärt. -/
  zulaessigErklaert : Bool
  /-- E2: Die Zulässigkeitserklärung ist rechtskräftig. -/
  rechtskraeftig : Bool
  /-- E3: Das Gericht, das die Bindung geltend macht, ist ein anderes Gericht. -/
  anderesGericht : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 17a Abs. 1 verdict. Silent when no admissibility declaration is present;
    Holds only when E1, E2 and E3 all hold; otherwise Negated. -/
def gvgS17aVerdict (f : GvgS17aFacts) : StatutoryVerdict :=
  if f.zulaessigErklaert then
    (if f.rechtskraeftig && f.anderesGericht then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No admissibility declaration at all: § 17a Abs. 1 is not engaged. -/
def factsSilent : GvgS17aFacts :=
  { zulaessigErklaert := false, rechtskraeftig := false, anderesGericht := false }

/-- Declaration present, but not final (E2 fails). -/
def factsNegated : GvgS17aFacts :=
  { zulaessigErklaert := true, rechtskraeftig := false, anderesGericht := true }

/-- Final declaration, relied on by a different court (E1, E2, E3 all hold). -/
def factsHolds : GvgS17aFacts :=
  { zulaessigErklaert := true, rechtskraeftig := true, anderesGericht := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : gvgS17aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a declaration that is not yet final. -/
theorem negated_witness : gvgS17aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a final declaration relied on by a different court. -/
theorem holds_witness : gvgS17aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only E2 (rechtskraeftig) turns Holds into Negated. -/
theorem boundary_witness :
    ({ factsHolds with rechtskraeftig := false } : GvgS17aFacts) = factsNegated ∧
    gvgS17aVerdict factsHolds = StatutoryVerdict.holds ∧
    gvgS17aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 17a Abs. 1 element. -/
theorem holds_requires_all_elements (f : GvgS17aFacts)
    (h : gvgS17aVerdict f = StatutoryVerdict.holds) :
    f.zulaessigErklaert = true ∧ f.rechtskraeftig = true ∧ f.anderesGericht = true := by
  cases f with
  | mk z r a =>
    cases z <;> cases r <;> cases a <;> revert h <;> decide

/-- Silent is reached only when no admissibility declaration is present. -/
theorem silent_requires_no_declaration (f : GvgS17aFacts)
    (h : gvgS17aVerdict f = StatutoryVerdict.silent) :
    f.zulaessigErklaert = false := by
  cases f with
  | mk z r a =>
    cases z <;> cases r <;> cases a <;> revert h <;> decide

end NormVM.Clusters.GvgS17a
