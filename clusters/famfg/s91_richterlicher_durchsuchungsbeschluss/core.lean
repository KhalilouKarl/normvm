import NormVM.DeonticCore

-- FamFG § 91 Abs. 1 (Durchsuchung der Wohnung des Verpflichteten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS91

open NormVM.DeonticCore

/-- Conditions of FamFG § 91 Abs. 1 as Boolean facts about one search. -/
structure S91Facts where
  /-- Trigger: die Wohnung des Verpflichteten wird ohne dessen Einwilligung durchsucht. -/
  searchWithoutConsent : Bool
  /-- Satz 1: für die Durchsuchung liegt ein richterlicher Beschluss vor. -/
  judicialOrderIssued : Bool
  /-- Satz 2: der Erlass des Beschlusses würde den Erfolg der Durchsuchung gefährden. -/
  orderWouldEndangerSuccess : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the search takes place with consent;
    Holds when a judicial order exists or its prior issue would endanger the search;
    otherwise Negated. -/
def s91Verdict (f : S91Facts) : StatutoryVerdict :=
  if f.searchWithoutConsent then
    (if f.judicialOrderIssued || f.orderWouldEndangerSuccess
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No search without consent: § 91 Abs. 1 is not engaged. -/
def factsSilent : S91Facts :=
  { searchWithoutConsent := false, judicialOrderIssued := false,
    orderWouldEndangerSuccess := false }

/-- Search without consent under a judicial order. -/
def factsHoldsOrder : S91Facts :=
  { searchWithoutConsent := true, judicialOrderIssued := true,
    orderWouldEndangerSuccess := false }

/-- Search without consent, no order, but the order would endanger the search. -/
def factsHoldsEndanger : S91Facts :=
  { searchWithoutConsent := true, judicialOrderIssued := false,
    orderWouldEndangerSuccess := true }

/-- Search without consent, no order, and no endangerment of the search. -/
def factsNegated : S91Facts :=
  { searchWithoutConsent := true, judicialOrderIssued := false,
    orderWouldEndangerSuccess := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : s91Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s91Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s91Verdict factsHoldsOrder = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the judicial order from present to absent turns Holds into Negated
    (the endangerment alternative is absent in both facts). -/
theorem boundary_witness :
    s91Verdict factsHoldsOrder = StatutoryVerdict.holds ∧
    s91Verdict { factsHoldsOrder with judicialOrderIssued := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the search to be engaged and at least one of the two alternatives of Satz 1 and
    Satz 2 to hold. -/
theorem holds_requires_trigger_and_alternative (f : S91Facts)
    (h : s91Verdict f = StatutoryVerdict.holds) :
    f.searchWithoutConsent = true ∧
    (f.judicialOrderIssued = true ∨ f.orderWouldEndangerSuccess = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the search is not without consent. -/
theorem silent_requires_no_search (f : S91Facts)
    (h : s91Verdict f = StatutoryVerdict.silent) :
    f.searchWithoutConsent = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS91
