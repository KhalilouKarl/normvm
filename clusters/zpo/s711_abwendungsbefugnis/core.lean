import NormVM.DeonticCore

-- ZPO § 711 Satz 1 (Abwendungsbefugnis): formal condition and consequence test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS711

open NormVM.DeonticCore

/-- The two elements of the modelled sentence as Boolean facts about one judgment. -/
structure Facts711 where
  /-- The case falls under § 708 Nr. 4 bis 11. -/
  caseUnder708Nr4To11 : Bool
  /-- The creditor has provided security before enforcement. -/
  creditorProvidedSecurity : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the case is outside § 708 Nr. 4 bis 11;
    Holds when it is inside and the creditor has not provided security; otherwise Negated. -/
def verdict711 (f : Facts711) : StatutoryVerdict :=
  if f.caseUnder708Nr4To11 then
    (if f.creditorProvidedSecurity then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- Case outside § 708 Nr. 4 bis 11: the sentence is not engaged. -/
def factsSilent : Facts711 :=
  { caseUnder708Nr4To11 := false, creditorProvidedSecurity := false }

/-- Case inside § 708 Nr. 4 bis 11, creditor has provided security. -/
def factsNegated : Facts711 :=
  { caseUnder708Nr4To11 := true, creditorProvidedSecurity := true }

/-- Case inside § 708 Nr. 4 bis 11, no security by the creditor. -/
def factsHolds : Facts711 :=
  { caseUnder708Nr4To11 := true, creditorProvidedSecurity := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : verdict711 factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: creditor security defeats the declaration. -/
theorem negated_witness : verdict711 factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: case inside the range, no creditor security. -/
theorem holds_witness : verdict711 factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transitions: flipping one element changes the verdict. -/
theorem boundary_witness :
    verdict711 factsHolds = StatutoryVerdict.holds ∧
    verdict711 { factsHolds with creditorProvidedSecurity := true } = StatutoryVerdict.negated ∧
    verdict711 { factsHolds with caseUnder708Nr4To11 := false } = StatutoryVerdict.silent := by
  decide

/-- Holds forces the case element and the absence of creditor security. -/
theorem holds_requires_case_and_no_security (f : Facts711)
    (h : verdict711 f = StatutoryVerdict.holds) :
    f.caseUnder708Nr4To11 = true ∧ f.creditorProvidedSecurity = false := by
  cases f with
  | mk c s =>
    cases c <;> cases s <;> revert h <;> decide

/-- Silent is reached only when the case is outside § 708 Nr. 4 bis 11. -/
theorem silent_requires_no_case (f : Facts711)
    (h : verdict711 f = StatutoryVerdict.silent) :
    f.caseUnder708Nr4To11 = false := by
  cases f with
  | mk c s =>
    cases c <;> cases s <;> revert h <;> decide

end NormVM.Clusters.ZpoS711
