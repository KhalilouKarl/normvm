import NormVM.DeonticCore

-- VermG § 1 Abs. 6 Satz 1: persecution-related property claims, formal elements test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VermgS1

open NormVM.DeonticCore

/-- The five elements of VermG § 1 Abs. 6 Satz 1 as Boolean facts about one claim. -/
structure Section1Facts where
  /-- E1: Ansprüche von Bürgern und Vereinigungen. -/
  claimantCitizenOrAssociation : Bool
  /-- E2: Verfolgung aus rassischen, politischen, religiösen oder weltanschaulichen Gründen. -/
  persecutedOnListedGround : Bool
  /-- E3: Verfolgung in der Zeit vom 30. Januar 1933 bis zum 8. Mai 1945. -/
  persecutionInPeriod : Bool
  /-- E4: Vermögensverlust durch Zwangsverkäufe, Enteignungen oder auf andere Weise. -/
  propertyLost : Bool
  /-- E5: der Verlust erfolgte deshalb, also wegen der Verfolgung. -/
  lossCausedByPersecution : Bool
  deriving DecidableEq, Repr

/-- Number of the five elements that hold (0 to 5). -/
def Section1Facts.satisfiedCount (f : Section1Facts) : Nat :=
  cond f.claimantCitizenOrAssociation 1 0 + cond f.persecutedOnListedGround 1 0
    + cond f.persecutionInPeriod 1 0 + cond f.propertyLost 1 0
    + cond f.lossCausedByPersecution 1 0

/-- Three-valued verdict. Silent when E1 fails; Holds only when all five hold; otherwise Negated. -/
def section1Verdict (f : Section1Facts) : StatutoryVerdict :=
  if f.claimantCitizenOrAssociation then
    (if f.persecutedOnListedGround && f.persecutionInPeriod && f.propertyLost
        && f.lossCausedByPersecution
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No claim by a citizen or association: § 1 Abs. 6 is not engaged. -/
def factsSilent : Section1Facts :=
  { claimantCitizenOrAssociation := false, persecutedOnListedGround := true,
    persecutionInPeriod := true, propertyLost := true, lossCausedByPersecution := true }

/-- Persecution outside the stated period (4 of 5 elements). -/
def factsOutsidePeriod : Section1Facts :=
  { claimantCitizenOrAssociation := true, persecutedOnListedGround := true,
    persecutionInPeriod := false, propertyLost := true, lossCausedByPersecution := true }

/-- Persecution-related loss within the period (5 of 5 elements). -/
def factsClaim : Section1Facts :=
  { claimantCitizenOrAssociation := true, persecutedOnListedGround := true,
    persecutionInPeriod := true, propertyLost := true, lossCausedByPersecution := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section1Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the period element fails. -/
theorem negated_witness : section1Verdict factsOutsidePeriod = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all five elements hold. -/
theorem holds_witness : section1Verdict factsClaim = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the period element (E3) changes Holds to Negated. -/
theorem boundary_witness :
    factsClaim.satisfiedCount = 5 ∧ factsOutsidePeriod.satisfiedCount = 4 ∧
    section1Verdict factsClaim = StatutoryVerdict.holds ∧
    section1Verdict factsOutsidePeriod = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element of § 1 Abs. 6 Satz 1. -/
theorem holds_requires_all_elements (f : Section1Facts)
    (h : section1Verdict f = StatutoryVerdict.holds) :
    f.claimantCitizenOrAssociation = true ∧ f.persecutedOnListedGround = true ∧
    f.persecutionInPeriod = true ∧ f.propertyLost = true ∧
    f.lossCausedByPersecution = true := by
  cases f with
  | mk c p t l k =>
    cases c <;> cases p <;> cases t <;> cases l <;> cases k <;> revert h <;> decide

/-- Silent is reached only when E1 fails. -/
theorem silent_requires_no_claimant (f : Section1Facts)
    (h : section1Verdict f = StatutoryVerdict.silent) :
    f.claimantCitizenOrAssociation = false := by
  cases f with
  | mk c p t l k =>
    cases c <;> cases p <;> cases t <;> cases l <;> cases k <;> revert h <;> decide

end NormVM.Clusters.VermgS1
