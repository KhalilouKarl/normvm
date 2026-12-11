import NormVM.DeonticCore

-- SG § 56 Abs. 4 Satz 1: Erstattung der Kosten des Studiums oder der Fachausbildung.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SgS56

open NormVM.DeonticCore

/-- The three conditions of § 56 Abs. 4 Satz 1 as Boolean facts about one former soldier. -/
structure Facts where
  /-- Militärische Ausbildung war mit einem Studium oder einer Fachausbildung verbunden. -/
  ausbildungMitStudium : Bool
  /-- Ein früherer Soldat auf Zeit. -/
  fruehererSoldatAufZeit : Bool
  /-- Einer der Gründe Nr. 1 bis 6 liegt vor. -/
  erstattungsgrundNr1Bis6 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the training condition fails;
    Holds only when all three conditions hold; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if f.ausbildungMitStudium then
    (if f.fruehererSoldatAufZeit && f.erstattungsgrundNr1Bis6
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- All three conditions hold. -/
def factsHolds : Facts :=
  { ausbildungMitStudium := true, fruehererSoldatAufZeit := true, erstattungsgrundNr1Bis6 := true }

/-- Same as factsHolds, but no ground Nr. 1 to 6 applies. -/
def factsNegated : Facts :=
  { ausbildungMitStudium := true, fruehererSoldatAufZeit := true, erstattungsgrundNr1Bis6 := false }

/-- No training combined with study or specialist training: the norm is not engaged. -/
def factsSilent : Facts :=
  { ausbildungMitStudium := false, fruehererSoldatAufZeit := true, erstattungsgrundNr1Bis6 := true }

/-- Non-empty Holds witness. -/
theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness. -/
theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary: two inputs differing only in the Nr. 1 to 6 condition give Holds and Negated. -/
theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsNegated = StatutoryVerdict.negated ∧
    factsHolds.fruehererSoldatAufZeit = factsNegated.fruehererSoldatAufZeit ∧
    factsHolds.ausbildungMitStudium = factsNegated.ausbildungMitStudium := by
  decide

/-- Holds forces every condition of § 56 Abs. 4 Satz 1. -/
theorem holds_requires_all_elements (f : Facts)
    (h : verdict f = StatutoryVerdict.holds) :
    f.ausbildungMitStudium = true ∧ f.fruehererSoldatAufZeit = true ∧
    f.erstattungsgrundNr1Bis6 = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the training condition is absent. -/
theorem silent_requires_no_training (f : Facts)
    (h : verdict f = StatutoryVerdict.silent) :
    f.ausbildungMitStudium = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.SgS56
