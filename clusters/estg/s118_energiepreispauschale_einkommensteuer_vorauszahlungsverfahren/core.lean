import NormVM.DeonticCore

-- EStG § 118 Abs. 1 Satz 2 (Energiepreispauschale bei festgesetzten Vorauszahlungen unter 300 Euro).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS118

open NormVM.DeonticCore

/-- Facts of EStG § 118 Abs. 1: the trigger of Satz 1 and the amount of Satz 2 (in cents). -/
structure Section118Facts where
  /-- Trigger (Satz 1): eine Einkommensteuer-Vorauszahlung auch für Einkünfte aus § 13, § 15 oder § 18
      für den 10. September 2022 ist festgesetzt worden. -/
  prepaymentSet : Bool
  /-- Satz 2: die für den 10. September 2022 festgesetzten Vorauszahlungen, in Cent. -/
  prepaymentsCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no prepayment was set for the date (Abs. 1 Satz 1 not engaged);
    Holds when the prepayments are below 300 Euro (30000 cents), so that the reduction to 0 Euro
    applies; otherwise Negated. -/
def estgS118Verdict (f : Section118Facts) : StatutoryVerdict :=
  if f.prepaymentSet then
    (if f.prepaymentsCents < 30000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No prepayment set for 10 September 2022 under § 13, § 15 or § 18: Abs. 1 is not engaged. -/
def factsSilent : Section118Facts :=
  { prepaymentSet := false, prepaymentsCents := 15000 }

/-- Prepayment set and below 300 Euro (15000 cents). -/
def factsHolds : Section118Facts :=
  { prepaymentSet := true, prepaymentsCents := 15000 }

/-- Prepayment set and exactly 300 Euro (30000 cents): the threshold is not undercut. -/
def factsAtThreshold : Section118Facts :=
  { prepaymentSet := true, prepaymentsCents := 30000 }

/-- Prepayment set and one cent below 300 Euro (29999 cents). -/
def factsJustBelow : Section118Facts :=
  { prepaymentSet := true, prepaymentsCents := 29999 }

/-- Non-empty Silent witness. -/
theorem silent_witness : estgS118Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : estgS118Verdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : estgS118Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: 29999 cents gives Holds, 30000 cents gives Negated (only the amount differs). -/
theorem boundary_witness :
    estgS118Verdict factsJustBelow = StatutoryVerdict.holds ∧
    estgS118Verdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and an amount below 300 Euro. -/
theorem holds_requires_trigger_and_threshold (f : Section118Facts)
    (h : estgS118Verdict f = StatutoryVerdict.holds) :
    f.prepaymentSet = true ∧ f.prepaymentsCents < 30000 := by
  unfold estgS118Verdict at h
  split at h
  · rename_i ha
    split at h
    · rename_i hn
      exact ⟨ha, hn⟩
    · cases h
  · cases h

/-- Silent is reached only when no prepayment was set for the date. -/
theorem silent_requires_no_trigger (f : Section118Facts)
    (h : estgS118Verdict f = StatutoryVerdict.silent) :
    f.prepaymentSet = false := by
  unfold estgS118Verdict at h
  split at h
  · split at h
    · cases h
    · cases h
  · rename_i ha
    exact Bool.eq_false_iff.mpr ha

end NormVM.Clusters.EstgS118
