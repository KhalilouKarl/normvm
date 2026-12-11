import NormVM.DeonticCore

-- BEEG § 2 Abs. 2 Satz 1 (Erhöhung des Prozentsatzes bei geringem Einkommen vor der Geburt).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BeegS2

open NormVM.DeonticCore

/-- The two condition elements of BEEG § 2 Abs. 2 Satz 1 about one eligible person. -/
structure Section2Facts where
  /-- E1: Einkommen aus Erwerbstätigkeit vor der Geburt liegt vor (Bezugsgröße des Abs. 2). -/
  preBirthEmploymentIncome : Bool
  /-- E2: Höhe des Einkommens aus Erwerbstätigkeit vor der Geburt in Eurocent. -/
  preBirthIncomeCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict for Abs. 2 Satz 1. Silent when E1 fails;
    Holds when E1 holds and E2 is below 1 000 Euro (100 000 cents); otherwise Negated. -/
def section2Verdict (f : Section2Facts) : StatutoryVerdict :=
  if f.preBirthEmploymentIncome then
    (if f.preBirthIncomeCents < 100000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Eligible person with pre-birth income of 500 Euro: the Abs. 2 Satz 1 increase applies. -/
def factsBelow : Section2Facts :=
  { preBirthEmploymentIncome := true, preBirthIncomeCents := 50000 }

/-- Eligible person with pre-birth income of exactly 1 000 Euro: the threshold is not undershot. -/
def factsAtThreshold : Section2Facts :=
  { preBirthEmploymentIncome := true, preBirthIncomeCents := 100000 }

/-- No pre-birth employment income: Abs. 2 Satz 1 is not engaged. -/
def factsNoIncome : Section2Facts :=
  { preBirthEmploymentIncome := false, preBirthIncomeCents := 50000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section2Verdict factsNoIncome = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: pre-birth income at the threshold is not below 1 000 Euro. -/
theorem negated_witness : section2Verdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: pre-birth income of 500 Euro. -/
theorem holds_witness : section2Verdict factsBelow = StatutoryVerdict.holds := by
  decide

/-- Boundary at the 1 000 Euro threshold: 99 999 cents (holds) versus 100 000 cents (negated),
    differing in the single integer element. -/
theorem boundary_witness :
    section2Verdict { preBirthEmploymentIncome := true, preBirthIncomeCents := 99999 }
      = StatutoryVerdict.holds ∧
    section2Verdict { preBirthEmploymentIncome := true, preBirthIncomeCents := 100000 }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1 and places E2 strictly below the 1 000 Euro threshold. -/
theorem holds_requires_income_and_threshold (f : Section2Facts)
    (h : section2Verdict f = StatutoryVerdict.holds) :
    f.preBirthEmploymentIncome = true ∧ f.preBirthIncomeCents < 100000 := by
  unfold section2Verdict at h
  by_cases he : f.preBirthEmploymentIncome = true
  · rw [if_pos he] at h
    by_cases hc : f.preBirthIncomeCents < 100000
    · exact ⟨he, hc⟩
    · rw [if_neg hc] at h
      exact absurd h (by decide)
  · rw [if_neg he] at h
    exact absurd h (by decide)

/-- Silent is reached only when E1 is absent. -/
theorem silent_requires_no_income (f : Section2Facts)
    (h : section2Verdict f = StatutoryVerdict.silent) :
    f.preBirthEmploymentIncome = false := by
  unfold section2Verdict at h
  by_cases he : f.preBirthEmploymentIncome = true
  · rw [if_pos he] at h
    by_cases hc : f.preBirthIncomeCents < 100000
    · rw [if_pos hc] at h
      exact absurd h (by decide)
    · rw [if_neg hc] at h
      exact absurd h (by decide)
  · exact Bool.eq_false_iff.mpr he

end NormVM.Clusters.BeegS2
