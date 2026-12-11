import NormVM.DeonticCore

-- ZPO § 59 (Streitgenossenschaft): formal joinder conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS59

open NormVM.DeonticCore

/-- Conditions of ZPO § 59 as Boolean facts about one joinder situation. -/
structure Section59Facts where
  /-- Trigger: mehrere Personen werden als Streitgenossen beteiligt. -/
  severalPersons : Bool
  /-- Erste Alternative: hinsichtlich des Streitgegenstandes in Rechtsgemeinschaft stehen. -/
  legalCommunity : Bool
  /-- Zweite Alternative: aus demselben tatsächlichen und rechtlichen Grund berechtigt oder verpflichtet sein. -/
  sameFactualLegalGround : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when several persons are not joined;
    Holds when at least one basis of § 59 holds; otherwise Negated. -/
def section59Verdict (f : Section59Facts) : StatutoryVerdict :=
  if f.severalPersons then
    (if f.legalCommunity || f.sameFactualLegalGround
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No joinder of several persons: § 59 is not engaged. -/
def factsSilent : Section59Facts :=
  { severalPersons := false, legalCommunity := false, sameFactualLegalGround := false }

/-- Several persons, in legal community only. -/
def factsHoldsLegal : Section59Facts :=
  { severalPersons := true, legalCommunity := true, sameFactualLegalGround := false }

/-- Several persons, same factual and legal ground only. -/
def factsHoldsGround : Section59Facts :=
  { severalPersons := true, legalCommunity := false, sameFactualLegalGround := true }

/-- Several persons, both bases present. -/
def factsHoldsBoth : Section59Facts :=
  { severalPersons := true, legalCommunity := true, sameFactualLegalGround := true }

/-- Several persons, neither basis present. -/
def factsNegated : Section59Facts :=
  { severalPersons := true, legalCommunity := false, sameFactualLegalGround := false }

/-- Trigger flip: no several persons, but the legal community is present. -/
def factsTriggerFlip : Section59Facts :=
  { severalPersons := false, legalCommunity := true, sameFactualLegalGround := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section59Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section59Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section59Verdict factsHoldsLegal = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the legal-community element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section59Verdict factsHoldsLegal = StatutoryVerdict.holds ∧
    section59Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces several persons and at least one of the two bases. -/
theorem holds_requires_all_elements (f : Section59Facts)
    (h : section59Verdict f = StatutoryVerdict.holds) :
    f.severalPersons = true ∧ (f.legalCommunity = true ∨ f.sameFactualLegalGround = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when several persons are not joined. -/
theorem silent_requires_no_persons (f : Section59Facts)
    (h : section59Verdict f = StatutoryVerdict.silent) :
    f.severalPersons = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS59
