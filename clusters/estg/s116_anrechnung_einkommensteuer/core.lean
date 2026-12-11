import NormVM.DeonticCore

-- EStG § 116 Abs. 2 (Auszahlung des Erstattungsbetrages nach der Anrechnung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS116

open NormVM.DeonticCore

/-- Conditions of EStG § 116 Abs. 2 as facts about one assessment. Amounts are euro cents. -/
structure Section116Facts where
  /-- Trigger: eine nach § 115 Absatz 1 festgesetzte Energiepreispauschale liegt vor. -/
  eppFestgesetzt : Bool
  /-- Die festgesetzte Energiepreispauschale (Euro-Cent). -/
  eppCents : Int
  /-- Die festgesetzte Einkommensteuer (Euro-Cent). -/
  estCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no lump sum under § 115 Abs. 1 was assessed;
    Holds only when the lump sum exceeds the assessed income tax after the set-off;
    otherwise Negated. -/
def section116Verdict (f : Section116Facts) : StatutoryVerdict :=
  if f.eppFestgesetzt then
    (if f.estCents < f.eppCents then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No lump sum assessed: § 116 Abs. 2 is not engaged. -/
def factsSilent : Section116Facts :=
  { eppFestgesetzt := false, eppCents := 0, estCents := 0 }

/-- Lump sum exceeds the assessed income tax: a refund arises after the set-off. -/
def factsHolds : Section116Facts :=
  { eppFestgesetzt := true, eppCents := 30000, estCents := 10000 }

/-- Lump sum below the assessed income tax: no refund after the set-off. -/
def factsMultiFail : Section116Facts :=
  { eppFestgesetzt := true, eppCents := 0, estCents := 10000 }

/-- Boundary, lower side: lump sum equal to the income tax, no refund. -/
def factsEqual : Section116Facts :=
  { eppFestgesetzt := true, eppCents := 10000, estCents := 10000 }

/-- Boundary, upper side: lump sum one cent above the income tax, refund. -/
def factsEqualPlusOne : Section116Facts :=
  { eppFestgesetzt := true, eppCents := 10001, estCents := 10000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section116Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section116Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section116Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: lump sum one cent above the income tax gives Holds; equal amounts give Negated. -/
theorem boundary_witness :
    section116Verdict factsEqualPlusOne = StatutoryVerdict.holds ∧
    section116Verdict factsEqual = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the strict excess of the lump sum over the income tax. -/
theorem holds_requires_all_elements (f : Section116Facts)
    (h : section116Verdict f = StatutoryVerdict.holds) :
    f.eppFestgesetzt = true ∧ f.estCents < f.eppCents := by
  unfold section116Verdict at h
  split at h
  · rename_i ht
    split at h
    · rename_i hc
      exact ⟨ht, hc⟩
    · cases h
  · cases h

/-- Silent is reached only when no lump sum under § 115 Abs. 1 was assessed. -/
theorem silent_requires_trigger_absent (f : Section116Facts)
    (h : section116Verdict f = StatutoryVerdict.silent) :
    f.eppFestgesetzt = false := by
  unfold section116Verdict at h
  split at h
  · split at h <;> cases h
  · rename_i ht
    exact Bool.eq_false_iff.mpr ht

end NormVM.Clusters.EstgS116
