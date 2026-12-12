import NormVM.DeonticCore

-- ZPO § 758a Abs. 1 (richterliche Durchsuchungsanordnung für die Wohnung des Schuldners): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS758a

open NormVM.DeonticCore

/-- Conditions of ZPO § 758a Abs. 1 as Boolean facts about one search. -/
structure Section758aFacts where
  /-- Trigger: die Durchsuchung der Wohnung des Schuldners erfolgt ohne dessen Einwilligung. -/
  searchWithoutConsent : Bool
  /-- Satz 1: Anordnung des Richters bei dem Amtsgericht liegt vor. -/
  judicialOrderObtained : Bool
  /-- Satz 2: die Einholung der Anordnung würde den Erfolg der Durchsuchung gefährden. -/
  orderDelayEndangersSuccess : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the search does not take place without consent;
    Holds when a judicial order exists or obtaining it would endanger the search;
    otherwise Negated. -/
def section758aVerdict (f : Section758aFacts) : StatutoryVerdict :=
  if f.searchWithoutConsent then
    (if f.judicialOrderObtained || f.orderDelayEndangersSuccess
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Search with consent: § 758a Abs. 1 is not engaged. -/
def factsSilent : Section758aFacts :=
  { searchWithoutConsent := false, judicialOrderObtained := false,
    orderDelayEndangersSuccess := false }

/-- Search without consent, judicial order obtained. -/
def factsHolds : Section758aFacts :=
  { searchWithoutConsent := true, judicialOrderObtained := true,
    orderDelayEndangersSuccess := false }

/-- Search without consent, no order, and obtaining an order would not endanger the search. -/
def factsNegated : Section758aFacts :=
  { searchWithoutConsent := true, judicialOrderObtained := false,
    orderDelayEndangersSuccess := false }

/-- Same as factsNegated, but obtaining the order would endanger the search (Satz 2). -/
def factsDelayHolds : Section758aFacts :=
  { searchWithoutConsent := true, judicialOrderObtained := false,
    orderDelayEndangersSuccess := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section758aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section758aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section758aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 condition from absent to present turns Negated into Holds. -/
theorem boundary_witness :
    section758aVerdict factsNegated = StatutoryVerdict.negated ∧
    section758aVerdict factsDelayHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the search to be without consent and at least one alternative of Abs. 1 to hold. -/
theorem holds_requires_alternative (f : Section758aFacts)
    (h : section758aVerdict f = StatutoryVerdict.holds) :
    f.searchWithoutConsent = true ∧
    (f.judicialOrderObtained = true ∨ f.orderDelayEndangersSuccess = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the search is not without consent. -/
theorem silent_requires_consent (f : Section758aFacts)
    (h : section758aVerdict f = StatutoryVerdict.silent) :
    f.searchWithoutConsent = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS758a
