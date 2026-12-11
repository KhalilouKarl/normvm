import NormVM.DeonticCore

-- TVG § 4a Abs. 2 Satz 2 Halbsatz 2 (Rechtsnormen eines nicht mehrheitlichen Tarifvertrags):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TvgS4a

open NormVM.DeonticCore

/-- Conditions of TVG § 4a Abs. 2 Satz 2 Halbsatz 2 as Boolean facts about one Betrieb. -/
structure Section4aFacts where
  /-- Trigger: kollidierende Tarifverträge verschiedener Gewerkschaften im Betrieb. -/
  collisionOfAgreements : Bool
  /-- Interessen von Arbeitnehmergruppen, die auch vom nicht anzuwendenden Tarifvertrag erfasst werden, sind betroffen. -/
  groupCoveredByOtherTv : Bool
  /-- Diese Interessen wurden beim Zustandekommen des Mehrheitstarifvertrags nicht ernsthaft und wirksam berücksichtigt. -/
  interestsNotConsidered : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no collision exists; Holds only when the group is covered
    by the other agreement and its interests were not seriously and effectively considered;
    otherwise Negated. -/
def section4aVerdict (f : Section4aFacts) : StatutoryVerdict :=
  if f.collisionOfAgreements then
    (if f.groupCoveredByOtherTv && f.interestsNotConsidered
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No collision of agreements: § 4a Abs. 2 Satz 2 is not engaged. -/
def factsSilent : Section4aFacts :=
  { collisionOfAgreements := false, groupCoveredByOtherTv := false,
    interestsNotConsidered := false }

/-- Collision, group covered by the other agreement, interests not seriously and effectively
    considered (all conditions met). -/
def factsHolds : Section4aFacts :=
  { collisionOfAgreements := true, groupCoveredByOtherTv := true,
    interestsNotConsidered := true }

/-- Collision, but the interests were considered: the second condition fails. -/
def factsNotConsidered : Section4aFacts :=
  { collisionOfAgreements := true, groupCoveredByOtherTv := true,
    interestsNotConsidered := false }

/-- Collision with several conditions failing. -/
def factsMultiFail : Section4aFacts :=
  { collisionOfAgreements := true, groupCoveredByOtherTv := false,
    interestsNotConsidered := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only interestsNotConsidered from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section4aVerdict factsHolds = StatutoryVerdict.holds ∧
    section4aVerdict factsNotConsidered = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Halbsatz 2. -/
theorem holds_requires_all_elements (f : Section4aFacts)
    (h : section4aVerdict f = StatutoryVerdict.holds) :
    f.collisionOfAgreements = true ∧ f.groupCoveredByOtherTv = true ∧
    f.interestsNotConsidered = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no collision of agreements exists. -/
theorem silent_requires_no_collision (f : Section4aFacts)
    (h : section4aVerdict f = StatutoryVerdict.silent) :
    f.collisionOfAgreements = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TvgS4a
