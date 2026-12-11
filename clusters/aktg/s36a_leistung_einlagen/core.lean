import NormVM.DeonticCore

-- AktG § 36a Abs. 1 Satz 1 (Mindesteinzahlung bei Bareinlagen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS36a

open NormVM.DeonticCore

/-- Conditions of AktG § 36a Abs. 1 Satz 1 as facts about one contribution. Amounts in cents. -/
structure Section36aFacts where
  /-- Trigger: Bei Bareinlagen. -/
  cashContribution : Bool
  /-- Der eingeforderte Betrag (§ 36 Abs. 2), in Cent. -/
  calledAmountCents : Int
  /-- Der geringste Ausgabebetrag, in Cent. -/
  lowestIssueAmountCents : Int
  deriving DecidableEq, Repr

/-- Silent when the contribution is not a cash contribution;
    Holds when the called amount is at least one quarter (4 x called >= lowest);
    otherwise Negated. -/
def section36aVerdict (f : Section36aFacts) : StatutoryVerdict :=
  if f.cashContribution then
    (if 4 * f.calledAmountCents ≥ f.lowestIssueAmountCents
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No cash contribution: Abs. 1 is not engaged. -/
def factsSilent : Section36aFacts :=
  { cashContribution := false, calledAmountCents := 0, lowestIssueAmountCents := 0 }

/-- Cash contribution, called amount exactly one quarter of the lowest issue amount. -/
def factsHolds : Section36aFacts :=
  { cashContribution := true, calledAmountCents := 2500, lowestIssueAmountCents := 10000 }

/-- Cash contribution, called amount below one quarter of the lowest issue amount. -/
def factsBelowQuarter : Section36aFacts :=
  { cashContribution := true, calledAmountCents := 2499, lowestIssueAmountCents := 10000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section36aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section36aVerdict factsBelowQuarter = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section36aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the called amount moving from 2500 to 2499 cents (one quarter of 10000 cents
    minus one) turns Holds into Negated. Only calledAmountCents differs. -/
theorem boundary_witness :
    section36aVerdict factsHolds = StatutoryVerdict.holds ∧
    section36aVerdict factsBelowQuarter = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the quarter condition. -/
theorem holds_requires_all_elements (f : Section36aFacts)
    (h : section36aVerdict f = StatutoryVerdict.holds) :
    f.cashContribution = true ∧ 4 * f.calledAmountCents ≥ f.lowestIssueAmountCents := by
  unfold section36aVerdict at h
  by_cases hc : f.cashContribution = true
  · rw [if_pos hc] at h
    by_cases hq : 4 * f.calledAmountCents ≥ f.lowestIssueAmountCents
    · exact ⟨hc, hq⟩
    · rw [if_neg hq] at h
      cases h
  · rw [if_neg hc] at h
    cases h

/-- Silent is reached only when there is no cash contribution. -/
theorem silent_requires_no_cash_contribution (f : Section36aFacts)
    (h : section36aVerdict f = StatutoryVerdict.silent) :
    f.cashContribution = false := by
  unfold section36aVerdict at h
  by_cases hc : f.cashContribution = true
  · rw [if_pos hc] at h
    by_cases hq : 4 * f.calledAmountCents ≥ f.lowestIssueAmountCents
    · rw [if_pos hq] at h
      cases h
    · rw [if_neg hq] at h
      cases h
  · exact Bool.eq_false_iff.mpr hc

end NormVM.Clusters.AktgS36a
