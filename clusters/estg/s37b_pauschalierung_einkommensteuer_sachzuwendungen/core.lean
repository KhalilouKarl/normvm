import NormVM.DeonticCore

-- EStG § 37b Abs. 1 (Pauschalierung der Einkommensteuer bei Sachzuwendungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS37b

open NormVM.DeonticCore

/-- Conditions of EStG § 37b Abs. 1 as facts about one benefit. Amounts in cents. -/
structure Section37bFacts where
  /-- Trigger: nicht in Geld bestehende betrieblich veranlasste Zuwendung oder Geschenk nach § 4 Abs. 5 Satz 1 Nr. 1. -/
  inKindBusinessBenefit : Bool
  /-- Satz 3 Nr. 1: Aufwendungen je Empfänger und Wirtschaftsjahr, in Cent. -/
  recipientYearExpensesCents : Int
  /-- Satz 3 Nr. 2: Aufwendungen für die einzelne Zuwendung, in Cent. -/
  singleGiftExpensesCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the benefit is not an in-kind business benefit or gift;
    Holds only when both expense amounts are at most 10 000 Euro (1 000 000 cents);
    otherwise Negated. -/
def section37bVerdict (f : Section37bFacts) : StatutoryVerdict :=
  if f.inKindBusinessBenefit then
    (if decide (f.recipientYearExpensesCents ≤ 1000000)
        && decide (f.singleGiftExpensesCents ≤ 1000000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No in-kind business benefit: § 37b Abs. 1 is not engaged. -/
def factsSilent : Section37bFacts :=
  { inKindBusinessBenefit := false, recipientYearExpensesCents := 0,
    singleGiftExpensesCents := 0 }

/-- In-kind business benefit with both expense amounts well below the limit. -/
def factsHolds : Section37bFacts :=
  { inKindBusinessBenefit := true, recipientYearExpensesCents := 500000,
    singleGiftExpensesCents := 100000 }

/-- Both expense amounts exactly at the limit of 10 000 Euro. -/
def factsAtLimit : Section37bFacts :=
  { inKindBusinessBenefit := true, recipientYearExpensesCents := 1000000,
    singleGiftExpensesCents := 1000000 }

/-- Same as factsAtLimit, but the single-benefit expenses exceed the limit by one cent. -/
def factsOverLimit : Section37bFacts :=
  { inKindBusinessBenefit := true, recipientYearExpensesCents := 1000000,
    singleGiftExpensesCents := 1000001 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section37bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section37bVerdict factsOverLimit = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section37bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the single-benefit expenses at 10 000 Euro give Holds; one cent more gives Negated.
    Only singleGiftExpensesCents differs. -/
theorem boundary_witness :
    section37bVerdict factsAtLimit = StatutoryVerdict.holds ∧
    section37bVerdict factsOverLimit = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both amount limits. -/
theorem holds_requires_all_elements (f : Section37bFacts)
    (h : section37bVerdict f = StatutoryVerdict.holds) :
    f.inKindBusinessBenefit = true ∧ f.recipientYearExpensesCents ≤ 1000000 ∧
    f.singleGiftExpensesCents ≤ 1000000 := by
  unfold section37bVerdict at h
  split at h
  · rename_i hb
    split at h
    · rename_i hl
      rw [Bool.and_eq_true] at hl
      exact ⟨hb, of_decide_eq_true hl.1, of_decide_eq_true hl.2⟩
    · exact absurd h (by decide)
  · exact absurd h (by decide)

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_benefit (f : Section37bFacts)
    (h : section37bVerdict f = StatutoryVerdict.silent) :
    f.inKindBusinessBenefit = false := by
  unfold section37bVerdict at h
  split at h
  · split at h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
  · rename_i hb
    exact Bool.eq_false_iff.mpr hb

end NormVM.Clusters.EstgS37b
