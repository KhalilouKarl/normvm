import NormVM.DeonticCore

-- EStG § 86 Abs. 1 Satz 1 (Kürzung der Zulage bei nicht geleistetem Mindesteigenbeitrag).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS86

open NormVM.DeonticCore

/-- Conditions of EStG § 86 Abs. 1 Satz 1 as facts about one Zulageberechtigter and one year.
    Amounts are in cents. -/
structure Section86Facts where
  /-- Trigger: der Zulageberechtigte hat Anspruch auf eine Zulage nach den §§ 84 und 85. -/
  zulageberechtigt : Bool
  /-- Geleistete Altersvorsorgebeiträge im Jahr (Cent). -/
  altersvorsorgebeitraegeCents : Int
  /-- Mindesteigenbeitrag nach Abs. 1 Satz 2 und 5, bereits ermittelt (Cent). -/
  mindesteigenbeitragCents : Int
  deriving DecidableEq, Repr

/-- Silent when the Zulage is not in question; Holds when the Altersvorsorgebeiträge are
    below the Mindesteigenbeitrag (the Zulage is reduced); otherwise Negated. -/
def section86Verdict (f : Section86Facts) : StatutoryVerdict :=
  if f.zulageberechtigt then
    (if f.altersvorsorgebeitraegeCents < f.mindesteigenbeitragCents
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Zulage entitlement: § 86 Abs. 1 is not engaged. -/
def factsSilent : Section86Facts :=
  { zulageberechtigt := false, altersvorsorgebeitraegeCents := 12000,
    mindesteigenbeitragCents := 6000 }

/-- Entitled, no contribution made, Mindesteigenbeitrag at the Sockelbetrag of 60 Euro. -/
def factsHolds : Section86Facts :=
  { zulageberechtigt := true, altersvorsorgebeitraegeCents := 0,
    mindesteigenbeitragCents := 6000 }

/-- Entitled, contributions equal to the Mindesteigenbeitrag. -/
def factsEqual : Section86Facts :=
  { zulageberechtigt := true, altersvorsorgebeitraegeCents := 6000,
    mindesteigenbeitragCents := 6000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section86Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section86Verdict factsEqual = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section86Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: contributions one cent below the Mindesteigenbeitrag give Holds, the
    Mindesteigenbeitrag itself gives Negated. -/
theorem boundary_witness :
    section86Verdict { zulageberechtigt := true, altersvorsorgebeitraegeCents := 5999,
                       mindesteigenbeitragCents := 6000 } = StatutoryVerdict.holds ∧
    section86Verdict { zulageberechtigt := true, altersvorsorgebeitraegeCents := 6000,
                       mindesteigenbeitragCents := 6000 } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the entitlement and contributions below the Mindesteigenbeitrag. -/
theorem holds_requires_all_elements (f : Section86Facts)
    (h : section86Verdict f = StatutoryVerdict.holds) :
    f.zulageberechtigt = true ∧
    f.altersvorsorgebeitraegeCents < f.mindesteigenbeitragCents := by
  unfold section86Verdict at h
  split at h
  · rename_i hz
    split at h
    · rename_i hb
      exact ⟨hz, hb⟩
    · exact absurd h (by decide)
  · exact absurd h (by decide)

/-- Silent is reached only when the Zulage entitlement is absent. -/
theorem silent_requires_no_entitlement (f : Section86Facts)
    (h : section86Verdict f = StatutoryVerdict.silent) :
    f.zulageberechtigt = false := by
  unfold section86Verdict at h
  split at h
  · exact absurd h (by split <;> decide)
  · rename_i hz
    exact Bool.eq_false_iff.mpr hz

end NormVM.Clusters.EstgS86
