import NormVM.DeonticCore

-- AktG § 59 Abs. 2 (Abschlagszahlung auf den Bilanzgewinn): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS59

open NormVM.DeonticCore

/-- Conditions of AktG § 59 Abs. 2 as facts about one advance payment.
    Amounts are integer EUR cents. -/
structure AktgS59Facts where
  /-- Trigger: der Vorstand zahlt einen Abschlag. -/
  advancePaymentMade : Bool
  /-- Abs. 2 Satz 1: ein vorläufiger Abschluß ergibt einen Jahresüberschuß. -/
  preliminaryProfitShown : Bool
  /-- Amount of the advance payment (EUR cents). -/
  advanceAmountCents : Int
  /-- Abs. 2 Satz 2: Betrag, der von dem Jahresüberschuß nach Abzug der Gewinnrücklagen verbleibt (EUR cents). -/
  remainingProfitCents : Int
  /-- Abs. 2 Satz 3: vorjähriger Bilanzgewinn (EUR cents). -/
  priorYearProfitCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no advance payment is made (norm not engaged);
    Holds only when the surplus is shown and the advance is at most half of each of the two bases;
    otherwise Negated. -/
def aktgS59Verdict (f : AktgS59Facts) : StatutoryVerdict :=
  if f.advancePaymentMade then
    (if f.preliminaryProfitShown
        && decide (2 * f.advanceAmountCents ≤ f.remainingProfitCents)
        && decide (2 * f.advanceAmountCents ≤ f.priorYearProfitCents)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No advance payment: AktG § 59 Abs. 2 is not engaged. -/
def factsSilent : AktgS59Facts :=
  { advancePaymentMade := false, preliminaryProfitShown := false,
    advanceAmountCents := 9999, remainingProfitCents := 0, priorYearProfitCents := 0 }

/-- Advance of 5000 cents; half of the remaining surplus (10000) and half of the prior profit (12000)
    are not exceeded; surplus shown. -/
def factsHolds : AktgS59Facts :=
  { advancePaymentMade := true, preliminaryProfitShown := true,
    advanceAmountCents := 5000, remainingProfitCents := 10000, priorYearProfitCents := 12000 }

/-- Same as factsHolds, but the advance is one cent above half of the remaining surplus. -/
def factsAdvPlusOne : AktgS59Facts :=
  { advancePaymentMade := true, preliminaryProfitShown := true,
    advanceAmountCents := 5001, remainingProfitCents := 10000, priorYearProfitCents := 12000 }

/-- Advance paid, no surplus shown and the advance exceeds half of the remaining surplus. -/
def factsMultiFail : AktgS59Facts :=
  { advancePaymentMade := true, preliminaryProfitShown := false,
    advanceAmountCents := 8000, remainingProfitCents := 10000, priorYearProfitCents := 12000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : aktgS59Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : aktgS59Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : aktgS59Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: raising the advance by one cent from 5000 to 5001 turns Holds into Negated,
    because only the remaining-surplus cap (2 * advance <= remaining) changes. -/
theorem boundary_witness :
    aktgS59Verdict factsHolds = StatutoryVerdict.holds ∧
    aktgS59Verdict factsAdvPlusOne = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the surplus condition and both half-caps. -/
theorem holds_requires_all_elements (f : AktgS59Facts)
    (h : aktgS59Verdict f = StatutoryVerdict.holds) :
    f.advancePaymentMade = true ∧ f.preliminaryProfitShown = true ∧
    2 * f.advanceAmountCents ≤ f.remainingProfitCents ∧
    2 * f.advanceAmountCents ≤ f.priorYearProfitCents := by
  unfold aktgS59Verdict at h
  split at h
  · rename_i hT
    split at h
    · rename_i hC
      rw [Bool.and_eq_true, Bool.and_eq_true] at hC
      obtain ⟨⟨hP, hR⟩, hPr⟩ := hC
      exact ⟨hT, hP, of_decide_eq_true hR, of_decide_eq_true hPr⟩
    · cases h
  · cases h

/-- Silent is reached only when no advance payment is made. -/
theorem silent_requires_no_trigger (f : AktgS59Facts)
    (h : aktgS59Verdict f = StatutoryVerdict.silent) :
    f.advancePaymentMade = false := by
  unfold aktgS59Verdict at h
  split at h
  · split at h <;> cases h
  · rename_i hF
    exact Bool.eq_false_iff.mpr hF

end NormVM.Clusters.AktgS59
