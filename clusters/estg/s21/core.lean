import NormVM.DeonticCore

-- EStG § 21 Abs. 2 Satz 1 (Aufteilung der Nutzungsüberlassung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS21

open NormVM.DeonticCore

/-- Conditions of EStG § 21 Abs. 2 Satz 1 as facts about one letting. -/
structure Section21Facts where
  /-- Trigger: eine Wohnung wird zu Wohnzwecken überlassen. -/
  wohnungZuWohnzwecken : Bool
  /-- Entgelt als Anteil der ortsüblichen Marktmiete, in Basispunkten (5000 = 50 Prozent). -/
  entgeltAnteilBps : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no dwelling is let for residential purposes;
    Holds when the rent is below 50 percent of the local market rent (the split applies);
    otherwise Negated. -/
def section21Verdict (f : Section21Facts) : StatutoryVerdict :=
  if f.wohnungZuWohnzwecken then
    (if f.entgeltAnteilBps < 5000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No residential letting: § 21 Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section21Facts :=
  { wohnungZuWohnzwecken := false, entgeltAnteilBps := 4999 }

/-- Residential letting at 49.99 percent of the local market rent: the split applies. -/
def factsHolds : Section21Facts :=
  { wohnungZuWohnzwecken := true, entgeltAnteilBps := 4999 }

/-- Same letting at exactly 50 percent: the threshold is not undershot. -/
def factsAtThreshold : Section21Facts :=
  { wohnungZuWohnzwecken := true, entgeltAnteilBps := 5000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section21Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section21Verdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section21Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: one basis point more of rent (4999 to 5000) turns Holds into Negated. -/
theorem boundary_witness :
    section21Verdict factsHolds = StatutoryVerdict.holds ∧
    section21Verdict factsAtThreshold = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and a rent below 50 percent of the local market rent. -/
theorem holds_requires_all_elements (f : Section21Facts)
    (h : section21Verdict f = StatutoryVerdict.holds) :
    f.wohnungZuWohnzwecken = true ∧ f.entgeltAnteilBps < 5000 := by
  unfold section21Verdict at h
  split at h
  · rename_i hw
    split at h
    · rename_i hlt
      exact ⟨hw, hlt⟩
    · cases h
  · cases h

end NormVM.Clusters.EstgS21
