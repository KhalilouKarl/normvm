import NormVM.DeonticCore

-- MarkenG § 8 Abs. 1 (Darstellbarkeit im Register): formal exclusion test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.MarkengS8

open NormVM.DeonticCore

/-- The three elements of MarkenG § 8 Abs. 1 as Boolean facts about one sign. -/
structure Section8Facts where
  /-- E1: Zeichen ist schutzfähig im Sinne des § 3. -/
  isProtectableSign : Bool
  /-- E2: die zuständigen Behörden können den Gegenstand des Schutzes nicht klar und eindeutig bestimmen. -/
  authoritiesCannotDetermine : Bool
  /-- E3: das Publikum kann den Gegenstand des Schutzes nicht klar und eindeutig bestimmen. -/
  publicCannotDetermine : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 8 Abs. 1 verdict. Silent when the sign is not protectable under § 3;
    Holds when the register representation fails for authorities or for the public;
    otherwise Negated. -/
def section8Verdict (f : Section8Facts) : StatutoryVerdict :=
  if f.isProtectableSign then
    (if f.authoritiesCannotDetermine || f.publicCannotDetermine
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a protectable sign: § 8 Abs. 1 is not engaged. -/
def factsSilent : Section8Facts :=
  { isProtectableSign := false, authoritiesCannotDetermine := true,
    publicCannotDetermine := false }

/-- Protectable sign that authorities cannot determine from the register. -/
def factsHolds : Section8Facts :=
  { isProtectableSign := true, authoritiesCannotDetermine := true,
    publicCannotDetermine := false }

/-- Protectable sign that both authorities and the public can determine. -/
def factsNegated : Section8Facts :=
  { isProtectableSign := true, authoritiesCannotDetermine := false,
    publicCannotDetermine := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section8Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section8Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section8Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only E2 from Holds to Negated changes the verdict. -/
theorem boundary_witness :
    section8Verdict factsHolds = StatutoryVerdict.holds ∧
    section8Verdict factsNegated = StatutoryVerdict.negated ∧
    factsHolds.authoritiesCannotDetermine = true ∧
    factsNegated.authoritiesCannotDetermine = false := by
  decide

/-- Holds requires E1 (protectable sign) and at least one of E2, E3. -/
theorem holds_requires_sign_and_failure (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.holds) :
    f.isProtectableSign = true ∧
    (f.authoritiesCannotDetermine = true ∨ f.publicCannotDetermine = true) := by
  cases f with
  | mk s a p =>
    cases s <;> cases a <;> cases p <;> revert h <;> decide

/-- Silent is reached only when E1 fails. -/
theorem silent_requires_not_protectable (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.silent) :
    f.isProtectableSign = false := by
  cases f with
  | mk s a p =>
    cases s <;> cases a <;> cases p <;> revert h <;> decide

end NormVM.Clusters.MarkengS8
